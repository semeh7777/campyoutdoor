// Importer Express
const express = require('express');
// Créer un routeur Express
const router = express.Router();
// Importer la connexion à la base de données
const pool = require('../db');

// Route GET pour obtenir toutes les sorties avec les détails de l'organisateur
// @route   GET /api/sorties
// @desc    Get all outings with organizer details
router.get('/', async (req, res) => {
    try {
        // Requête pour sélectionner toutes les sorties avec jointure
        const query = `
      SELECT s.*, u.nom as organisateur_nom 
      FROM sorties s 
      JOIN users u ON s.organisateur_id = u.id 
      ORDER BY s.date_sortie DESC
    `;
        // Exécuter la requête
        const [sorties] = await pool.query(query);
        // Retourner les sorties en JSON
        res.json(sorties);
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route GET pour obtenir une sortie par ID
// @route   GET /api/sorties/:id
// @desc    Get sortie by ID
router.get('/:id', async (req, res) => {
    try {
        // Requête pour sélectionner la sortie par ID avec jointure
        const query = `
      SELECT s.*, u.nom as organisateur_nom 
      FROM sorties s 
      JOIN users u ON s.organisateur_id = u.id 
      WHERE s.id = ?
    `;
        // Exécuter la requête avec le paramètre ID
        const [sorties] = await pool.query(query, [req.params.id]);
        // Vérifier si la sortie existe
        if (sorties.length === 0) return res.status(404).json({ message: 'Sortie non trouvée' });
        // Retourner la sortie
        res.json(sorties[0]);
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route POST pour créer une nouvelle sortie
// @route   POST /api/sorties
// @desc    Create a new sortie
router.post('/', async (req, res) => {
    try {
        // Extraire les données du corps
        const { titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description } = req.body;
        // Insérer la nouvelle sortie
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
