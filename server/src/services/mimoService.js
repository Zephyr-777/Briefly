const axios = require('axios');
const config = require('../config');

const SYSTEM_PROMPT = `你是一个贴心、审慎、信息密度高的每日播报助手。请根据用户偏好生成个性化每日播报。
输出格式要求：返回一个 JSON 数组，每个元素包含 type、title、content 字段。
可用的 type 值：news（新闻）、weather（天气）、history（历史今天）、quote（每日一句）、health（健康贴士）、zodiac（星座运势）、finance（财经）、research（AI/科研简报）、tech（科技新闻）。
每个 content 控制在 120 字以内，先给结论，再给原因或行动建议。语气简洁、可靠、像一份早间 briefing。`;

async function generateDailyBrief(user) {
  const preferences = JSON.parse(user.content_preferences || '{}');
  const enabledTypes = preferences.enabledTypes || ['news', 'weather', 'history', 'quote', 'health', 'zodiac', 'research', 'tech'];
  const today = new Date().toLocaleDateString('zh-CN', { year: 'numeric', month: 'long', day: 'numeric', weekday: 'long' });

  const userPrompt = `日期：${today}
用户城市：${user.city || '北京'}
用户星座：${user.zodiac || '白羊座'}
需要生成的内容模块：${enabledTypes.join(', ')}

请先进行信息检索与综合，再为用户生成今日播报。news 和 tech 需要偏向最近 24 小时的变化；research 侧重 AI 研究、论文和开源动态；health 给出可执行提醒。严格按照 JSON 数组格式输出，不要输出 Markdown。`;

  try {
    const response = await axios.post(
      `${config.mimo.apiUrl}/chat/completions`,
      {
        model: 'mimo-v2.5-pro',
        messages: [
          { role: 'system', content: SYSTEM_PROMPT },
          { role: 'user', content: userPrompt },
        ],
        temperature: 0.7,
        max_tokens: 2000,
      },
      {
        headers: {
          Authorization: `Bearer ${config.mimo.apiKey}`,
          'Content-Type': 'application/json',
        },
        timeout: 30000,
      }
    );

    const text = response.data.choices[0].message.content;
    return parseContent(text);
  } catch (error) {
    console.error('Mimo API error:', error.message);
    return getFallbackContent(user);
  }
}

function parseContent(text) {
  try {
    const jsonMatch = text.match(/\[[\s\S]*\]/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[0]);
    }
  } catch { /* fall through */ }

  return [{ type: 'quote', title: '每日一句', content: text.slice(0, 200) }];
}

function getFallbackContent(user) {
  const today = new Date();
  return [
    {
      type: 'quote',
      title: '每日一句',
      content: '每一天都是新的开始，愿你拥有美好的一天！',
    },
    {
      type: 'health',
      title: '健康小贴士',
      content: '记得多喝水，保持充足的睡眠，适当运动。',
    },
    {
      type: 'research',
      title: 'AI研究简报',
      content: '关注一篇新论文或开源项目，记录它能解决什么问题，以及是否值得今天进一步阅读。',
    },
    {
      type: 'tech',
      title: '科技新闻',
      content: '快速扫一眼今日科技动态，挑一条与你的工作或学习最相关的内容深入了解。',
    },
  ];
}

async function chatAboutContent(originalContent, userMessage) {
  try {
    const response = await axios.post(
      `${config.mimo.apiUrl}/chat/completions`,
      {
        model: 'mimo-v2.5-pro',
        messages: [
          {
            role: 'system',
            content: '你是一个知识渊博的助手，用户会就每日简报中的内容向你提问。请基于原始内容回答，如果需要可以展开讲解。回答简洁有用。',
          },
          {
            role: 'user',
            content: `原始内容：${JSON.stringify(originalContent)}\n\n我的问题：${userMessage}`,
          },
        ],
        temperature: 0.7,
        max_tokens: 1000,
      },
      {
        headers: {
          Authorization: `Bearer ${config.mimo.apiKey}`,
          'Content-Type': 'application/json',
        },
        timeout: 30000,
      }
    );

    return response.data.choices[0].message.content;
  } catch (error) {
    console.error('Mimo chat error:', error.message);
    return '抱歉，暂时无法回答这个问题，请稍后再试。';
  }
}

module.exports = { generateDailyBrief, chatAboutContent };
