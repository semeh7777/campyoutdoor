// Importer Express
const express = require('express');
// Créer un routeur Express
const router = express.Router();
// Importer la connexion à la base de données
const pool = require('../db');

// Route GET pour obtenir tous les sites de camping
// @route   GET /api/sites
// @desc    Get all camping sites
router.get('/', async (req, res) => {
    try {
        // Requête pour sélectionner tous les sites
        const [sites] = await pool.query('SELECT * FROM sites ORDER BY created_at DESC');
        // Retourner les sites en JSON
        res.json(sites);
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route GET pour obtenir un site par ID
// @route   GET /api/sites/:id
// @desc    Get site by ID
router.get('/:id', async (req, res) => {
    try {
        // Requête pour sélectionner le site par ID
        const [sites] = await pool.query('SELECT * FROM sites WHERE id = ?', [req.params.id]);
        // Vérifier si le site existe
        if (sites.length === 0) return res.status(404).json({ message: 'Site non trouvé' });
        // Retourner le site
        res.json(sites[0]);
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route POST pour créer un nouveau site
// @route   POST /api/sites
// @desc    Create a new site
router.post('/', async (req, res) => {
    try {
        // Extraire les données du corps
        const { nom, localisation, description, rating, capacite, prix_nuit, equipements, status } = req.body;
        // Convertir les équipements en JSON
        const equipJson = JSON.stringify(equipements || []);
        // Insérer le nouveau site
        const [result] = await pool.query(
            'INSERT INTO sites (nom, localisation, description, rating, capacite, prix_nuit, equipements, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            [nom, localisation, description || null, rating || 0.0, capacite, prix_nuit, equipJson, status || 'Actif']
        );
        // Retourner le site créé
        res.status(201).json({ id: result.insertId, nom, localisation, description, rating, capacite, prix_nuit, equipements, status });
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route PUT pour mettre à jour un site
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
