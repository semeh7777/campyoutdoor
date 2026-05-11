const admin = require('firebase-admin');
const pool = require('../db');

// In a real scenario, you would put your serviceAccountKey.json in the backend folder
// and initialize like this:
/*
const serviceAccount = require("../serviceAccountKey.json");
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});
*/

// For now, we'll provide the function but keep it safe if not initialized
const sendPushNotification = async (userIds, title, body, data = {}) => {
    try {
        if (!admin.apps.length) {
            console.log('Firebase not initialized. Notification not sent:', { title, body });
            return;
        }

        // Get tokens for the users
        const [rows] = await pool.query('SELECT fcm_token FROM users WHERE id IN (?) AND fcm_token IS NOT NULL', [userIds]);
        const tokens = rows.map(r => r.fcm_token);

        if (tokens.length === 0) return;

        const message = {
            notification: { title, body },
            data: data,
            tokens: tokens,
        };

        const response = await admin.messaging().sendMulticast(message);
        console.log('Successfully sent push notifications:', response.successCount);
    } catch (error) {
        console.error('Error sending push notification:', error);
    }
};

module.exports = { sendPushNotification };
