const express = require('express');
const cors = require('cors');
const config = require('./config');
const { startScheduler } = require('./scheduler/cron');

const app = express();

app.use(cors());
app.use(express.json());

// Routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/content', require('./routes/content'));
app.use('/api/reminders', require('./routes/reminders'));
app.use('/api/preferences', require('./routes/preferences'));
app.use('/api/chat', require('./routes/chat'));

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', time: new Date().toISOString() });
});

// Start scheduler
startScheduler();

app.listen(config.port, () => {
  console.log(`Daily Push server running on port ${config.port}`);
});
