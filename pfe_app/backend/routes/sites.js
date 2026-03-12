const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/sites
// @desc    Get all camping sites
router.get('/', async (req, res) => {
    try {
        const [sites] = await pool.query('SELECT * FROM sites ORDER BY created_at DESC');
        res.json(sites);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sites/:id
// @desc    Get site by ID
router.get('/:id', async (req, res) => {
    try {
        const [sites] = await pool.query('SELECT * FROM sites WHERE id = ?', [req.params.id]);
        if (sites.length === 0) return res.status(404).json({ message: 'Site non trouvé' });
        res.json(sites[0]);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/sites
// @desc    Create a new site
router.post('/', async (req, res) => {
    try {
        const { nom, localisation, description, rating, capacite, prix_nuit, equipements, status } = req.body;
        const equipJson = JSON.stringify(equipements || []);
        const [result] = await pool.query(
            'INSERT INTO sites (nom, localisation, description, rating, capacite, prix_nuit, equipements, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            [nom, localisation, description || null, rating || 0.0, capacite, prix_nuit, equipJson, status || 'Actif']
        );
        res.status(201).json({ id: result.insertId, nom, localisation, description, rating, capacite, prix_nuit, equipements, status });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/sites/:id
// @desc    Update a site
router.put('/:id', async (req, res) => {
    try {
        const { nom, localisation, description, rating, capacite, prix_nuit, equipements, status } = req.body;
        const equipJson = JSON.stringify(equipements || []);
        await pool.query(
            'UPDATE sites SET nom = ?, localisation = ?, description = ?, rating = ?, capacite = ?, prix_nuit = ?, equipements = ?, status = ? WHERE id = ?',
            [nom, localisation, description, rating, capacite, prix_nuit, equipJson, status, req.params.id]
        );
        res.json({ id: req.params.id, nom, localisation, description, rating, capacite, prix_nuit, equipements, status });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/sites/:id
// @desc    Delete a site
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM sites WHERE id = ?', [req.params.id]);
        res.json({ message: 'Site supprimé' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
