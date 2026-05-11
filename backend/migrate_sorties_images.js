const pool = require('./db');

async function migrate() {
    try {
        await pool.query('ALTER TABLE sorties ADD COLUMN images JSON AFTER description');
        console.log('Column images added to sorties table');
        
        // Update existing sorties with default images
        await pool.query(`UPDATE sorties SET images = '["https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80", "https://images.unsplash.com/photo-1523987355523-c7b5b0dd90a7?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80"]' WHERE images IS NULL`);
        console.log('Default images updated for existing sorties');

    } catch (err) {
        console.error('Migration failed:', err);
    } finally {
        process.exit();
    }
}

migrate();
