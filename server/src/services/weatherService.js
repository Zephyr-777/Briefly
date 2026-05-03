const axios = require('axios');

async function getWeather(city) {
  try {
    const response = await axios.get('https://wttr.in/' + encodeURIComponent(city), {
      params: { format: 'j1', lang: 'zh' },
      timeout: 5000,
    });
    const current = response.data.current_condition[0];
    return {
      city,
      temp: current.temp_C,
      feelsLike: current.FeelsLikeC,
      desc: current.lang_zh?.[0]?.value || current.weatherDesc[0].value,
      humidity: current.humidity,
    };
  } catch {
    return null;
  }
}

module.exports = { getWeather };
