const express = require('express');
const { body, validationResult, query } = require('express-validator');
const Resource = require('../models/Resource');
const { protect } = require('../middleware/auth');
const { calculateDistance } = require('../services/locationService');

const router = express.Router();

// @route   POST /api/resources
// @desc    Create a new resource listing
// @access  Private
router.post('/', protect, [
  body('title').trim().notEmpty().withMessage('Title is required'),
  body('description').trim().notEmpty().withMessage('Description is required'),
  body('category').isIn(['food', 'clothing', 'household']).withMessage('Invalid category'),
  body('coordinates').isArray({ min: 2, max: 2 }).withMessage('Valid coordinates required'),
  body('coordinates.*').isFloat().withMessage('Coordinates must be numbers')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { title, description, category, images, coordinates, address, quantity, expiryDate } = req.body;
    const [longitude, latitude] = coordinates;

    if (longitude < -180 || longitude > 180 || latitude < -90 || latitude > 90) {
      return res.status(400).json({ message: 'Invalid coordinates' });
    }

    const resource = await Resource.create({
      title,
      description,
      category,
      images: images || [],
      donorId: req.user._id,
      location: {
        type: 'Point',
        coordinates: [longitude, latitude],
        address: address || ''
      },
      quantity,
      expiryDate: expiryDate ? new Date(expiryDate) : undefined
    });

    const populatedResource = await Resource.findById(resource._id)
      .populate('donorId', 'name email phone');

    res.status(201).json(populatedResource);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   GET /api/resources
// @desc    Get all resources with optional filters
// @access  Public (but can filter by user location if authenticated)
router.get('/', [
  query('category').optional().isIn(['food', 'clothing', 'household']),
  query('latitude').optional().isFloat(),
  query('longitude').optional().isFloat(),
  query('radius').optional().isFloat().withMessage('Radius must be a number'),
  query('status').optional().isIn(['available', 'claimed', 'completed'])
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { category, latitude, longitude, radius, status } = req.query;
    let query = {};

    // Filter by category
    if (category) {
      query.category = category;
    }

    // Filter by status (default to available if not specified)
    query.status = status || 'available';

    // Location-based filtering
    if (latitude && longitude) {
      const lat = parseFloat(latitude);
      const lon = parseFloat(longitude);
      const maxRadius = radius ? parseFloat(radius) : 10; // Default 10km radius

      // MongoDB geospatial query
      query.location = {
        $near: {
          $geometry: {
            type: 'Point',
            coordinates: [lon, lat]
          },
          $maxDistance: maxRadius * 1000 // Convert km to meters
        }
      };
    }

    const resources = await Resource.find(query)
      .populate('donorId', 'name email phone')
      .populate('claimedBy', 'name email')
      .sort({ createdAt: -1 });

    // Calculate distances if location provided
    let resourcesWithDistance = resources;
    if (latitude && longitude) {
      const lat = parseFloat(latitude);
      const lon = parseFloat(longitude);
      
      resourcesWithDistance = resources.map(resource => {
        const resourceObj = resource.toObject();
        if (resource.location && resource.location.coordinates) {
          const [resLon, resLat] = resource.location.coordinates;
          resourceObj.distance = calculateDistance(lat, lon, resLat, resLon);
        }
        return resourceObj;
      });
    }

    res.json(resourcesWithDistance);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   GET /api/resources/:id
// @desc    Get single resource by ID
// @access  Public
router.get('/:id', async (req, res) => {
  try {
    const resource = await Resource.findById(req.params.id)
      .populate('donorId', 'name email phone')
      .populate('claimedBy', 'name email');

    if (!resource) {
      return res.status(404).json({ message: 'Resource not found' });
    }

    res.json(resource);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   PUT /api/resources/:id
// @desc    Update resource
// @access  Private (only donor can update)
router.put('/:id', protect, [
  body('title').optional().trim().notEmpty(),
  body('description').optional().trim().notEmpty(),
  body('category').optional().isIn(['food', 'clothing', 'household'])
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const resource = await Resource.findById(req.params.id);

    if (!resource) {
      return res.status(404).json({ message: 'Resource not found' });
    }

    // Check if user is the donor
    if (resource.donorId.toString() !== req.user._id.toString()) {
      return res.status(403).json({ message: 'Not authorized to update this resource' });
    }

    const { title, description, category, images, quantity, expiryDate } = req.body;

    if (title) resource.title = title;
    if (description) resource.description = description;
    if (category) resource.category = category;
    if (images) resource.images = images;
    if (quantity !== undefined) resource.quantity = quantity;
    if (expiryDate) resource.expiryDate = new Date(expiryDate);

    const updatedResource = await resource.save();
    const populatedResource = await Resource.findById(updatedResource._id)
      .populate('donorId', 'name email phone');

    res.json(populatedResource);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   DELETE /api/resources/:id
// @desc    Delete resource
// @access  Private (only donor can delete)
router.delete('/:id', protect, async (req, res) => {
  try {
    const resource = await Resource.findById(req.params.id);

    if (!resource) {
      return res.status(404).json({ message: 'Resource not found' });
    }

    // Check if user is the donor
    if (resource.donorId.toString() !== req.user._id.toString()) {
      return res.status(403).json({ message: 'Not authorized to delete this resource' });
    }

    await resource.deleteOne();
    res.json({ message: 'Resource deleted successfully' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   PUT /api/resources/:id/claim
// @desc    Claim a resource
// @access  Private
router.put('/:id/claim', protect, async (req, res) => {
  try {
    const resource = await Resource.findById(req.params.id);

    if (!resource) {
      return res.status(404).json({ message: 'Resource not found' });
    }

    if (resource.status !== 'available') {
      return res.status(400).json({ message: 'Resource is not available' });
    }

    // Donor cannot claim their own resource
    if (resource.donorId.toString() === req.user._id.toString()) {
      return res.status(400).json({ message: 'Cannot claim your own resource' });
    }

    resource.status = 'claimed';
    resource.claimedBy = req.user._id;

    const updatedResource = await resource.save();
    const populatedResource = await Resource.findById(updatedResource._id)
      .populate('donorId', 'name email phone')
      .populate('claimedBy', 'name email');

    res.json(populatedResource);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   GET /api/resources/my/listings
// @desc    Get current user's resource listings
// @access  Private
router.get('/my/listings', protect, async (req, res) => {
  try {
    const resources = await Resource.find({ donorId: req.user._id })
      .populate('claimedBy', 'name email')
      .sort({ createdAt: -1 });

    res.json(resources);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

// @route   GET /api/resources/my/claimed
// @desc    Get resources claimed by current user
// @access  Private
router.get('/my/claimed', protect, async (req, res) => {
  try {
    const resources = await Resource.find({ claimedBy: req.user._id })
      .populate('donorId', 'name email phone')
      .sort({ createdAt: -1 });

    res.json(resources);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;

