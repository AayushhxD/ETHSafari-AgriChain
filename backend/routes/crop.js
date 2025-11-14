const express = require('express');
const jwt = require('jsonwebtoken');
const Crop = require('../models/Crop');

const router = express.Router();

// Middleware to verify token
const verifyToken = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'Unauthorized' });
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.userId = decoded.id;
    next();
  } catch (error) {
    res.status(401).json({ error: 'Invalid token' });
  }
};

// Add crop
router.post('/', verifyToken, async (req, res) => {
  try {
    const crop = new Crop({ ...req.body, farmerId: req.userId });
    await crop.save();
    res.json(crop);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Get all crops
router.get('/', async (req, res) => {
  try {
    const crops = await Crop.find().populate('farmerId', 'name');
    res.json(crops);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

module.exports = router;
