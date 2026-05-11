const pool = require('./db');

async function seed() {
    try {
        console.log('Starting seeding test data...');

        // 1. Find a guide or create one
        let [guides] = await pool.query("SELECT * FROM users WHERE role = 'guide_camping' LIMIT 1");
        let guide;

        if (guides.length === 0) {
            console.log('No guide found, creating a new guide user...');
            const [result] = await pool.query(
                "INSERT INTO users (nom, email, password_hash, role, telephone) VALUES (?, ?, ?, ?, ?)",
                ['Guide Test', 'guide@test.com', '$2b$10$O0S2cE4767I72.67I72.6ue7777777777777777777777777777', 'guide_camping', '12345678']
            );
            const [newGuides] = await pool.query('SELECT * FROM users WHERE id = ?', [result.insertId]);
            guide = newGuides[0];
        } else {
            guide = guides[0];
            console.log('Found existing guide:', guide.email);
        }

        // 2. Find a site and assign it
        const [sites] = await pool.query('SELECT id FROM sites LIMIT 1');
        if (sites.length > 0) {
            const siteId = sites[0].id;
            console.log(`Assigning site ID ${siteId} to guide ID ${guide.id}...`);
            await pool.query('UPDATE users SET site_id = ? WHERE id = ?', [siteId, guide.id]);
        } else {
            console.log('Warning: No sites found to assign.');
        }

        // 3. Clear and add materials
        console.log('Adding test materiels...');
        // We don't necessarily want to clear if we're just adding, but for a "seed" it's cleaner.
        // await pool.query('DELETE FROM materiels WHERE guide_id = ?', [guide.id]);

        const materials = [
            {
                nom: 'Tente 4 places Quechua',
                description: 'Tente spacieuse et facile à monter, idéale pour les familles.',
                prix_location: 25.0,
                disponibilite: 5,
                image_url: 'https://contents.mediadecathlon.com/p2153704/k$8b1b5e3f/tente-de-camping-arpenaz-41-f-4-personnes-1-chambre.jpg'
            },
            {
                nom: 'Sac de couchage -10°C',
                description: 'Sac de couchage grand froid pour nuits en montagne.',
                prix_location: 10.0,
                disponibilite: 10,
                image_url: 'https://contents.mediadecathlon.com/p1749025/k$b9a9f24e/sac-de-couchage-de-trekking-mt900-0c-duvet.jpg'
            },
            {
                nom: 'Lampe frontale LED',
                description: 'Puissante lampe frontale avec plusieurs modes d éclairage.',
                prix_location: 5.0,
                disponibilite: 20,
                image_url: 'https://contents.mediadecathlon.com/k$5e5d38f8f2b3b7b7b7b7b7b7b7b7b7b7/p2153704.jpg'
            },
            {
                nom: 'Réchaud à gaz',
                description: 'Réchaud compact et stable pour cuisiner en plein air.',
                prix_location: 12.0,
                disponibilite: 8,
                image_url: 'https://contents.mediadecathlon.com/p1575745/k$3c5c9fa4/rechaud-de-camping-bleuet-micro-plus.jpg'
            }
        ];

        for (const mat of materials) {
            // Check if material already exists to avoid duplicates on multiple runs
            const [existing] = await pool.query('SELECT id FROM materiels WHERE nom = ? AND guide_id = ?', [mat.nom, guide.id]);
            if (existing.length === 0) {
                await pool.query(
                    'INSERT INTO materiels (nom, description, prix_location, disponibilite, image_url, guide_id) VALUES (?, ?, ?, ?, ?, ?)',
                    [mat.nom, mat.description, mat.prix_location, mat.disponibilite, mat.image_url, guide.id]
                );
                console.log(`Added material: ${mat.nom}`);
            } else {
                console.log(`Material already exists: ${mat.nom}`);
            }
        }

        console.log('Seeding completed successfully!');
        process.exit(0);
    } catch (err) {
        console.error('Error during seeding:', err);
        process.exit(1);
    }
}

seed();
