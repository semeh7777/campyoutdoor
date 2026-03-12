// Importe le module mysql2 avec support des promesses
const mysql = require('mysql2/promise');
// Charge les variables d'environnement depuis .env
require('dotenv').config();

// Fonction asynchrone pour importer la base de données
async function importDb() {
    // Variable pour la connexion
    let connection;
    // Essaie d'exécuter le code
    try {
        // Crée une connexion MySQL
        connection = await mysql.createConnection({
            // Hôte
            host: process.env.DB_HOST,
            // Utilisateur
            user: process.env.DB_USER,
            // Mot de passe
            password: process.env.DB_PASSWORD,
        });

        // Log la connexion réussie
        console.log('Connected to MySQL server.');

        // Crée la base de données si elle n'existe pas
        await connection.query('CREATE DATABASE IF NOT EXISTS campy_outdoor;');
        // Utilise la base de données
        await connection.query('USE campy_outdoor;');

        // Schéma SQL pour créer les tables
        const schema = `
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  telephone VARCHAR(20),
  role ENUM('admin', 'user') DEFAULT 'user',
  status ENUM('Actif', 'Inactif', 'Suspendu') DEFAULT 'Actif',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS sites (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  localisation VARCHAR(150) NOT NULL,
  description TEXT,
  rating DECIMAL(3, 1) DEFAULT 0.0,
  capacite INT NOT NULL,
  prix_nuit DECIMAL(8, 2) NOT NULL,
  equipements JSON,
  status ENUM('Actif', 'Maintenance', 'Fermé') DEFAULT 'Actif',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS sorties (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titre VARCHAR(100) NOT NULL,
  organisateur_id INT NOT NULL,
  localisation VARCHAR(150) NOT NULL,
  date_sortie DATE NOT NULL,
  heure TIME NOT NULL,
  participants INT DEFAULT 1,
  max_participants INT NOT NULL,
  status ENUM('upcoming', 'ongoing', 'finished', 'cancelled') DEFAULT 'upcoming',
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (organisateur_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  expediteur_id INT NOT NULL,
  destinataire_id INT,
  sortie_id INT,
  contenu TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (expediteur_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (destinataire_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE
);
    `;

        // Divise le schéma en déclarations individuelles
        const statements = schema.split(';').map(s => s.trim()).filter(s => s.length > 0);
        // Exécute chaque déclaration
        for (let stmt of statements) {
            await connection.query(stmt);
        }

        // Essaie d'insérer des utilisateurs par défaut
        try {
            await connection.query(`INSERT INTO users (nom, email, password_hash, telephone, role, status) VALUES
        ('Semah Dridi', 'dridisemeh9@gmail.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 95 123 456', 'admin', 'Actif'),
        ('Oueslati Chaker', 'oueslatichaker@gmail.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 92 456 789', 'user', 'Actif')`);
        } catch (e) { } // Ignore si déjà inséré

        // Essaie d'insérer un site par défaut
        try {
            await connection.query(`INSERT INTO sites (nom, localisation, description, rating, capacite, prix_nuit, equipements, status) VALUES
        ('Parc National Ichkeul', 'Bizerte, Tunisie', 'Un site naturel classé UNESCO', 4.8, 150, 25.0, '["Eau potable", "WiFi", "Restaurant"]', 'Actif')`);
        } catch (e) { }

        // Log le succès
        console.log('Database schema imported successfully.');

    // Capture les erreurs
    } catch (error) {
        // Log l'erreur
        console.error('Error importing database:', error);
        // Quitte le processus avec code d'erreur
        process.exit(1);
    // Toujours exécuté
    } finally {
        // Ferme la connexion si elle existe
        if (connection) await connection.end();
    }
}

// Appelle la fonction pour importer la base de données
importDb();
