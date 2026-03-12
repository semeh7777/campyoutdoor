// Importer Express
const express = require('express');
// Créer un routeur Express
const router = express.Router();
// Importer la connexion à la base de données
const pool = require('../db');

// Route GET pour obtenir les messages d'un utilisateur
// @route   GET /api/messages/:userId
// @desc    Get messages for a user (Inbox style: latest message per conversation)
router.get('/:userId', async (req, res) => {
    try {
        // Requête simplifiée : retourner tous les messages impliquant l'utilisateur
        const query = `
            SELECT m.*, 
                   u1.nom as expediteur_nom, 
                   u2.nom as destinataire_nom,
                   s.titre as sortie_titre
            FROM messages m
            LEFT JOIN users u1 ON m.expediteur_id = u1.id
            LEFT JOIN users u2 ON m.destinataire_id = u2.id
            LEFT JOIN sorties s ON m.sortie_id = s.id
            WHERE m.expediteur_id = ? 
               OR m.destinataire_id = ?
               OR m.sortie_id IS NOT NULL
            ORDER BY m.created_at DESC
        `;
        // Exécuter la requête avec l'ID utilisateur
        const [messages] = await pool.query(query, [req.params.userId, req.params.userId]);
        // Retourner les messages en JSON
        res.json(messages);
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route POST pour envoyer un message
// @route   POST /api/messages
// @desc    Send a message
router.post('/', async (req, res) => {
    try {
        // Extraire les données du corps
        const { expediteur_id, destinataire_id, sortie_id, contenu } = req.body;
        // Insérer le nouveau message
        const [result] = await pool.query(
            'INSERT INTO messages (expediteur_id, destinataire_id, sortie_id, contenu) VALUES (?, ?, ?, ?)',
            [expediteur_id, destinataire_id || null, sortie_id || null, contenu]
        );
        // Retourner le message créé
        res.status(201).json({ id: result.insertId, expediteur_id, destinataire_id, sortie_id, contenu });
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Exporter le routeur
module.exports = router;
