const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/sites
// @desc    Get all camping sites
router.get('/', async (req, res) => {
    try {
        const query = `
            SELECT s.*, 
                   (SELECT COUNT(*) FROM site_reservations sr WHERE sr.site_id = s.id) AS reservations_count,
                   (SELECT COALESCE(AVG(note), 0) FROM evaluations e WHERE e.site_id = s.id) AS avg_rating,
                   (SELECT COUNT(*) FROM evaluations e WHERE e.site_id = s.id) AS review_count
            FROM sites s 
            ORDER BY s.created_at DESC
        `;
        const [sites] = await pool.query(query);
        res.json(sites);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sites/:id
// @desc    Get site by ID
router.get('/:id', async (req, res) => {
    try {
        const query = `
            SELECT s.*, 
                   (SELECT COUNT(*) FROM site_reservations sr WHERE sr.site_id = s.id) AS reservations_count,
                   (SELECT COALESCE(AVG(note), 0) FROM evaluations e WHERE e.site_id = s.id) AS avg_rating,
                   (SELECT COUNT(*) FROM evaluations e WHERE e.site_id = s.id) AS review_count
            FROM sites s 
            WHERE s.id = ?
        `;
        const [sites] = await pool.query(query, [req.params.id]);
        if (sites.length === 0) return res.status(404).json({ message: 'Site non trouvé' });
        res.json(sites[0]);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/sites
// @desc    Create a new site
router.post('/', async (req, res) => {
    try {
        const { nom, localisation, description, rating, capacite, prix_nuit, equipements, images, status } = req.body;
        const equipJson = JSON.stringify(equipements || []);
        const imagesJson = JSON.stringify(images || []);
        const [result] = await pool.query(
            'INSERT INTO sites (nom, localisation, description, rating, capacite, prix_nuit, equipements, images, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [nom, localisation, description || null, rating || 0.0, capacite, prix_nuit, equipJson, imagesJson, status || 'Actif']
        );
        res.status(201).json({ id: result.insertId, nom, localisation, description, rating, capacite, prix_nuit, equipements, images, status });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/sites/:id
// @desc    Update a site
router.put('/:id', async (req, res) => {
    try {
        const { nom, localisation, description, rating, capacite, prix_nuit, equipements, images, status } = req.body;
        const equipJson = JSON.stringify(equipements || []);
        const imagesJson = JSON.stringify(images || []);
        await pool.query(
            'UPDATE sites SET nom = ?, localisation = ?, description = ?, rating = ?, capacite = ?, prix_nuit = ?, equipements = ?, images = ?, status = ? WHERE id = ?',
            [nom, localisation, description, rating, capacite, prix_nuit, equipJson, imagesJson, status, req.params.id]
        );
        res.json({ id: req.params.id, nom, localisation, description, rating, capacite, prix_nuit, equipements, images, status });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/sites/:id
// @desc    Delete a site
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM sites WHERE id = ?', [req.params.id]);
        res.json({ message: 'Site supprimé' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/sites/:id/reserve
// @desc    Reserve a site
router.post('/:id/reserve', async (req, res) => {
    try {
        const { user_id } = req.body;
        if (!user_id) return res.status(400).json({ message: 'User ID requis' });

        // Check capacity and existing reservation
        const checkQuery = `
            SELECT s.capacite, 
                   (SELECT COUNT(*) FROM site_reservations sr WHERE sr.site_id = s.id) AS current_reservations,
                   (SELECT COUNT(*) FROM site_reservations sr WHERE sr.site_id = s.id AND sr.user_id = ?) AS user_has_reserved
            FROM sites s
            WHERE s.id = ?
        `;
        const [results] = await pool.query(checkQuery, [user_id, req.params.id]);
        
        if (results.length === 0) return res.status(404).json({ message: 'Site non trouvé' });
        
        const siteStatus = results[0];
        
        if (siteStatus.user_has_reserved > 0) {
            return res.status(400).json({ message: 'Vous avez déjà réservé ce site' });
        }
        
        if (siteStatus.current_reservations >= siteStatus.capacite) {
            return res.status(400).json({ message: 'Ce site est complet' });
        }

        await pool.query('INSERT INTO site_reservations (site_id, user_id) VALUES (?, ?)', [req.params.id, user_id]);
        res.json({ message: 'Site réservé' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sites/guide/:guide_id/reservations
// @desc    Get all reservations for sites belonging to a specific guide
router.get('/guide/:guide_id/reservations', async (req, res) => {
    try {
        const query = `
      SELECT u.id, u.nom, u.email, u.telephone, s.nom as site_nom, s.id as site_id
      FROM site_reservations sr
      JOIN users u ON sr.user_id = u.id
      JOIN sites s ON sr.site_id = s.id
      JOIN users guide ON guide.site_id = s.id
      WHERE guide.id = ?
    `;
        const [reservations] = await pool.query(query, [req.params.guide_id]);

        /*
        -- Site Reservations
        CREATE TABLE IF NOT EXISTS site_reservations (
          id INT AUTO_INCREMENT PRIMARY KEY,
          site_id INT NOT NULL,
          user_id INT NOT NULL,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (site_id) REFERENCES sites(id) ON DELETE CASCADE,
          FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
          UNIQUE(site_id, user_id)
        );

        -- Sortie Participants (Registrations)
        */

        res.json(reservations);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sites/reservations/all
// @desc    Get all site reservations (Admin)
router.get('/reservations/all', async (req, res) => {
    try {
        const query = `
      SELECT sr.id, u.nom as user_nom, u.email, u.telephone, s.nom as site_nom, s.id as site_id, sr.created_at
      FROM site_reservations sr
      JOIN users u ON sr.user_id = u.id
      JOIN sites s ON sr.site_id = s.id
      ORDER BY sr.created_at DESC
    `;
        const [reservations] = await pool.query(query);
        res.json(reservations);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
