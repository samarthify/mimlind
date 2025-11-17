const mongoose = require('mongoose');

const resourceSchema = mongoose.Schema({
  title: {
    type: String,
    required: [true, 'Please add a title'],
    trim: true
  },
  description: {
    type: String,
    required: [true, 'Please add a description'],
    trim: true
  },
  category: {
    type: String,
    enum: ['food', 'clothing', 'household'],
    required: [true, 'Please specify a category']
  },
  images: [{
    type: String
  }],
  donorId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  status: {
    type: String,
    enum: ['available', 'claimed', 'completed'],
    default: 'available'
  },
  claimedBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User'
  },
  location: {
    type: {
      type: String,
      enum: ['Point'],
      default: 'Point'
    },
    coordinates: {
      type: [Number],
      required: true
    },
    address: {
      type: String,
      trim: true
    }
  },
  quantity: {
    type: String,
    trim: true
  },
  expiryDate: {
    type: Date
  }
}, {
  timestamps: true
});

// Create geospatial index for location-based queries
resourceSchema.index({ 'location': '2dsphere' });

module.exports = mongoose.model('Resource', resourceSchema);

