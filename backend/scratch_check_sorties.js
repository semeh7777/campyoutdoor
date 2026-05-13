const pool = require('./db');

async function checkData() {
    try {
        const [rows] = await pool.query('SELECT id, titre, images FROM sorties');
        console.log('Sorties Data:');
        console.log(JSON.stringify(rows, null, 2));
    } catch (err) {
        console.error(err);
    } finally {
        process.exit();
    }
}

checkData();
