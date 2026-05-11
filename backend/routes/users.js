const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/users
// @desc    Get all users
router.get('/', async (req, res) => {
    try {
        const [users] = await pool.query('SELECT id, nom, email, telephone, role, status, created_at FROM users ORDER BY created_at DESC');
        res.json(users);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/users/:id
// @desc    Get user by ID
router.get('/:id', async (req, res) => {
    try {
        const [users] = await pool.query('SELECT id, nom, email, telephone, role, status, created_at FROM users WHERE id = ?', [req.params.id]);
        if (users.length === 0) return res.status(404).json({ message: 'Utilisateur non trouvé' });
        res.json(users[0]);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/users
// @desc    Create a new user (admin usually)
router.post('/', async (req, res) => {
    try {
        const { nom, email, telephone, role, status } = req.body;
        // Temp default password for created users: 'user123'
        const passwordHash = '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue';
        const [result] = await pool.query(
            'INSERT INTO users (nom, email, password_hash, telephone, role, status) VALUES (?, ?, ?, ?, ?, ?)',
            [nom, email, passwordHash, telephone || null, role || 'user', status || 'Actif']
        );
        res.status(201).json({ id: result.insertId, nom, email, telephone, role, status });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/users/:id
// @desc    Update user
router.put('/:id', async (req, res) => {
    try {
        const { nom, email, telephone, role, status } = req.body;
        await pool.query(
            'UPDATE users SET nom = ?, email = ?, telephone = ?, role = ?, status = ? WHERE id = ?',
            [nom, email, telephone, role, status, req.params.id]
        );
        res.json({ id: req.params.id, nom, email, telephone, role, status });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/users/:id
// @desc    Delete user
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM users WHERE id = ?', [req.params.id]);
        res.json({ message: 'Utilisateur supprimé' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/users/fcm-token
// @desc    Update FCM token for push notifications
router.post('/fcm-token', async (req, res) => {
    try {
        const { user_id, token } = req.body;
        if (!user_id || !token) return res.status(400).json({ message: 'User ID et token requis' });

        await pool.query('UPDATE users SET fcm_token = ? WHERE id = ?', [token, user_id]);
        res.json({ message: 'Token FCM mis à jour' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
