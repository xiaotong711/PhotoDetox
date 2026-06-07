# KeepOne

一个 iPhone 照片整理助理，目标是把“整理相册”变成每周几分钟的小习惯。

## 解决的问题

- 每周自动提醒你处理最近一周的新照片。
- 分批推送旧照片，降低一次性清理的心理负担。
- 让你快速做出三种决定：收藏、保留、删除。

## MVP 目标

第一版只做最核心的闭环：

1. 每周日晚上定时提醒，时间可改。
2. 展示最近 7 天新增照片，逐张整理。
3. 支持旧照片分批提醒，按时间段清理。
4. 记录整理结果，给出统计反馈。

## 产品原则

- 少打扰。
- 决策要快。
- 每次只处理一小批。
- 先建立习惯，再做智能化。

## 页面结构

### 1. 首页

- `整理本周`
- `整理旧照`
- 下一次提醒时间
- 本月清理统计

### 2. 整理页

- 单张照片卡片
- 三个动作：
  - 收藏
  - 删除
  - 跳过
- 进度显示：`12 / 48`

### 3. 设置页

- 每周提醒开关
- 每周提醒时间
- 每月旧照提醒开关
- 每月提醒时间
- 每次处理数量
- 旧照时间段

### 4. 统计页

- 本周处理数量
- 删除数量
- 收藏数量
- 释放空间

## 用户流程

```mermaid
flowchart TD
  A["收到提醒"] --> B["打开首页"]
  B --> C["整理本周"]
  B --> D["整理旧照"]
  C --> E["逐张处理照片"]
  D --> E
  E --> F["收藏 / 删除 / 跳过"]
  F --> G["查看统计"]
```

## 技术建议

- UI: SwiftUI
- 照片访问: Photos
- 定时提醒: UserNotifications
- 本地状态: ObservableObject / SwiftData 或 Core Data
- 统计缓存: 本地数据库

## 后续可以加的能力

- 重复照片识别
- 模糊照识别
- 截图自动筛选
- 旅行、家人、工作等场景分类
- 智能推荐保留最佳照片

## 目录建议

```text
KeepOne/
  README.md
  ios/
    PhotoDetox/
      KeepOneApp.swift
      ContentView.swift
      AppState.swift
      Models/
        PhotoItem.swift
      Services/
        PhotoLibraryService.swift
        NotificationScheduler.swift
      Views/
        HomeView.swift
        ReviewDeckView.swift
        PhotoCardView.swift
        SettingsView.swift
        StatsView.swift
```

## 运行方式

1. 用 Xcode 打开 `ios/PhotoDetox.xcodeproj`
2. 选择一个 iPhone Simulator
3. 点击 Run

首次启动时会请求照片权限和通知权限。
