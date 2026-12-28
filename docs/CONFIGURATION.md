# 配置说明（CONFIGURATION）

`Flotte` 启动时通过 `EnvironmentConfigLoader` 按「代码命名常量默认值 → `.env.local` → 进程环境变量 → 本地已保存的用户偏好 JSON」优先级读取并校验配置，绝不硬编码魔法数字。

## 一、 环境变量与 `.env.local` 配置项

参考仓库根目录 [.env.example](../.env.example)：

| 键名 | 默认值 | 合法区间 / 可选值 | 说明 |
| --- | --- | --- | --- |
| `FLOTTE_DEFAULT_FOCUS_MINUTES` | `25` | `1..180` | 首次启动默认专注分钟数 |
| `FLOTTE_DEFAULT_SHORT_BREAK_MINUTES` | `5` | `1..60` | 首次启动默认短休分钟数 |
| `FLOTTE_DEFAULT_LONG_BREAK_MINUTES` | `15` | `1..90` | 首次启动默认长休分钟数 |
| `FLOTTE_SESSIONS_PER_CYCLE` | `4` | `2..8` | 触发一次长休所需的连续专注轮次数 |
| `FLOTTE_MINDFUL_CHIME_MINUTES` | `15` | `5..90` | `R2` 途中觉察轻叩默认间隔（分钟） |
| `FLOTTE_IDLE_REMINDER_MINUTES` | `8` | `1..60` | `R3` 暂停或休息超时未动作唤回阈值（分钟） |
| `FLOTTE_STORAGE_FOLDER_NAME` | `flotte` | 字母数字与 `_` | `~/Library/Application Support/` 下的存储目录名 |
| `FLOTTE_LOG_LEVEL` | `INFO` | `DEBUG` / `INFO` / `WARN` / `ERROR` | 结构化日志最低输出级别 |

## 二、 界面运行时可调配置

1. **主界面底部「`25m / 45m · 节律`」**：可一键切换 `25/5` 或 `45/10` 档位，或点开「节律」面板自定义专注/短休/长休分钟数、`F1` 心流顺延开关、`R1/R2/R3` 提醒开关、静音模式及触发「发送测试提醒」。
2. **`M1` 桌面水彩书签浮窗右键菜单**：可随时切换 **`T1` 静默分钟模式 / 精确读秒模式** 以及 **`I2` 专注意图小字显隐**。
