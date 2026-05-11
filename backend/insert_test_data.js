const pool = require('./db');

async function addTestData() {
    try {
        console.log('Creating sortie_participants table if not exists...');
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

        console.log('Inserting test users (Alice & Bob)...');
        await pool.query(`
            INSERT IGNORE INTO users (nom, email, password_hash, telephone, role, status) VALUES
            ('Alice Martin', 'alice@test.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 12 345 678', 'user', 'Actif'),
            ('Bob Dupont', 'bob@test.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', '+216 87 654 321', 'user', 'Actif')
        `);

        // Get their IDs
        const [[alice]] = await pool.query('SELECT id FROM users WHERE email = ?', ['alice@test.com']);
        const [[bob]] = await pool.query('SELECT id FROM users WHERE email = ?', ['bob@test.com']);

        console.log('Registering users for Sortie 3 (Nuit Sahara Douz)...');
        if (alice && bob) {
            await pool.query('INSERT IGNORE INTO sortie_participants (sortie_id, user_id) VALUES (?, ?), (?, ?)', [3, alice.id, 3, bob.id]);
        }
        
        // Also register existing users 1 and 2 for Sortie 3
        await pool.query('INSERT IGNORE INTO sortie_participants (sortie_id, user_id) VALUES (3, 1), (3, 2)');

        // Update participants count in sorties table for sortie 3
        await pool.query('UPDATE sorties SET participants = (SELECT COUNT(*) FROM sortie_participants WHERE sortie_id = 3) WHERE id = 3');

        console.log('Test data added successfully!');
        process.exit(0);
    } catch (err) {
        console.error('Error adding test data:', err);
        process.exit(1);
    }
}

addTestData();
