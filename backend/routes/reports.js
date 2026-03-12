// Importer Express
const express = require('express');
// Créer un routeur Express
const router = express.Router();
// Importer la connexion à la base de données
const pool = require('../db');

// Route GET pour obtenir les statistiques du tableau de bord administrateur
// @route   GET /api/reports/stats
// @desc    Get dashboard statistics for admin
router.get('/stats', async (req, res) => {
    try {
        // Compter les utilisateurs
        const [users] = await pool.query('SELECT COUNT(*) as count FROM users');
        // Compter les sites
        const [sites] = await pool.query('SELECT COUNT(*) as count FROM sites');
        // Compter les sorties
        const [sorties] = await pool.query('SELECT COUNT(*) as count FROM sorties');
        // Compter les messages
        const [messages] = await pool.query('SELECT COUNT(*) as count FROM messages');

        // Retourner les statistiques en JSON
        res.json({
            users: users[0].count,
            sites: sites[0].count,
            sorties: sorties[0].count,
            messages: messages[0].count
        });
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Exporter le routeur
module.exports = router;
