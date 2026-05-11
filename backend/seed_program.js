const pool = require('./db');

async function seedProgram() {
    try {
        console.log('Starting seeding program data...');

        // 1. Find a sortie
        const [sorties] = await pool.query('SELECT id FROM sorties LIMIT 1');
        if (sorties.length === 0) {
            console.log('No sorties found. Please run main seed first.');
            process.exit(1);
        }
        const sortieId = sorties[0].id;

        // 2. Add program items
        const programItems = [
            { heure: '08:00', activite: 'Rassemblement', description: 'Point de rencontre au centre ville' },
            { heure: '09:00', activite: 'Départ', description: 'Départ en bus vers le site' },
            { heure: '10:30', activite: 'Arrivée et Briefing', description: 'Consignes de sécurité et début de la marche' },
            { heure: '13:00', activite: 'Pause Déjeuner', description: 'Pique-nique en pleine nature' },
            { heure: '16:00', activite: 'Retour', description: 'Retour vers le point de départ' },
        ];

        for (const item of programItems) {
            await pool.query(
                'INSERT INTO programme (sortie_id, heure, activite, description) VALUES (?, ?, ?, ?)',
                [sortieId, item.heure, item.activite, item.description]
            );
            console.log(`Added activity: ${item.activite}`);
        }

        console.log('Program seeding completed!');
        process.exit(0);
    } catch (err) {
        console.error('Error seeding program:', err);
        process.exit(1);
    }
}

seedProgram();
