# 测试策略与覆盖范围（TESTING）

## 一、 测试运行方式

因 macOS Command Line Tools 默认不含独立 Xcode 的 `XCTest.framework`，本项目在 `tests/harness/TestHarness.swift` 中内置了零外部依赖的轻量测试断言引擎，并通过 `FlotteTestRunner` 可执行目标在任意仅安装 Command Line Tools 的 Mac 上一键执行：

```bash
./scripts/run_tests.sh
```

所有测试目录严格镜像 `src/` 结构，测试函数遵循 `test<预期行为>When<条件>()` 行为陈述命名规范。

## 二、 测试覆盖清单（共 35 项用例）

| 层级 | 测试文件 | 用例数 | 覆盖的正常路径与边界条件 |
| --- | --- | --- | --- |
| **单元测试（工具层）** | `tests/utils/TimeFormatterTests.swift` | 6 | 标准倒计时格式化、`+MM:SS` 心流顺延格式化、超 1 小时格式化、`T1` 静默分钟不足 1 分钟向上取整与 0 秒边界、今日累计时长格式化、`I2` 迷你浮窗超长意图截断 |
| **单元测试（工具层）** | `tests/utils/InputSanitizerTests.swift` | 4 | 控制字符与多余空白过滤、超长意图截断至 `MAX_INTENT_CHARACTER_COUNT`、非法时长返回 `INVALID_FOCUS_DURATION` 业务错误、越界配置自动钳制 |
| **单元测试（核心层）** | `tests/core/FocusStateMachineTests.swift` | 4 | 任意大跨度时间戳跳变零漂移（误差 `<50ms`）、专注满额自动平滑转入 `F1` 心流顺延、暂停与恢复准确扣除暂停耗时、第 4 轮满额顺延收尾晋升长休并完整记录总秒数 |
| **单元测试（核心层）** | `tests/core/CapsuleStageResolverTests.swift` | 3 | 待命与专注初段返回 `dawnEntry`、`35%` 与 `75%` 阈值精确切入 `deepPond` 与 `afternoonGlow`、顺延/暂停/短休分别映射独立水彩色阶 |
| **单元测试（核心层）** | `tests/core/ReminderEvaluatorTests.swift` | 3 | 满额转顺延触发 `R1` 阶段提醒、`R2` 途中觉察轻叩按间隔每阶仅触发一次、`R3` 暂停超时仅温和唤回一次不重复打扰 |
| **单元测试（核心层）** | `tests/core/DailyProgressTrackerTests.swift` | 3 | 同日轮次与专注秒数累加、跨自然日自动清零切换新日期键、零或负数异常秒数忽略保护 |
| **集成测试（服务与适配器层）** | `tests/services/FocusSessionServiceTests.swift` | 6 | 存储读取异常向 `STORAGE_READ_FAILED` 业务错误转换、静音模式抑制音频仅发通知、`JsonFileStorageAdapter` 原子落盘与重启恢复、`io.github.hoffmann371117-arch.flotte` 包标识与 `AppIcon.icns` 常量校验、旧存档目录向 `flotte` 目录自动平滑迁移、`triggerTestReminder()` 即时通知分发不污染计时状态 |
| **端到端测试（全链路）** | `tests/e2e/FocusWorkflowE2ETests.swift` | 1 | 从 `FLOTTE_*` 环境变量加载配置 → 输入意图启动 45m 专注 → 15m 触发 `R2` 水滴轻叩 → 暂停超 8m 触发 `R3` 唤回 → 恢复并进入 `+04:12` 心流顺延触发 `R1` → 手动收尾转短休并落盘 2952s → 跨自然日自动归零 |
| **语言与输入** | `tests/e2e/LanguageWorkflowTests.swift` | 5 | 系统偏好顺序与空列表、重启恢复与无效值、计时中切换语言与横幅重绘、逐字输入英语与长度边界、各类提醒及混合语言任务名 |

## 三、语言验证

用独立的 UserDefaults 域测试偏好持久化，在模拟时钟和通知端口上核对切换前后快照、存档和提醒次数。手动检查时，打开「节律 / Settings」，依次选择 English、简体中文、跟随系统，确认主窗口、设置、胶囊菜单和菜单栏同步变化。输入带空格的英文短句，确认按键之间的空格被保留。用「测试提醒 / Test」核对当前语言。
