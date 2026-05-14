const pool = require('./db');

async function migratePosts() {
    console.log('[migrate_posts] Starting migration...');
    try {
        // Posts table (no FK since users table uses MyISAM)
        await pool.query(`
            CREATE TABLE IF NOT EXISTS posts (
                id          INT AUTO_INCREMENT PRIMARY KEY,
                user_id     INT NOT NULL,
                content     TEXT,
                created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
                INDEX idx_user (user_id),
                INDEX idx_created (created_at)
            ) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
        `);

        // Media table
        await pool.query(`
            CREATE TABLE IF NOT EXISTS post_media (
                id          INT AUTO_INCREMENT PRIMARY KEY,
                post_id     INT NOT NULL,
                media_url   VARCHAR(500) NOT NULL,
                media_type  ENUM('image','video') DEFAULT 'image',
                created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
                INDEX idx_post (post_id)
            ) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
        `);

        // Reactions table
        await pool.query(`
            CREATE TABLE IF NOT EXISTS post_reactions (
                id              INT AUTO_INCREMENT PRIMARY KEY,
                post_id         INT NOT NULL,
                user_id         INT NOT NULL,
                reaction_type   ENUM('like','love','haha','wow','sad') DEFAULT 'like',
                created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY unique_reaction (post_id, user_id)
            ) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
        `);

        // Comments table
        await pool.query(`
            CREATE TABLE IF NOT EXISTS post_comments (
                id          INT AUTO_INCREMENT PRIMARY KEY,
                post_id     INT NOT NULL,
                user_id     INT NOT NULL,
                content     TEXT NOT NULL,
                created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
                INDEX idx_post (post_id)
            ) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
        `);

        console.log('[migrate_posts] Tables created successfully.');

        // Seed test data if no posts exist yet
        const [existing] = await pool.query('SELECT COUNT(*) AS cnt FROM posts');
        if (existing[0].cnt === 0) {
            const [users] = await pool.query('SELECT id FROM users LIMIT 5');
            if (users.length > 0) {
                const uid1 = users[0].id;
                const uid2 = users.length > 1 ? users[1].id : uid1;

                const testPosts = [
                    [uid1, '🏕️ Incroyable week-end au camping de Tabarka ! L\'air frais de la montagne, le feu de camp, les étoiles... Une expérience inoubliable que je recommande à tous les aventuriers.'],
                    [uid2, '🥾 Randonnée de 12km dans les gorges de Selja aujourd\'hui. Les paysages sont à couper le souffle ! On a même aperçu un aigle royal en vol planant. Nature à l\'état pur ! 🦅'],
                    [uid1, '⛺ Notre premier bivouac en famille dans les forêts de l\'Ain Draham. Les enfants ont adoré dormir sous les étoiles et préparer le petit déjeuner au feu de camp. Souvenirs gravés pour toujours ! 🌲'],
                    [uid2, '🌄 Lever de soleil depuis le Jebel Zaghouan ce matin. Réveil à 4h, montée dans le noir, mais quelle récompense ! Cette lumière dorée qui illumine toute la plaine... Indescriptible. Qui veut joindre la prochaine ascension ?'],
                    [uid1, '🏊 Journée parfaite au lac de Siliana avec l\'équipe. Kayak, pique-nique et bonne humeur au programme. La nature tunisienne a tant à offrir ! Partagez vos spots favoris en commentaires 👇'],
                ];

                for (const [userId, content] of testPosts) {
                    await pool.query('INSERT INTO posts (user_id, content) VALUES (?, ?)', [userId, content]);
                }

                // Add some reactions
                const [insertedPosts] = await pool.query('SELECT id FROM posts ORDER BY id LIMIT 5');
                if (insertedPosts.length >= 2) {
                    await pool.query(
                        'INSERT IGNORE INTO post_reactions (post_id, user_id, reaction_type) VALUES (?, ?, ?)',
                        [insertedPosts[0].id, uid2, 'love']
                    );
                    await pool.query(
                        'INSERT IGNORE INTO post_reactions (post_id, user_id, reaction_type) VALUES (?, ?, ?)',
                        [insertedPosts[1].id, uid1, 'like']
                    );
                }

                // Add some comments
                if (insertedPosts.length >= 1) {
                    await pool.query(
                        'INSERT INTO post_comments (post_id, user_id, content) VALUES (?, ?, ?)',
                        [insertedPosts[0].id, uid2, 'Super expérience ! J\'ai hâte de faire pareil 😍']
                    );
                    await pool.query(
                        'INSERT INTO post_comments (post_id, user_id, content) VALUES (?, ?, ?)',
                        [insertedPosts[0].id, uid1, 'Oui c\'est magnifique, à refaire absolument !']
                    );
                }

                console.log('[migrate_posts] Test data seeded.');
            }
        }

        console.log('[migrate_posts] Done.');
    } catch (e) {
        console.error('[migrate_posts] Error:', e);
        throw e;
    }
}

module.exports = migratePosts;

// Run directly: node migrate_posts.js
if (require.main === module) {
    migratePosts().then(() => process.exit(0)).catch(() => process.exit(1));
}
