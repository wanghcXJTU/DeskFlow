import AppKit
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let store = AppStore.shared
    private var panel: DesktopPanel!
    private var statusItem: NSStatusItem!
    private var hotKeyManager: GlobalHotKeyManager?
    private var isTemporarilySummoned = false
    private var savedLayerBeforeSummon: WindowLayerMode = .desktop

    private let widgetWidth: CGFloat = 380
    private let expandedHeight: CGFloat = 528
    private let compactHeight: CGFloat = 58

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        setupPanel()
        setupStatusBar()
        bindStoreCallbacks()
        setupGlobalHotKey()

        panel.orderFrontRegardless()
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotKeyManager?.unregister()
        store.shutdownAudio()
        store.shutdownQuickActions()
        store.saveStateNow()
    }

    // MARK: - 全局快捷键（Option + D 一键召唤 / 退回桌面）

    private func setupGlobalHotKey() {
        hotKeyManager = GlobalHotKeyManager { [weak self] in
            Task { @MainActor [weak self] in
                self?.toggleSummon()
            }
        }
    }

    @objc private func toggleSummon() {
        if !panel.isVisible {
            savedLayerBeforeSummon = store.layerMode
            isTemporarilySummoned = true
            store.layerMode = .floating
            panel.orderFrontRegardless()
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKey()
        } else if isTemporarilySummoned {
            isTemporarilySummoned = false
            store.layerMode = savedLayerBeforeSummon
            NSApp.hide(nil)
            // 贴回桌面时仍保持可见
            panel.orderFrontRegardless()
        } else if store.layerMode == .desktop {
            savedLayerBeforeSummon = .desktop
            isTemporarilySummoned = true
            store.layerMode = .floating
            panel.orderFrontRegardless()
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKey()
        } else {
            panel.orderOut(nil)
        }
        rebuildStatusMenu()
    }

    // MARK: - 桌面窗口初始化

    private func setupPanel() {
        let initialHeight = store.isCompact ? compactHeight : expandedHeight
        let initialOrigin = resolvedInitialOrigin(height: initialHeight)
        let rect = NSRect(origin: initialOrigin, size: NSSize(width: widgetWidth, height: initialHeight))

        panel = DesktopPanel(contentRect: rect)
        panel.delegate = self

        let rootView = WidgetRootView()
            .environmentObject(store)
        let hostingView = NSHostingView(rootView: rootView)
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor

        panel.contentView = hostingView
        panel.applyConfig(store: store)
    }

    private func resolvedInitialOrigin(height: CGFloat) -> NSPoint {
        if let x = store.windowX, let y = store.windowY {
            let point = NSPoint(x: x, y: y)
            let inAnyScreen = NSScreen.screens.contains { screen in
                screen.visibleFrame.insetBy(dx: -120, dy: -120).contains(point)
            }
            if inAnyScreen {
                return point
            }
        }
        return defaultTopRightOrigin(height: height)
    }

    private func defaultTopRightOrigin(height: CGFloat) -> NSPoint {
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let margin: CGFloat = 28
        return NSPoint(
            x: screenFrame.maxX - widgetWidth - margin,
            y: screenFrame.maxY - height - margin
        )
    }

    private func bindStoreCallbacks() {
        store.onWindowConfigChanged = { [weak self] in
            guard let self else { return }
            self.panel.applyConfig(store: self.store)
            self.rebuildStatusMenu()
        }

        store.onCompactModeChanged = { [weak self] isCompact in
            guard let self else { return }
            self.resizePanel(compact: isCompact)
            self.rebuildStatusMenu()
        }

        store.onStatusBarUpdate = { [weak self] in
            self?.updateStatusBarTitle()
        }
    }

    private func resizePanel(compact: Bool) {
        let targetHeight = compact ? compactHeight : expandedHeight
        var frame = panel.frame
        let topY = frame.maxY
        frame.size.height = targetHeight
        frame.size.width = widgetWidth
        frame.origin.y = topY - targetHeight

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.22
            ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            panel.animator().setFrame(frame, display: true)
        }
        store.updateWindowPosition(x: Double(frame.origin.x), y: Double(frame.origin.y))
    }

    // MARK: - NSWindowDelegate

    func windowDidMove(_ notification: Notification) {
        let origin = panel.frame.origin
        store.updateWindowPosition(x: Double(origin.x), y: Double(origin.y))
    }

    // MARK: - 顶部菜单栏控制

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateStatusBarTitle()
        rebuildStatusMenu()
    }

    private func updateStatusBarTitle() {
        guard let button = statusItem?.button else { return }
        let symbolName = store.isTimerRunning ? "timer" : "sparkles.rectangle.stack"
        button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "DeskFlow")
        button.imagePosition = .imageLeading

        if store.isTimerRunning {
            button.title = " \(store.formattedRemaining)"
            button.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        } else {
            button.title = ""
        }
    }

    private func rebuildStatusMenu() {
        let menu = NSMenu()

        let summonItem = NSMenuItem(
            title: "快速召唤 / 退回桌面 (⌥D)",
            action: #selector(toggleSummon),
            keyEquivalent: ""
        )
        summonItem.target = self
        menu.addItem(summonItem)

        let visibleItem = NSMenuItem(
            title: panel.isVisible ? "隐藏桌面插件" : "显示桌面插件",
            action: #selector(toggleVisibility),
            keyEquivalent: "h"
        )
        visibleItem.target = self
        menu.addItem(visibleItem)

        let compactItem = NSMenuItem(
            title: store.isCompact ? "展开完整面板" : "收起为迷你胶囊",
            action: #selector(toggleCompact),
            keyEquivalent: "m"
        )
        compactItem.target = self
        menu.addItem(compactItem)

        menu.addItem(.separator())

        // 8 套主题配色 + 每日自动换肤子菜单
        let themeMenu = NSMenu()
        let autoThemeItem = NSMenuItem(
            title: "✨ 每日自动主题（按节日与星期）",
            action: #selector(toggleAutoDailyTheme),
            keyEquivalent: ""
        )
        autoThemeItem.target = self
        autoThemeItem.state = store.autoDailyTheme ? .on : .off
        themeMenu.addItem(autoThemeItem)
        themeMenu.addItem(.separator())

        for theme in GlassTheme.allCases {
            let item = NSMenuItem(title: theme.rawValue, action: #selector(selectTheme(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = theme.rawValue
            item.state = (!store.autoDailyTheme && store.theme == theme) ? .on : .off
            themeMenu.addItem(item)
        }
        let themeRoot = NSMenuItem(title: "主题配色", action: nil, keyEquivalent: "")
        themeRoot.submenu = themeMenu
        menu.addItem(themeRoot)

        // 玻璃外观子菜单
        let appearanceMenu = NSMenu()
        for style in GlassAppearance.allCases {
            let item = NSMenuItem(title: style.rawValue, action: #selector(selectAppearance(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = style.rawValue
            item.state = store.appearance == style ? .on : .off
            appearanceMenu.addItem(item)
        }
        let appearanceRoot = NSMenuItem(title: "玻璃外观", action: nil, keyEquivalent: "")
        appearanceRoot.submenu = appearanceMenu
        menu.addItem(appearanceRoot)

        // 透明度子菜单
        let opacityMenu = NSMenu()
        let presets: [(String, Double)] = [
            ("轻盈通透 (84%)", 0.84),
            ("精致毛玻璃 (94%)", 0.94),
            ("清晰饱满 (100%)", 1.00)
        ]
        for (title, value) in presets {
            let item = NSMenuItem(title: title, action: #selector(selectOpacity(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = value
            item.state = abs(store.opacityLevel - value) < 0.03 ? .on : .off
            opacityMenu.addItem(item)
        }
        let opacityRoot = NSMenuItem(title: "窗口透明度", action: nil, keyEquivalent: "")
        opacityRoot.submenu = opacityMenu
        menu.addItem(opacityRoot)

        menu.addItem(.separator())

        let desktopItem = NSMenuItem(title: "贴在桌面（不遮挡窗口）", action: #selector(setDesktopLayer), keyEquivalent: "")
        desktopItem.target = self
        desktopItem.state = store.layerMode == .desktop ? .on : .off
        menu.addItem(desktopItem)

        let floatingItem = NSMenuItem(title: "悬浮置顶（始终最前）", action: #selector(setFloatingLayer), keyEquivalent: "")
        floatingItem.target = self
        floatingItem.state = store.layerMode == .floating ? .on : .off
        menu.addItem(floatingItem)

        let lockItem = NSMenuItem(
            title: store.isLocked ? "解锁窗口拖动" : "锁定窗口位置",
            action: #selector(toggleLock),
            keyEquivalent: ""
        )
        lockItem.target = self
        menu.addItem(lockItem)

        let resetPosItem = NSMenuItem(title: "移回桌面右上角", action: #selector(resetPosition), keyEquivalent: "")
        resetPosItem.target = self
        menu.addItem(resetPosItem)

        let launchAtLoginItem = NSMenuItem(
            title: "开机自动启动",
            action: #selector(toggleLaunchAtLogin),
            keyEquivalent: ""
        )
        launchAtLoginItem.target = self
        launchAtLoginItem.state = (SMAppService.mainApp.status == .enabled) ? .on : .off
        menu.addItem(launchAtLoginItem)

        // 数据备份子菜单
        let backupMenu = NSMenu()
        let exportItem = NSMenuItem(title: "导出数据备份…", action: #selector(exportDataBackup), keyEquivalent: "")
        exportItem.target = self
        backupMenu.addItem(exportItem)

        let importItem = NSMenuItem(title: "从备份文件恢复…", action: #selector(importDataBackup), keyEquivalent: "")
        importItem.target = self
        backupMenu.addItem(importItem)

        let backupRoot = NSMenuItem(title: "数据备份与恢复", action: nil, keyEquivalent: "")
        backupRoot.submenu = backupMenu
        menu.addItem(backupRoot)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "退出 DeskFlow", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    // MARK: - 菜单动作

    @objc private func toggleVisibility() {
        if panel.isVisible {
            panel.orderOut(nil)
        } else {
            panel.orderFrontRegardless()
        }
        rebuildStatusMenu()
    }

    @objc private func toggleCompact() {
        store.isCompact.toggle()
    }

    @objc private func toggleAutoDailyTheme() {
        store.autoDailyTheme.toggle()
    }

    @objc private func selectTheme(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String,
           let theme = GlassTheme(rawValue: raw) {
            store.selectManualTheme(theme)
        }
    }

    @objc private func setDesktopLayer() {
        store.layerMode = .desktop
    }

    @objc private func setFloatingLayer() {
        store.layerMode = .floating
        panel.orderFrontRegardless()
    }

    @objc private func toggleLock() {
        store.isLocked.toggle()
    }

    @objc private func selectAppearance(_ sender: NSMenuItem) {
        if let raw = sender.representedObject as? String,
           let style = GlassAppearance(rawValue: raw) {
            store.appearance = style
        }
    }

    @objc private func selectOpacity(_ sender: NSMenuItem) {
        if let val = sender.representedObject as? Double {
            store.opacityLevel = val
        }
    }

    @objc private func resetPosition() {
        let height = store.isCompact ? compactHeight : expandedHeight
        let origin = defaultTopRightOrigin(height: height)
        panel.setFrameOrigin(origin)
        store.updateWindowPosition(x: Double(origin.x), y: Double(origin.y))
        panel.orderFrontRegardless()
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            // 非 /Applications 路径或系统策略阻止时静默忽略，刷新菜单状态
        }
        rebuildStatusMenu()
    }

    @objc private func exportDataBackup() {
        NSApp.activate(ignoringOtherApps: true)
        let savePanel = NSSavePanel()
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd"
        savePanel.nameFieldStringValue = "DeskFlow-Backup-\(f.string(from: Date())).json"
        savePanel.allowedContentTypes = [.json]
        savePanel.canCreateDirectories = true

        if savePanel.runModal() == .OK, let url = savePanel.url {
            do {
                try store.exportBackup(to: url)
                showAlert(title: "备份导出成功", message: "已保存到：\n\(url.path)")
            } catch {
                showAlert(title: "导出失败", message: error.localizedDescription)
            }
        }
    }

    @objc private func importDataBackup() {
        NSApp.activate(ignoringOtherApps: true)
        let openPanel = NSOpenPanel()
        openPanel.allowedContentTypes = [.json]
        openPanel.allowsMultipleSelection = false

        if openPanel.runModal() == .OK, let url = openPanel.url {
            do {
                try store.importBackup(from: url)
                showAlert(title: "数据恢复成功", message: "所有待办、便签、常用片段、倒数日与习惯已恢复。")
            } catch {
                showAlert(title: "恢复失败", message: "文件格式无效：\(error.localizedDescription)")
            }
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.runModal()
    }

    @objc private func quitApp() {
        store.shutdownAudio()
        store.shutdownQuickActions()
        store.saveStateNow()
        NSApp.terminate(nil)
    }
}
