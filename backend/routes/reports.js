const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/reports/stats
// @desc    Get dashboard statistics for admin
router.get('/stats', async (req, res) => {
    try {
        const [users] = await pool.query('SELECT COUNT(*) as count FROM users');
        const [sites] = await pool.query('SELECT COUNT(*) as count FROM sites');
        const [sorties] = await pool.query('SELECT COUNT(*) as count FROM sorties');
        const [messages] = await pool.query('SELECT COUNT(*) as count FROM messages');

        res.json({
            users: users[0].count,
            sites: sites[0].count,
            sorties: sorties[0].count,
            messages: messages[0].count
        });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
