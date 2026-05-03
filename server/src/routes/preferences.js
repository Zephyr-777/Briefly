const express = require('express');
const authMiddleware = require('../middleware/auth');
const userModel = require('../models/user');

const router = express.Router();
router.use(authMiddleware);

router.get('/', (req, res) => {
  const user = userModel.findById(req.userId);
  if (!user) return res.status(404).json({ error: 'User not found' });

  res.json({
    city: user.city,
    zodiac: user.zodiac,
    pushHour: user.push_hour,
    pushMinute: user.push_minute,
    contentPreferences: JSON.parse(user.content_preferences || '{}'),
  });
});

router.put('/', (req, res) => {
  const { city, zodiac, pushHour, pushMinute, contentPreferences } = req.body;
  userModel.updatePreferences(req.userId, { city, zodiac, pushHour, pushMinute, contentPreferences });
  const updated = userModel.findById(req.userId);
  res.json({
    city: updated.city,
    zodiac: updated.zodiac,
    pushHour: updated.push_hour,
    pushMinute: updated.push_minute,
    contentPreferences: JSON.parse(updated.content_preferences || '{}'),
  });
});

module.exports = router;
