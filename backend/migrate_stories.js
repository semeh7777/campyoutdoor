const pool = require('./db');

async function migrateStories() {
    try {
        // Table: stories
        await pool.query(`
            CREATE TABLE IF NOT EXISTS stories (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                content TEXT,
                media_url VARCHAR(500),
                media_type ENUM('image', 'video', 'text') DEFAULT 'text',
                background_color VARCHAR(20) DEFAULT '#2E7D32',
                duration INT DEFAULT 5,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                expires_at TIMESTAMP DEFAULT (CURRENT_TIMESTAMP + INTERVAL 24 HOUR),
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            )
        `);
        console.log('[Stories] Table stories OK');

        // Table: story_reactions
        await pool.query(`
            CREATE TABLE IF NOT EXISTS story_reactions (
                id INT AUTO_INCREMENT PRIMARY KEY,
                story_id INT NOT NULL,
                user_id INT NOT NULL,
                reaction_type VARCHAR(20) NOT NULL DEFAULT 'like',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY unique_story_reaction (story_id, user_id),
                FOREIGN KEY (story_id) REFERENCES stories(id) ON DELETE CASCADE,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            )
        `);
        console.log('[Stories] Table story_reactions OK');

        // Table: story_replies
        await pool.query(`
            CREATE TABLE IF NOT EXISTS story_replies (
                id INT AUTO_INCREMENT PRIMARY KEY,
                story_id INT NOT NULL,
                user_id INT NOT NULL,
                content TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (story_id) REFERENCES stories(id) ON DELETE CASCADE,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            )
        `);
        console.log('[Stories] Table story_replies OK');

        // Table: story_views
        await pool.query(`
            CREATE TABLE IF NOT EXISTS story_views (
                id INT AUTO_INCREMENT PRIMARY KEY,
                story_id INT NOT NULL,
                user_id INT NOT NULL,
                viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY unique_story_view (story_id, user_id),
                FOREIGN KEY (story_id) REFERENCES stories(id) ON DELETE CASCADE,
                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
            )
        `);
        console.log('[Stories] Table story_views OK');

        // Refresh expired test stories so they are visible
        await pool.query('UPDATE stories SET expires_at = DATE_ADD(NOW(), INTERVAL 24 HOUR) WHERE expires_at < NOW()');
        console.log('[Stories] Expired stories refreshed');

        // Seed some test stories if table is empty
        const [existing] = await pool.query('SELECT COUNT(*) as cnt FROM stories');
        if (existing[0].cnt === 0) {
            const [users] = await pool.query('SELECT id FROM users LIMIT 5');
            if (users.length > 0) {
                const colors = ['#1B5E20', '#0D47A1', '#4A148C', '#BF360C', '#006064', '#1A237E'];
                const textStories = [
                    { content: '🏕️ Belle journée en plein air ! Le camping sous les étoiles était magique.', color: '#1B5E20' },
                    { content: '🥾 Randonnée épique aujourd\'hui ! 15km parcourus avec une vue incroyable au sommet.', color: '#0D47A1' },
                    { content: '🌄 Le lever de soleil en montagne, rien de tel pour commencer la journée en beauté !', color: '#4A148C' },
                    { content: '🏔️ Prêt pour ma prochaine aventure outdoor ! Qui veut rejoindre ?', color: '#BF360C' },
                    { content: '🌿 La nature est notre meilleure thérapie. Profitez de chaque moment en plein air !', color: '#006064' },
                ];

                for (let i = 0; i < Math.min(users.length, textStories.length); i++) {
                    await pool.query(
                        `INSERT INTO stories (user_id, content, media_type, background_color, expires_at)
                         VALUES (?, ?, 'text', ?, DATE_ADD(NOW(), INTERVAL 24 HOUR))`,
                        [users[i].id, textStories[i].content, textStories[i].color]
                    );
                }
                console.log('[Stories] Test stories seeded');
            }
        }

        console.log('[Stories] Migration completed successfully');
    } catch (err) {
        console.error('[Stories] Migration error:', err);
    }
}

module.exports = migrateStories;

if (require.main === module) {
    migrateStories().then(() => process.exit(0));
}
