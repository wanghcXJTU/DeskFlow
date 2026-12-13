<div align="center">
  <img src="assets/icon.png" alt="DeskFlow Icon" width="128" height="128" />
  <h1>DeskFlow</h1>
  <p><strong>Native Liquid-Glass Desktop Productivity Hub for macOS</strong></p>
  <p>100% Native Swift + SwiftUI + AppKit · Zero Third-Party Dependencies · Universal Binary · Menu Bar Only</p>

  <p>
    <a href="README.md">简体中文</a> · <strong>English</strong>
  </p>

  <p>
    <a href="https://github.com/wanghcXJTU/DeskFlow/releases/latest">
      <img src="https://img.shields.io/github/v/release/wanghcXJTU/DeskFlow?style=flat-square&color=7c6af7&label=Release" alt="Release" />
    </a>
    <img src="https://img.shields.io/badge/macOS-14.0%2B-000000?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+" />
    <img src="https://img.shields.io/badge/Arch-Apple%20Silicon%20%26%20Intel-2ea44f?style=flat-square" alt="Universal Binary" />
    <img src="https://img.shields.io/badge/Swift-5%20%2F%20SwiftUI-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift" />
    <a href="LICENSE">
      <img src="https://img.shields.io/github/license/wanghcXJTU/DeskFlow?style=flat-square&color=38bdf8" alt="MIT License" />
    </a>
  </p>

  <p>
    <a href="https://github.com/wanghcXJTU/DeskFlow/releases/latest">⬇️ Download Latest (.app)</a> ·
    <a href="#preview">🖼️ Preview</a> ·
    <a href="#features">✨ Features</a> ·
    <a href="#build-from-source">🛠️ Build from Source</a>
  </p>
</div>

---

## Preview

<div align="center">
  <table>
    <tr>
      <td align="center">
        <img src="assets/preview-christmas.jpg" alt="Winter Christmas Theme" width="320" /><br />
        <sub><strong>🎄 Winter Christmas</strong> · Live Snowfall + Breathing Fairy Lights + Live Weather</sub>
      </td>
      <td align="center">
        <img src="assets/preview-light.jpg" alt="Liquid Glass Theme" width="320" /><br />
        <sub><strong>✨ Liquid Glass</strong> · Real-time Vibrancy + Pomodoro & Native White Noise</sub>
      </td>
    </tr>
  </table>
</div>

## Why DeskFlow?

macOS native WidgetKit desktop widgets look great, but they **don't allow typing notes, editing todos inline, or toggling floating focus mode**. On the other hand, Electron-based desktop utilities consume hundreds of megabytes of RAM.

**DeskFlow** is built purely with **Swift, SwiftUI, and AppKit** with zero third-party dependencies. Packaged as a tiny **Universal Binary** (Apple Silicon & Intel), it rests quietly on your desktop wallpaper without blocking normal windows, responds on a single click, and summons instantly from anywhere with **`Option + D`**.

## Features

| Module | Highlights |
| :--- | :--- |
| **🎨 8 Liquid-Glass Themes & Daily Auto-Theme** | Includes **Winter Christmas** (live bokeh & crystal snowfall, breathing fairy lights, pine snow hills), **Sakura** (drifting cherry petals), **Aurora** (flowing northern lights), **Sunset** (rising golden stardust), **Cyber** (subtle neon scan grid), Emerald, Midnight, and Frost. Automatically switches by holidays and day of the week at midnight. |
| **✅ Todos** | Instant Enter-to-add, 3 priority levels, All/Pending/Done filters, **double-click inline editing**, and one-click **Pomodoro task focus linking**. |
| **⏱️ Pomodoro + Native White Noise** | 25/5/15m presets with `±5m` fine-tuning, live countdown in the menu bar, plus zero-asset real-time synthesized **Gentle Rain** and **Warm Wind** ambient sound via `AVAudioEngine`. |
| **📝 Multi-Tab Notes** | Multiple notes with 5 color tags, inline renaming, one-click checklist (`- [ ]`) & timestamp insertion, instant auto-save, and one-click copy. |
| **📋 Clipboard History & Snippets** | Lightweight background pasteboard monitor (last 25 items, auto-deduplicated), single-click copy, pin favorites as permanent **Snippets**, live search, and **Privacy Pause** mode. |
| **✨ Daily Hub** | Real-time system metrics (**CPU / Memory / Battery / Live Upload & Download Speed**), **Mac Quick Toggles** (☕ Keep Awake / 🧹 Hide Desktop Icons / 🌓 System Dark Mode), **Daily Micro-Habits** (water/stretch/eye rest), Mini Calendar, and Countdowns. |
| **☁️ Live Weather & Backup** | Top-bar live temperature & weather icon with **custom city override** (VPN-friendly), one-click **Launch at Login** (`SMAppService`), and full JSON Backup Export/Import. |

## Shortcuts & Usage

- **`Option + D` (`⌥ + D`)**: Summon DeskFlow to the front from any app; press again to send it back to the desktop layer.
- **Header Controls**: Theme switcher dot, Desktop/Floating pin toggle, Position lock, and 58pt Mini Capsule collapse mode.
- **Menu Bar Extra**: Runs with `LSUIElement = true` (no Dock clutter). Toggle visibility, Daily Auto-Theme, Launch at Login, or Backup/Restore anytime.
- **Local Storage**: All data stays 100% local in `~/Library/Application Support/DeskFlow/state.json`.

## Download & Install

1. Download the latest `DeskFlow-*-macos-universal.zip` from [Releases](https://github.com/wanghcXJTU/DeskFlow/releases/latest).
2. Unzip and drag `DeskFlow.app` into `/Applications`, then double-click to launch.
3. Click the menu bar icon and enable **Launch at Login** if desired.

## Build from Source

Requires macOS 14.0+ and Xcode Command Line Tools:

```bash
git clone https://github.com/wanghcXJTU/DeskFlow.git
cd DeskFlow
chmod +x build_app.sh
./build_app.sh
open DeskFlow.app
```

## License

[MIT](LICENSE)
