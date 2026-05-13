const pool = require('./db');

async function migrate() {
    try {
        console.log('Starting migration: evaluations table...');
        
        const createTableQuery = `
            CREATE TABLE IF NOT EXISTS evaluations (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                site_id INT NULL,
                sortie_id INT NULL,
                note INT NOT NULL CHECK (note >= 1 AND note <= 5),
                commentaire TEXT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                FOREIGN KEY (site_id) REFERENCES sites(id) ON DELETE CASCADE,
                FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE
            )
        `;
        
        await pool.query(createTableQuery);
        console.log('Table evaluations created or already exists.');
        
        console.log('Migration completed successfully.');
        process.exit(0);
    } catch (err) {
        console.error('Migration failed:', err);
        process.exit(1);
    }
}

migrate();
