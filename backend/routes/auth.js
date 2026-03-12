// Importer Express
const express = require('express');
// Créer un routeur Express
const router = express.Router();
// Importer bcrypt pour le hachage des mots de passe
const bcrypt = require('bcrypt');
// Importer jsonwebtoken pour les tokens JWT
const jwt = require('jsonwebtoken');
// Importer la connexion à la base de données
const pool = require('../db');

// Route POST pour l'inscription
// @route   POST /api/auth/register
// @desc    Register a new user
router.post('/register', async (req, res) => {
    // Log du début de la requête
    console.log('--- Register request started ---');
    // Log du corps de la requête
    console.log('Body:', req.body);
    try {
        // Extraire les données du corps
        const { nom, email, password } = req.body;
        // Log de vérification de l'utilisateur existant
        console.log('Checking existing user for email:', email);

        // Vérifier si l'utilisateur existe
        const [existingUsers] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
        // Log du nombre d'utilisateurs trouvés
        console.log('Found existing users:', existingUsers.length);
        if (existingUsers.length > 0) {
            // Log si l'utilisateur existe déjà
            console.log('User already exists, returning 400');
            return res.status(400).json({ message: 'Un utilisateur avec cet email existe déjà' });
        }

        // Hacher le mot de passe
        console.log('Hashing password...');
        const salt = await bcrypt.genSalt(10);
        console.log('Salt generated');
        const passwordHash = await bcrypt.hash(password, salt);
        console.log('Password hashed');

        // Insérer l'utilisateur
        console.log('Inserting user...');
        const [result] = await pool.query(
            'INSERT INTO users (nom, email, password_hash) VALUES (?, ?, ?)',
            [nom, email, passwordHash]
        );
        // Log de l'ID inséré
        console.log('User inserted, ID:', result.insertId);

        // Créer le JWT
        console.log('Creating JWT... secret is:', process.env.JWT_SECRET);
        const payload = { user: { id: result.insertId, role: 'user' } };

        // Signer le token
        console.log('Calling jwt.sign...');
        const token = jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '7d' });
        console.log('Token created successfully');

        // Envoyer la réponse
        console.log('Sending response...');
        res.status(201).json({ token, user: { id: result.insertId, nom, email, role: 'user' } });
        console.log('Response sent.');
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// @route   POST /api/auth/login
// @desc    Authenticate user & get token
router.post('/login', async (req, res) => {
    try {
        const { email, password } = req.body;

        // Check for user
        const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
        if (users.length === 0) {
            return res.status(400).json({ message: 'Identifiants invalides' });
        }

        const user = users[0];

        // Check pass
        const isMatch = await bcrypt.compare(password, user.password_hash);
        if (!isMatch) {
            return res.status(400).json({ message: 'Identifiants invalides' });
        }

        if (user.status !== 'Actif') {
            return res.status(403).json({ message: 'Compte inactif ou suspendu' });
        }

        // Create JWT
        const payload = { user: { id: user.id, role: user.role } };
        const token = jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '7d' });

        res.json({ token, user: { id: user.id, nom: user.nom, email: user.email, role: user.role } });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// @route   POST /api/auth/forgot-password
// @desc    Stub for forgot password
router.post('/forgot-password', async (req, res) => {
    try {
        const { email } = req.body;
        const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
        if (users.length === 0) {
            return res.status(404).json({ message: 'Email non trouvé' });
        }
        // Stub: Would send an email here
        res.json({ message: 'Si l\'email existe, un lien de réinitialisation sera envoyé.' });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

module.exports = router;
