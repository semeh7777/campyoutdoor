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

// Static folders
app.use('/uploads', express.static('uploads'));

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
app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
});
