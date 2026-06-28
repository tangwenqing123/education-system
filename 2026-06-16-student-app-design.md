# 智能英语学习系统 — 学生端 App 需求规格说明书

> **版本**: v1.0
> **日期**: 2026-06-16
> **文档状态**: 草稿
> **适用范围**: 学生端 App（iOS + Android）

---

## 目录

1. [项目概述](#1-项目概述)
2. [技术决策汇总](#2-技术决策汇总)
3. [整体技术架构](#3-整体技术架构)
4. [核心服务层设计](#4-核心服务层设计)
5. [模块 1：首页与个人中心](#5-模块-1首页与个人中心)
6. [模块 2：同步课本学习](#6-模块-2同步课本学习)
7. [模块 3：AI跟读纠音打分](#7-模块-3ai跟读纠音打分)
8. [模块 4：AI情景口语对练](#8-模块-4ai情景口语对练)
9. [模块 5：单词学习模块](#9-模块-5单词学习模块)
10. [模块 6：听力泛听模块](#10-模块-6听力泛听模块)
11. [模块 7：纸质学案联动功能](#11-模块-7纸质学案联动功能)
12. [模块 8：作业与测评系统](#12-模块-8作业与测评系统)
13. [模块 9：学习数据中心](#13-模块-9学习数据中心)
14. [MVP 剪裁建议](#14-mvp-剪裁建议)
15. [附录：全量功能清单](#附录全量功能清单)

---

## 1. 项目概述

### 1.1 项目背景

智能英语学习系统是一个面向 K12 学段（幼启蒙至九年级）的一体化英语学习平台，覆盖学生端、家长端、老师端和运营后台四大子系统。本文档聚焦**学生端 App** 的完整需求规格设计。

### 1.2 项目目标

- 为学生提供同步课本学习、AI 口语评测、情景对话对练等一体化学习体验
- 对标行业头部 AI 英语评测能力，实现音素级精准纠音
- 支持离线录音、弱网续传，保障网络不佳环境下的学习体验
- MVP 阶段覆盖三年级 + 七年级（人教 PEP 版），后续扩展全年级全版本

### 1.3 术语定义

| 术语 | 说明 |
|------|------|
| ASR | Automatic Speech Recognition，自动语音识别 |
| VAD | Voice Activity Detection，静音检测 |
| 音素级纠错 | 将发音错误定位到具体音素（如 /θ/ → /s/） |
| 四维打分 | 准确度、流利度、完整度、语调四个维度的口语评分 |
| 记忆曲线 | 基于艾宾浩斯遗忘曲线的智能复习算法 |
| PEP | 人民教育出版社（人教版） |

---

## 2. 技术决策汇总

| 决策项 | 选择 | 理由 |
|--------|------|------|
| 终端形态 | 纯独立 App（iOS + Android） | 第三方 AI SDK 深度集成、离线录音、音频处理需原生能力 |
| 开发框架 | Flutter | 跨平台效率高，音频/录音插件生态成熟，性能接近原生 |
| AI 策略 | 混合方案 | 第三方引擎（讯飞/百度/腾讯）负责 ASR + 口语评测；自研/微调引擎负责情景对话 NLU、记忆曲线、学习推荐 |
| 子系统策略 | 按子系统拆解 | 学生端作为独立子系统优先设计，各子系统独立迭代 |
| MVP 年级 | 三年级 + 七年级 | 小学和初中各选一个代表年级，验证产品模式后扩展 |
| MVP 教材 | 人教 PEP 版 | 市场占有率最高的教材版本 |
| 架构模式 | 功能模块化架构 | 9 个功能模块独立开发测试，通过共享核心服务层通信 |

---

## 3. 整体技术架构

### 3.1 分层架构

```
┌─────────────────────────────────────────────────────────┐
│                    表现层 (Presentation)                  │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐         │
│  │ 首页  │ │课本学习│ │AI纠音│ │AI口语│ │单词  │  ...    │
│  └──────┘ └──────┘ └──────┘ └──────┘ └──────┘         │
├─────────────────────────────────────────────────────────┤
│                    业务层 (Business Logic)               │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐  │
│  │用户管理器 │ │学习流程引擎│ │测评评分引擎│ │数据报告引擎│  │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘  │
├─────────────────────────────────────────────────────────┤
│                    核心服务层 (Core Services)             │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐        │
│  │AI引擎 │ │音频管道│ │网络  │ │存储  │ │认证  │        │
│  │适配器 │ │      │ │网关  │ │服务  │ │服务  │        │
│  └──────┘ └──────┘ └──────┘ └──────┘ └──────┘        │
├─────────────────────────────────────────────────────────┤
│                    平台层 (Platform)                     │
│  ┌────────┐ ┌────────┐ ┌──────────┐ ┌──────────────┐  │
│  │Flutter │ │Audio   │ │Platform  │ │Native Bridge │  │
│  │Engine  │ │Plugins │ │Channels │ │(Swift/Kotlin)│  │
│  └────────┘ └────────┘ └──────────┘ └──────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### 3.2 各层职责

| 层级 | 职责 | 技术选型 |
|------|------|----------|
| 表现层 | 各模块页面/Widget、路由管理、主题/国际化 | Flutter Widget + GoRouter |
| 业务层 | 各模块的业务规则、状态管理、流程编排 | Riverpod / Bloc |
| 核心服务层 | AI 引擎调用、音频处理、网络请求、本地存储、认证 | 单例服务类 + 依赖注入 |
| 平台层 | Flutter 框架、原生插件、平台通道（桥接原生能力） | pub.dev 生态插件 |

### 3.3 模块划分

```
学生端 App
├── 模块 1: 首页与个人中心（14 项功能）
├── 模块 2: 同步课本学习（14 项功能）— 核心 P0
├── 模块 3: AI跟读纠音打分（10 项功能）— 核心 P0
├── 模块 4: AI情景口语对练（8 项功能）— 核心差异化
├── 模块 5: 单词学习模块（12 项功能）
├── 模块 6: 听力泛听模块（9 项功能）
├── 模块 7: 纸质学案联动功能（7 项功能）
├── 模块 8: 作业与测评系统（7 项功能）
└── 模块 9: 学习数据中心（11 项功能）
```

---

## 4. 核心服务层设计

### 4.1 AI 引擎适配器

#### 4.1.1 架构

```
业务层
   │
   ▼
┌─────────────────────────────────────┐
│         AI Engine Adapter            │
│         (统一抽象接口)               │
├─────────────────────────────────────┤
│  ┌───────────────┐ ┌──────────────┐ │
│  │ 第三方引擎路由 │ │ 自研/微调引擎│ │
│  │ (Routing)     │ │ (Custom)     │ │
│  └───────────────┘ └──────────────┘ │
└─────────────────────────────────────┘
```

#### 4.1.2 统一抽象接口

```dart
abstract class IAiEngine {
  // 语音识别 (ASR)
  Future<AsrResult> recognizeSpeech({
    required String audioFilePath,
    required AsrOptions options,
  });

  // 口语评测
  Future<PronunciationResult> evaluatePronunciation({
    required String audioFilePath,
    required String referenceText,
    required EvaluateOptions options,
  });

  // 情景对话
  Stream<DialogTurn> startConversation({
    required String sceneId,
    required String userLevel,
    ChatHistory history,
  });

  // 语法纠错
  Future<GrammarCheckResult> checkGrammar(String text);

  // 学习推荐
  Future<List<Recommendation>> recommend({
    required String userId,
    required RecommendContext context,
  });
}
```

#### 4.1.3 引擎路由规则

| 请求类型 | 路由策略 | 说明 |
|----------|----------|------|
| ASR 语音识别 | → 第三方引擎 | 依赖成熟 ASR 能力，暂不自研 |
| 跟读纠音打分 | → 第三方引擎 | 音素级评测需要专业引擎 |
| 情景对话 NLU | → 自研/微调引擎 | 差异化能力，可迭代优化 |
| 语法纠错 | → 第三方 + 自研叠加 | 第三方做基础纠错，自研做学习场景特化 |
| 记忆曲线/推荐 | → 自研引擎 | 纯算法能力，无需外部依赖 |

---

### 4.2 音频管道

#### 4.2.1 架构

```
录音链:
[麦克风] → [降噪/AGC] → [VAD静音检测] → [编码] → [输出]

播放链:
[音频源] → [解码] → [倍速处理] → [音效] → [扬声器]

管理:
[录制缓存] [离线队列] [弱网上传] [格式转换]
```

#### 4.2.2 抽象接口

```dart
abstract class IAudioPipeline {
  // 录音
  Future<void> startRecording({required RecordConfig config});
  Future<AudioFile> stopRecording();
  Stream<double> get volumeStream;

  // 播放
  Future<void> play(String audioUrl, {PlayConfig config});
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seek(Duration position);
  Stream<PlaybackState> get playbackStateStream;

  // 倍速控制
  Future<void> setSpeed(double rate); // 0.5x / 1x / 2x / 3x

  // 离线 & 弱网
  Future<void> enqueueOfflineUpload(AudioFile file);
  Future<UploadStatus> getUploadStatus(String fileId);
}
```

#### 4.2.3 关键参数配置

| 参数 | 值 | 说明 |
|------|-----|------|
| 采样率 | 16kHz | 语音识别标准采样率 |
| 编码格式 | PCM 16bit / Opus | 录音用 PCM 保持质量，上传用 Opus 压缩 |
| VAD 静音阈值 | 300ms | 连续静音 300ms 自动结束录音 |
| 降噪方案 | RNNoise / 讯飞降噪 SDK | 优先用第三方引擎自带降噪 |
| 离线队列上限 | 50 条 | 防止磁盘占满 |
| 弱网续传策略 | 指数退避重试 | 1s → 2s → 4s → 8s → 30s 上限 |

#### 4.2.4 技术选型

| 能力 | 推荐插件 |
|------|----------|
| 音频录制 | `record` |
| 音频播放 | `just_audio`（支持倍速/循环） |
| 降噪处理 | Native Bridge → 原生降噪库 |
| 格式转换 | FFmpeg via `ffmpeg_kit_flutter` |

---

### 4.3 网络层与离线策略

#### 4.3.1 架构

```
┌─────────────────────────────────────────────────────┐
│                   Network Layer                       │
├─────────────────────────────────────────────────────┤
│  ┌──────────┐   ┌──────────┐   ┌──────────┐        │
│  │ API 网关  │   │ 离线队列  │   │ 缓存策略  │        │
│  │ 统一鉴权  │   │ 录音暂存  │   │ LRU 缓存  │        │
│  │ 请求加密  │   │ 学习记录  │   │ 预加载   │        │
│  │ 超时重试  │   │ 断点续传  │   │ 增量更新  │        │
│  │ 拦截器链  │   │ 冲突合并  │   │ 过期策略  │        │
│  └──────────┘   └──────────┘   └──────────┘        │
│                                                       │
│  ┌──────────────────────────────────────────────┐    │
│  │              连接状态管理                      │    │
│  │  [在线] ←→ [弱网] ←→ [离线]                   │    │
│  │  实时同步    降级体验    本地缓存+操作队列     │    │
│  └──────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────┘
```

#### 4.3.2 离线-在线数据同步策略

| 场景 | 离线行为 | 恢复在线后 |
|------|----------|------------|
| 查看课本内容 | 已缓存→直接展示；未缓存→展示占位，提示联网 | 后台预加载缺失内容 |
| 录音跟读 | 本地录音、本地暂存 | 自动上传队列中的录音 |
| 学习记录/打卡 | 本地数据库记录，标记"待同步" | 批量上传，服务端去重 |
| AI 测评打分 | 离线录音暂存，无法实时打分 | 自动上传录音→回调通知评测结果 |
| 情景对话 | 降级为离线对话模式（本地引擎或提示联网） | 恢复完整 AI 对话能力 |

#### 4.3.3 缓存分级策略

| 数据层级 | 缓存策略 | 过期时间 | 容量上限 |
|----------|----------|----------|----------|
| 课本/教材内容（静态） | 首次加载后持久化 + 版本号增量更新 | 无过期，按版本更新 | 500MB |
| 音频资源 | 按当前学习年级预加载，LRU 淘汰 | 按年级切换时淘汰旧年级 | 200MB |
| 学习记录 | 本地优先写入，批量上传 | 上传后保留 7 天本地副本 | 50MB |
| API 响应缓存 | 内存 LRU + 磁盘两级缓存 | 按接口配置 | 内存 50MB / 磁盘 100MB |

---

### 4.4 本地存储服务

#### 4.4.1 存储架构

| 存储类型 | 技术方案 | 内容 |
|----------|----------|------|
| SQLite / drift | 结构化数据 | 学习记录、单词/错题库、测评报告、打卡记录、课本元数据、会话记录 |
| KV 存储 | SharedPreferences / MMKV | 用户偏好设置、App 配置、登录 Token、缓存索引、下载进度 |
| 文件存储 | 文件系统 | 课本音频缓存、用户录音、对话录音缓存、课本图片缓存、离线操作队列 |

#### 4.4.2 核心数据表

```sql
-- 学习记录
CREATE TABLE study_record (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  module TEXT NOT NULL,        -- textbook/vocabulary/listening/pronunciation/scenario
  content_id TEXT,
  action TEXT NOT NULL,        -- read/practice/test
  score REAL,
  duration_seconds INTEGER,
  detail_json TEXT,
  status TEXT DEFAULT 'pending', -- pending/synced
  created_at INTEGER NOT NULL
);

-- 错题/薄弱词
CREATE TABLE error_item (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  type TEXT NOT NULL,          -- word/grammar/pronunciation
  content_id TEXT NOT NULL,
  error_count INTEGER DEFAULT 1,
  last_error_at INTEGER,
  next_review_at INTEGER,      -- 基于记忆曲线计算的下次复习时间
  mastered INTEGER DEFAULT 0   -- 0未掌握 1已掌握
);

-- 测评报告
CREATE TABLE assessment_report (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  type TEXT NOT NULL,          -- sentence/lesson/scenario
  content_id TEXT,
  total_score REAL,
  accuracy REAL,
  fluency REAL,
  completeness REAL,
  intonation REAL,
  detail_json TEXT,
  created_at INTEGER NOT NULL
);

-- 离线操作队列
CREATE TABLE offline_queue (
  id TEXT PRIMARY KEY,
  operation TEXT NOT NULL,     -- upload_recording/sync_record/submit_assessment
  payload_json TEXT NOT NULL,
  retry_count INTEGER DEFAULT 0,
  max_retries INTEGER DEFAULT 5,
  created_at INTEGER NOT NULL
);
```

---

### 4.5 认证服务

#### 4.5.1 认证方式

| 认证方式 | 说明 | 优先级 |
|----------|------|--------|
| 微信登录 | 微信 SDK 唤起授权 → 获取 openId → 服务端签发 JWT | 全量 |
| 短信验证码登录 | 手机号 + 验证码 → 服务端签发 JWT | 全量 |
| 自动授权 | 微信已授权期限内免重复授权 | 全量 |
| Token 刷新 | access_token 过期 → refresh_token 自动续期，用户无感知 | 全量 |

#### 4.5.2 Token 机制

- **access_token**: 有效期 2 小时，过期用 refresh_token 静默续期
- **refresh_token**: 有效期 30 天，过期需重新登录
- 网络请求通过拦截器自动注入 `Authorization: Bearer {token}`

```dart
abstract class IAuthService {
  Future<AuthResult> loginByWechat();
  Future<AuthResult> loginBySms(String phone, String code);
  Future<AuthResult> refreshToken();
  bool get isLoggedIn;
  User? get currentUser;
  Stream<AuthState> get authStateStream;
  Future<void> logout();
}
```

---

## 5. 模块 1：首页与个人中心

### 5.1 功能清单

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 整体展示 | App 启动页，展示学生基本信息、学习概览 |
| 2 | 微信登录 | 微信 SDK 一键登录 |
| 3 | 自动授权 | 微信自动授权，免重复登录 |
| 4 | 年级选择 | 幼启蒙 ~ 九年级 + 预留拓展年级，按上下册区分 |
| 5 | 今日学习任务 | 当日需完成的学习内容清单 |
| 6 | 每日打卡 | 每日学习完成打卡记录 |
| 7 | 连续打卡天数 | 连续打卡天数展示，激励连续学习 |
| 8 | 学习勋章 | 成就勋章系统展示 |
| 9 | 推荐课程 | AI 自动推荐个性化学习内容 |
| 10 | 热门口语训练 | 系统热门课程推荐 |
| 11 | 同步课本专区 | 同步课本快捷入口 |
| 12 | 会员入口 | VIP 会员开通/查看入口 |
| 13 | 剩余权益展示 | 当前会员剩余权益（AI 对话次数、测评次数等） |
| 14 | 我的 | 个人信息、课程、订单等全部个人数据汇总 |

### 5.2 页面路由

```
首页 (/home)
├── 顶部: 用户信息栏（头像/昵称/会员标识/连续打卡天数）
├── 年级选择器（下拉切换年级）
├── 今日学习任务卡片组
├── 功能快捷入口区
│   ├── 同步课本 ──→ /textbook
│   ├── AI跟读 ──→ /pronunciation
│   ├── AI口语 ──→ /scenario
│   ├── 单词学习 ──→ /vocabulary
│   ├── 听力 ──→ /listening
│   └── 更多...
├── 每日打卡按钮
├── 推荐课程/热门内容横滑列表
└── 底部导航栏 (首页/学习/发现/我的)

我的 (/profile)
├── 个人信息（头像/昵称/年级/学校）
├── 会员入口 + 权益展示
├── 学习勋章墙
├── 打卡日历
├── 学习报告入口 → /report
├── 生词本入口 → /vocabulary/wordbook
├── 错题本入口 → /assessment/errors
└── 设置（账号安全/清除缓存/关于/退出登录）
```

### 5.3 API 接口

```dart
abstract class IHomeService {
  Future<HomeAggregation> getHomeData();
  Future<List<TaskItem>> getTodayTasks();
  Future<CheckInResult> dailyCheckIn();
  Future<List<RecommendItem>> getRecommendations({int limit = 10});
  Future<List<PopularItem>> getPopularContent({int limit = 10});
  Future<UserStats> getUserStats();
}

abstract class IUserService {
  Future<UserProfile> getProfile();
  Future<void> updateProfile(UserProfileUpdate update);
  Future<void> switchGrade(String gradeId);
  Future<MembershipInfo> getMembership();
  Future<CheckInCalendar> getCheckInCalendar(int year, int month);
  Future<List<Badge>> getBadges();
  Future<CacheInfo> clearCache();
  Future<CacheInfo> getCacheSize();
}
```

### 5.4 核心数据模型

```dart
class HomeAggregation {
  final UserBrief user;
  final List<TaskItem> todayTasks;
  final int continuousDays;
  final CheckInStatus todayCheckIn;
  final List<Badge> recentBadges;
  final MembershipSummary membership;
}

class UserProfile {
  final String userId;
  final String nickname;
  final String avatarUrl;
  final String? gradeId;
  final String? gradeName;
  final String? schoolName;
  final DateTime createdAt;
  final int totalStudyDays;
  final Duration totalStudyDuration;
}

class CheckInCalendar {
  final int year;
  final int month;
  final List<int> checkedDays;
  final int continuousDays;
  final int totalCheckIns;
}

enum CheckInStatus { unchecked, checked, makeupAvailable }
```

---

## 6. 模块 2：同步课本学习

### 6.1 功能清单（核心 P0）

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 教材版本适配 | 全国主流教材（人教、外研、译林等），后台可动态新增 |
| 2 | 年级分层 | 幼启蒙 ~ 九年级上下册，预留拓展年级 |
| 3 | 单元目录 | 按"版本→年级→单元→课文→单词→句子"分层展示 |
| 4 | 课本目录 | 课文列表，展示标题、页码 |
| 5 | 单词目录 | 当前单元/课文关联单词列表 |
| 6 | 句子目录 | 当前单元/课文核心句型列表 |
| 7 | 标准真人音频播放 | 课文标准真人发音播放 |
| 8 | 单句循环 | 选中单句循环播放 |
| 9 | 跟读复读 | 播放后自动留白等待跟读 |
| 10 | 断点播放 | 从指定句子开始播放 |
| 11 | 倍速播放 | 支持 0.5x / 1x / 2x / 3x 快慢速切换 |
| 12 | 隐藏中文模式 | 仅显示英文，用于纯英文练习 |
| 13 | 隐藏英文模式 | 仅显示中文翻译，用于汉→英转换练习 |
| 14 | 生词本收录 | 点击"收录"按钮，课文生词一键进入个人生词库 |

### 6.2 页面结构

```
教材选择 (/textbook)
├── 版本选择页（人教PEP/外研/译林...）
└── 进入选中的版本

课本目录 (/textbook/:versionId)
├── 年级选择器（三年级上下册 / 七年级上下册）
├── 单元列表
│   └── Unit 1 / Unit 2 / ...
└── 点击单元 → 进入单元详情

单元详情 (/textbook/:versionId/:unitId)
├── Tab切换: [课文] [单词] [句子]
├── 课文列表 → /textbook/:versionId/:unitId/:lessonId
├── 单词列表 → /vocabulary?unitId=xxx
└── 句子列表 → /textbook/:versionId/:unitId/:lessonId/sentences

课文学习页 (/textbook/:versionId/:unitId/:lessonId)
├── 顶部: 课文标题 + 当前播放模式指示
├── 正文区: 逐句展示（中/英文可切换隐藏）
│   ├── 当前播放句子高亮
│   ├── 点击句子: 弹出操作菜单（播放/循环/跟读/收录生词）
│   └── 生词标注（蓝色下划线，点击查看释义）
├── 底部播放控制栏:
│   ├── 断点选择器
│   ├── 播放/暂停
│   ├── 上一句/下一句
│   ├── 倍速切换 (0.5x / 1x / 2x / 3x)
│   ├── 播放模式: [顺序] [单句循环] [跟读复读]
│   ├── 显示切换: [中英] [仅英] [仅中]
│   └── 跟读按钮 → /pronunciation
└── 生词本快捷入口
```

### 6.3 播放状态机

```
           ┌─────────────┐
    ┌────→ │   STOPPED   │ ←────┐
    │      └──────┬──────┘      │
    │             │ play()      │ stop()
    │             ▼             │
    │      ┌─────────────┐      │
    │      │   PLAYING   │──────┘
    │      └──────┬──────┘
    │    pause()  │  sentenceEnd()
    │             ▼
    │      ┌─────────────┐
    │      │   PAUSED    │──→ resume() → PLAYING
    │      └─────────────┘
    │
    └── 播放模式切换 ──────────────────────┐
                                           │
    PlayMode.normal:    播放完→下一句→结束
    PlayMode.loopOne:   当前句播放完→重播
    PlayMode.shadow:    播放完→静音等待N秒→播放下一句
    PlayMode.singleSentence: 只播放选中的句子
```

### 6.4 API 接口

```dart
abstract class ITextbookService {
  Future<List<TextbookVersion>> getVersions();
  Future<List<GradeInfo>> getGrades(String versionId);
  Future<List<UnitInfo>> getUnits(String versionId, String gradeId);
  Future<List<LessonInfo>> getLessons(String unitId);
  Future<LessonDetail> getLessonDetail(String lessonId);
  Future<Map<String, String>> getSentenceAudioUrls(String lessonId);
  Future<List<WordInfo>> getUnitWords(String unitId);
  Future<List<WordInfo>> getLessonWords(String lessonId);
  Future<void> addToWordBook(String wordId);
  Future<void> batchAddToWordBook(List<String> wordIds);
}
```

### 6.5 核心数据模型

```dart
class TextbookVersion {
  final String id;
  final String name;
  final String shortName;
  final String coverUrl;
  final bool isActive;
}

class GradeInfo {
  final String id;
  final String versionId;
  final String name;
  final int gradeLevel;
  final String semester;
  final int sortOrder;
}

class LessonDetail {
  final String id;
  final String unitId;
  final String title;
  final String audioUrl;
  final List<SentenceInfo> sentences;
  final List<WordMark> wordMarks;
  final int sentenceCount;
  final Duration totalDuration;
}

class SentenceInfo {
  final String id;
  final String english;
  final String chinese;
  final String audioUrl;
  final Duration startTime;
  final Duration endTime;
  final List<WordInSentence> words;
  final int index;
}

class WordInSentence {
  final String wordId;
  final String text;
  final String phonetic;
  final bool isKeyWord;
}
```

---

## 7. 模块 3：AI跟读纠音打分

### 7.1 功能清单（核心 P0）

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 语音识别（ASR） | 实时录音采集，支持降噪处理、静音检测，自动结束录音 |
| 2 | AI 四维打分 | 准确度、流利度、完整度、语调四维评分 |
| 3 | 音素级纠错 | 将跟读错误定位到音素级别，逐词标红错误音标 |
| 4 | 错误分类 | 精确区分：辅音错误、元音偏差、连读错误、重音错误 |
| 5 | 逐词标记 | 绿色正确、红色发音错误、黄色漏读、蓝色多读 |
| 6 | 记录留痕 | 每次测评结果持久保存，每句生成独立测评报告 |
| 7 | 解锁关卡机制 | 达标解锁下一关，未达标需重复练习 |
| 8 | 整课测评 | 对整课所有句子连续测评，生成课程综合报告 |
| 9 | 单句测评 | 逐句测评模式，每次只评测一句 |
| 10 | 随机抽查 | 从已学内容中随机抽取句子测评 |

### 7.2 页面结构

```
跟读测评总览 (/pronunciation/:lessonId)
├── 顶部：课文标题 + 关卡进度条（已通过/当前/未解锁）
├── 句子列表（每句显示状态图标：✅已通过 🔒未解锁 ⏳待评测）
├── 整课测评入口按钮
├── 随机抽查入口按钮
└── 点击句子 → 进入单句测评

单句测评页 (/pronunciation/:lessonId/:sentenceId)
├── 原文展示区（大字展示当前句子，中/英）
├── 标准音频播放按钮
├── 录音区域:
│   ├── 录音按钮（长按录音/点击开始结束）
│   ├── 实时波形可视化
│   ├── 倒计时/静音检测提示
│   └── 录音倒计时结束自动停止
├── 评测结果区（录音结束后展示）:
│   ├── 总分 + 四维雷达图
│   ├── 句子逐词标注（绿/红/黄/蓝）
│   ├── 错误详情展开
│   └── 优化建议文字
├── 底部操作: [再试一次] [听我的录音] [下一句]

整课测评页 (/pronunciation/:lessonId/all)
├── 评测流程引导页
├── 逐句自动录音+评测
├── 完成页：整课综合报告
│   ├── 总分 + 四维平均分
│   ├── 各句得分条形图
│   ├── 错误类型分布饼图
│   ├── 薄弱音素统计
│   └── 学习建议
└── 保存报告 / 分享报告
```

### 7.3 评测流程时序

```
用户                   App                  服务端              AI引擎
 │                      │                      │                   │
 │── 点击录音按钮 ─────→│                      │                   │
 │                      │── 启动录音 ─→ 音频管道                   │
 │                      │   VAD静音检测                            │
 │                      │   自动停止录音                           │
 │                      │                      │                   │
 │                      │── 上传录音 ────────→│                   │
 │                      │   POST /evaluate    │── 调用评测 ───────→│
 │                      │                      │  audio + text     │
 │                      │                      │←── 评测结果 ──────│
 │                      │←── 返回结果 ────────│  四维分+逐词纠错   │
 │                      │                      │                   │
 │                      │── 渲染结果页                              │
 │←── 展示评分+纠错 ────│                                           │
 │                      │                                           │
 │  达标? Yes: 解锁下一句│                                           │
 │  No: 提示重复练习     │                                           │
```

### 7.4 API 接口

```dart
abstract class IPronunciationService {
  Future<PronunciationResult> evaluateSentence({
    required String sentenceId,
    required String audioFilePath,
    required String referenceText,
  });

  Stream<BatchEvaluateProgress> evaluateLesson({
    required String lessonId,
    required List<SentenceRecording> recordings,
  });

  Future<PronunciationResult> evaluateRandom({
    required String lessonId,
    required String audioFilePath,
    required String referenceText,
  });

  Future<SentenceInfo> getRandomSentence(String lessonId);
  Future<LessonProgress> getLessonProgress(String lessonId);
  Future<void> unlockNextSentence(String lessonId, String currentSentenceId);
  Future<List<PronunciationResult>> getSentenceHistory(String sentenceId);
  Future<List<PronunciationResult>> getLessonHistory(String lessonId);
}
```

### 7.5 核心数据模型

```dart
class PronunciationResult {
  final String id;
  final String sentenceId;
  final String audioUrl;
  final String referenceText;
  final double totalScore;
  final ScoreDetail scoreDetail;
  final List<WordScore> wordScores;
  final List<ErrorDetail> errors;
  final String advice;
  final DateTime evaluatedAt;
}

class ScoreDetail {
  final double accuracy;     // 准确度 0-100
  final double fluency;      // 流利度 0-100
  final double completeness; // 完整度 0-100
  final double intonation;   // 语调 0-100
}

class WordScore {
  final String word;
  final int position;
  final PronStatus status;   // correct/mispronounced/missing/extra
  final String? correctPhonetic;
  final String? actualPhonetic;
  final List<PhonemeError>? phonemeErrors;
}

enum PronStatus { correct, mispronounced, missing, extra }

class ErrorDetail {
  final ErrorType type;      // consonantError/vowelDeviation/liaisonError/stressError
  final String description;
  final String? suggestion;
}

class LessonProgress {
  final String lessonId;
  final int totalSentences;
  final int passedSentences;
  final int currentIndex;
  final double passThreshold; // 默认80分
  final DateTime? lastPracticeAt;
  final List<ProgressNode> nodes;
}

class ProgressNode {
  final String sentenceId;
  final bool isUnlocked;
  final bool isPassed;
  final double? bestScore;
  final int attemptCount;
}
```

---

## 8. 模块 4：AI情景口语对练

### 8.1 功能清单（核心差异化）

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 场景库 | 内置海量情景对话场景：课堂、购物、问路、日常交流、校园对话等，后台可扩充 |
| 2 | AI 主动对话 | AI 随机发起对话话题，学生语音回答，AI 实时接话，模拟真实对话体验 |
| 3 | AI 语法纠错 | 对话过程中实时检测语法错误、时态错误并提示 |
| 4 | AI 发音纠错 | 对话过程中实时检测发音问题并提示 |
| 5 | AI 综合评分 | 每轮对话结束生成综合评分报告 |
| 6 | 自由对话模式 | 不限定话题，AI 与学生自由聊天式英语对话 |
| 7 | 主题训练模式 | 选择特定主题，AI 在该主题框架内引导对话 |
| 8 | 考级模拟模式 | 模拟 KET/PET 等少儿英语考级口语考试流程和题型 |

### 8.2 页面结构

```
场景广场 (/scenario)
├── 顶部：模式切换Tab [场景对练] [自由对话] [主题训练] [考级模拟]
├── 场景卡片列表（课堂对话/购物场景/问路指路/日常交流/校园对话...）
├── 每个场景卡片显示：场景名、难度等级、对话轮数、历史最佳得分
└── 点击场景 → 进入对话

对话进行页 (/scenario/:sceneId/dialog)
├── 顶部：场景名称 + 对话轮数计数器 + 计时器
├── 对话气泡区（类似聊天界面）：
│   ├── AI消息气泡（左侧）：文字 + 播放AI语音按钮 + 纠错提示
│   └── 用户消息气泡（右侧）：语音转文字 + 播放自己录音 + 错误标记
├── 底部录音区：录音按钮（按住说话/释放发送）+ 实时波形 + 文字输入备用
└── 结束对话按钮 → 跳转报告页

对话报告页 (/scenario/result/:sessionId)
├── 总分 + 评级（优秀/良好/需加强）
├── 评分维度：发音/语法/流利度/词汇丰富度
├── 薄弱点分析 + 错误例句列表 + 针对性练习推荐
├── 对话回放
└── 再来一局 / 返回场景广场
```

### 8.3 WebSocket 对话事件流

```
// 客户端 → 服务端
{ "type": "user_audio", "sessionId": "xxx", "audioPath": "...", "timestamp": 123456 }
{ "type": "user_text",  "sessionId": "xxx", "text": "...", "timestamp": 123456 }
{ "type": "end_session", "sessionId": "xxx" }

// 服务端 → 客户端
{ "type": "ai_text",      "sessionId": "xxx", "text": "...", "audioUrl": "...", "turn": 3 }
{ "type": "error_hint",   "sessionId": "xxx", "errorType": "grammar", "original": "...", "correction": "..." }
{ "type": "pron_hint",    "sessionId": "xxx", "word": "...", "phoneme": "/θ/", "suggestion": "..." }
{ "type": "turn_timeout", "sessionId": "xxx", "message": "请尽快回答" }
{ "type": "session_end",  "sessionId": "xxx" }
```

### 8.4 API 接口

```dart
abstract class IScenarioService {
  Future<List<ScenarioInfo>> getScenarios({String? mode});
  Future<ScenarioDetail> getScenarioDetail(String sceneId);
  Future<DialogSession> startDialog({required String sceneId, DialogMode mode = DialogMode.scenario});
  Stream<DialogEvent> connectDialogStream(String sessionId);
  Future<void> sendUserAudio(String sessionId, String audioFilePath);
  Future<void> sendUserText(String sessionId, String text);
  Future<DialogResult> endDialog(String sessionId);
  Future<List<DialogSession>> getDialogHistory({int page, int limit});
  Future<DialogDetail> getDialogDetail(String sessionId);
  Future<DialogResult> getDialogResult(String sessionId);
}

enum DialogMode { scenario, free, theme, exam }

class DialogResult {
  final String sessionId;
  final double totalScore;
  final ScoreBreakdown breakdown;    // pronunciation/grammar/fluency/vocabulary
  final List<ErrorRecord> errors;
  final List<WeakPoint> weakPoints;
  final String advice;
  final List<DialogTurn> turns;
}
```

---

## 9. 模块 5：单词学习模块

### 9.1 功能清单

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 单词发音 | 单词标准发音播放，支持英美音切换 |
| 2 | 自然拼读 | 按自然拼读规则拆解单词发音 |
| 3 | 音标学习 | 展示国际音标，支持逐个音标点读 |
| 4 | 释义学习 | 中英文释义、词性标注、用法说明 |
| 5 | 例句学习 | 每个单词配多个场景例句，含真人朗读音频 |
| 6 | 单词跟读打分 | 单个单词跟读后 AI 评分 |
| 7 | 单词听写 | 播放单词发音 → 学生拼写输入 → 自动批改 |
| 8 | 记忆曲线复习 | 基于艾宾浩斯遗忘曲线算法，自动推送需复习的单词 |
| 9 | 薄弱单词自动重推 | 错误频率 ≥3 次的单词自动标记为薄弱词，提高推送频率 |
| 10 | 单词闯关 | 闯关形式组织单词练习，每关 N 个单词，错题自动记录 |
| 11 | 计时训练 | 限时单词答题模式，错题自动记录 |
| 12 | 错题自动收录 | 训练中所有错误自动收录，形成个人单词错题库 |

### 9.2 页面结构

```
单词首页 (/vocabulary)
├── 顶部：年级筛选器 + 搜索框
├── 统计卡片：已学单词数 / 掌握率 / 待复习数 / 薄弱词数
├── 快捷入口：按课本学单词/自然拼读/音标/闯关/计时/听写/生词本/错题库
└── AI复习推荐列表（基于记忆曲线排序）

单词详情页 (/vocabulary/:wordId)
├── 大字展示单词 + 音标
├── 发音按钮（英音/美音切换）
├── 自然拼读拆解展示
├── 释义区（中英文释义 + 词性）
├── 例句区（多个场景例句 + 真人朗读）
├── 跟读打分按钮 → /pronunciation?wordId=xxx
└── 加入生词本 / 标记已掌握

单词闯关 (/vocabulary/challenge)
├── 关卡地图（N关，每关M个单词）
├── 闯关模式：看英文选中文/看中文拼英文/听发音选意思/跟读发音
├── 错误立即反馈 + 自动收录
├── 过关动画 + 星级评价
└── 失败：显示错题 + 重新挑战
```

### 9.3 艾宾浩斯记忆曲线复习节点

| 复习轮次 | 间隔 | 说明 |
|----------|------|------|
| 第 1 轮 | 学习后 20 分钟 | 短时巩固 |
| 第 2 轮 | 1 天后 | 首次隔天复习 |
| 第 3 轮 | 2 天后 | 间隔拉长 |
| 第 4 轮 | 4 天后 | |
| 第 5 轮 | 7 天后 | |
| 第 6 轮 | 15 天后 | |
| 第 7 轮 | 30 天后 | 进入长期记忆 |

> 薄弱词（错误 ≥3 次）不受此规律约束，系统高频推送。

### 9.4 API 接口

```dart
abstract class IVocabularyService {
  Future<List<WordDetail>> getUnitWords(String unitId);
  Future<WordDetail> getWordDetail(String wordId);
  Future<List<WordDetail>> searchWords(String keyword, {String? gradeId});
  Future<List<WordBookItem>> getWordBook({int page, int limit});
  Future<void> addToWordBook(String wordId, {String? source});
  Future<void> removeFromWordBook(String wordId);
  Future<List<ErrorWordItem>> getWordErrors({int page, int limit});
  Future<List<ErrorWordItem>> getWeakWords();
  Future<List<ReviewWordItem>> getReviewQueue();
  Future<void> completeReview(String wordId, {bool remembered = true});
  Future<List<ChallengeLevel>> getChallengeLevels(String gradeId);
  Future<ChallengeRound> startChallenge(String levelId);
  Future<ChallengeResult> submitChallenge(String roundId, List<Answer> answers);
  Future<List<WordDetail>> generateDictationList({String? unitId, int count = 20});
  Future<DictationResult> submitDictation(List<DictationAnswer> answers);
}
```

---

## 10. 模块 6：听力泛听模块

### 10.1 功能清单

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 分级听力 | 按难度分级（入门/基础/进阶/高阶），匹配不同年级水平 |
| 2 | 儿歌 | 英文儿歌听力资源，适合低龄段，配歌词展示 |
| 3 | 故事 | 英文小故事听力，配图文辅助理解 |
| 4 | 短文听力 | 短文篇章听力训练，配理解题 |
| 5 | 单句精听 | 逐句播放，可反复回放、AB 循环 |
| 6 | 整段泛听 | 整段音频连续播放，训练整体理解能力 |
| 7 | 填空听力 | 播放音频，在文本中留空填入听到的单词 |
| 8 | 听力语速调节 | 支持 0.5x / 0.75x / 1x / 1.25x / 1.5x 多档语速调节 |
| 9 | 自动断句 | 系统根据音频停顿自动切分句子，方便逐句精听 |

### 10.2 页面结构

```
听力首页 (/listening)
├── 顶部：难度分级选择器（入门/基础/进阶/高阶）
├── 继续上次收听（断点续听快捷入口）
├── 内容分类卡片：英文儿歌/英文故事/短文听力/自定义听力
├── 推荐列表（按当前年级+难度推荐）
└── 播放中迷你控制条（悬浮底部）

听力播放页 (/listening/:contentId)
├── 顶部：标题 + 难度等级 + 收藏按钮
├── 内容展示区：原文展示（当前播放句高亮）/ 填空模式（挖空填入）
├── 进度条（可拖拽定位）
├── 播放控制栏：
│   ├── AB循环按钮 | 上一句/下一句 | 播放/暂停
│   ├── 语速调节 0.5x/0.75x/1x/1.25x/1.5x
│   ├── 自动断句开关
│   └── 显示模式切换（全文/填空/隐藏）
├── 单句操作（点击某句弹出）：精听此句/查看翻译/加入跟读练习
└── 听后练习入口
```

### 10.3 API 接口

```dart
abstract class IListeningService {
  Future<List<ListeningContent>> getContentList({
    String? category, int? difficultyLevel, String? gradeId,
    int page = 1, int limit = 20,
  });
  Future<ListeningDetail> getContentDetail(String contentId);
  Future<List<ListeningContent>> searchContent(String keyword);
  Future<void> saveProgress(String contentId, PlaybackProgress progress);
  Future<PlaybackProgress?> getProgress(String contentId);
  Future<List<ListenHistory>> getHistory({int page, int limit});
  Future<ClozeExercise> generateCloze({
    required String contentId, int blankCount = 10, int difficulty = 1,
  });
  Future<ClozeResult> submitCloze(String clozeId, List<ClozeAnswer> answers);
  Future<void> toggleFavorite(String contentId);
  Future<List<ListeningContent>> getFavorites();
}
```

---

## 11. 模块 7：纸质学案联动功能

### 11.1 功能清单

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 电子题库匹配 | 后台为每份纸质学案配置对应的电子题库，App 内可直接作答 |
| 2 | 扫码提交 | 纸质学案顶部印有章节二维码，扫码进入对应章节提交答案 |
| 3 | AI 拍照批改 | 学生对纸质答题纸拍照上传，AI 图像识别提取答案内容 |
| 4 | 客观题自动批改 | 选择题、填空题等客观题自动对照答案批改 |
| 5 | 错题自动归集 | 批改后错题自动收入错题本，按知识点分类 |
| 6 | 学案完成报告 | 批改完成后自动生成得分统计、各题型正确率、用时分析 |
| 7 | 薄弱知识点报告 | 根据错题分布自动分析薄弱知识点，形成知识图谱缺口标注 |

### 11.2 拍照批改流程

```
用户                    App                    服务端                  AI引擎
 │                       │                       │                       │
 │── 拍照 ──────────────→│                       │                       │
 │                       │── 压缩+裁剪预处理 ──→│                       │
 │                       │   POST /worksheet/   │                       │
 │                       │   photo-submit       │                       │
 │                       │                       │── OCR识别 ──────────→│
 │                       │                       │   图片→文本提取       │
 │                       │                       │←── 识别文本+坐标 ────│
 │                       │                       │                       │
 │                       │                       │── 匹配题目+比对答案   │
 │                       │                       │   客观题自动批改      │
 │                       │                       │                       │
 │                       │←── 客观题结果 ────────│                       │
 │                       │                       │                       │
 │                       │── 主观题 → 人工批改队列│                      │
 │                       │                       │                       │
 │←── 展示批改结果 ──────│  (批改完成后推送通知)  │                       │
```

### 11.3 API 接口

```dart
abstract class IWorksheetService {
  Future<List<WorksheetInfo>> getWorksheetList({String? unitId, String? gradeId, int page = 1, int limit = 20});
  Future<WorksheetDetail> getWorksheetDetail(String worksheetId);
  Future<WorksheetDetail> scanWorksheet(String qrCode);
  Future<SubmitResult> submitAnswers(String worksheetId, List<QuestionAnswer> answers);
  Future<PhotoSubmitResult> uploadWorksheetPhoto({required String worksheetId, required String imagePath, int pageNumber = 1});
  Future<PhotoGradingStatus> getPhotoGradingStatus(String submissionId);
  Future<GradingResult> getGradingResult(String worksheetId, String submissionId);
  Future<WorksheetReport> getReport(String worksheetId, String submissionId);
  Future<List<SubmissionRecord>> getSubmissionHistory(String worksheetId);
}
```

---

## 12. 模块 8：作业与测评系统

### 12.1 功能清单

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 线上作业 | 接收并展示老师布置的线上作业，支持文字/音频/图片等多种题型 |
| 2 | 单元测评 | 老师发布的单元测试，以考试模式呈现 |
| 3 | 专项测评 | 针对特定技能的专项测试（听力/口语/语法） |
| 4 | 自动计时 | 作业/测评开始后自动倒计时，到期提醒 |
| 5 | 自动收卷 | 计时结束或主动提交后自动收卷，防止超时作答 |
| 6 | 自动评分 | 客观题自动批改出分，主观题 AI 辅助评分 |
| 7 | 错题本 | 所有错题永久留存，支持按科目/知识点/时间筛选 |
| 8 | 同类题型推送 | 根据错题涉及的题型/知识点，自动推送同类题目巩固强化 |

### 12.2 页面结构

```
作业首页 (/assessment)
├── 顶部Tab: [待完成] [已提交] [已批改]
├── 待完成列表（作业卡片：标题/老师/截止时间/题目数量/总分）
├── 即将到期的红色提醒
├── 已提交列表 → 显示提交时间、批改状态
├── 已批改列表 → 显示得分、排名
└── 错题本快捷入口 → /assessment/errors

作业答题页 (/assessment/:assignmentId)
├── 顶部：标题 + 倒计时器 + 题目进度
├── 题目区域（逐题展示）：
│   ├── 选择题/填空题/判断题/口语题（录音）/听力题（播放+作答）/主观题
├── 答题卡浮窗（查看所有题目作答状态）
├── 底部：上一题/下一题 + 提交按钮（二次确认弹窗）
├── 倒计时到期 → 自动收卷提示
└── 交卷确认弹窗

批改结果页 (/assessment/:assignmentId/result)
├── 总分大数字 + 排名（如开启）
├── 各题型得分概览
├── 逐题展示（✅/❌ + 正确答案 + 解析 + 知识点标签）
├── 错题一键加入错题本按钮
└── 同类题型推荐练习入口

错题本 (/assessment/errors)
├── 筛选栏：按科目/知识点/时间/题型
├── 错题列表（题干/错误答案/正确答案/错误次数）
├── 错题重做模式（选中的错题重新组卷）
└── 掌握标记
```

### 12.3 API 接口

```dart
abstract class IAssessmentService {
  Future<List<AssignmentInfo>> getAssignments({AssignmentStatus? status, int page = 1, int limit = 20});
  Future<AssignmentDetail> getAssignmentDetail(String assignmentId);
  Future<AnswerSession> startAnswering(String assignmentId);
  Future<void> saveDraft(String sessionId, List<QuestionAnswer> answers);
  Future<SubmitAssessmentResult> submitAssessment(String sessionId, List<QuestionAnswer> answers);
  Future<AssessmentResult> getResult(String assignmentId, String submissionId);
  Future<RankingInfo?> getRanking(String assignmentId, String submissionId);
  Future<ErrorStats> getErrorStats({String? knowledgePoint});
  Future<List<ErrorQuestion>> getErrorBook({...filter params...});
  Future<void> markErrorMastered(String errorId);
  Future<AssignmentDetail> generateRetryAssignment(List<String> errorIds);
  Future<List<RecommendQuestion>> getSimilarQuestions(String errorId, {int count = 5});
}
```

---

## 13. 模块 9：学习数据中心

### 13.1 功能清单

| # | 功能点 | 说明 |
|---|--------|------|
| 1 | 每日学习报告 | 当日学习总时长、完成内容数、得分概况、打卡状态 |
| 2 | 每周学习报告 | 本周累计学习时长、趋势对比、各模块完成情况汇总 |
| 3 | 每月学习报告 | 月度综合报告，含排名变化、进步幅度、系统推荐 |
| 4 | 学习趋势 | 口语得分趋势折线图、单词掌握率变化曲线、听力正确率变化曲线 |
| 5 | 单词掌握率 | 已学单词总量、掌握率、薄弱词数量、建议复习数量 |
| 6 | 听力正确率 | 各难度级别听力正确率统计 |
| 7 | 薄弱知识点图谱 | 以雷达图/知识图谱形式展示各知识点掌握程度 |
| 8 | 个性化学习建议 | AI 根据学习数据给出学习路径建议 |
| 9 | 学习时长统计 | 日/周/月学习时长，按模块拆分统计 |
| 10 | 打卡记录 | 打卡日历视图，连续/累计天数、漏卡标记 |
| 11 | 勋章成就 | 成就墙展示：学习时长/连续打卡/满分成就/闯关达人等 |

### 13.2 页面结构

```
数据首页 (/report)
├── 顶部日期选择器：日 / 周 / 月
├── 学习概览卡片组（今日学习时长/完成内容数/打卡状态/本周排名）
├── 趋势图表区（口语得分趋势/单词掌握率变化/听力正确率趋势）
├── 学习时长分布饼图
├── 薄弱知识点图谱（雷达图）
├── AI个性化建议卡片
├── 打卡日历入口 → /report/calendar
├── 勋章墙入口 → /report/badges
└── 历史报告归档 → /report/history

每周报告 (/report/weekly)
├── 本周 vs 上周对比数据
├── 学习趋势变化（上升/下降箭头标注）
├── 各天学习时长柱状图
├── 各维度每周变化
├── 新增薄弱知识点
├── AI周度学习总结
└── 下周学习计划建议

每月报告 (/report/monthly)
├── 月度综合评分（A/B/C/D等级）
├── 各模块月度统计对比
├── 薄弱知识点图谱（含变化趋势）
├── 成就里程碑回顾
├── AI月度学习总结 + 下月建议
└── 分享报告按钮（生成分享图）
```

### 13.3 报告生成流程

```
定时任务 / 手动触发
           │
           ▼
┌─────────────────────┐
│  数据聚合引擎        │
│  (服务端定时执行)    │
├─────────────────────┤
│ 日报告：每日凌晨汇总 │
│ 周报告：每周一汇总   │
│ 月报告：每月1号汇总  │
└────────┬────────────┘
         │
         ▼
┌─────────────────────┐
│  AI分析引擎          │
│  (分析趋势+生成建议) │
├─────────────────────┤
│ • 趋势检测(上升/下降)│
│ • 薄弱点识别         │
│ • 个性化建议生成     │
│ • 同级对比分析       │
└────────┬────────────┘
         │
         ▼
   App 拉取展示
   + 推送通知提醒查看
```

### 13.4 API 接口

```dart
abstract class IReportService {
  Future<ReportOverview> getOverview();
  Future<DailyReport> getDailyReport(DateTime date);
  Future<WeeklyReport> getWeeklyReport({DateTime? startDate});
  Future<MonthlyReport> getMonthlyReport(int year, int month);
  Future<List<TrendPoint>> getPronunciationTrend({required TrendGranularity granularity, DateTime? startDate, DateTime? endDate});
  Future<List<TrendPoint>> getVocabularyTrend({required TrendGranularity granularity, DateTime? startDate, DateTime? endDate});
  Future<List<TrendPoint>> getListeningTrend({required TrendGranularity granularity, DateTime? startDate, DateTime? endDate});
  Future<KnowledgeMap> getKnowledgeMap();
  Future<LearningAdvice> getAdvice();
  Future<DurationDistribution> getDurationDistribution({DateTime? startDate, DateTime? endDate});
  Future<CheckInCalendar> getCheckInCalendar(int year, int month);
  Future<List<BadgeInfo>> getAllBadges();
  Future<List<BadgeInfo>> getRecentBadges({int limit = 5});
  Future<List<ReportSummary>> getReportHistory({int page, int limit});
  Future<String> generateShareImage(String reportId, {ReportType type});
}
```

---

## 14. MVP 剪裁建议

### 14.1 MVP 包含

| 模块 | 包含范围 |
|------|----------|
| 首页 | 年级选择、今日任务、每日打卡、连续打卡天数、学习勋章 |
| 同步课本学习 | 人教 PEP（三/七年级）、单元-课文-单词-句子目录、音频播放/循环/跟读复读/断点/倍速、隐藏中英文、生词本 |
| AI跟读纠音打分 | 录音降噪、四维打分、逐词纠错标红、记录留痕、解锁关卡、单句测评 |
| AI情景口语对练 | 内置场景对话、AI主动对话、AI纠错、对话评分报告 |
| 单词学习模块 | 单词发音/拼读/释义/例句、跟读打分、听写、闯关、错题收录 |
| 听力训练模块 | 分级听力、单句精听、语速调节 |
| 学习数据中心 | 每日/每周报告、学习时长、打卡记录、勋章 |

### 14.2 MVP 暂缓

| 模块 | 暂缓内容 | 原因 |
|------|----------|------|
| 首页 | 推荐课程、热门口语、会员/权益 | 内容生态和付费体系在后续版本建立 |
| 同步课本 | 外研版/译林版等扩展教材 | 先验证人教 PEP |
| AI跟读 | 整课测评、随机抽查 | 核心单句测评先跑通 |
| AI口语 | 自由对话、考级模拟 | 场景对练和主题训练先验证 |
| 单词 | 记忆曲线复习、薄弱词重推、计时训练 | 需学习数据积累 |
| 听力 | 儿歌、故事、填空听力、自动断句 | 先做核心精听和泛听 |
| 全部 | 纸质学案联动、作业与测评系统 | 依赖其他子系统（老师端/后台） |

### 14.3 MVP 简化

- 微信登录 → 暂用短信验证码 + 微信登录（SDK集成），后续再加自动授权
- 会员/权益体系 → 首版不做，所有内容免费开放验证

---

## 15. 附录：全量功能清单

| 序号 | 模块 | 功能点 | 说明 |
|------|------|--------|------|
| 1 | 首页 | 整体展示 | App 启动页，展示学生基本信息、学习概览 |
| 2 | 首页 | 微信登录 | 微信 SDK 一键登录 |
| 3 | 首页 | 自动授权 | 微信自动授权，免重复登录 |
| 4 | 首页 | 年级选择 | 幼启蒙 ~ 九年级上下册 + 预留拓展年级 |
| 5 | 首页 | 今日学习任务 | 当日需完成的学习内容清单 |
| 6 | 首页 | 每日打卡 | 每日学习完成打卡记录 |
| 7 | 首页 | 连续打卡天数 | 连续打卡天数展示 |
| 8 | 首页 | 学习勋章 | 成就勋章系统展示 |
| 9 | 首页 | 推荐课程 | AI 自动推荐个性化学习内容 |
| 10 | 首页 | 热门口语训练 | 系统热门课程推荐 |
| 11 | 首页 | 同步课本专区 | 同步课本快捷入口 |
| 12 | 首页 | 会员入口 | VIP 会员开通/查看入口 |
| 13 | 首页 | 剩余权益展示 | 当前会员剩余权益 |
| 14 | 首页 | 我的 | 个人信息、课程、订单等全部个人数据 |
| 15 | 课本学习 | 教材版本适配 | 全国主流教材，后台可动态新增 |
| 16 | 课本学习 | 年级分层 | 幼启蒙 ~ 九年级上下册 |
| 17 | 课本学习 | 单元目录 | 版本→年级→单元→课文→单词→句子分层 |
| 18 | 课本学习 | 课本目录 | 课文列表，展示标题、页码 |
| 19 | 课本学习 | 单词目录 | 当前单元/课文关联单词列表 |
| 20 | 课本学习 | 句子目录 | 当前单元/课文核心句型列表 |
| 21 | 课本学习 | 标准真人音频播放 | 课文标准真人发音播放 |
| 22 | 课本学习 | 单句循环 | 选中单句循环播放 |
| 23 | 课本学习 | 跟读复读 | 播放后自动留白等待跟读 |
| 24 | 课本学习 | 断点播放 | 从指定句子开始播放 |
| 25 | 课本学习 | 倍速播放 | 0.5x / 1x / 2x / 3x 切换 |
| 26 | 课本学习 | 隐藏中文模式 | 仅显示英文 |
| 27 | 课本学习 | 隐藏英文模式 | 仅显示中文翻译 |
| 28 | 课本学习 | 生词本收录 | 课文生词一键进入个人生词库 |
| 29 | AI纠音 | 语音识别（ASR） | 实时录音、降噪、静音检测 |
| 30 | AI纠音 | AI四维打分 | 准确度/流利度/完整度/语调 |
| 31 | AI纠音 | 音素级纠错 | 逐词标红错误音标 |
| 32 | AI纠音 | 错误分类 | 辅音/元音/连读/重音 |
| 33 | AI纠音 | 逐词标记 | 绿/红/黄/蓝标注 |
| 34 | AI纠音 | 记录留痕 | 每次评测结果持久保存 |
| 35 | AI纠音 | 解锁关卡 | 达标解锁下一关 |
| 36 | AI纠音 | 整课测评 | 整课连续测评 |
| 37 | AI纠音 | 单句测评 | 逐句测评模式 |
| 38 | AI纠音 | 随机抽查 | 随机抽取已学句子测评 |
| 39 | AI口语 | 场景库 | 课堂/购物/问路/日常/校园 |
| 40 | AI口语 | AI主动对话 | AI发起话题、语音回答、实时接话 |
| 41 | AI口语 | AI语法纠错 | 语法/时态检测 |
| 42 | AI口语 | AI发音纠错 | 发音问题检测 |
| 43 | AI口语 | AI综合评分 | 综合得分/薄弱点/优化建议 |
| 44 | AI口语 | 自由对话模式 | 不限定话题 |
| 45 | AI口语 | 主题训练模式 | 特定主题框架对话 |
| 46 | AI口语 | 考级模拟模式 | KET/PET等考级模拟 |
| 47 | 单词 | 单词发音 | 标准发音，英美音切换 |
| 48 | 单词 | 自然拼读 | 拼读规则拆解 |
| 49 | 单词 | 音标学习 | 国际音标+点读 |
| 50 | 单词 | 释义学习 | 中英释义+词性+用法 |
| 51 | 单词 | 例句学习 | 场景例句+真人朗读 |
| 52 | 单词 | 单词跟读打分 | 单词语音评分 |
| 53 | 单词 | 单词听写 | 发音→拼写→批改 |
| 54 | 单词 | 记忆曲线复习 | 艾宾浩斯遗忘曲线 |
| 55 | 单词 | 薄弱词重推 | 错误≥3次重点推送 |
| 56 | 单词 | 单词闯关 | 闯关练习+错题记录 |
| 57 | 单词 | 计时训练 | 限时答题 |
| 58 | 单词 | 错题自动收录 | 自动形成错题库 |
| 59 | 听力 | 分级听力 | 入门/基础/进阶/高阶 |
| 60 | 听力 | 儿歌 | 英文儿歌+歌词 |
| 61 | 听力 | 故事 | 英文故事+图文 |
| 62 | 听力 | 短文听力 | 短文+理解题 |
| 63 | 听力 | 单句精听 | 逐句播放/AB循环 |
| 64 | 听力 | 整段泛听 | 连续播放 |
| 65 | 听力 | 填空听力 | 挖空填入 |
| 66 | 听力 | 语速调节 | 0.5x~1.5x |
| 67 | 听力 | 自动断句 | 音频停顿自动切分 |
| 68 | 学案 | 电子题库匹配 | 纸质学案对应电子题 |
| 69 | 学案 | 扫码提交 | 二维码扫码进入 |
| 70 | 学案 | AI拍照批改 | OCR识别+答案提取 |
| 71 | 学案 | 客观题批改 | 自动对照答案 |
| 72 | 学案 | 错题归集 | 自动收入错题本 |
| 73 | 学案 | 学案报告 | 得分/正确率/用时 |
| 74 | 学案 | 薄弱知识报告 | 知识图谱缺口标注 |
| 75 | 作业 | 线上作业 | 文字/音频/图片题型 |
| 76 | 作业 | 单元测评 | 考试模式 |
| 77 | 作业 | 专项测评 | 听力/口语/语法 |
| 78 | 作业 | 自动计时 | 倒计时+提醒 |
| 79 | 作业 | 自动收卷 | 到期/主动提交 |
| 80 | 作业 | 自动评分 | 客观题+AI主观题 |
| 81 | 作业 | 错题本 | 永久留存 |
| 82 | 作业 | 同类题推送 | 自动推荐巩固 |
| 83 | 数据中心 | 每日报告 | 时长/完成数/得分/打卡 |
| 84 | 数据中心 | 每周报告 | 周累计/趋势/各模块 |
| 85 | 数据中心 | 每月报告 | 月综合/排名/建议 |
| 86 | 数据中心 | 学习趋势 | 口语/单词/听力趋势图 |
| 87 | 数据中心 | 单词掌握率 | 总量/率/薄弱词 |
| 88 | 数据中心 | 听力正确率 | 各级别统计 |
| 89 | 数据中心 | 薄弱知识图谱 | 雷达图展示 |
| 90 | 数据中心 | 个性化建议 | AI学习路径建议 |
| 91 | 数据中心 | 学习时长 | 按模块拆分统计 |
| 92 | 数据中心 | 打卡记录 | 日历视图 |
| 93 | 数据中心 | 勋章成就 | 成就墙展示 |

> **总计：93 项功能**

---

## 修订记录

| 版本 | 日期 | 修订内容 | 作者 |
|------|------|----------|------|
| v1.0 | 2026-06-16 | 初始版本，完成学生端全部 9 个模块的详细设计 | — |
