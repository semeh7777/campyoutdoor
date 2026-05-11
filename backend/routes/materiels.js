const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/materiels
// @desc    Get all available materiels
router.get('/', async (req, res) => {
    try {
        const [materiels] = await pool.query('SELECT m.*, m.image_url as images, u.nom as guide_nom FROM materiels m JOIN users u ON m.guide_id = u.id ORDER BY m.created_at DESC');
        res.json(materiels);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/materiels/guide/:guide_id
// @desc    Get materiels managed by a specific guide
router.get('/guide/:guide_id', async (req, res) => {
    try {
        const [materiels] = await pool.query('SELECT *, image_url as images FROM materiels WHERE guide_id = ? ORDER BY created_at DESC', [req.params.guide_id]);
        res.json(materiels);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/materiels
// @desc    Create a new materiel
router.post('/', async (req, res) => {
    try {
        const { nom, description, prix_location, disponibilite, images, guide_id } = req.body;
        const imagesStr = typeof images === 'string' ? images : JSON.stringify(images || []);
        const [result] = await pool.query(
            'INSERT INTO materiels (nom, description, prix_location, disponibilite, image_url, guide_id) VALUES (?, ?, ?, ?, ?, ?)',
            [nom, description, prix_location, disponibilite, imagesStr, guide_id]
        );
        res.status(201).json({ id: result.insertId, nom, description, prix_location, disponibilite, images: imagesStr, guide_id });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/materiels/:id
// @desc    Update a materiel
router.put('/:id', async (req, res) => {
    try {
        const { nom, description, prix_location, disponibilite, images } = req.body;
        const imagesStr = typeof images === 'string' ? images : JSON.stringify(images || []);
        await pool.query(
            'UPDATE materiels SET nom = ?, description = ?, prix_location = ?, disponibilite = ?, image_url = ? WHERE id = ?',
            [nom, description, prix_location, disponibilite, imagesStr, req.params.id]
        );
        res.json({ message: 'Materiel mis à jour' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/materiels/:id
// @desc    Delete a materiel
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM materiels WHERE id = ?', [req.params.id]);
        res.json({ message: 'Materiel supprimé' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/materiels/rent
// @desc    Rent a materiel
router.post('/rent', async (req, res) => {
    try {
        const { user_id, materiel_id, date_debut, date_fin, quantite, prix_total } = req.body;
        
        // Basic validation: check availability
        const [mats] = await pool.query('SELECT disponibilite FROM materiels WHERE id = ?', [materiel_id]);
        if (mats.length === 0) return res.status(404).json({ message: 'Materiel non trouvé' });
        
        if (mats[0].disponibilite < quantite) {
            return res.status(400).json({ message: 'Quantité demandée non disponible' });
        }

        const [result] = await pool.query(
            'INSERT INTO locations_materiel (user_id, materiel_id, date_debut, date_fin, quantite, prix_total, status) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [user_id, materiel_id, date_debut, date_fin, quantite, prix_total, 'en attente']
        );
        
        // Optionally update availability immediately or when confirmed
        // For now let's keep it simple.
        
        res.status(201).json({ id: result.insertId, message: 'Demande de location envoyée' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/materiels/reservations/user/:user_id
// @desc    Get user's reservations
router.get('/reservations/user/:user_id', async (req, res) => {
    try {
        const query = `
            SELECT lm.*, m.nom, m.image_url, u.nom as guide_nom
            FROM locations_materiel lm
            JOIN materiels m ON lm.materiel_id = m.id
            JOIN users u ON m.guide_id = u.id
            WHERE lm.user_id = ?
            ORDER BY lm.created_at DESC
        `;
        const [reservations] = await pool.query(query, [req.params.user_id]);
        res.json(reservations);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/materiels/reservations/guide/:guide_id
// @desc    Get guide's received reservations
router.get('/reservations/guide/:guide_id', async (req, res) => {
    try {
        const query = `
            SELECT lm.*, m.nom, m.image_url, u.nom as client_nom, u.telephone as client_tel
            FROM locations_materiel lm
            JOIN materiels m ON lm.materiel_id = m.id
            JOIN users u ON lm.user_id = u.id
            WHERE m.guide_id = ?
            ORDER BY lm.created_at DESC
        `;
        const [reservations] = await pool.query(query, [req.params.guide_id]);
        res.json(reservations);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/materiels/reservations/:id/status
// @desc    Update reservation status
router.put('/reservations/:id/status', async (req, res) => {
    try {
        const { status } = req.body;
        await pool.query('UPDATE locations_materiel SET status = ? WHERE id = ?', [status, req.params.id]);
        res.json({ message: 'Statut mis à jour' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/materiels/reservations
// @desc    Get all material reservations (Admin)
router.get('/reservations/all', async (req, res) => {
    try {
        const query = `
            SELECT lm.*, m.nom as materiel_nom, m.image_url, u.nom as client_nom, u.telephone as client_tel, g.nom as guide_nom
            FROM locations_materiel lm
            JOIN materiels m ON lm.materiel_id = m.id
            JOIN users u ON lm.user_id = u.id
            JOIN users g ON m.guide_id = g.id
            ORDER BY lm.created_at DESC
        `;
        const [reservations] = await pool.query(query);
        res.json(reservations);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
