# 环境与构建指南（SETUP）

## 一、 环境依赖

- **操作系统**：macOS 13.0（Ventura）及以上
- **编译工具链**：Apple Swift 6.0+（macOS Command Line Tools 即可直接编译测试，**无需安装完整 15GB Xcode**，亦零第三方外部包依赖）

核查命令：
```bash
swift --version
```

## 二、 常用命令

1. **运行全量自动化测试套件（30 项）**：
   ```bash
   ./scripts/run_tests.sh
   ```
2. **构建并安装原生 macOS 应用包 `/Applications/Flotte.app`**（自动打包全尺寸 `AppIcon.icns` 应用图标与莫奈水彩贴图资源，并在 `./dist/Flotte.app` 建立软链接）：
   ```bash
   ./scripts/build_app.sh
   ```
3. **运行应用**：
   ```bash
   open /Applications/Flotte.app
   ```
   *(首次启动点击「允许通知」后，可在主界面「节律 → 发送测试提醒」当场验证右上角系统通知与图标。)*
4. **导出实时像素渲染快照**：
   ```bash
   /Applications/Flotte.app/Contents/MacOS/Flotte --export-ui-previews ./dist/previews
   ```

## 三、公开版本安装说明

公开版 Bundle ID 为 `io.github.hoffmann371117-arch.flotte`。构建脚本优先写入 `/Applications`，无写入权限时使用 `~/Applications`。安装会替换目标目录下现有的 Flotte.app，并移除该目录的旧版 GivernyFocus.app。通过 `open ./dist/Flotte.app` 可以从项目根目录打开实际安装位置。更换构建版本后，系统可能再次请求通知权限。
