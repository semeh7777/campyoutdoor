const express = require('express');
const router = express.Router();
const stripe = require('stripe')(process.env.STRIPE_SECRET_KEY);
const pool = require('../db');

// @route   POST /api/payments/create-checkout-session
// @desc    Create a Stripe Checkout Session for a site or sortie
router.post('/create-checkout-session', async (req, res) => {
    try {
        const { type, id, user_id, amount, name } = req.body;

        if (!type) return res.status(400).json({ message: 'Type manquant (site ou sortie)' });
        if (!id) return res.status(400).json({ message: 'ID manquant' });
        if (!user_id) return res.status(400).json({ message: 'User ID manquant' });
        if (amount === undefined || amount === null) return res.status(400).json({ message: 'Montant manquant' });
        if (!name) return res.status(400).json({ message: 'Nom/Titre manquant' });

        // Stripe requires amount > 0
        const stripeAmount = Math.round(amount * 100);
        if (stripeAmount <= 0) {
            return res.status(400).json({ message: 'Le montant doit être supérieur à 0 pour utiliser Stripe. Veuillez mettre à jour le prix dans la base de données.' });
        }

        // Create a checkout session
        const session = await stripe.checkout.sessions.create({
            payment_method_types: ['card'],
            line_items: [
                {
                    price_data: {
                        currency: 'eur', // TND not supported by Stripe — using EUR
                        product_data: {
                            name: name,
                        },
                        unit_amount: stripeAmount,
                    },
                    quantity: 1,
                },
            ],
            mode: 'payment',
            success_url: `${process.env.SUCCESS_URL}?session_id={CHECKOUT_SESSION_ID}`,
            cancel_url: `${process.env.CANCEL_URL}`,
            metadata: {
                type,
                id,
                user_id
            }
        });

        // Optionally, create a pending reservation in the DB
        if (type === 'site') {
            await pool.query(
                'INSERT INTO site_reservations (site_id, user_id, payment_status, stripe_session_id) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE stripe_session_id = ?',
                [id, user_id, 'pending', session.id, session.id]
            );
        } else if (type === 'sortie') {
            await pool.query(
                'INSERT INTO sortie_participants (sortie_id, user_id, payment_status, stripe_session_id) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE stripe_session_id = ?',
                [id, user_id, 'pending', session.id, session.id]
            );
        }

        res.json({ id: session.id, url: session.url });
    } catch (err) {
        console.error('Stripe Session Error:', err);
        res.status(500).json({ message: 'Erreur lors de la création de la session de paiement', error: err.message });
    }
});

// @route   GET /api/payments/success
// @desc    Handle successful payment redirect
router.get('/success', async (req, res) => {
    const { session_id } = req.query;
    try {
        const session = await stripe.checkout.sessions.retrieve(session_id);
        const { type, id, user_id } = session.metadata;

        // Update reservation status to 'paid'
        if (type === 'site') {
            await pool.query(
                'UPDATE site_reservations SET payment_status = ? WHERE site_id = ? AND user_id = ?',
                ['paid', id, user_id]
            );
        } else if (type === 'sortie') {
            await pool.query(
                'UPDATE sortie_participants SET payment_status = ? WHERE sortie_id = ? AND user_id = ?',
                ['paid', id, user_id]
            );
        }

        res.send('<h1>Paiement réussi !</h1><p>Votre réservation a été confirmée. Vous pouvez retourner à l\'application.</p>');
    } catch (err) {
        console.error('Success Redirect Error:', err);
        res.status(500).send('Erreur lors de la confirmation du paiement');
    }
});

// @route   GET /api/payments/cancel
// @desc    Handle cancelled payment redirect
router.get('/cancel', (req, res) => {
    res.send('<h1>Paiement annulé</h1><p>Votre paiement a été annulé. Vous pouvez réessayer plus tard.</p>');
});

// @route   POST /api/payments/webhook
// @desc    Stripe Webhook to handle asynchronous events
router.post('/webhook', express.raw({type: 'application/json'}), async (req, res) => {
    const sig = req.headers['stripe-signature'];
    let event;

    try {
        event = stripe.webhooks.constructEvent(req.body, sig, process.env.STRIPE_WEBHOOK_SECRET);
    } catch (err) {
        console.error('Webhook Signature Error:', err.message);
        return res.status(400).send(`Webhook Error: ${err.message}`);
    }

    // Handle the event
    if (event.type === 'checkout.session.completed') {
        const session = event.data.object;
        const { type, id, user_id } = session.metadata;

        // Update reservation status to 'paid'
        if (type === 'site') {
            await pool.query(
                'UPDATE site_reservations SET payment_status = ? WHERE site_id = ? AND user_id = ?',
                ['paid', id, user_id]
            );
        } else if (type === 'sortie') {
            await pool.query(
                'UPDATE sortie_participants SET payment_status = ? WHERE sortie_id = ? AND user_id = ?',
                ['paid', id, user_id]
            );
        }
    }

    res.json({received: true});
});

module.exports = router;
