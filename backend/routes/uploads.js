const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');

// Configure storage
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'uploads/');
    },
    filename: function (req, file, cb) {
        cb(null, Date.now() + path.extname(file.originalname));
    }
});

const upload = multer({ 
    storage: storage,
    limits: { fileSize: 50 * 1024 * 1024 } // 50MB limit for videos/audio
});

// @route   POST /api/upload
// @desc    Upload a file (image, video, audio) and return its path
router.post('/', upload.single('file'), (req, res) => {
    if (!req.file) {
        return res.status(400).json({ message: 'Aucun fichier téléchargé' });
    }
    // Log for debugging
    console.log('File uploaded:', req.file.filename, 'Size:', req.file.size);
    
    // Return the relative path
    const filePath = `/uploads/${req.file.filename}`;
    res.json({ url: filePath });
});

module.exports = router;
