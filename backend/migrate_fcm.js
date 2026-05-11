const pool = require('./db');

async function migrate() {
    try {
        console.log('Starting migration...');
        
        // Add columns to users if they don't exist
        const [userCols] = await pool.query("SHOW COLUMNS FROM users");
        const userColNames = userCols.map(c => c.Field);
        
        if (!userColNames.includes('site_id')) {
            await pool.query("ALTER TABLE users ADD COLUMN site_id INT");
            console.log('Added site_id to users');
        }
        if (!userColNames.includes('sortie_id')) {
            await pool.query("ALTER TABLE users ADD COLUMN sortie_id INT");
            console.log('Added sortie_id to users');
        }
        if (!userColNames.includes('fcm_token')) {
            await pool.query("ALTER TABLE users ADD COLUMN fcm_token VARCHAR(255)");
            console.log('Added fcm_token to users');
        }
        
        // Update role ENUM
        await pool.query("ALTER TABLE users MODIFY COLUMN role ENUM('admin', 'user', 'guide_camping', 'guide_sortie') DEFAULT 'user'");
        console.log('Updated role ENUM in users');

        // Add columns to messages if they don't exist
        const [msgCols] = await pool.query("SHOW COLUMNS FROM messages");
        const msgColNames = msgCols.map(c => c.Field);
        
        if (!msgColNames.includes('site_id')) {
            await pool.query("ALTER TABLE messages ADD COLUMN site_id INT");
            await pool.query("ALTER TABLE messages ADD CONSTRAINT fk_site_id FOREIGN KEY (site_id) REFERENCES sites(id) ON DELETE CASCADE");
            console.log('Added site_id to messages');
        }

        console.log('Migration completed successfully!');
        process.exit(0);
    } catch (err) {
        console.error('Migration failed:', err);
        process.exit(1);
    }
}

migrate();
