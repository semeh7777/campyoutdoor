const express = require('express');
const router = express.Router();
const pool = require('../db');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');

// ─── Multer setup ─────────────────────────────────────────────────────────────
const storage = multer.diskStorage({
    destination: (req, file, cb) => cb(null, 'uploads/'),
    filename: (req, file, cb) => cb(null, `story_${Date.now()}${path.extname(file.originalname)}`),
});
const upload = multer({ storage, limits: { fileSize: 100 * 1024 * 1024 } });

// ─── Auth middleware ──────────────────────────────────────────────────────────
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
//  GET /api/stories  — All active stories grouped by user (last 24h)
// ═══════════════════════════════════════════════════════════════════════════
router.get('/', authMiddleware, async (req, res) => {
    try {
        const userId = req.userId;

        // Get all active stories (not expired), newest first
        const [stories] = await pool.query(`
            SELECT
                s.*,
                u.nom AS author_name,
                (SELECT url FROM photos p WHERE p.user_id = s.user_id ORDER BY p.created_at DESC LIMIT 1) AS author_avatar,
                (SELECT COUNT(*) FROM story_reactions sr WHERE sr.story_id = s.id) AS reactions_count,
                (SELECT COUNT(*) FROM story_replies srp WHERE srp.story_id = s.id) AS replies_count,
                (SELECT COUNT(*) FROM story_views sv WHERE sv.story_id = s.id) AS views_count,
                (SELECT reaction_type FROM story_reactions sr2 WHERE sr2.story_id = s.id AND sr2.user_id = ? LIMIT 1) AS my_reaction,
                (SELECT COUNT(*) FROM story_views sv2 WHERE sv2.story_id = s.id AND sv2.user_id = ?) AS i_viewed
            FROM stories s
            JOIN users u ON u.id = s.user_id
            WHERE s.expires_at > NOW()
            ORDER BY s.user_id = ? DESC, s.created_at DESC
        `, [userId, userId, userId]);

        res.json(stories);
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  POST /api/stories  — Create story (multipart or JSON for text)
// ═══════════════════════════════════════════════════════════════════════════
router.post('/', authMiddleware, upload.single('media'), async (req, res) => {
    try {
        const { content, media_type, background_color, duration } = req.body;
        const userId = req.userId;
        const file = req.file;

        let finalMediaUrl = null;
        let finalMediaType = media_type || 'text';
        let finalBgColor = background_color || '#2E7D32';

        if (file) {
            finalMediaUrl = `/uploads/${file.filename}`;
            const ext = path.extname(file.originalname).toLowerCase();
            finalMediaType = ['.mp4', '.mov', '.avi', '.mkv'].includes(ext) ? 'video' : 'image';
        }

        if (!content && !finalMediaUrl) {
            return res.status(400).json({ message: 'Contenu ou média requis' });
        }

        const [result] = await pool.query(
            `INSERT INTO stories (user_id, content, media_url, media_type, background_color, duration, expires_at)
             VALUES (?, ?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL 24 HOUR))`,
            [userId, content || null, finalMediaUrl, finalMediaType, finalBgColor, duration || 5]
        );

        res.status(201).json({ id: result.insertId, message: 'Story publiée avec succès' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  DELETE /api/stories/:id  — Delete own story
// ═══════════════════════════════════════════════════════════════════════════
router.delete('/:id', authMiddleware, async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT * FROM stories WHERE id = ?', [req.params.id]);
        if (!rows.length) return res.status(404).json({ message: 'Story introuvable' });
        if (rows[0].user_id !== req.userId) return res.status(403).json({ message: 'Non autorisé' });

        await pool.query('DELETE FROM stories WHERE id = ?', [req.params.id]);
        res.json({ message: 'Story supprimée' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  POST /api/stories/:id/view  — Mark story as viewed
// ═══════════════════════════════════════════════════════════════════════════
router.post('/:id/view', authMiddleware, async (req, res) => {
    try {
        await pool.query(
            'INSERT IGNORE INTO story_views (story_id, user_id) VALUES (?, ?)',
            [req.params.id, req.userId]
        );
        res.json({ message: 'Vue enregistrée' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  POST /api/stories/:id/react  — React to a story
// ═══════════════════════════════════════════════════════════════════════════
router.post('/:id/react', authMiddleware, async (req, res) => {
    try {
        const { reaction_type } = req.body;
        const storyId = req.params.id;
        const userId = req.userId;

        const [existing] = await pool.query(
            'SELECT * FROM story_reactions WHERE story_id = ? AND user_id = ?',
            [storyId, userId]
        );

        if (existing.length > 0) {
            if (existing[0].reaction_type === reaction_type) {
                await pool.query('DELETE FROM story_reactions WHERE story_id = ? AND user_id = ?', [storyId, userId]);
                return res.json({ action: 'removed' });
            } else {
                await pool.query(
                    'UPDATE story_reactions SET reaction_type = ? WHERE story_id = ? AND user_id = ?',
                    [reaction_type, storyId, userId]
                );
                return res.json({ action: 'updated', reaction_type });
            }
        }

        await pool.query(
            'INSERT INTO story_reactions (story_id, user_id, reaction_type) VALUES (?, ?, ?)',
            [storyId, userId, reaction_type]
        );
        res.json({ action: 'added', reaction_type });
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  GET /api/stories/:id/replies  — Get replies for a story
// ═══════════════════════════════════════════════════════════════════════════
router.get('/:id/replies', authMiddleware, async (req, res) => {
    try {
        const [replies] = await pool.query(`
            SELECT sr.*, u.nom AS author_name, 
                   (SELECT url FROM photos p WHERE p.user_id = sr.user_id ORDER BY p.created_at DESC LIMIT 1) AS author_avatar
            FROM story_replies sr
            JOIN users u ON u.id = sr.user_id
            WHERE sr.story_id = ?
            ORDER BY sr.created_at ASC
        `, [req.params.id]);
        res.json(replies);
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// ═══════════════════════════════════════════════════════════════════════════
//  POST /api/stories/:id/replies  — Reply to a story
// ═══════════════════════════════════════════════════════════════════════════
router.post('/:id/replies', authMiddleware, async (req, res) => {
    try {
        const { content } = req.body;
        if (!content?.trim()) return res.status(400).json({ message: 'Réponse vide' });

        const [result] = await pool.query(
            'INSERT INTO story_replies (story_id, user_id, content) VALUES (?, ?, ?)',
            [req.params.id, req.userId, content]
        );
        const [rows] = await pool.query(`
            SELECT sr.*, u.nom AS author_name, 
                   (SELECT url FROM photos p WHERE p.user_id = sr.user_id ORDER BY p.created_at DESC LIMIT 1) AS author_avatar
            FROM story_replies sr JOIN users u ON u.id = sr.user_id
            WHERE sr.id = ?
        `, [result.insertId]);

        res.status(201).json(rows[0]);
    } catch (e) {
        console.error(e);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

module.exports = router;
