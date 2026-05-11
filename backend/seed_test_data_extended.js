const pool = require('./db');

async function seed() {
    try {
        console.log('Starting seeding extended test data...');

        // 1. Get guide (ID 16 based on previous output)
        const [guides] = await pool.query("SELECT id FROM users WHERE role = 'guide_camping' LIMIT 1");
        if (guides.length === 0) {
            console.error('No guide found. Run the first seed script first.');
            process.exit(1);
        }
        const guideId = guides[0].id;
        const siteId = 2; // From previous output

        // 2. Get a user (ID 2 based on previous output)
        const [users] = await pool.query("SELECT id FROM users WHERE role = 'user' LIMIT 1");
        if (users.length === 0) {
            console.error('No normal user found.');
            process.exit(1);
        }
        const userId = users[0].id;

        // 3. Add Site Reservation
        console.log(`Adding site reservation for user ${userId} on site ${siteId}...`);
        try {
            await pool.query('INSERT INTO site_reservations (site_id, user_id) VALUES (?, ?)', [siteId, userId]);
            console.log('Site reservation added.');
        } catch (e) {
            console.log('Site reservation already exists or error:', e.message);
        }

        // 4. Add Material Rental Request
        const [mats] = await pool.query('SELECT id FROM materiels WHERE guide_id = ? LIMIT 2', [guideId]);
        if (mats.length > 0) {
            console.log(`Adding material rental request for user ${userId}...`);
            const matId = mats[0].id;
            const startDate = '2026-05-01';
            const endDate = '2026-05-03';
            await pool.query(
                'INSERT INTO locations_materiel (user_id, materiel_id, date_debut, date_fin, quantite, prix_total, status) VALUES (?, ?, ?, ?, ?, ?, ?)',
                [userId, matId, startDate, endDate, 2, 50.0, 'en attente']
            );
            console.log('Material rental request added.');
        }

        console.log('Extended seeding completed!');
        process.exit(0);
    } catch (err) {
        console.error('Error during seeding:', err);
        process.exit(1);
    }
}

seed();
