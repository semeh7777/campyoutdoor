const pool = require('./db');

async function initReservations() {
    try {
        console.log('Creating site_reservations table...');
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

        console.log('Site reservations table created successfully!');
        process.exit(0);
    } catch (err) {
        console.error('Error creating reservations table:', err);
        process.exit(1);
    }
}

initReservations();
