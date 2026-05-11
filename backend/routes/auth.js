const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const pool = require('../db');
const nodemailer = require('nodemailer');


// @route   POST /api/auth/register
// @desc    Register a new user
router.post('/register', async (req, res) => {
    console.log('--- Register request started ---');
    console.log('Body:', req.body);
    try {
        const { nom, email, password } = req.body;
        console.log('Checking existing user for email:', email);

        // Check if user exists
        const [existingUsers] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
        console.log('Found existing users:', existingUsers.length);
        if (existingUsers.length > 0) {
            console.log('User already exists, returning 400');
            return res.status(400).json({ message: 'Un utilisateur avec cet email existe déjà' });
        }

        // Hash password
        console.log('Hashing password...');
        const salt = await bcrypt.genSalt(10);
        console.log('Salt generated');
        const passwordHash = await bcrypt.hash(password, salt);
        console.log('Password hashed');

        // Insert user
        console.log('Inserting user...');
        const [result] = await pool.query(
            'INSERT INTO users (nom, email, password_hash) VALUES (?, ?, ?)',
            [nom, email, passwordHash]
        );
        console.log('User inserted, ID:', result.insertId);

        // Create JWT
        console.log('Creating JWT... secret is:', process.env.JWT_SECRET);
        const payload = { user: { id: result.insertId, role: 'user' } };

        console.log('Calling jwt.sign...');
        const token = jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '7d' });
        console.log('Token created successfully');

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

        res.json({ token, user: { id: user.id, nom: user.nom, email: user.email, role: user.role, site_id: user.site_id, sortie_id: user.sortie_id } });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// @route   POST /api/auth/forgot-password
// @desc    Forgot password
router.post('/forgot-password', async (req, res) => {
    try {
        const { email } = req.body;
        const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
        if (users.length === 0) {
            return res.status(404).json({ message: 'Email non trouvé' });
        }
        
        const user = users[0];
        // Create reset token valid for 15 minutes
        const resetToken = jwt.sign({ id: user.id, email: user.email }, process.env.JWT_SECRET, { expiresIn: '15m' });
        const resetLink = `http://${req.headers.host}/api/auth/reset-password-page?token=${resetToken}`;

        try {
            const transporter = nodemailer.createTransport({
                service: 'gmail',
                auth: {
                    user: process.env.EMAIL_USER,
                    pass: process.env.EMAIL_PASS
                }
            });

            const mailOptions = {
                from: process.env.EMAIL_USER,
                to: user.email,
                subject: 'Réinitialisation de votre mot de passe - Campy Outdoor',
                html: `
                    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 10px;">
                        <h2 style="color: #27BA65; text-align: center;">Campy Outdoor</h2>
                        <h3 style="color: #333; text-align: center;">Réinitialisation de mot de passe</h3>
                        <p style="color: #555;">Bonjour ${user.nom},</p>
                        <p style="color: #555;">Vous avez demandé la réinitialisation de votre mot de passe. Cliquez sur le bouton ci-dessous pour créer un nouveau mot de passe. Ce lien est valable pendant 15 minutes.</p>
                        <div style="text-align: center; margin: 30px 0;">
                            <a href="${resetLink}" style="background-color: #27BA65; color: white; padding: 12px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;">Réinitialiser mon mot de passe</a>
                        </div>
                        <p style="color: #777; font-size: 12px; text-align: center;">Si vous n'avez pas demandé cette réinitialisation, veuillez ignorer cet email.</p>
                    </div>
                `
            };

            await transporter.sendMail(mailOptions);
        } catch (emailErr) {
            console.error('Erreur email:', emailErr);
            return res.status(500).json({ message: 'Erreur lors de l\\"envoi de l\\"email. Vérifiez vos configurations email.' });
        }

        res.json({ message: 'Lien de réinitialisation envoyé par email.' });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// @route   GET /api/auth/reset-password-page
// @desc    Web interface matching Flutter design for password reset
router.get('/reset-password-page', (req, res) => {
    const token = req.query.token;
    if (!token) return res.status(400).send('Jeton manquant.');

    const html = `
    <!DOCTYPE html>
    <html lang="fr">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Nouveau mot de passe</title>
        <style>
            body {
                font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
                margin: 0;
                padding: 0;
                background-color: #ffffff;
                display: flex;
                flex-direction: column;
                align-items: center;
                padding-top: 80px;
                color: #0F172A;
            }
            .container {
                width: 100%;
                max-width: 400px;
                padding: 0 25px;
                box-sizing: border-box;
                text-align: center;
            }
            .icon {
                color: #27BA65;
                margin-bottom: 20px;
            }
            h1 {
                font-size: 26px;
                font-weight: bold;
                margin-bottom: 10px;
            }
            p {
                color: #64748B;
                font-size: 16px;
                line-height: 1.5;
                margin-bottom: 40px;
            }
            input[type="password"] {
                width: 100%;
                padding: 15px 45px;
                border: 2px solid transparent;
                border-radius: 12px;
                font-size: 16px;
                background-color: #F8FAFC;
                box-sizing: border-box;
                margin-bottom: 20px;
                color: #0F172A;
                outline: none;
                transition: border-color 0.3s;
            }
            input[type="password"]:focus {
                border-color: #27BA65;
            }
            .input-wrapper {
                position: relative;
                width: 100%;
            }
            .input-icon {
                position: absolute;
                top: 50%;
                left: 15px;
                transform: translateY(-50%);
                color: #94A3B8;
            }
            button {
                width: 100%;
                background-color: #27BA65;
                color: #ffffff;
                border: none;
                padding: 16px;
                border-radius: 16px;
                font-size: 16px;
                font-weight: bold;
                cursor: pointer;
                transition: background-color 0.3s;
                margin-top: 10px;
            }
            button:hover {
                background-color: #209953;
            }
            button:disabled {
                background-color: #94A3B8;
                cursor: not-allowed;
            }
            .message {
                margin-top: 20px;
                font-size: 15px;
                font-weight: 500;
            }
            .success-msg { color: #27BA65; }
            .error-msg { color: #EF4444; }
        </style>
    </head>
    <body>
        <div class="container">
            <!-- Icon imitating Icons.forest from forgetpass.dart -->
            <svg class="icon" viewBox="0 0 24 24" fill="currentColor" width="100" height="100">
                <path d="M12,2L4,14H9V22H15V14H20L12,2Z"></path>
            </svg>
            <h1>Nouveau mot de passe</h1>
            <p>Veuillez entrer votre nouveau mot de passe pour le compte associé.</p>
            
            <form id="resetForm">
                <div class="input-wrapper">
                    <svg class="input-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                        <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                    </svg>
                    <input type="password" id="password" placeholder="Nouveau mot de passe" required minlength="6">
                </div>
                <div class="input-wrapper">
                    <svg class="input-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                        <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                    </svg>
                    <input type="password" id="confirmPassword" placeholder="Confirmer mot de passe" required minlength="6">
                </div>
                <button type="submit" id="submitBtn">Enregistrer le mot de passe</button>
            </form>
            <div id="message" class="message"></div>
        </div>

        <script>
            document.getElementById('resetForm').addEventListener('submit', async (e) => {
                e.preventDefault();
                const pwd = document.getElementById('password').value;
                const confirmPwd = document.getElementById('confirmPassword').value;
                const msgEl = document.getElementById('message');
                const btn = document.getElementById('submitBtn');
                
                if (pwd !== confirmPwd) {
                    msgEl.className = 'message error-msg';
                    msgEl.textContent = 'Les mots de passe ne correspondent pas.';
                    return;
                }
                
                btn.disabled = true;
                btn.textContent = 'Chargement...';
                
                try {
                    const response = await fetch('/api/auth/reset-password-confirm', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ token: '${token}', newPassword: pwd })
                    });
                    
                    const data = await response.json();
                    
                    if (response.ok) {
                        msgEl.className = 'message success-msg';
                        msgEl.textContent = 'Mot de passe réinitialisé avec succès ! Vous pouvez maintenant vous connecter depuis l\\'application.';
                        document.getElementById('resetForm').style.display = 'none';
                    } else {
                        msgEl.className = 'message error-msg';
                        msgEl.textContent = data.message || 'Erreur lors de la réinitialisation.';
                        btn.disabled = false;
                        btn.textContent = 'Enregistrer le mot de passe';
                    }
                } catch (err) {
                    msgEl.className = 'message error-msg';
                    msgEl.textContent = 'Erreur de réseau ou de serveur.';
                    btn.disabled = false;
                    btn.textContent = 'Enregistrer le mot de passe';
                }
            });
        </script>
    </body>
    </html>
    `;
    res.send(html);
});

// @route   POST /api/auth/reset-password-confirm
// @desc    Process the new password and update DB
router.post('/reset-password-confirm', async (req, res) => {
    try {
        const { token, newPassword } = req.body;
        if (!token || !newPassword) {
            return res.status(400).json({ message: 'Données manquantes' });
        }
        
        let decoded;
        try {
            decoded = jwt.verify(token, process.env.JWT_SECRET);
        } catch (err) {
            return res.status(400).json({ message: 'Lien de réinitialisation invalide ou expiré.' });
        }
        
        const salt = await bcrypt.genSalt(10);
        const newHash = await bcrypt.hash(newPassword, salt);
        
        await pool.query('UPDATE users SET password_hash = ? WHERE id = ?', [newHash, decoded.id]);
        
        res.json({ message: 'Mot de passe mis à jour avec succès' });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

// @route   POST /api/auth/change-password
// @desc    Change user password
router.post('/change-password', async (req, res) => {
    try {
        const { email, currentPassword, newPassword } = req.body;
        if (!email || !currentPassword || !newPassword) {
            return res.status(400).json({ message: 'Tous les champs sont requis' });
        }
        const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
        if (users.length === 0) {
            return res.status(404).json({ message: 'Utilisateur non trouvé' });
        }
        const user = users[0];
        const isMatch = await bcrypt.compare(currentPassword, user.password_hash);
        if (!isMatch) {
            return res.status(400).json({ message: 'Mot de passe actuel incorrect' });
        }
        if (newPassword.length < 6) {
            return res.status(400).json({ message: 'Le nouveau mot de passe doit avoir au moins 6 caractères' });
        }
        const salt = await bcrypt.genSalt(10);
        const newHash = await bcrypt.hash(newPassword, salt);
        await pool.query('UPDATE users SET password_hash = ? WHERE email = ?', [newHash, email]);
        res.json({ message: 'Mot de passe mis à jour avec succès' });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Erreur serveur' });
    }
});

module.exports = router;
