-- MySQL Database Setup for Campy Outdoor
CREATE DATABASE IF NOT EXISTS campy_outdoor;
USE campy_outdoor;

-- Users Table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  telephone VARCHAR(20),
  role ENUM('admin', 'user', 'guide_camping', 'guide_sortie') DEFAULT 'user',
  status ENUM('Actif', 'Inactif', 'Suspendu') DEFAULT 'Actif',
  site_id INT, -- For guides
  sortie_id INT, -- For guides
  fcm_token VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sites Table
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

-- Sorties (Outings) Table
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

-- Messages Table
CREATE TABLE IF NOT EXISTS messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  expediteur_id INT NOT NULL,
  destinataire_id INT, -- NULL if group message
  sortie_id INT, -- NULL if direct or site message
  site_id INT, -- NULL if direct or sortie message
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

-- Programme Table
CREATE TABLE IF NOT EXISTS programme (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sortie_id INT NOT NULL,
  heure TIME NOT NULL,
  activite VARCHAR(255) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE
);

-- Insert Seed Data --

-- Admin & Users
INSERT INTO users (nom, email, password_hash, telephone, role, status) VALUES
('Semah Dridi', 'dridisemeh9@gmail.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 95 123 456', 'admin', 'Actif'),
('Oueslati Chaker', 'oueslatichaker@gmail.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 92 456 789', 'user', 'Actif'),

-- password is: user123

-- Sites
INSERT INTO sites (nom, localisation, description, rating, capacite, prix_nuit, equipements, images, status) VALUES
('Parc National Ichkeul', 'Bizerte, Tunisie', 'Un site naturel classé UNESCO', 4.8, 150, 25.0, '["Eau potable", "WiFi", "Restaurant"]', '["https://img.freepik.com/photos-gratuite/paysage-lac-montagne-calme_23-2151624452.jpg"]', 'Actif'),
('Jebel Zaghouan', 'Zaghouan, Tunisie', 'Randonnée au sommet avec vue panoramique', 4.5, 100, 20.0, '["Eau potable", "Toilettes", "Parking"]', '["https://img.freepik.com/photos-gratuite/paysage-lac-montagne-calme_23-2151624467.jpg"]', 'Actif'),
('Plage de Sidi Ali El Mekki', 'Ghar el Melh, Tunisie', 'Plage sauvage avec lagon turquoise', 4.7, 200, 30.0, '["Douches", "Restaurant", "Boutique"]', '["https://img.freepik.com/photos-gratuite/paysage-lac-montagne-calme_23-2151624513.jpg"]', 'Actif'),
('Forêt de Ain Snoussi', 'Jendouba, Tunisie', 'Forêt de chênes lièges idéale en famille', 4.3, 120, 18.0, '["Pique-nique", "Sentiers", "Toilettes"]', '["https://img.freepik.com/photos-gratuite/foret-mysterieuse-brume-matinale_23-2151121085.jpg"]', 'Maintenance'),
('Désert de Douz', 'Kébili, Tunisie', 'Expérience unique sous les étoiles du Sahara', 4.9, 300, 35.0, '["Eau potable", "WiFi", "Guides"]', '["https://img.freepik.com/photos-gratuite/dunes-sable-desert-sous-ciel-bleu_23-2151034567.jpg"]', 'Actif');

-- Sorties
INSERT INTO sorties (titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description) VALUES
('Randonnée Jebel Zaghouan', 1, 'Zaghouan', '2026-03-15', '08:00:00', 8, 15, 'upcoming', 'Une sortie en montagne pour tous niveaux. Prévoir de bonnes chaussures, de l''eau et un pique-nique. Nous partirons à l''aube pour profiter du lever du soleil au sommet.'),
('Campement Plage Sidi Ali', 2, 'Ghar el Melh', '2026-03-22', '16:00:00', 12, 20, 'upcoming', 'Campement de deux jours en bord de mer sur cette plage sauvage exceptionnelle. Baignade, barbecue et nuit sous les étoiles au programme.'),
('Nuit Sahara Douz', 1, 'Douz, Kébili', '2026-04-05', '14:00:00', 5, 10, 'upcoming', 'Expérience inoubliable dans le désert du Sahara. Balade en chameau, dîner traditionnel sous une tente bédouine et observation des étoiles.'),
('Forêt Ain Snoussi', 4, 'Jendouba', '2026-03-01', '09:00:00', 18, 18, 'ongoing', 'Exploration de la forêt de chênes lièges, observation de la faune locale et pique-nique dans la nature.'),
('Randonnée Ichkeul', 1, 'Bizerte', '2026-02-12', '07:30:00', 10, 10, 'finished', 'Visite du parc national d''Ichkeul, observation des oiseaux migrateurs et tour du lac en kayak.'),
('Gorges de Selja', 6, 'Gafsa', '2026-01-20', '10:00:00', 6, 12, 'cancelled', 'Exploration des gorges spectaculaires et voyage sur le train historique. Annulée en raison des conditions météorologiques.');

-- Messages
INSERT INTO messages (expediteur_id, destinataire_id, sortie_id, contenu) VALUES
(2, 1, 1, 'Super ! À samedi alors pour la sortie 🏕️'),
(1, NULL, 1, 'N''oubliez pas vos chaussures de rando !'),
(3, 1, NULL, 'Tu as vu le nouveau site près de Douz ?'),
(4, 1, NULL, 'Ok je suis partant pour la forêt 🌲'),
(6, 1, NULL, 'La sortie est malheureusement annulée...'),
(1, NULL, 2, 'On se retrouve à 16h au parking !');
