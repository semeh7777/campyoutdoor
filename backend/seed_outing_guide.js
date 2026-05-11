const pool = require('./db');

async function seedOutingGuide() {
    try {
        console.log('Setting up Outing Guide test data...');

        // 1. Find or create an outing guide
        let [guides] = await pool.query("SELECT * FROM users WHERE role = 'guide_sortie' LIMIT 1");
        let guide;
        if (guides.length === 0) {
            console.log('No outing guide found, creating one...');
            const [result] = await pool.query(
                "INSERT INTO users (nom, email, password_hash, role, status) VALUES (?, ?, ?, ?, ?)",
                ['Guide Semah', 'semah@guide.com', '$2a$10$wT33tTfLkV4R/VHTzGtoMubl5U/p1bFGEtKIny22fT1gH/A7v1pue', 'guide_sortie', 'Actif']
            );
            const [newGuides] = await pool.query('SELECT * FROM users WHERE id = ?', [result.insertId]);
            guide = newGuides[0];
        } else {
            guide = guides[0];
            console.log('Found existing outing guide:', guide.email);
        }

        // 2. Find a sortie and assign it
        const [sorties] = await pool.query('SELECT id FROM sorties LIMIT 1');
        if (sorties.length > 0) {
            const sortieId = sorties[0].id;
            console.log(`Assigning sortie ID ${sortieId} to guide ID ${guide.id}...`);
            await pool.query('UPDATE users SET sortie_id = ? WHERE id = ?', [sortieId, guide.id]);
            
            // 3. Add program items for this sortie
            console.log('Adding program items...');
            const programItems = [
                { heure: '08:00', activite: 'Rassemblement', description: 'Point de rencontre au centre ville' },
                { heure: '09:00', activite: 'Départ', description: 'Départ en bus vers le site' },
                { heure: '10:30', activite: 'Arrivée et Briefing', description: 'Consignes de sécurité et début de la marche' },
            ];

            for (const item of programItems) {
                // Check if already exists
                const [existing] = await pool.query('SELECT id FROM programme WHERE sortie_id = ? AND activite = ?', [sortieId, item.activite]);
                if (existing.length === 0) {
                    await pool.query(
                        'INSERT INTO programme (sortie_id, heure, activite, description) VALUES (?, ?, ?, ?)',
                        [sortieId, item.heure, item.activite, item.description]
                    );
                }
            }
        }

        console.log('Outing Guide setup completed!');
        process.exit(0);
    } catch (err) {
        console.error('Error during setup:', err);
        process.exit(1);
    }
}

seedOutingGuide();
