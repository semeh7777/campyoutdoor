const mysql = require('mysql2/promise');
require('dotenv').config();

async function importDb() {
    let connection;
    try {
        connection = await mysql.createConnection({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
        });

        console.log('Connected to MySQL server.');

        await connection.query('CREATE DATABASE IF NOT EXISTS campy_outdoor;');
        await connection.query('USE campy_outdoor;');

        const schema = `
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  telephone VARCHAR(20),
  role ENUM('admin', 'user', 'guide_camping', 'guide_sortie') DEFAULT 'user',
  status ENUM('Actif', 'Inactif', 'Suspendu') DEFAULT 'Actif',
  site_id INT,
  sortie_id INT,
  fcm_token VARCHAR(255),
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
  images JSON,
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
  site_id INT,
  contenu TEXT NOT NULL,
  media_url VARCHAR(255),
  media_type VARCHAR(20) DEFAULT 'text',
  reactions JSON,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (expediteur_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (destinataire_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE,
  FOREIGN KEY (site_id) REFERENCES sites(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS photos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  url VARCHAR(255) NOT NULL,
  caption VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS programme (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sortie_id INT NOT NULL,
  heure TIME NOT NULL,
  activite VARCHAR(255) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE
);
    `;

        const statements = schema.split(';').map(s => s.trim()).filter(s => s.length > 0);
        for (let stmt of statements) {
            await connection.query(stmt);
        }

        try {
            await connection.query(`INSERT INTO users (nom, email, password_hash, telephone, role, status) VALUES
        ('Semah Dridi', 'dridisemeh9@gmail.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 95 123 456', 'admin', 'Actif'),
        ('Oueslati Chaker', 'oueslatichaker@gmail.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 92 456 789', 'user', 'Actif')`);
        } catch (e) { } // Ignore if already inserted

        try {
            await connection.query(`INSERT INTO sites (nom, localisation, description, rating, capacite, prix_nuit, equipements, images, status) VALUES
        ('Parc National Ichkeul', 'Bizerte, Tunisie', 'Un site naturel classé UNESCO', 4.8, 150, 25.0, '["Eau potable", "WiFi", "Restaurant"]', '["https://img.freepik.com/photos-gratuite/paysage-lac-montagne-calme_23-2151624452.jpg"]', 'Actif')`);
        } catch (e) { }

        try {
            await connection.query(`INSERT INTO photos (user_id, url, caption) VALUES
        (1, 'assets/fb.jpg', 'Belle vue au parc'),
        (1, 'assets/cheker.jpg', 'Souvenir de rando'),
        (2, 'assets/fb.jpg', 'Ma photo de profil')`);
        } catch (e) { }

        console.log('Database schema imported successfully.');

    } catch (error) {
        console.error('Error importing database:', error);
        process.exit(1);
    } finally {
        if (connection) await connection.end();
    }
}

importDb();
