# 智能备忘录 (Smart Memo)

Flutter 本地备忘录应用，支持自然语言解析、时间/位置提醒、情绪统计。

## 项目结构

```
lib/
├── main.dart
├── models/
│   ├── user_model.dart          # 用户模型
│   └── memo_model.dart          # 备忘录模型
├── services/
│   ├── database_service.dart    # sqflite 数据库 CRUD
│   ├── nlp_service.dart         # 自然语言解析
│   ├── sentiment_service.dart   # 情感分析词库
│   ├── notification_service.dart # 本地通知
│   └── location_service.dart    # GPS + 地理编码
├── providers/
│   ├── auth_provider.dart       # 登录/注册/改密
│   ├── memo_provider.dart       # 备忘录状态管理
│   ├── theme_provider.dart      # 浅色/深色/系统主题
│   └── settings_provider.dart   # 通知/位置开关
└── pages/
    ├── login_page.dart          # 登录
    ├── register_page.dart       # 注册
    ├── main_layout.dart         # 底部导航栏（4 tab）
    ├── all_memos_page.dart      # 所有备忘录 + 倒计时
    ├── upcoming_page.dart       # 即将触发 + 高亮
    ├── emotion_stats_page.dart  # 情绪饼图 + 折线图
    ├── profile_page.dart        # 个人中心（头像/开关/主题）
    ├── add_edit_memo_page.dart  # 添加/编辑备忘
    └── change_password_page.dart # 修改密码
```

## 快速开始

```bash
flutter pub get
flutter run
```

## 运行平台限制

- **sqflite** 不支持 Web 平台，请使用 Android/iOS 模拟器或真机运行。
- 在真机上完整支持通知和位置功能。

## 功能一览

| 功能 | 说明 |
|------|------|
| 本地账户 | sqflite 存储，注册/登录/改密 |
| 自然语言解析 | 提取时间/地点/标题 |
| 情感分析 | 正/中/负向评分 + 卡片着色 |
| 定时通知 | flutter_local_notifications |
| 位置触发 | GPS + 关键词匹配 |
| 情绪统计 | fl_chart 饼图 + 周趋势折线图 |
| 主题切换 | 浅色/深色/跟随系统 |
