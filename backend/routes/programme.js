const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/programme/:sortie_id
// @desc    Get programme for a specific outing
router.get('/:sortie_id', async (req, res) => {
    try {
        const [rows] = await pool.query(
            'SELECT * FROM programme WHERE sortie_id = ? ORDER BY heure ASC',
            [req.params.sortie_id]
        );
        res.json(rows);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/programme
// @desc    Add a programme item
router.post('/', async (req, res) => {
    try {
        const { sortie_id, heure, activite, description } = req.body;
        const [result] = await pool.query(
            'INSERT INTO programme (sortie_id, heure, activite, description) VALUES (?, ?, ?, ?)',
            [sortie_id, heure, activite, description]
        );
        res.status(201).json({ id: result.insertId, sortie_id, heure, activite, description });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/programme/:id
// @desc    Update a programme item
router.put('/:id', async (req, res) => {
    try {
        const { heure, activite, description } = req.body;
        await pool.query(
            'UPDATE programme SET heure = ?, activite = ?, description = ? WHERE id = ?',
            [heure, activite, description, req.params.id]
        );
        res.json({ id: req.params.id, heure, activite, description });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/programme/:id
// @desc    Delete a programme item
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM programme WHERE id = ?', [req.params.id]);
        res.json({ message: 'Item supprimé' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
