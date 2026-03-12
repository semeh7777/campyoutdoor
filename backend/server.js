// Importe le module Express pour créer le serveur
const express = require('express');
// Importe le module CORS pour gérer les requêtes cross-origin
const cors = require('cors');
// Charge les variables d'environnement depuis .env
require('dotenv').config();

// Crée une instance d'Express
const app = express();
// Définit le port, utilise la variable d'environnement ou 3000 par défaut
const PORT = process.env.PORT || 3000;

// Middleware
// Utilise CORS pour permettre les requêtes cross-origin
app.use(cors());
// Parse les requêtes JSON
app.use(express.json());

// Import Routes
// Importe les routes d'authentification
const authRoutes = require('./routes/auth');
// Importe les routes des utilisateurs
const userRoutes = require('./routes/users');
// Importe les routes des sites
const siteRoutes = require('./routes/sites');
// Importe les routes des sorties
const sortieRoutes = require('./routes/sorties');
// Importe les routes des messages
const messageRoutes = require('./routes/messages');
// Importe les routes des rapports
const reportRoutes = require('./routes/reports');

// Apply Routes
// Applique les routes d'authentification sous /api/auth
app.use('/api/auth', authRoutes);
// Applique les routes des utilisateurs sous /api/users
app.use('/api/users', userRoutes);
// Applique les routes des sites sous /api/sites
app.use('/api/sites', siteRoutes);
// Applique les routes des sorties sous /api/sorties
app.use('/api/sorties', sortieRoutes);
// Applique les routes des messages sous /api/messages
app.use('/api/messages', messageRoutes);
// Applique les routes des rapports sous /api/reports
app.use('/api/reports', reportRoutes);

// Route GET pour la racine
app.get('/', (req, res) => {
    // Envoie une réponse indiquant que l'API fonctionne
    res.send('Campy Outdoor API is running');
});

// Test POST route
// Route POST pour tester
app.post('/api/test', (req, res) => {
    // Log la réception de la requête
    console.log('Received POST request on /api/test');
    // Log le corps de la requête
    console.log('Body:', req.body);
    // Envoie une réponse JSON avec succès
    res.json({ success: true, received: req.body });
});

// Start the server
// Démarre le serveur sur le port défini
app.listen(PORT, () => {
    // Log que le serveur écoute
    console.log(`Server listening on port ${PORT}`);
});

