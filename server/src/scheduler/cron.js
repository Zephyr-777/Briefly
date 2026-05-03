const cron = require('node-cron');
const userModel = require('../models/user');
const { generateAndStoreDailyReport } = require('../services/dailyReportService');

function startScheduler() {
  // Run every minute, check if any user's push time matches
  cron.schedule('* * * * *', async () => {
    const now = new Date();
    const currentHour = now.getHours();
    const currentMinute = now.getMinutes();
    const users = userModel.getAll();

    for (const user of users) {
      if (user.push_hour !== currentHour || user.push_minute !== currentMinute) continue;

      console.log(`Generating daily brief for user ${user.id} (${user.email})`);

      try {
        const result = await generateAndStoreDailyReport(user, { sendNotification: true });
        console.log(
          result.generated
            ? `Daily report generated for user ${user.id}, ${result.contents.length} items`
            : `Daily report already exists for user ${user.id}`
        );
      } catch (error) {
        console.error(`Failed to generate brief for user ${user.id}:`, error.message);
      }
    }
  });

  console.log('Scheduler started - checking every minute for push time matches');
}

module.exports = { startScheduler };
