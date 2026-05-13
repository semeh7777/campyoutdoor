const mysql = require('mysql2/promise');
require('dotenv').config();

async function migrate() {
    let connection;
    try {
        connection = await mysql.createConnection({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            database: process.env.DB_NAME,
        });

        console.log('Connected to database.');

        // Add media_url and media_type to messages table if they don't exist
        const [columns] = await connection.query('SHOW COLUMNS FROM messages');
        const columnNames = columns.map(c => c.Field);

        if (!columnNames.includes('media_url')) {
            await connection.query('ALTER TABLE messages ADD COLUMN media_url VARCHAR(255) AFTER contenu');
            console.log('Added media_url column.');
        }

        if (!columnNames.includes('media_type')) {
            await connection.query('ALTER TABLE messages ADD COLUMN media_type VARCHAR(20) DEFAULT "text" AFTER media_url');
            console.log('Added media_type column.');
        }

        if (!columnNames.includes('reactions')) {
            await connection.query('ALTER TABLE messages ADD COLUMN reactions JSON AFTER media_type');
            console.log('Added reactions column.');
        }

        console.log('Migration completed successfully.');
    } catch (error) {
        console.error('Migration failed:', error);
    } finally {
        if (connection) await connection.end();
    }
}

module.exports = migrate;
if (require.main === module) {
    migrate();
}
