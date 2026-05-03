const express = require('express');
const authMiddleware = require('../middleware/auth');
const pushContentModel = require('../models/pushContent');
const { generateForUser } = require('../services/dailyReportService');

const router = express.Router();
router.use(authMiddleware);

router.get('/today', (req, res) => {
  const today = new Date().toISOString().split('T')[0];
  const contents = pushContentModel.getByUserAndDate(req.userId, today);
  res.json({ date: today, contents });
});

router.post('/generate', async (req, res) => {
  try {
    const force = req.body?.force === true;
    const result = await generateForUser(req.userId, {
      force,
      sendNotification: true,
    });
    res.status(result.generated ? 201 : 200).json(result);
  } catch (error) {
    res.status(error.status || 500).json({ error: error.message || 'Failed to generate report' });
  }
});

router.get('/date/:date', (req, res) => {
  const contents = pushContentModel.getByUserAndDate(req.userId, req.params.date);
  res.json({ date: req.params.date, contents });
});

router.get('/history', (req, res) => {
  const limit = parseInt(req.query.limit) || 30;
  const offset = parseInt(req.query.offset) || 0;
  const contents = pushContentModel.getHistory(req.userId, limit, offset);
  res.json({ contents });
});

router.get('/favorites', (req, res) => {
  const contents = pushContentModel.getFavorites(req.userId);
  res.json({ contents });
});

router.post('/:id/read', (req, res) => {
  pushContentModel.markRead(req.params.id);
  res.json({ success: true });
});

router.post('/:id/favorite', (req, res) => {
  pushContentModel.toggleFavorite(req.params.id);
  res.json({ success: true });
});

module.exports = router;
