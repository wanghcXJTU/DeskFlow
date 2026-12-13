# DeskFlow — macOS 原生液态玻璃桌面插件

**DeskFlow** 是一款使用纯原生 **Swift + SwiftUI + AppKit** 打造的超轻量级 macOS 桌面效率小组件（打包后不足 1MB，零第三方依赖，不占 Dock 图标）。它将高频办公工具与高颜值原生实时毛玻璃美学融为一体，安静贴在桌面壁纸上，随时可点、随时可记。

## 核心特性

### 1. 液态玻璃美学 & 8 套每日智能主题（含冬日圣诞限定）
- **实时高斯模糊毛玻璃**：基于 `NSVisualEffectView`，自带折射高光描边与柔和氛围光晕。
- **每日自动换肤引擎**：自动按节日（圣诞季 12.10~12.26 触发冬日圣诞、元旦触发日落琥珀、情人节/520 触发樱花微醺）与周一至周日每天轮换不同主题，跨零点自动切换，也可随时手动锁定任意主题。
- **8 套主题**：冬日圣诞（雪夜飘雪 + 呼吸灯串 + 松树雪坡）、极光流光、日落琥珀、樱花微醺、森系薄荷、赛博霓虹、星夜曜黑、纯净霜白。
- **全局快捷键一键召唤（`⌥ + D`）**：在任意应用里按 `Option + D` 瞬间呼到最前，再按一次优雅退回桌面底层。
- **实时天气胶囊**：顶栏静默显示当前城市实时温度与天气图标，点击可随时刷新。

### 2. 五大高频实用模块
- **待办（Todos）**：回车快速添加、三级优先级色点、全部/未完成/已完成筛选、主题渐变完成进度条。
- **专注（Pomodoro + 原生白噪音）**：25/5/15 分钟番茄钟与 ±5m 微调，菜单栏同步显示倒计时；内置基于 `AVAudioEngine` 纯原生实时合成的 **柔雨 / 暖风** 专注白噪音（零外部音频素材）。
- **便签（Notes）**：支持多张便签、5 色标签切换、重命名、一键插入清单项 (`- [ ]`) 与时间戳、实时自动保存与一键复制。
- **剪贴（Clipboard & Snippets）**：后台轻量监听系统剪贴板（自动去重保留最近 25 条），单击秒复制；支持一键收藏为永久 **常用片段**、关键词搜索与 **隐私暂停模式**。
- **日常（Daily Hub）**：实时系统状态监控（CPU / 内存 / 电池电量）、每日微习惯打卡（喝水 / 拉伸 / 护眼，支持自定义新增与跨日重置）、迷你月历、自定义倒数日卡片。

### 3. 顶部菜单栏常驻控制
- 不占用 Dock 栏（`LSUIElement = true`），通过顶部菜单栏图标随时显隐面板、切换主题/外观/透明度、切换贴桌面或置顶、重置位置或退出。
- 所有数据自动本地持久化至 `~/Library/Application Support/DeskFlow/state.json`。

---

## 环境要求

- macOS 14.0 (Sonoma) 或更高版本（推荐 macOS 15 Sequoia，Apple Silicon）
- Xcode Command Line Tools (`swiftc`, `sips`, `iconutil`, `codesign`)

## 快速构建与运行

```bash
git clone https://github.com/wanghcXJTU/DeskFlow.git
cd DeskFlow
chmod +x build_app.sh
./build_app.sh
open DeskFlow.app
```

> **开机自启建议**：将生成的 `DeskFlow.app` 拖入 `/Applications`（应用程序）文件夹，然后在 **系统设置 → 通用 → 登录项与扩展** 中添加 `DeskFlow` 即可。

## 项目结构

```text
DeskFlow/
├── Package.swift                      # Swift Package 描述文件
├── build_app.sh                       # 一键编译、生成图标、打包与本地签名脚本
├── generate_icon.swift                # CoreGraphics 原生液态玻璃应用图标生成器
└── Sources/DeskFlow/
    ├── main.swift                     # AppKit 启动入口
    ├── AppDelegate.swift              # 桌面窗口生命周期与顶部菜单栏控制
    ├── DesktopPanel.swift             # 无边框毛玻璃面板（层级与单击激活控制）
    ├── Models.swift                   # 数据模型与 6 套主题配色定义
    ├── AppStore.swift                 # 全局状态管理、剪贴板监听与本地持久化
    ├── AmbientSoundEngine.swift       # AVAudioEngine 实时合成白噪音引擎
    ├── SystemMonitor.swift            # Darwin / IOKit 实时 CPU、内存与电池采集
    ├── WidgetRootView.swift           # 主窗口外壳、顶栏、迷你胶囊与导航
    ├── ChristmasOverlayView.swift     # 冬日圣诞限定动态飘雪、灯串与雪景插画层
    ├── TodosView.swift                # 待办清单模块
    ├── PomodoroView.swift             # 番茄钟与白噪音模块
    ├── NotesView.swift                # 多标签快捷便签模块
    ├── ClipboardView.swift            # 剪贴板历史与常用片段模块
    └── DailyHubView.swift             # 系统监控、迷你月历与倒数日模块
```

## License

[MIT](LICENSE)
