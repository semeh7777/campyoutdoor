const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/photos
// @desc    Get all photos or filter by user
router.get('/', async (req, res) => {
    try {
        const userId = req.query.user_id;
        let query = 'SELECT * FROM photos ORDER BY created_at DESC';
        let params = [];
        
        if (userId) {
            query = 'SELECT * FROM photos WHERE user_id = ? ORDER BY created_at DESC';
            params = [userId];
        }

        const [photos] = await pool.query(query, params);
        res.json(photos);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/photos
// @desc    Add a new photo
router.post('/', async (req, res) => {
    try {
        const { user_id, url, caption } = req.body;
        const [result] = await pool.query(
            'INSERT INTO photos (user_id, url, caption) VALUES (?, ?, ?)',
            [user_id, url, caption]
        );
        res.json({ id: result.insertId, user_id, url, caption });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
