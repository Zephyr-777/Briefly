const db = require('./db');

const user = {
  create(email, passwordHash) {
    const stmt = db.prepare(
      'INSERT INTO users (email, password_hash) VALUES (?, ?)'
    );
    return stmt.run(email, passwordHash);
  },

  findByEmail(email) {
    return db.prepare('SELECT * FROM users WHERE email = ?').get(email);
  },

  findById(id) {
    return db.prepare('SELECT * FROM users WHERE id = ?').get(id);
  },

  updateDeviceToken(id, deviceToken) {
    db.prepare('UPDATE users SET device_token = ? WHERE id = ?').run(deviceToken, id);
  },

  updatePreferences(id, { city, zodiac, pushHour, pushMinute, contentPreferences }) {
    const fields = [];
    const values = [];
    if (city !== undefined) { fields.push('city = ?'); values.push(city); }
    if (zodiac !== undefined) { fields.push('zodiac = ?'); values.push(zodiac); }
    if (pushHour !== undefined) { fields.push('push_hour = ?'); values.push(pushHour); }
    if (pushMinute !== undefined) { fields.push('push_minute = ?'); values.push(pushMinute); }
    if (contentPreferences !== undefined) {
      fields.push('content_preferences = ?');
      values.push(JSON.stringify(contentPreferences));
    }
    if (fields.length === 0) return;
    values.push(id);
    db.prepare(`UPDATE users SET ${fields.join(', ')} WHERE id = ?`).run(...values);
  },

  getAll() {
    return db.prepare('SELECT * FROM users').all();
  },

  getAllWithTokens() {
    return db.prepare('SELECT * FROM users WHERE device_token IS NOT NULL').all();
  },
};

module.exports = user;
