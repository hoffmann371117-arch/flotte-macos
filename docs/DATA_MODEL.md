# 数据模型文档（DATA_MODEL）

## 一、 运行时内存状态模型

### `TimerStateSnapshot`
| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `phase` | `FocusPhase` | `idle` / `focusing` / `paused` / `overtime` / `shortBreak` / `longBreak` / `breakEnded` |
| `intentText` | `String` | 经 `InputSanitizer` 清洗后的当前专注意图（≤ 36 字符） |
| `completedInCycle` | `Int` | 当前长休周期内已完成的轮次数 |
| `phaseStartedAt` | `TimeInterval?` | 当前阶段启动时的系统单调时钟秒数 |
| `targetDurationSeconds` | `TimeInterval` | 当前阶段目标总秒数 |
| `accumulatedPausedSeconds` | `TimeInterval` | 本轮累计暂停秒数 |
| `pauseStartedAt` | `TimeInterval?` | 当前暂停开始的单调时钟秒数 |
| `breakEndedAt` | `TimeInterval?` | 休息结束进入待命态的单调时钟秒数 |
| `remainingSeconds` | `TimeInterval` | 当前倒计时剩余秒数 |
| `overtimeSeconds` | `TimeInterval` | `F1` 心流顺延已正向累加秒数 |
| `lastMindfulChimeStep` | `Int` | 本轮已触发的 `R2` 觉察轻叩步进序号 |
| `hasSentIdleReminderInCurrentWait` | `Bool` | 当前等待周期是否已发送过单次 `R3` 唤回提醒 |

## 二、 本地 JSON 持久化结构（`focus_state_v1.json`）

默认存储路径：`~/Library/Application Support/flotte/focus_state_v1.json`（原子写入；若首次启动发现旧目录存在历史记录会自动无损迁移）：

```json
{
  "configuration": {
    "focusMinutes": 25,
    "idleReminderThresholdMinutes": 8,
    "isFlowOvertimeEnabled": true,
    "isIdleReminderEnabled": true,
    "isMindfulChimeEnabled": true,
    "isMiniIntentVisible": true,
    "isMiniSilentMinuteMode": true,
    "isPhaseTransitionReminderEnabled": true,
    "isSoundMuted": false,
    "longBreakMinutes": 15,
    "mindfulChimeIntervalMinutes": 15,
    "sessionsPerCycle": 4,
    "shortBreakMinutes": 5
  },
  "dailyRecord": {
    "completedSessions": 3,
    "dayKey": "2026-12-28",
    "totalFocusedSeconds": 5100
  },
  "lastIntentText": "数学分析 · 第四章"
}
```
## 三、语言偏好与临时编辑状态

语言偏好与上面的 JSON 分开存储。应用的 UserDefaults 键 `FlotteLanguagePreference` 写入 `en` 或 `zh-Hans`。缺失、未知值或选择跟随系统时按系统偏好解析。旧档无需迁移。切换语言不触发会话存档。
`ReminderEvent` 保存提醒场景和触发时的任务文字，展示时生成本地化正文。`intentDraft` 只用于当前编辑，最多 36 个字符，持久化和小窗仍读取整理后的文本。
