const userModel = require('../models/user');
const pushContentModel = require('../models/pushContent');
const { generateDailyBrief } = require('./mimoService');
const { sendPush } = require('./apnsService');

function todayKey() {
  return new Date().toISOString().split('T')[0];
}

async function generateAndStoreDailyReport(user, { force = false, sendNotification = false } = {}) {
  const date = todayKey();
  const existing = pushContentModel.getByUserAndDate(user.id, date);

  if (existing.length > 0 && !force) {
    return { date, contents: existing, generated: false };
  }

  if (existing.length > 0 && force) {
    pushContentModel.deleteByUserAndDate(user.id, date);
  }

  const generated = await generateDailyBrief(user);
  for (const item of generated) {
    pushContentModel.create(user.id, date, item.type, item.title, item.content, item);
  }

  const contents = pushContentModel.getByUserAndDate(user.id, date);

  if (sendNotification && user.device_token) {
    const summary = contents.map((item) => item.title).join(' · ');
    await sendPush(
      user.device_token,
      '今日播报已生成',
      summary.slice(0, 120),
      { type: 'daily_brief', date }
    );
  }

  return { date, contents, generated: true };
}

async function generateForUser(userId, options = {}) {
  const user = userModel.findById(userId);
  if (!user) {
    const error = new Error('User not found');
    error.status = 404;
    throw error;
  }
  return generateAndStoreDailyReport(user, options);
}

module.exports = {
  todayKey,
  generateAndStoreDailyReport,
  generateForUser,
};
