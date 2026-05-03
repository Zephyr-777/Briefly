const db = require('./db');

const pushContent = {
  create(userId, date, contentType, title, contentText, contentJson = {}) {
    const stmt = db.prepare(
      'INSERT INTO push_contents (user_id, date, content_type, title, content_text, content_json) VALUES (?, ?, ?, ?, ?, ?)'
    );
    return stmt.run(userId, date, contentType, title, contentText, JSON.stringify(contentJson));
  },

  getByUserAndDate(userId, date) {
    return db.prepare(
      'SELECT * FROM push_contents WHERE user_id = ? AND date = ? ORDER BY created_at'
    ).all(userId, date);
  },

  deleteByUserAndDate(userId, date) {
    db.prepare('DELETE FROM push_contents WHERE user_id = ? AND date = ?').run(userId, date);
  },

  getHistory(userId, limit = 30, offset = 0) {
    return db.prepare(
      'SELECT * FROM push_contents WHERE user_id = ? ORDER BY date DESC, created_at DESC LIMIT ? OFFSET ?'
    ).all(userId, limit, offset);
  },

  markRead(id) {
    db.prepare('UPDATE push_contents SET is_read = 1 WHERE id = ?').run(id);
  },

  toggleFavorite(id) {
    db.prepare('UPDATE push_contents SET is_favorite = 1 - is_favorite WHERE id = ?').run(id);
  },

  getFavorites(userId) {
    return db.prepare(
      'SELECT * FROM push_contents WHERE user_id = ? AND is_favorite = 1 ORDER BY date DESC'
    ).all(userId);
  },

  getById(id) {
    return db.prepare('SELECT * FROM push_contents WHERE id = ?').get(id);
  },
};

module.exports = pushContent;
