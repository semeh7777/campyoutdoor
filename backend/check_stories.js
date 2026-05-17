const pool = require('./db');

async function checkStories() {
    try {
        const [stories] = await pool.query('SELECT * FROM stories');
        console.log('Total stories:', stories.length);
        console.log('Stories:', JSON.stringify(stories, null, 2));
    } catch (e) {
        console.error(e);
    } finally {
        process.exit(0);
    }
}

checkStories();
