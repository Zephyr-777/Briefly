const db = require('./db');

const reminder = {
  create(userId, { title, body, reminderType, hour, minute, repeatType }) {
    const stmt = db.prepare(
      'INSERT INTO reminders (user_id, title, body, reminder_type, hour, minute, repeat_type) VALUES (?, ?, ?, ?, ?, ?, ?)'
    );
    return stmt.run(userId, title, body || '', reminderType || 'custom', hour, minute, repeatType || 'daily');
  },

  getByUser(userId) {
    return db.prepare('SELECT * FROM reminders WHERE user_id = ? ORDER BY hour, minute').all(userId);
  },

  findDuplicate(userId, { title, hour, minute }) {
    return db.prepare(
      'SELECT * FROM reminders WHERE user_id = ? AND title = ? AND hour = ? AND minute = ?'
    ).get(userId, title, hour, minute);
  },

  getById(id) {
    return db.prepare('SELECT * FROM reminders WHERE id = ?').get(id);
  },

  update(id, fields) {
    const allowed = ['title', 'body', 'reminder_type', 'hour', 'minute', 'repeat_type', 'is_active'];
    const updates = [];
    const values = [];
    for (const [key, value] of Object.entries(fields)) {
      const col = key === 'reminderType' ? 'reminder_type' : key === 'repeatType' ? 'repeat_type' : key === 'isActive' ? 'is_active' : key;
      if (allowed.includes(col)) {
        updates.push(`${col} = ?`);
        values.push(value);
      }
    }
    if (updates.length === 0) return;
    values.push(id);
    db.prepare(`UPDATE reminders SET ${updates.join(', ')} WHERE id = ?`).run(...values);
  },

  delete(id) {
    db.prepare('DELETE FROM reminders WHERE id = ?').run(id);
  },

  toggleActive(id) {
    db.prepare('UPDATE reminders SET is_active = 1 - is_active WHERE id = ?').run(id);
  },
};

module.exports = reminder;
