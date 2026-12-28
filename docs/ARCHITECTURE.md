# 架构设计文档（ARCHITECTURE）

## 一、 分层架构与单向依赖关系

`Flotte` 采用 Swift Package 多模块编译级隔离，从编译器层面强制保证单向依赖（`UI → Services → Core → Utils / Types`），核心业务层完全不依赖 `AppKit`、`SwiftUI`、`AVFoundation` 或 `UserNotifications`。

```mermaid
flowchart TD
    App["Flotte (src/app 装配入口)"]
    UI["FlotteUI (src/ui 主界面 / M1 置顶浮窗 / M3 菜单栏)"]
    Services["FlotteServices (src/services 会话与提醒用例编排)"]
    Adapters["FlotteAdapters (src/adapters 时钟 / 存储 / 语言偏好 / 通知 / 器物音效 / 日志)"]
    Core["FlotteCore (src/core 状态机 / 胶囊色阶 / 三维提醒判定 / 跨日统计)"]
    Utils["FlotteUtils (src/utils 时间格式化 / 输入校验与 sanitize)"]
    Types["FlotteTypes (src/types 值类型 / 常量 / 业务错误 / 端口协议)"]

    App --> UI
    App --> Services
    App --> Adapters
    UI --> Services
    UI --> Utils
    UI --> Types
    Services --> Core
    Services --> Utils
    Services --> Types
    Adapters --> Utils
    Adapters --> Types
    Core --> Utils
    Core --> Types
    Utils --> Types
```

## 二、 核心设计考量

1. **单调时钟差值防漂移**：`FocusStateMachine` 不维护自减秒数计数器，一切剩余时间与心流顺延秒数均由 `(phaseStartedAt, targetDurationSeconds, accumulatedPausedSeconds, currentMonotonicSeconds)` 纯函数实时计算，从根源消除定时器抖动与系统休眠漂移。
2. **三窗口单一事实来源**：主窗口（`NSWindow`）、`M1` 无边框置顶书签浮窗（`NSPanel`）与 `M3` 系统状态栏（`NSStatusItem` + `NSPopover`）共享同一个 `@MainActor FocusViewModel` 与底层 `FocusSessionService`，读数与状态严格一致。
3. **三层错误处理**：
   - 捕获层（`FlotteAdapters`）：捕获文件读写、音频与通知异常并记录结构化日志；
   - 转换层（`FlotteServices`）：转换为携带 `code`、`message`、`context` 的 `FocusDomainError`；
   - 展示层（`FlotteUI`）：呈现温和友好的提示，不暴露系统底层堆栈。
4. **语言切换**　装配层把同一个语言偏好适配器通过 `ServicePorts.LanguagePort` 注入视图模型和通知适配器。核心层仅判断提醒场景。界面与系统通知通过 `ReminderEvent.localized(in:)` 在展示时选择语言。
