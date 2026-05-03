const express = require('express');
const authMiddleware = require('../middleware/auth');
const pushContentModel = require('../models/pushContent');
const { chatAboutContent } = require('../services/mimoService');

const router = express.Router();
router.use(authMiddleware);

router.post('/', async (req, res) => {
  const { contentId, message } = req.body;
  if (!message) {
    return res.status(400).json({ error: 'message is required' });
  }

  let originalContent = null;
  if (contentId) {
    originalContent = pushContentModel.getById(contentId);
    if (!originalContent || originalContent.user_id !== req.userId) {
      return res.status(404).json({ error: 'Content not found' });
    }
  }

  try {
    const reply = await chatAboutContent(
      originalContent ? { title: originalContent.title, content: originalContent.content_text } : null,
      message
    );
    res.json({ reply });
  } catch (error) {
    res.status(500).json({ error: 'Failed to get response' });
  }
});

module.exports = router;
