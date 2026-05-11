require('dotenv').config();
const pool = require('./db');

async function migrateStripe() {
    console.log('🚀 Running Stripe migration...');

    const migrations = [
        {
            label: 'sorties: ADD COLUMN prix',
            sql: `ALTER TABLE sorties ADD COLUMN prix DECIMAL(8, 2) DEFAULT 0.0`
        },
        {
            label: 'site_reservations: ADD COLUMN payment_status',
            sql: `ALTER TABLE site_reservations ADD COLUMN payment_status ENUM('pending', 'paid', 'failed') DEFAULT 'pending'`
        },
        {
            label: 'site_reservations: ADD COLUMN stripe_session_id',
            sql: `ALTER TABLE site_reservations ADD COLUMN stripe_session_id VARCHAR(255)`
        },
        {
            label: 'sortie_participants: ADD COLUMN payment_status',
            sql: `ALTER TABLE sortie_participants ADD COLUMN payment_status ENUM('pending', 'paid', 'failed') DEFAULT 'pending'`
        },
        {
            label: 'sortie_participants: ADD COLUMN stripe_session_id',
            sql: `ALTER TABLE sortie_participants ADD COLUMN stripe_session_id VARCHAR(255)`
        },
    ];

    for (const migration of migrations) {
        try {
            await pool.query(migration.sql);
            console.log(`✅ ${migration.label}`);
        } catch (err) {
            if (err.code === 'ER_DUP_FIELDNAME') {
                console.log(`⏭️  ${migration.label} — Already exists, skipping.`);
            } else {
                console.error(`❌ ${migration.label}: ${err.message}`);
            }
        }
    }

    // Set default prices for existing sorties that have prix = 0
    try {
        await pool.query(`UPDATE sorties SET prix = 15.0 WHERE prix = 0 OR prix IS NULL`);
        console.log('✅ Updated default prix (15 DT) for existing sorties');
    } catch (err) {
        console.error('❌ Error updating default prix:', err.message);
    }

    console.log('\n✅ Migration complete!');
    console.log('\n⚠️  IMPORTANT: Add your Stripe keys to .env file:');
    console.log('   STRIPE_SECRET_KEY=sk_test_...');
    console.log('   STRIPE_WEBHOOK_SECRET=whsec_...\n');

    process.exit(0);
}

migrateStripe().catch(err => {
    console.error('Migration failed:', err);
    process.exit(1);
});
