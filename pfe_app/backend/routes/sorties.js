const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/sorties
// @desc    Get all outings with organizer details
router.get('/', async (req, res) => {
    try {
        const query = `
      SELECT s.*, u.nom as organisateur_nom 
      FROM sorties s 
      JOIN users u ON s.organisateur_id = u.id 
      ORDER BY s.date_sortie DESC
    `;
        const [sorties] = await pool.query(query);
        res.json(sorties);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sorties/:id
// @desc    Get sortie by ID
router.get('/:id', async (req, res) => {
    try {
        const query = `
      SELECT s.*, u.nom as organisateur_nom 
      FROM sorties s 
      JOIN users u ON s.organisateur_id = u.id 
      WHERE s.id = ?
    `;
        const [sorties] = await pool.query(query, [req.params.id]);
        if (sorties.length === 0) return res.status(404).json({ message: 'Sortie non trouvée' });
        res.json(sorties[0]);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/sorties
// @desc    Create a new sortie
router.post('/', async (req, res) => {
    try {
        const { titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description } = req.body;
        const [result] = await pool.query(
            'INSERT INTO sorties (titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [titre, organisateur_id, localisation, date_sortie, heure, participants || 1, max_participants, status || 'upcoming', description]
        );
        res.status(201).json({ id: result.insertId, titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/sorties/:id
// @desc    Update a sortie
router.put('/:id', async (req, res) => {
    try {
        const { titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description } = req.body;
        await pool.query(
            'UPDATE sorties SET titre = ?, organisateur_id = ?, localisation = ?, date_sortie = ?, heure = ?, participants = ?, max_participants = ?, status = ?, description = ? WHERE id = ?',
            [titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description, req.params.id]
        );
        res.json({ id: req.params.id, titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/sorties/:id
// @desc    Delete a sortie
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM sorties WHERE id = ?', [req.params.id]);
        res.json({ message: 'Sortie supprimée' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
