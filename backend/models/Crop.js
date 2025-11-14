const mongoose = require('mongoose');

const cropSchema = new mongoose.Schema({
  farmerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  cropType: { type: String, required: true },
  imageUrl: { type: String, required: true },
  price: { type: Number, required: true },
  metadataHash: { type: String, required: true },
  aiQualityRating: { type: Number, default: 0 },
  tokenId: { type: String },
  status: { type: String, enum: ['pending', 'tokenized', 'sold'], default: 'pending' },
  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model('Crop', cropSchema);
