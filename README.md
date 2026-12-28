<p align="center"><img src="src/resources/app_icon_1024.png" width="94" alt="Flotte watercolor droplet"></p>

# Flotte

**A floating focus capsule for Mac.** Write down one thing you want to do. Flotte keeps it in sight when you switch windows. If your mind wanders, a gentle chime can bring you back.

<p align="center">
  <img src="docs/images/live_ab_stage1_dawn.png" width="31%" alt="Blue and lavender capsule, 24 minutes left">
  <img src="docs/images/live_ab_stage2_pond.png" width="31%" alt="Green and pink capsule, 12 minutes left">
  <img src="docs/images/live_ab_stage3_glow.png" width="31%" alt="Gold and peach capsule, 3 minutes left">
</p>

**macOS 13+** · Swift 6 · SwiftUI and AppKit · [MIT](LICENSE) · [中文说明](README.zh-CN.md)

## Quick start

**[Download Flotte 1.3.0 for Mac](https://github.com/hoffmann371117-arch/flotte-macos/releases/download/v1.3.0/Flotte-1.3.0-universal.dmg)** · DMG · 2.8 MB · Apple Silicon and Intel · [Release notes and SHA-256](https://github.com/hoffmann371117-arch/flotte-macos/releases/tag/v1.3.0)

Open the DMG, drag **Flotte** to **Applications**, then eject the disk image. Launch Flotte from Applications. If you're updating, quit Flotte first.

This build is ad hoc signed and has no Apple Developer ID signature or notarization. If macOS blocks the first launch, review [Apple’s guidance](https://support.apple.com/en-us/102445) and proceed only if you trust the source.

**English and Simplified Chinese.** Flotte follows your Mac’s preferred languages by default. In **Settings → Language**, choose **System**, **简体中文** or **English**. Changes take effect immediately, even during a session, and are remembered after you quit.

## How it works

1. **Name the task.** In the main window, type something short, like *Finish my poem*, and press play.
2. **Keep it in sight.** Collapse the window into a floating capsule. Its watercolor washes change as you work. Hover for precise time and controls.
3. **Choose your reminders.** In Settings (节律), set a chime interval or mute it. When time runs out, Flotte keeps counting until you decide to take a break.
4. **Clear the desktop.** Click the droplet in the Mac menu bar to see the task and progress, pause the session, or hide the capsule.

Daily totals and session settings stay on your Mac. The app has no third-party Swift package dependencies.

## Build from source

Use a Mac with macOS 13 or later and a Swift 6 or newer toolchain. Run `swift --version` to check your setup.

```sh
git clone https://github.com/hoffmann371117-arch/flotte-macos.git
cd flotte-macos
./scripts/run_tests.sh
swift build -c release --product Flotte
```

### Install and launch

The install script puts the app in `/Applications` if writable, or `~/Applications` otherwise. It **replaces any existing Flotte.app and removes the legacy GivernyFocus.app** in that directory. To compile without installing, stop after the build command above.

```sh
./scripts/build_app.sh
open ./dist/Flotte.app
```

The script signs the local build ad hoc. Its bundle identifier is `io.github.hoffmann371117-arch.flotte`. Allow notifications if you want system alerts.

## Configuration

Open **Settings** (节律) for session lengths, reminders and language. System mode uses the first Chinese or English entry in your preferred languages. All Chinese variants use Simplified Chinese. English is the fallback. For launch defaults, see [.env.example](.env.example) and the [configuration guide](docs/CONFIGURATION.md). The capsule shows up to 14 characters of the task.

## Project layout

- `src/ui` and `src/resources` contain the three views, icon and watercolor artwork.
- `src/app` assembles the app and exports the capsule previews above.
- `src/core`, `src/services`, `src/types` and `src/utils` implement sessions, reminders and daily records.
- `src/adapters` handles the clock, local storage, notifications and synthesized sounds.
- `scripts`, `tests` and `docs` contain build scripts, tests and technical notes.

## Tests

Run `./scripts/run_tests.sh` for the 35 unit, integration and end-to-end tests. See [test coverage](docs/TESTING.md) and [build notes](docs/SETUP.md).

## Changelog

See the [changelog](CHANGELOG.md).

## License

[MIT](LICENSE) © 2026 hoffmann371117-arch
