# 每日简报 (Daily Push)

一个 iOS 每日推送 App，每天定时推送个性化内容，接入 mimo-v2.5 大模型生成智能内容。

## 项目结构

```
DailyPushApp/
├── server/          # Node.js 后端
│   ├── src/
│   │   ├── index.js           # Express 入口
│   │   ├── config.js          # 配置
│   │   ├── scheduler/cron.js  # 定时任务
│   │   ├── services/          # mimo API、APNs 推送等
│   │   ├── routes/            # API 路由
│   │   ├── models/            # 数据模型 (SQLite)
│   │   └── middleware/        # JWT 认证
│   └── .env                   # 环境变量配置
└── iOS/DailyPush/             # SwiftUI iOS App
    ├── App/                   # App 入口
    ├── Models/                # 数据模型
    ├── Views/                 # 界面
    ├── ViewModels/            # 视图模型
    ├── Services/              # API 服务
    └── Utils/                 # 工具类
```

## 快速开始

### 1. 后端

```bash
cd server
npm install
# 编辑 .env 填入你的 mimo API Key 和 APNs 配置
npm run dev
```

服务启动在 http://localhost:3000

### 2. iOS App

1. 在 Xcode 中创建新的 iOS App 项目，命名为 `DailyPush`
2. 将 `iOS/DailyPush/` 下的所有文件添加到项目中
3. 在 `Info.plist` 中添加推送权限描述
4. 连接真机测试推送功能

### 3. 配置

编辑 `server/.env`：

- `MIMO_API_KEY` - 你的 mimo-v2.5 API Key
- `MIMO_API_URL` - mimo API 地址
- `JWT_SECRET` - JWT 密钥（改成随机字符串）
- `APNS_*` - Apple 推送证书配置

## API 接口

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/auth/register | 注册 |
| POST | /api/auth/login | 登录 |
| GET | /api/auth/me | 获取当前用户 |
| GET | /api/content/today | 获取今日内容 |
| GET | /api/content/history | 历史记录 |
| GET | /api/content/favorites | 收藏列表 |
| POST | /api/content/:id/favorite | 切换收藏 |
| GET | /api/reminders | 获取提醒 |
| POST | /api/reminders | 创建提醒 |
| DELETE | /api/reminders/:id | 删除提醒 |
| POST | /api/chat | AI 对话 |
| GET | /api/preferences | 获取偏好 |
| PUT | /api/preferences | 更新偏好 |
