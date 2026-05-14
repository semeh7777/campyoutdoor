const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Import Routes
const authRoutes = require('./routes/auth');
const userRoutes = require('./routes/users');
const siteRoutes = require('./routes/sites');
const sortieRoutes = require('./routes/sorties');
const messageRoutes = require('./routes/messages');
const reportRoutes = require('./routes/reports');
const photoRoutes = require('./routes/photos');
const chatbotRoutes = require('./routes/chatbot');
const materielRoutes = require('./routes/materiels');
const uploadRoutes = require('./routes/uploads');
const programmeRoutes = require('./routes/programme');
const paymentRoutes = require('./routes/payments');
const evaluationRoutes = require('./routes/evaluations');
const postRoutes = require('./routes/posts');
const storyRoutes = require('./routes/stories');

// Apply Routes
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/sites', siteRoutes);
app.use('/api/sorties', sortieRoutes);
app.use('/api/messages', messageRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/photos', photoRoutes);
app.use('/api/chatbot', chatbotRoutes);
app.use('/api/materiels', materielRoutes);
app.use('/api/upload', uploadRoutes);
app.use('/api/programme', programmeRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/evaluations', evaluationRoutes);
app.use('/api/posts', postRoutes);
app.use('/api/stories', storyRoutes);

// Static folders
app.use('/uploads', (req, res, next) => {
    const ext = req.url.split('.').pop().toLowerCase();
    if (ext === 'm4a') res.setHeader('Content-Type', 'audio/mp4');
    else if (ext === 'wav') res.setHeader('Content-Type', 'audio/wav');
    else if (ext === 'aac') res.setHeader('Content-Type', 'audio/aac');
    else if (ext === 'mp3') res.setHeader('Content-Type', 'audio/mpeg');
    
    // Enable range requests for seeking
    res.setHeader('Accept-Ranges', 'bytes');
    
    console.log(`[Uploads] Request for: ${req.url} (Type: ${res.getHeader('Content-Type')})`);
    next();
}, express.static('uploads'));
const path = require('path');
app.use('/uploads', express.static(path.join(__dirname, '../../admin-pfe-app/backend/uploads')));

app.get('/', (req, res) => {
    res.send('Campy Outdoor API is running');
});

// Test POST route
app.post('/api/test', (req, res) => {
    console.log('Received POST request on /api/test');
    console.log('Body:', req.body);
    res.json({ success: true, received: req.body });
});

// Start Server
app.listen(PORT, async () => {
    console.log(`Server is running on port ${PORT}`);
    
    // Auto-migrate database schema
    try {
        const migrateMessagesMedia = require('./migrate_messages_media');
        await migrateMessagesMedia();
        const migratePosts = require('./migrate_posts');
        await migratePosts();
        const migrateHiddenPosts = require('./migrate_hidden_posts');
        await migrateHiddenPosts();
        const migrateStories = require('./migrate_stories');
        await migrateStories();
    } catch (e) {
        console.error('Auto-migration failed:', e);
    }
});
