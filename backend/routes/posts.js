const express = require('express');
const router = express.Router();
const pool = require('../db');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');

// ─── Multer setup (images & videos) ─────────────────────────────────────────
const storage = multer.diskStorage({
    destination: (req, file, cb) => cb(null, 'uploads/'),
    filename: (req, file, cb) => cb(null, `post_${Date.now()}${path.extname(file.originalname)}`),
});
const upload = multer({ storage, limits: { fileSize: 100 * 1024 * 1024 } }); // 100 MB

// ─── Auth middleware ─────────────────────────────────────────────────────────
function authMiddleware(req, res, next) {
    const authHeader = req.headers['authorization'];
    if (!authHeader) return res.status(401).json({ message: 'Token manquant' });
    const token = authHeader.split(' ')[1];
    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.userId = decoded.user.id;
        next();
    } catch (e) {
        return res.status(401).json({ message: 'Token invalide' });
    }
}

// ═══════════════════════════════════════════════════════════════════════════
//  POSTS
// ═══════════════════════════════════════════════════════════════════════════

// GET /api/posts  — news feed (newest first)
router.get('/', authMiddleware, async (req, res) => {
    try {
        const userId = req.userId;
        const [posts] = await pool.query(`
            SELECT
                p.*,
                u.nom AS author_name,
                (SELECT COUNT(*) FROM post_reactions pr WHERE pr.post_id = p.id)      AS reactions_count,
                (SELECT COUNT(*) FROM post_comments pc WHERE pc.post_id = p.id)       AS comments_count,
                (SELECT reaction_type FROM post_reactions pr2
                 WHERE pr2.post_id = p.id AND pr2.user_id = ? LIMIT 1)               AS my_reaction
            FROM posts p
            JOIN users u ON u.id = p.user_id
            WHERE p.id NOT IN (SELECT post_id FROM hidden_posts WHERE user_id = ?)
            ORDER BY p.created_at DESC
        `, [userId, userId]);

        // Fetch media for each post
        const postIds = posts.map(p => p.id);
        let mediaMap = {};
        if (postIds.length > 0) {
            const [mediaRows] = await pool.query(
                `SELECT * FROM post_media WHERE post_id IN (${postIds.map(() => '?').join(',')})`,
                postIds
            );
            mediaRows.forEach(m => {
                if (!mediaMap[m.post_id]) mediaMap[m.post_id] = [];
                mediaMap[m.post_id].push(m);
            });
        }

        const result = posts.map(p => ({ ...p, media: mediaMap[p.id] || [] }));
        res.json(result);
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// POST /api/posts  — create post (multipart/form-data)
router.post('/', authMiddleware, upload.array('media', 10), async (req, res) => {
    try {
        const { content } = req.body;
        const userId = req.userId;
        const files = req.files || [];

        const [result] = await pool.query(
            'INSERT INTO posts (user_id, content) VALUES (?, ?)',
            [userId, content || '']
        );
        const postId = result.insertId;

        for (const file of files) {
            const ext = path.extname(file.originalname).toLowerCase();
            const mediaType = ['.mp4', '.mov', '.avi', '.mkv'].includes(ext) ? 'video' : 'image';
            await pool.query(
                'INSERT INTO post_media (post_id, media_url, media_type) VALUES (?, ?, ?)',
                [postId, `/uploads/${file.filename}`, mediaType]
            );
        }

        res.status(201).json({ id: postId, message: 'Publication créée avec succès' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// PUT /api/posts/:id — edit post
router.put('/:id', authMiddleware, async (req, res) => {
    try {
        const { content } = req.body;
        const [posts] = await pool.query('SELECT * FROM posts WHERE id = ?', [req.params.id]);
        if (!posts.length) return res.status(404).json({ message: 'Publication introuvable' });
        if (posts[0].user_id !== req.userId) return res.status(403).json({ message: 'Non autorisé' });

        await pool.query('UPDATE posts SET content = ? WHERE id = ?', [content, req.params.id]);
        res.json({ message: 'Publication mise à jour' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// POST /api/posts/hide — hide post for current user
router.post('/hide', authMiddleware, async (req, res) => {
    try {
        const { post_id } = req.body;
        await pool.query(
            'INSERT IGNORE INTO hidden_posts (user_id, post_id) VALUES (?, ?)',
            [req.userId, post_id]
        );
        res.json({ message: 'Publication masquée' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// DELETE /api/posts/:id
router.delete('/:id', authMiddleware, async (req, res) => {
    try {
        const [posts] = await pool.query('SELECT * FROM posts WHERE id = ?', [req.params.id]);
        if (!posts.length) return res.status(404).json({ message: 'Publication introuvable' });
        if (posts[0].user_id !== req.userId) return res.status(403).json({ message: 'Non autorisé' });
        await pool.query('DELETE FROM posts WHERE id = ?', [req.params.id]);
        res.json({ message: 'Publication supprimée' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  REACTIONS  (like / love / haha / wow / sad)
// ═══════════════════════════════════════════════════════════════════════════

// POST /api/posts/:id/react
router.post('/:id/react', authMiddleware, async (req, res) => {
    try {
        const { reaction_type } = req.body; // 'like','love','haha','wow','sad'
        const postId = req.params.id;
        const userId = req.userId;

        const [existing] = await pool.query(
            'SELECT * FROM post_reactions WHERE post_id = ? AND user_id = ?',
            [postId, userId]
        );

        if (existing.length > 0) {
            if (existing[0].reaction_type === reaction_type) {
                // Same reaction → toggle off
                await pool.query('DELETE FROM post_reactions WHERE post_id = ? AND user_id = ?', [postId, userId]);
                return res.json({ action: 'removed' });
            } else {
                // Different reaction → update
                await pool.query(
                    'UPDATE post_reactions SET reaction_type = ? WHERE post_id = ? AND user_id = ?',
                    [reaction_type, postId, userId]
                );
                return res.json({ action: 'updated', reaction_type });
            }
        }

        await pool.query(
            'INSERT INTO post_reactions (post_id, user_id, reaction_type) VALUES (?, ?, ?)',
            [postId, userId, reaction_type]
        );
        res.json({ action: 'added', reaction_type });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// GET /api/posts/:id/reactions — reaction counts per type
router.get('/:id/reactions', authMiddleware, async (req, res) => {
    try {
        const [rows] = await pool.query(
            `SELECT reaction_type, COUNT(*) AS count
             FROM post_reactions WHERE post_id = ?
             GROUP BY reaction_type`,
            [req.params.id]
        );
        res.json(rows);
    } catch (e) {
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  COMMENTS
// ═══════════════════════════════════════════════════════════════════════════

// GET /api/posts/:id/comments
router.get('/:id/comments', authMiddleware, async (req, res) => {
    try {
        const [comments] = await pool.query(`
            SELECT pc.*, u.nom AS author_name
            FROM post_comments pc
            JOIN users u ON u.id = pc.user_id
            WHERE pc.post_id = ?
            ORDER BY pc.created_at ASC
        `, [req.params.id]);
        res.json(comments);
    } catch (e) {
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// POST /api/posts/:id/comments
router.post('/:id/comments', authMiddleware, async (req, res) => {
    try {
        const { content } = req.body;
        if (!content?.trim()) return res.status(400).json({ message: 'Commentaire vide' });
        const [result] = await pool.query(
            'INSERT INTO post_comments (post_id, user_id, content) VALUES (?, ?, ?)',
            [req.params.id, req.userId, content]
        );
        const [rows] = await pool.query(`
            SELECT pc.*, u.nom AS author_name
            FROM post_comments pc JOIN users u ON u.id = pc.user_id
            WHERE pc.id = ?
        `, [result.insertId]);
        res.status(201).json(rows[0]);
    } catch (e) {
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// DELETE /api/posts/comments/:commentId
router.delete('/comments/:commentId', authMiddleware, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM post_comments WHERE id = ?', [req.params.commentId]);
        if (!rows.length) return res.status(404).json({ message: 'Commentaire introuvable' });
        if (rows[0].user_id !== req.userId) return res.status(403).json({ message: 'Non autorisé' });
        await pool.query('DELETE FROM post_comments WHERE id = ?', [req.params.commentId]);
        res.json({ message: 'Commentaire supprimé' });
    } catch (e) {
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

module.exports = router;
