const pool = require('./db');

async function migrateHiddenPosts() {
    console.log('[migrate_hidden_posts] Starting migration...');
    try {
        await pool.query(`
            CREATE TABLE IF NOT EXISTS hidden_posts (
                id          INT AUTO_INCREMENT PRIMARY KEY,
                user_id     INT NOT NULL,
                post_id     INT NOT NULL,
                created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY unique_hide (user_id, post_id)
            ) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
        `);
        console.log('[migrate_hidden_posts] Table created successfully.');
    } catch (e) {
        console.error('[migrate_hidden_posts] Error:', e);
    }
}

module.exports = migrateHiddenPosts;

if (require.main === module) {
    migrateHiddenPosts().then(() => process.exit(0)).catch(() => process.exit(1));
}
