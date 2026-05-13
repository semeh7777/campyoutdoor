const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/messages/:userId
// @desc    Get messages for a user (Inbox style: latest message per conversation)
router.get('/:userId', async (req, res) => {
    try {
        // Simplified: Just returning all messages involving the user for now
        const query = `
            SELECT m.*, 
                   u1.nom as expediteur_nom, 
                   u2.nom as destinataire_nom,
                   s.titre as sortie_titre,
                   si.nom as site_nom
            FROM messages m
            LEFT JOIN users u1 ON m.expediteur_id = u1.id
            LEFT JOIN users u2 ON m.destinataire_id = u2.id
            LEFT JOIN sorties s ON m.sortie_id = s.id
            LEFT JOIN sites si ON m.site_id = si.id
            WHERE 
                (m.expediteur_id = ? OR m.destinataire_id = ?) -- Direct messages
                OR 
                (m.sortie_id IS NOT NULL AND (
                    EXISTS (SELECT 1 FROM sortie_participants sp WHERE sp.sortie_id = m.sortie_id AND sp.user_id = ?)
                    OR
                    EXISTS (SELECT 1 FROM sorties s_inner WHERE s_inner.id = m.sortie_id AND s_inner.organisateur_id = ?)
                    OR
                    EXISTS (SELECT 1 FROM users guide WHERE guide.id = ? AND guide.sortie_id = m.sortie_id)
                ))
                OR
                (m.site_id IS NOT NULL AND (
                    EXISTS (SELECT 1 FROM site_reservations sr WHERE sr.site_id = m.site_id AND sr.user_id = ?)
                    OR
                    EXISTS (SELECT 1 FROM users guide WHERE guide.id = ? AND guide.site_id = m.site_id)
                ))
            ORDER BY m.created_at DESC
        `;
        const [messages] = await pool.query(query, [req.params.userId, req.params.userId, req.params.userId, req.params.userId, req.params.userId, req.params.userId, req.params.userId]);
        res.json(messages);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/messages
// @desc    Send a message
router.post('/', async (req, res) => {
    try {
        const { expediteur_id, destinataire_id, sortie_id, site_id, contenu, media_url, media_type } = req.body;
        const [result] = await pool.query(
            'INSERT INTO messages (expediteur_id, destinataire_id, sortie_id, site_id, contenu, media_url, media_type) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [expediteur_id, destinataire_id || null, sortie_id || null, site_id || null, contenu || '', media_url || null, media_type || 'text']
        );

        // --- Push Notification Logic ---
        try {
            const { sendPushNotification } = require('../services/notification_service');
            let recipients = [];
            let title = "Nouveau message";

            if (destinataire_id) {
                recipients = [destinataire_id];
            } else if (sortie_id) {
                const [parts] = await pool.query('SELECT user_id FROM sortie_participants WHERE sortie_id = ? AND user_id != ?', [sortie_id, expediteur_id]);
                const [organizer] = await pool.query('SELECT organisateur_id FROM sorties WHERE id = ? AND organisateur_id != ?', [sortie_id, expediteur_id]);
                recipients = [...parts.map(p => p.user_id), ...organizer.map(o => o.organisateur_id)];
                title = "Message de groupe (Sortie)";
            } else if (site_id) {
                const [reservers] = await pool.query('SELECT user_id FROM site_reservations WHERE site_id = ? AND user_id != ?', [site_id, expediteur_id]);
                const [guides] = await pool.query('SELECT id FROM users WHERE site_id = ? AND role = "guide_camping" AND id != ?', [site_id, expediteur_id]);
                recipients = [...reservers.map(r => r.user_id), ...guides.map(g => g.id)];
                title = "Message de groupe (Camping)";
            }

            if (recipients.length > 0) {
                sendPushNotification(recipients, title, contenu);
            }
        } catch (notifyErr) {
            console.error('Notification failed:', notifyErr);
        }
        // --------------------------------

        res.status(201).json({ id: result.insertId, expediteur_id, destinataire_id, sortie_id, site_id, contenu, media_url, media_type });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PATCH /api/messages/:id/reactions
// @desc    Update reactions for a message
router.patch('/:id/reactions', async (req, res) => {
    try {
        const { reactions } = req.body; // Expecting an array of strings
        await pool.query('UPDATE messages SET reactions = ? WHERE id = ?', [JSON.stringify(reactions), req.params.id]);
        res.json({ success: true });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PATCH /api/messages/:id
// @desc    Modify message content
router.patch('/:id', async (req, res) => {
    try {
        const { contenu } = req.body;
        await pool.query('UPDATE messages SET contenu = ? WHERE id = ?', [contenu, req.params.id]);
        res.json({ success: true });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/messages/:id
// @desc    Delete a message
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM messages WHERE id = ?', [req.params.id]);
        res.json({ success: true });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/messages/conversation/:userId/:partnerId?sortieId=...&siteId=...
// @desc    Clear all messages in a conversation
router.delete('/conversation/:userId/:partnerId', async (req, res) => {
    try {
        const { userId, partnerId } = req.params;
        const { sortieId, siteId } = req.query;

        let query = '';
        let params = [];

        if (sortieId) {
            query = 'DELETE FROM messages WHERE sortie_id = ?';
            params = [sortieId];
        } else if (siteId) {
            query = 'DELETE FROM messages WHERE site_id = ?';
            params = [siteId];
        } else {
            query = 'DELETE FROM messages WHERE (expediteur_id = ? AND destinataire_id = ?) OR (expediteur_id = ? AND destinataire_id = ?)';
            params = [userId, partnerId, partnerId, userId];
        }

        await pool.query(query, params);
        res.json({ success: true });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
