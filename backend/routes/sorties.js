const express = require('express');
const router = express.Router();
const pool = require('../db');

// @route   GET /api/sorties
// @desc    Get all outings with organizer details
router.get('/', async (req, res) => {
    try {
        const query = `
      SELECT s.*, u.nom as organisateur_nom,
             (SELECT COUNT(*) FROM sortie_participants sp WHERE sp.sortie_id = s.id) AS participants,
             (SELECT COALESCE(AVG(note), 0) FROM evaluations e WHERE e.sortie_id = s.id) AS avg_rating,
             (SELECT COUNT(*) FROM evaluations e WHERE e.sortie_id = s.id) AS review_count
      FROM sorties s 
      JOIN users u ON s.organisateur_id = u.id 
      ORDER BY s.date_sortie DESC
    `;
        const [sorties] = await pool.query(query);
        res.json(sorties);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sorties/:id
// @desc    Get sortie by ID
router.get('/:id', async (req, res) => {
    try {
        const query = `
      SELECT s.*, u.nom as organisateur_nom,
             (SELECT COUNT(*) FROM sortie_participants sp WHERE sp.sortie_id = s.id) AS participants,
             (SELECT COALESCE(AVG(note), 0) FROM evaluations e WHERE e.sortie_id = s.id) AS avg_rating,
             (SELECT COUNT(*) FROM evaluations e WHERE e.sortie_id = s.id) AS review_count
      FROM sorties s 
      JOIN users u ON s.organisateur_id = u.id 
      WHERE s.id = ?
    `;
        const [sorties] = await pool.query(query, [req.params.id]);
        if (sorties.length === 0) return res.status(404).json({ message: 'Sortie non trouvée' });
        res.json(sorties[0]);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/sorties
// @desc    Create a new sortie
router.post('/', async (req, res) => {
    try {
        const { titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description, prix } = req.body;
        const [result] = await pool.query(
            'INSERT INTO sorties (titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description, prix) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            [titre, organisateur_id, localisation, date_sortie, heure, participants || 1, max_participants, status || 'upcoming', description, prix || 0.0]
        );
        res.status(201).json({ id: result.insertId, titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description, prix: prix || 0.0 });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   PUT /api/sorties/:id
// @desc    Update a sortie
router.put('/:id', async (req, res) => {
    try {
        const { titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description, prix } = req.body;
        await pool.query(
            'UPDATE sorties SET titre = ?, organisateur_id = ?, localisation = ?, date_sortie = ?, heure = ?, participants = ?, max_participants = ?, status = ?, description = ?, prix = ? WHERE id = ?',
            [titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description, prix, req.params.id]
        );
        res.json({ id: req.params.id, titre, organisateur_id, localisation, date_sortie, heure, participants, max_participants, status, description, prix });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   DELETE /api/sorties/:id
// @desc    Delete a sortie
router.delete('/:id', async (req, res) => {
    try {
        await pool.query('DELETE FROM sorties WHERE id = ?', [req.params.id]);
        res.json({ message: 'Sortie supprimée' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   POST /api/sorties/:id/join
// @desc    Join a sortie
router.post('/:id/join', async (req, res) => {
    try {
        const { user_id } = req.body;
        if (!user_id) return res.status(400).json({ message: 'User ID requis' });

        // Check if already joined
        const [existing] = await pool.query('SELECT * FROM sortie_participants WHERE sortie_id = ? AND user_id = ?', [req.params.id, user_id]);
        if (existing.length > 0) return res.status(400).json({ message: 'Vous avez déjà rejoint cette sortie' });

        // Check capacity
        const [[sortie]] = await pool.query('SELECT max_participants, (SELECT COUNT(*) FROM sortie_participants WHERE sortie_id = ?) AS current_count FROM sorties WHERE id = ?', [req.params.id, req.params.id]);
        if (sortie && sortie.current_count >= sortie.max_participants) {
            return res.status(400).json({ message: 'La sortie est complète' });
        }

        // Insert participation record only (count is computed dynamically)
        await pool.query('INSERT INTO sortie_participants (sortie_id, user_id) VALUES (?, ?)', [req.params.id, user_id]);

        res.json({ message: 'Sortie rejointe' });
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sorties/guide/:guide_id/participants
// @desc    Get all participants for outings belonging to a specific guide
router.get('/guide/:guide_id/participants', async (req, res) => {
    try {
        const query = `
      SELECT u.id, u.nom, u.email, u.telephone, s.titre as sortie_titre, s.id as sortie_id
      FROM sortie_participants sp
      JOIN users u ON sp.user_id = u.id
      JOIN sorties s ON sp.sortie_id = s.id
      JOIN users guide ON (s.organisateur_id = guide.id OR guide.sortie_id = s.id)
      WHERE guide.id = ?
    `;
        const [participants] = await pool.query(query, [req.params.guide_id]);
        res.json(participants);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

// @route   GET /api/sorties/participants/all
// @desc    Get all outing participants (Admin)
router.get('/participants/all', async (req, res) => {
    try {
        const query = `
      SELECT sp.id, u.nom as user_nom, u.email, u.telephone, s.titre as sortie_titre, s.id as sortie_id, sp.created_at
      FROM sortie_participants sp
      JOIN users u ON sp.user_id = u.id
      JOIN sorties s ON sp.sortie_id = s.id
      ORDER BY sp.created_at DESC
    `;
        const [participants] = await pool.query(query);
        res.json(participants);
    } catch (err) {
        console.error(err);
        res.status(500).send('Erreur serveur');
    }
});

module.exports = router;
