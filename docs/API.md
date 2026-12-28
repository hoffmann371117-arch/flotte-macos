# 模块接口说明（API）

## 一、 `FlotteCore` 纯业务接口

### 1. `FocusStateMachine`
- `startFocus(from: TimerStateSnapshot, configuration: SessionConfiguration, now: TimeInterval) -> TimerStateSnapshot`
  启动新一轮专注会话，自动归一化满轮后的长休周期计数并对意图文本执行 sanitize。
- `pauseFocus(current: TimerStateSnapshot, now: TimeInterval) -> TimerStateSnapshot`
  在 `.focusing` 阶段冻结当前进度并记录 `pauseStartedAt`。
- `resumeFocus(current: TimerStateSnapshot, now: TimeInterval) -> TimerStateSnapshot`
  累加暂停耗时至 `accumulatedPausedSeconds` 并恢复 `.focusing`。
- `evaluateTick(current: TimerStateSnapshot, configuration: SessionConfiguration, now: TimeInterval) -> TransitionOutcome`
  根据当前单调时钟时间戳纯函数计算最新剩余时间、顺延时间（`Overtime`）或休息结束流转。
- `completeFocusAndStartBreak(current: TimerStateSnapshot, configuration: SessionConfiguration, now: TimeInterval) -> TransitionOutcome`
  结束当前专注或心流顺延，返回应计入今日统计的实际专注秒数并切入 `.shortBreak` 或 `.longBreak`。
- `resetToIdle(current: TimerStateSnapshot, configuration: SessionConfiguration) -> TimerStateSnapshot`
  重置当前轮次回到待命态 `.idle`。

### 2. `ReminderEvaluator`
- `evaluateReminders(_ input: EvaluationInput) -> EvaluationResult`
  对比前后状态快照与当前时间戳，纯函数产出阶段切换提醒（`R1`）、定距觉察轻叩（`R2`）及暂停/休息超时单次唤回（`R3`）事件列表。

### 3. `DailyProgressTracker`
- `synchronizeDayRollover(record: DailyFocusRecord, todayKey: String) -> DailyFocusRecord`
- `recordCompletedFocus(record: DailyFocusRecord, todayKey: String, focusedSeconds: Int) -> DailyFocusRecord`

### 4. `CapsuleStageResolver`
- `resolveStage(for snapshot: TimerStateSnapshot) -> CapsulePaletteStage`
  根据当前会话阶段与 `progressRatio` 纯函数解析浮动胶囊的 `A+B` 双端水彩色阶（`dawnEntry` / `deepPond` / `afternoonGlow` / `flowOvertime` / `gentleBreak` / `pausedMist`）。

---

## 二、 `FlotteServices` 应用编排接口

### `FocusSessionService`
- `bootstrapFromStorage() -> Result<Void, FocusDomainError>`：从持久化端口加载配置与今日统计（含旧存档无损迁移），执行跨自然日核对。
- `updateIntentText(_ rawIntent: String)`：清理并保存本轮专注意图。
- `applyFocusPreset(focusMinutes: Int, shortBreakMinutes: Int) -> Result<Void, FocusDomainError>`：校验并切换常用专注/短休档位。
- `applyConfiguration(_ newConfig: SessionConfiguration)`：校验并持久化完整节律与三维提醒配置。
- `startOrResumeFocus()` / `pauseActiveFocus()` / `finishFlowAndStartBreak()` / `resetCurrentSession()` / `triggerTestReminder()` / `processClockTick()`。

---

## 三、 `FlotteTypes.ServicePorts` 适配器端口契约

- `ClockPort`：`currentMonotonicSeconds() -> TimeInterval`、`currentCalendarDate() -> Date`
- `StoragePort`：`loadAppState() throws -> PersistedAppState?`、`saveAppState(_ state: PersistedAppState) throws`
- `NotificationPort`：`deliverNotification(_ event: ReminderEvent)`
- `SoundPort`：`playCue(_ cue: SoundCue)`
- `LoggerPort`：`logEntry(_ event: LogEvent)`
