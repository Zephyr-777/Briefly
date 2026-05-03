const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const config = require('../config');
const userModel = require('../models/user');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

router.post('/register', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }
  if (password.length < 6) {
    return res.status(400).json({ error: 'Password must be at least 6 characters' });
  }

  const existing = userModel.findByEmail(email);
  if (existing) {
    return res.status(409).json({ error: 'Email already registered' });
  }

  const hash = await bcrypt.hash(password, 10);
  const result = userModel.create(email, hash);
  const token = jwt.sign({ userId: result.lastInsertRowid }, config.jwtSecret, { expiresIn: '30d' });

  res.status(201).json({
    token,
    user: { id: result.lastInsertRowid, email },
  });
});

router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  const user = userModel.findByEmail(email);
  if (!user) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }

  const valid = await bcrypt.compare(password, user.password_hash);
  if (!valid) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }

  const token = jwt.sign({ userId: user.id }, config.jwtSecret, { expiresIn: '30d' });
  res.json({
    token,
    user: {
      id: user.id,
      email: user.email,
      city: user.city,
      zodiac: user.zodiac,
      pushHour: user.push_hour,
      pushMinute: user.push_minute,
    },
  });
});

router.get('/me', authMiddleware, (req, res) => {
  const user = userModel.findById(req.userId);
  if (!user) return res.status(404).json({ error: 'User not found' });

  res.json({
    id: user.id,
    email: user.email,
    city: user.city,
    zodiac: user.zodiac,
    pushHour: user.push_hour,
    pushMinute: user.push_minute,
    contentPreferences: JSON.parse(user.content_preferences || '{}'),
  });
});

router.put('/device-token', authMiddleware, (req, res) => {
  const { deviceToken } = req.body;
  if (!deviceToken) return res.status(400).json({ error: 'deviceToken is required' });
  userModel.updateDeviceToken(req.userId, deviceToken);
  res.json({ success: true });
});

module.exports = router;
