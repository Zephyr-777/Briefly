const express = require('express');
const authMiddleware = require('../middleware/auth');
const reminderModel = require('../models/reminder');

const router = express.Router();
router.use(authMiddleware);

const recommendedReminders = [
  {
    title: '早睡提醒-放下手机',
    body: '睡前提醒：今晚目标 12 点前熄灯。把手机放到客厅或其他房间充电，不要带进卧室。明早起床后再读想看的书。',
    reminderType: 'sleep',
    hour: 23,
    minute: 30,
    repeatType: 'daily',
  },
  {
    title: '早起打卡+晨读提醒',
    body: '早上好，起床啦！目标 8:00 前离开床。洗漱后打开昨晚想好的那本书，读完打个卡，今天继续加油。',
    reminderType: 'reading',
    hour: 8,
    minute: 5,
    repeatType: 'daily',
  },
  {
    title: 'mimo 每日播报',
    body: '使用 mimo-2.5-pro 生成你的每日播报：新闻、天气、历史今天、健康贴士、每日一句和研究/科技关注点。',
    reminderType: 'daily_brief',
    hour: 8,
    minute: 30,
    repeatType: 'daily',
  },
  {
    title: 'AI每日研究简报',
    body: '请整理今日 AI 研究简报：最新论文、开源项目、产业进展各选 2-3 条，并给出一句行动建议。',
    reminderType: 'research',
    hour: 9,
    minute: 0,
    repeatType: 'daily',
  },
  {
    title: '每日科技新闻推送',
    body: '抓取并整理今日最新科技新闻，精选 10 条，每条用 1-2 句话说明标题、核心内容和影响。',
    reminderType: 'tech_news',
    hour: 9,
    minute: 0,
    repeatType: 'daily',
  },
  {
    title: '午间复盘',
    body: '花 3 分钟确认上午最重要的一件事有没有推进。若卡住了，把下一步拆成 15 分钟内能完成的小动作。',
    reminderType: 'focus',
    hour: 12,
    minute: 20,
    repeatType: 'daily',
  },
  {
    title: '晚间收束',
    body: '整理明天第一件要做的事，关掉不必要的通知，给大脑一个清爽的结束信号。',
    reminderType: 'reflection',
    hour: 22,
    minute: 20,
    repeatType: 'daily',
  },
];

router.get('/', (req, res) => {
  const reminders = reminderModel.getByUser(req.userId);
  res.json({ reminders });
});

router.get('/recommended', (_req, res) => {
  res.json({ reminders: recommendedReminders });
});

router.post('/recommended/import', (req, res) => {
  const created = [];
  const skipped = [];

  for (const item of recommendedReminders) {
    const duplicate = reminderModel.findDuplicate(req.userId, item);
    if (duplicate) {
      skipped.push(duplicate);
      continue;
    }

    const result = reminderModel.create(req.userId, item);
    created.push(reminderModel.getById(result.lastInsertRowid));
  }

  res.status(201).json({
    created,
    skipped,
    reminders: reminderModel.getByUser(req.userId),
  });
});

router.post('/', (req, res) => {
  const { title, body, reminderType, hour, minute, repeatType } = req.body;
  if (title === undefined || hour === undefined || minute === undefined) {
    return res.status(400).json({ error: 'title, hour, minute are required' });
  }
  const result = reminderModel.create(req.userId, { title, body, reminderType, hour, minute, repeatType });
  const created = reminderModel.getById(result.lastInsertRowid);
  res.status(201).json({ reminder: created });
});

router.put('/:id', (req, res) => {
  const existing = reminderModel.getById(req.params.id);
  if (!existing || existing.user_id !== req.userId) {
    return res.status(404).json({ error: 'Reminder not found' });
  }
  reminderModel.update(req.params.id, req.body);
  const updated = reminderModel.getById(req.params.id);
  res.json({ reminder: updated });
});

router.delete('/:id', (req, res) => {
  const existing = reminderModel.getById(req.params.id);
  if (!existing || existing.user_id !== req.userId) {
    return res.status(404).json({ error: 'Reminder not found' });
  }
  reminderModel.delete(req.params.id);
  res.json({ success: true });
});

router.post('/:id/toggle', (req, res) => {
  const existing = reminderModel.getById(req.params.id);
  if (!existing || existing.user_id !== req.userId) {
    return res.status(404).json({ error: 'Reminder not found' });
  }
  reminderModel.toggleActive(req.params.id);
  const updated = reminderModel.getById(req.params.id);
  res.json({ reminder: updated });
});

module.exports = router;
