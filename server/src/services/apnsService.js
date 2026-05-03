const apn = require('apn');
const config = require('../config');

let provider = null;

function getProvider() {
  if (provider) return provider;

  if (!config.apns.keyId || !config.apns.teamId) {
    console.warn('APNs not configured, push notifications will be skipped');
    return null;
  }

  try {
    provider = new apn.Provider({
      token: {
        key: config.apns.keyPath,
        keyId: config.apns.keyId,
        teamId: config.apns.teamId,
      },
      production: config.apns.production,
    });
    return provider;
  } catch (error) {
    console.error('Failed to initialize APNs provider:', error.message);
    return null;
  }
}

async function sendPush(deviceToken, title, body, payload = {}) {
  const p = getProvider();
  if (!p) {
    console.log(`[Mock Push] To: ${deviceToken.slice(0, 8)}... Title: ${title}`);
    return null;
  }

  const notification = new apn.Notification();
  notification.alert = { title, body };
  notification.badge = 1;
  notification.sound = 'default';
  notification.topic = config.apns.bundleId;
  notification.payload = payload;
  notification.expiry = Math.floor(Date.now() / 1000) + 86400;

  try {
    const result = await p.send(notification, deviceToken);
    if (result.failed.length > 0) {
      console.error('APNs push failed:', result.failed[0].response);
    }
    return result;
  } catch (error) {
    console.error('APNs send error:', error.message);
    return null;
  }
}

module.exports = { sendPush };
