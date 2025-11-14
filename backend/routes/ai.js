const express = require('express');
const router = express.Router();

// Mock AI prediction
router.post('/predict', (req, res) => {
  const { cropType, region } = req.body;
  // Mock prediction logic
  const predictedYield = Math.floor(Math.random() * 100) + 50;
  const demandScore = Math.floor(Math.random() * 10) + 1;
  res.json({ predictedYield, demandScore });
});

module.exports = router;
