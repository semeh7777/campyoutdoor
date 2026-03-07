const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/messages/:userId
// @desc    Get messages for a user (Inbox style: latest message per conversation)
router.get('/:userId', async (req, res) => {
    try {
        // Simplified: Just returning all messages involving the user for now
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
        const [messages] = await pool.query(query, [req.params.userId, req.params.userId]);
        res.json(messages);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/messages
// @desc    Send a message
router.post('/', async (req, res) => {
    try {
        const { expediteur_id, destinataire_id, sortie_id, contenu } = req.body;
        const [result] = await pool.query(
            'INSERT INTO messages (expediteur_id, destinataire_id, sortie_id, contenu) VALUES (?, ?, ?, ?)',
            [expediteur_id, destinataire_id || null, sortie_id || null, contenu]
        );
        res.status(201).json({ id: result.insertId, expediteur_id, destinataire_id, sortie_id, contenu });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
