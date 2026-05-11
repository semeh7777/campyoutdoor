const pool = require('./db');

async function initMateriels() {
    try {
        console.log('Creating materiels table...');
        await pool.query(`
            CREATE TABLE IF NOT EXISTS materiels (
                id INT AUTO_INCREMENT PRIMARY KEY,
                nom VARCHAR(100) NOT NULL,
                description TEXT,
                prix_location DECIMAL(10, 2) NOT NULL,
                disponibilite INT DEFAULT 1,
                image_url VARCHAR(255),
                guide_id INT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (guide_id) REFERENCES users(id) ON DELETE CASCADE
            )
        `);

        console.log('Creating locations_materiel table...');
        await pool.query(`
            CREATE TABLE IF NOT EXISTS locations_materiel (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                materiel_id INT NOT NULL,
                date_debut DATE NOT NULL,
                date_fin DATE NOT NULL,
                quantite INT DEFAULT 1,
                prix_total DECIMAL(10, 2) NOT NULL,
                status ENUM('en attente', 'confirmé', 'annulé', 'terminé') DEFAULT 'en attente',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                FOREIGN KEY (materiel_id) REFERENCES materiels(id) ON DELETE CASCADE
            )
        `);

        console.log('Materiels tables created successfully!');
        process.exit(0);
    } catch (err) {
        console.error('Error creating materiels tables:', err);
        process.exit(1);
    }
}

initMateriels();
