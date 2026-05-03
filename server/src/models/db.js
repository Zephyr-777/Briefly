const Database = require('better-sqlite3');
const path = require('path');

const dbPath = path.join(__dirname, '../../data/daily_push.db');
const db = new Database(dbPath);

db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');

db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    device_token TEXT,
    city TEXT DEFAULT '北京',
    zodiac TEXT DEFAULT '白羊座',
    push_hour INTEGER DEFAULT 7,
    push_minute INTEGER DEFAULT 0,
    content_preferences TEXT DEFAULT '{}',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS push_contents (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    date TEXT NOT NULL,
    content_type TEXT NOT NULL,
    title TEXT NOT NULL,
    content_text TEXT NOT NULL,
    content_json TEXT DEFAULT '{}',
    is_read INTEGER DEFAULT 0,
    is_favorite INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS reminders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    title TEXT NOT NULL,
    body TEXT DEFAULT '',
    reminder_type TEXT NOT NULL DEFAULT 'custom',
    hour INTEGER NOT NULL,
    minute INTEGER NOT NULL,
    repeat_type TEXT NOT NULL DEFAULT 'daily',
    is_active INTEGER DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS conversations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    push_content_id INTEGER,
    messages TEXT NOT NULL DEFAULT '[]',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (push_content_id) REFERENCES push_contents(id) ON DELETE SET NULL
  );

  CREATE INDEX IF NOT EXISTS idx_push_contents_user_date ON push_contents(user_id, date);
  CREATE INDEX IF NOT EXISTS idx_reminders_user ON reminders(user_id);
`);

module.exports = db;
