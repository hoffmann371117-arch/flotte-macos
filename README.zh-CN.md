# Flotte

## 项目简介
Flotte 是一款原生 macOS 专注浮动胶囊。写下眼前的一件事，切换窗口时也能看见它。走神时，一声轻叩提醒你回到手上的事。

## 快速开始

**[下载 Flotte 1.3.0 安装包](https://github.com/hoffmann371117-arch/flotte-macos/releases/download/v1.3.0/Flotte-1.3.0-universal.dmg)** · DMG · 2.8 MB · [版本说明和 SHA-256 校验值](https://github.com/hoffmann371117-arch/flotte-macos/releases/tag/v1.3.0)

适用于 macOS 13 及以上版本的 Apple 芯片和 Intel Mac。打开 DMG，将 **Flotte** 拖入「应用程序」文件夹，推出磁盘映像，再从「应用程序」打开 Flotte。更新前请先退出正在运行的 Flotte。

此版本使用本地临时签名，未经 Apple Developer ID 签名和 Apple 公证。若 macOS 阻止首次打开，请先阅读 [Apple 官方说明](https://support.apple.com/zh-cn/102445)，仅在确认信任来源后继续。

### 从源码构建

```bash
# 1. 运行全量单元、集成与端到端测试（35 项）
./scripts/run_tests.sh

# 2. 编译并安装原生应用包（安装会替换目标目录中的 Flotte.app，移除旧版 GivernyFocus.app）
./scripts/build_app.sh

# 3. 启动应用
open ./dist/Flotte.app
```

## 功能列表
- **中英双语**　主窗口底部点「节律 / Settings」，在「语言 / Language」选择「跟随系统 / System」「简体中文」或「English」。切换立即生效并自动保存，不影响当前计时、任务和统计。跟随系统时按 macOS 偏好顺序选择支持的语言，中文统一使用简体，均不匹配时使用英文。
- **单调时钟防漂移计时**：基于系统单调时钟时间戳差值（`systemUptime`）推导进度，休眠唤醒或高负载下零累积漂移，内置 `25m / 5m`、`45m / 10m` 节律与 `1..180m` 自定义时长及 4 轮长休循环。
- **心流顺延保护（`F1` Overtime）**：专注满额时温和提示但不强行掐断心流，自动转入 `+MM:SS` 正向顺延计时，手动点击「收尾休息」后将额定专注与顺延时长一并计入今日统计。
- **原版 B 主界面（展开态）**：温暖亚麻水彩纸大片留白、莫奈水彩天光晕染块面、纤细水平基准线衬线计时排印、无边框专注意图输入与轻量今日统计。
- **桌面置顶水彩书签浮窗（`M1` 缩小态，`A+B` 四时双端冷暖对晕）**：基于 AppKit `NSPanel` 实现跨空间/全屏文档置顶且不抢焦点；采用莫奈连作四时天光流转 × 左右两端冷暖互补复色对晕（初段晨雾靛蓝×珍珠浅紫 → 中段睡莲青翠×淡荷粉 → 尾声午后柳金×暖杏沙 → 顺延落日琥珀×暮霭紫罗兰，并区分休息嫩绿×桃粉与暂停塞纳雾银灰）；默认启用 **`T1` 静默分钟模式**与 **`I2` 本轮专注意图展示**，鼠标悬停或顺延态自动展开精确读数与操作控件。
- **macOS 顶部系统菜单栏常驻（`M3` 缩小态）**：`0` 屏幕遮挡显示**莫奈三色水彩晨露水滴**与等宽时间读数，点击弹出水彩进度控制卡。
- **三维温和专注提醒（`R1 + R2 + R3`）**：支持阶段到点提醒（`R1`）、途中定距觉察轻叩防走神（`R2`）、暂停遗忘/休息超时单次温和唤回（`R3`），搭配内存预合成的温和颂钵/水滴器物泛音、独立静音开关与即时测试提醒验证。
- **今日轻量专注记录**：本地持久化当日已完成轮次与总专注时长，跨自然日自动归零新计，无打卡断签惩罚。
- **晨露水滴原生图标**：配备 `1024×1024` 满幅无灰框全尺寸视网膜 `AppIcon.icns`，在 Dock、Finder 与 macOS 系统通知横幅中统一呈现单层圆角水彩晨露图标。

## 配置说明
应用支持通过环境变量或项目根目录 `.env.local`（可从 [.env.example](.env.example) 复制，`FLOTTE_*` 前缀）覆盖默认启动参数，亦可直接在界面「节律」面板中实时调整并持久化。详见 [docs/CONFIGURATION.md](docs/CONFIGURATION.md)。

## 项目结构
所有目录严格采用 `snake_case` 命名，遵循 `ui → services → core → types/utils` 单向依赖与 `adapters` 外部隔离：

```text
src/
  types/        # FlotteTypes：领域值类型、常量、业务错误与端口协议（零外部依赖）
  utils/        # FlotteUtils：纯函数工具（时间格式化、输入校验与 sanitize、日期键）
  core/         # FlotteCore：纯业务逻辑（计时状态机、胶囊色阶判定、三维提醒判定、跨日统计）
  services/     # FlotteServices：应用用例层（会话生命周期编排、提醒分发、错误转换）
  adapters/     # FlotteAdapters：系统适配器（结构化日志、单调时钟、JSON 原子存储、通知、泛音合成）
  ui/           # FlotteUI：视图层（theme / components / main_view / mini_view / menubar_view）
  app/          # Flotte：应用装配入口与渲染快照导出器
  resources/    # 莫奈水彩贴图资源与 AppIcon.icns
tests/          # FlotteTestRunner：镜像 src 结构的单元、集成与 E2E 测试套件
docs/           # 架构、接口、配置、数据模型、安装与测试文档
scripts/        # 自动化测试与 .app 单源安装脚本
```

## 测试
执行 `./scripts/run_tests.sh`（或 `swift run FlotteTestRunner`）运行全部 35 个单元、集成与端到端测试用例。测试详情见 [docs/TESTING.md](docs/TESTING.md)。

## 变更日志
详见 [CHANGELOG.md](CHANGELOG.md)。

## 开源许可
采用 [MIT 许可证](LICENSE)。公开版的安装位置、应用标识和系统通知说明请见[构建指南](docs/SETUP.md)。
