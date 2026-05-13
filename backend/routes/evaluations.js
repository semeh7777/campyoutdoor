const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   POST /api/evaluations
// @desc    Create a new evaluation
router.post('/', async (req, res) => {
    try {
        const { user_id, site_id, sortie_id, note, commentaire } = req.body;
        
        if (!user_id || (!site_id && !sortie_id) || !note) {
            return res.status(400).json({ message: 'Veuillez fournir user_id, note et soit site_id soit sortie_id.' });
        }

        // Check if user already evaluated this site/sortie
        let checkQuery = '';
        let checkParams = [];
        if (site_id) {
            checkQuery = 'SELECT id FROM evaluations WHERE user_id = ? AND site_id = ?';
            checkParams = [user_id, site_id];
        } else {
            checkQuery = 'SELECT id FROM evaluations WHERE user_id = ? AND sortie_id = ?';
            checkParams = [user_id, sortie_id];
        }

        const [existing] = await pool.query(checkQuery, checkParams);
        if (existing.length > 0) {
            // Update existing evaluation
            await pool.query(
                'UPDATE evaluations SET note = ?, commentaire = ? WHERE id = ?',
                [note, commentaire, existing[0].id]
            );
            return res.json({ message: 'Évaluation mise à jour', id: existing[0].id });
        }

        const [result] = await pool.query(
            'INSERT INTO evaluations (user_id, site_id, sortie_id, note, commentaire) VALUES (?, ?, ?, ?, ?)',
            [user_id, site_id || null, sortie_id || null, note, commentaire || null]
        );
        
        res.status(201).json({ id: result.insertId, message: 'Évaluation ajoutée' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/evaluations/site/:site_id
// @desc    Get all evaluations for a site
router.get('/site/:site_id', async (req, res) => {
    try {
        const query = `
            SELECT e.*, u.nom as user_nom 
            FROM evaluations e 
            JOIN users u ON e.user_id = u.id 
            WHERE e.site_id = ? 
            ORDER BY e.created_at DESC
        `;
        const [evaluations] = await pool.query(query, [req.params.site_id]);
        res.json(evaluations);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/evaluations/sortie/:sortie_id
// @desc    Get all evaluations for a sortie
router.get('/sortie/:sortie_id', async (req, res) => {
    try {
        const query = `
            SELECT e.*, u.nom as user_nom 
            FROM evaluations e 
            JOIN users u ON e.user_id = u.id 
            WHERE e.sortie_id = ? 
            ORDER BY e.created_at DESC
        `;
        const [evaluations] = await pool.query(query, [req.params.sortie_id]);
        res.json(evaluations);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
