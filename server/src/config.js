const path = require('path');

require('dotenv').config({ path: path.join(__dirname, '../.env') });

module.exports = {
  port: process.env.PORT || 3000,
  jwtSecret: process.env.JWT_SECRET || 'dev_secret',
  mimo: {
    apiKey: process.env.MIMO_API_KEY,
    apiUrl: process.env.MIMO_API_URL || 'https://api.mimo.com/v1',
  },
  apns: {
    keyId: process.env.APNS_KEY_ID,
    teamId: process.env.APNS_TEAM_ID,
    bundleId: process.env.APNS_BUNDLE_ID,
    keyPath: process.env.APNS_KEY_PATH,
    production: process.env.APNS_PRODUCTION === 'true',
  },
  push: {
    hour: parseInt(process.env.DEFAULT_PUSH_HOUR) || 7,
    minute: parseInt(process.env.DEFAULT_PUSH_MINUTE) || 0,
  },
};
