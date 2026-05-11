const pool = require('./db');

async function migrate() {
    try {
        console.log('Ensuring reservation tables exist...');
        
        await pool.query(`
            CREATE TABLE IF NOT EXISTS site_reservations (
                id INT AUTO_INCREMENT PRIMARY KEY,
                site_id INT NOT NULL,
                user_id INT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (site_id) REFERENCES sites(id) ON DELETE CASCADE,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                UNIQUE(site_id, user_id)
            )
        `);
        console.log('Table site_reservations ensured');

        await pool.query(`
            CREATE TABLE IF NOT EXISTS sortie_participants (
                id INT AUTO_INCREMENT PRIMARY KEY,
                sortie_id INT NOT NULL,
                user_id INT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                UNIQUE(sortie_id, user_id)
            )
        `);
        console.log('Table sortie_participants ensured');

    } catch (err) {
        console.error('Migration failed:', err);
    } finally {
        process.exit();
    }
}

migrate();
