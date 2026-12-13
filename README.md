<div align="center">
  <img src="assets/icon.png" alt="DeskFlow Icon" width="128" height="128" />
  <h1>DeskFlow</h1>
  <p><strong>macOS 原生液态玻璃桌面效率中枢</strong></p>
  <p>纯 Swift + SwiftUI + AppKit · 零第三方依赖 · Universal 通用包 · 不占 Dock 图标</p>

  <p>
    <strong>简体中文</strong> · <a href="README_EN.md">English</a>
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
    <a href="https://github.com/wanghcXJTU/DeskFlow/releases/latest">⬇️ 直接下载最新版 (.app)</a> ·
    <a href="#效果预览">🖼️ 效果预览</a> ·
    <a href="#功能全景">✨ 功能全景</a> ·
    <a href="#快速从源码构建">🛠️ 从源码构建</a>
  </p>
</div>

---

## 效果预览

<div align="center">
  <table>
    <tr>
      <td align="center">
        <img src="assets/preview-christmas.jpg" alt="冬日圣诞限定主题" width="320" /><br />
        <sub><strong>🎄 冬日圣诞限定</strong> · 深冬雪夜飘雪 + 顶部呼吸灯串 + 实时天气</sub>
      </td>
      <td align="center">
        <img src="assets/preview-light.jpg" alt="日常液态玻璃主题" width="320" /><br />
        <sub><strong>✨ 液态玻璃主题</strong> · 通透高斯模糊 + 番茄钟与专注白噪音</sub>
      </td>
    </tr>
  </table>
</div>

## 为什么做 DeskFlow？

macOS 原生桌面小组件虽然好看，但**无法直接打字记便签、编辑待办或自由切换悬浮**；而基于 Electron 的桌面工具动辄几百 MB 内存。

**DeskFlow** 完全使用苹果原生框架编写，编译成 **Universal 通用二进制**（同时原生支持 Apple Silicon 与 Intel Mac），安静贴在桌面壁纸上不遮挡工作窗口，同时 100% 支持单击响应、自由输入与 **`Option + D`** 全局秒召唤。

## 功能全景

| 模块 | 核心体验 |
| :--- | :--- |
| **🎨 8 套液态玻璃主题 & 每日自动换肤** | 内置 **冬日圣诞**（雪夜双层飘雪 + 顶部呼吸灯串 + 松树雪坡）、**樱花微醺**（飘落花瓣）、**极光流光**（丝绸波带）、**日落琥珀**（暖金星尘）、**赛博霓虹**（微光网格）、森系薄荷、星夜曜黑、纯净霜白；支持按节日与周一至周日跨零点自动换肤 |
| **✅ 待办清单（Todos）** | 回车速建、三级优先级、全部/未完成/已完成筛选、**双击行内编辑**、一键带任务联动番茄钟专注 |
| **⏱️ 专注番茄钟 + 原生白噪音** | 25/5/15m 番茄钟与 `±5m` 微调，菜单栏同步显示倒计时；内置基于 `AVAudioEngine` 零素材实时合成的 **柔雨 / 暖风** 专注白噪音 |
| **📝 多标签便签（Notes）** | 支持多张便签、5 色标签切换、重命名、一键插入清单项 (`- [ ]`) 与时间戳、实时自动保存与一键复制 |
| **📋 剪贴板历史 & 常用片段** | 轻量后台监听最近 25 条复制记录（自动去重），单击秒复制；悬停一键收藏为永久常用片段，支持搜索与**隐私暂停模式** |
| **✨ 日常中枢（Daily Hub）** | 实时系统监控（**CPU / 内存 / 电池 / 实时上传下载网速**）、**Mac 极客快捷开关**（☕ 防休眠咖啡因模式 / 🧹 一键隐藏桌面图标 / 🌓 切换系统深浅色）、**每日微习惯打卡**（喝水/拉伸/护眼）、迷你月历、自定义倒数日 |
| **☁️ 顶栏实时天气 & 数据备份** | 顶栏展示实时天气与温度，点击支持**自定义固定城市**（防代理定位漂移）；菜单栏支持一键**开机自动启动**与 JSON 数据导出/导入恢复 |

## 快捷键与日常用法

- **`Option + D` (`⌥ + D`)**：全局一键召唤插件浮到最前聚焦，再按一次优雅退回桌面底层。
- **顶部快捷按钮**：从左到右依次为「主题切换圆点」「贴桌面 / 悬浮置顶图钉」「位置锁定」「收起为 58pt 迷你胶囊」。
- **顶部菜单栏**：不占 Dock 图标，随时显隐、开关「每日自动主题」、设置开机自启、导出或恢复数据备份。
- **本地存储路径**：所有数据纯本地保存于 `~/Library/Application Support/DeskFlow/state.json`。

## 直接下载安装

1. 前往 [Releases 页面](https://github.com/wanghcXJTU/DeskFlow/releases/latest) 下载最新的 `DeskFlow-*-macos-universal.zip`。
2. 解压后将 `DeskFlow.app` 拖入 **`/Applications`（应用程序）** 文件夹，双击运行。
3. 点击顶部菜单栏图标，勾选 **「开机自动启动」** 即可常驻桌面。

## 快速从源码构建

需要 macOS 14.0+ 及 Xcode Command Line Tools：

```bash
git clone https://github.com/wanghcXJTU/DeskFlow.git
cd DeskFlow
chmod +x build_app.sh
./build_app.sh
open DeskFlow.app
```

## 项目架构

```text
DeskFlow/
├── .github/workflows/release.yml      # GitHub Actions 自动编译 Universal 包与发版
├── Package.swift                      # Swift Package 描述文件
├── build_app.sh                       # 一键编译 arm64 + x86_64 Universal 包与签名
├── generate_icon.swift                # CoreGraphics 原生液态玻璃图标生成器
├── assets/icon.png                    # README 展示图标
└── Sources/DeskFlow/
    ├── main.swift                     # AppKit 启动入口
    ├── AppDelegate.swift              # 窗口生命周期、开机自启、备份与菜单栏控制
    ├── DesktopPanel.swift             # 无边框毛玻璃面板（层级与单击激活控制）
    ├── GlobalHotKey.swift             # Carbon 原生全局快捷键 (Option + D)
    ├── Models.swift                   # 数据模型、8 套主题与每日自动主题引擎
    ├── AppStore.swift                 # 全局状态管理、剪贴板监听与持久化
    ├── AmbientSoundEngine.swift       # AVAudioEngine 实时合成柔雨/暖风白噪音
    ├── SystemMonitor.swift            # Darwin / IOKit 实时 CPU、内存、电池与网速
    ├── WeatherService.swift           # 免 Key 实时天气（支持自定义城市）
    ├── MacQuickActions.swift          # 防休眠、隐藏桌面图标与切换系统深浅色
    ├── WidgetRootView.swift           # 主窗口外壳、天气弹窗、迷你胶囊与导航
    ├── ChristmasOverlayView.swift     # 冬日圣诞限定动态飘雪、灯串与雪景插画层
    ├── ThemeAmbientEffects.swift      # 樱花、极光、星尘与赛博动态主题特效层
    ├── TodosView.swift                # 待办清单（双击编辑 + 联动番茄钟）
    ├── PomodoroView.swift             # 番茄钟与白噪音控制
    ├── NotesView.swift                # 多标签快捷便签
    ├── ClipboardView.swift            # 剪贴板历史与常用片段
    └── DailyHubView.swift             # 系统监控、极客开关、微习惯、月历与倒数日
```

## License

[MIT](LICENSE)
