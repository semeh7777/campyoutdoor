// Importer Express
const express = require('express');
// Créer un routeur Express
const router = express.Router();
// Importer la connexion à la base de données
const pool = require('../db');

// Route GET pour obtenir tous les utilisateurs
// @route   GET /api/users
// @desc    Get all users
router.get('/', async (req, res) => {
    try {
        // Requête pour sélectionner tous les utilisateurs
        const [users] = await pool.query('SELECT id, nom, email, telephone, role, status, created_at FROM users ORDER BY created_at DESC');
        // Retourner les utilisateurs en JSON
        res.json(users);
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route GET pour obtenir un utilisateur par ID
// @route   GET /api/users/:id
// @desc    Get user by ID
router.get('/:id', async (req, res) => {
    try {
        // Requête pour sélectionner l'utilisateur par ID
        const [users] = await pool.query('SELECT id, nom, email, telephone, role, status, created_at FROM users WHERE id = ?', [req.params.id]);
        // Vérifier si l'utilisateur existe
        if (users.length === 0) return res.status(404).json({ message: 'Utilisateur non trouvé' });
        // Retourner l'utilisateur
        res.json(users[0]);
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route GET pour obtenir des statistiques de l'utilisateur (nombre de sorties/photos/amis)
// @route   GET /api/users/:id/stats
// @desc    Get counts for profile stats
router.get('/:id/stats', async (req, res) => {
    try {
        const userId = req.params.id;
        // compter les sorties organisées par l'utilisateur
        const [[{count: sortiesCount}]] = await pool.query(
            'SELECT COUNT(*) as count FROM sorties WHERE organisateur_id = ?',
            [userId]
        );
        // compter les photos de l'utilisateur
        const [[{count: photosCount}]] = await pool.query(
            'SELECT COUNT(*) as count FROM photos WHERE user_id = ?',
            [userId]
        );
        // compter les amis acceptés (soit user_id = ? soit friend_id = ?)
        const [[{count: friendsCount}]] = await pool.query(
            'SELECT COUNT(*) as count FROM friends WHERE status = "accepted" AND (user_id = ? OR friend_id = ?)',
            [userId, userId]
        );
        res.json({ sorties: sortiesCount, photos: photosCount, amis: friendsCount });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// Route pour récupérer les photos d'un utilisateur
// @route   GET /api/users/:id/photos
router.get('/:id/photos', async (req, res) => {
    try {
        const userId = req.params.id;
        const [photos] = await pool.query(
            'SELECT id, url, caption, created_at FROM photos WHERE user_id = ? ORDER BY created_at DESC',
            [userId]
        );
        res.json(photos);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// Route POST pour créer un nouvel utilisateur
// @route   POST /api/users
// @desc    Create a new user (admin usually)
router.post('/', async (req, res) => {
    try {
        // Extraire les données du corps
        const { nom, email, telephone, role, status } = req.body;
        // Mot de passe par défaut haché pour les utilisateurs créés
        const passwordHash = '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue';
        // Insérer le nouvel utilisateur
        const [result] = await pool.query(
            'INSERT INTO users (nom, email, password_hash, telephone, role, status) VALUES (?, ?, ?, ?, ?, ?)',
            [nom, email, passwordHash, telephone || null, role || 'user', status || 'Actif']
        );
        // Retourner l'utilisateur créé
        res.status(201).json({ id: result.insertId, nom, email, telephone, role, status });
    } catch (err) {
        // Log de l'erreur
        console.error(err);
        // Réponse d'erreur serveur
        res.status(500).send('Erreur serveur');
    }
});

// Route PUT pour mettre à jour un utilisateur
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

module.exports = router;
