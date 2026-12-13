import Foundation
import IOKit.pwr_mgt

/// 原生 Mac 极客快捷控制（防休眠咖啡因模式 / 桌面图标显隐 / 系统深浅色切换）
@MainActor
final class MacQuickActions {
    private var sleepAssertionID: IOPMAssertionID = 0
    private(set) var isKeepAwakeEnabled: Bool = false

    func toggleKeepAwake() -> Bool {
        if isKeepAwakeEnabled {
            disableKeepAwake()
        } else {
            enableKeepAwake()
        }
        return isKeepAwakeEnabled
    }

    func disableKeepAwake() {
        if sleepAssertionID != 0 {
            IOPMAssertionRelease(sleepAssertionID)
            sleepAssertionID = 0
        }
        isKeepAwakeEnabled = false
    }

    private func enableKeepAwake() {
        var assertionID: IOPMAssertionID = 0
        let reason = "DeskFlow 咖啡因模式：保持屏幕唤醒" as CFString
        let result = IOPMAssertionCreateWithName(
            kIOPMAssertionTypeNoDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            reason,
            &assertionID
        )
        if result == kIOReturnSuccess {
            sleepAssertionID = assertionID
            isKeepAwakeEnabled = true
        }
    }

    /// 读取当前 Finder 是否隐藏了桌面图标
    func isDesktopIconsHidden() -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        task.arguments = ["read", "com.apple.finder", "CreateDesktop"]
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = Pipe()
        do {
            try task.run()
            task.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let out = String(data: data, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased() ?? ""
            return out == "0" || out == "false"
        } catch {
            return false
        }
    }

    /// 一键隐藏 / 显示桌面图标
    func toggleDesktopIcons() -> Bool {
        let currentlyHidden = isDesktopIconsHidden()
        let nextVisible = currentlyHidden ? "true" : "false"

        let writeTask = Process()
        writeTask.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        writeTask.arguments = ["write", "com.apple.finder", "CreateDesktop", "-bool", nextVisible]
        try? writeTask.run()
        writeTask.waitUntilExit()

        let killTask = Process()
        killTask.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        killTask.arguments = ["Finder"]
        try? killTask.run()

        return !currentlyHidden
    }

    /// 一键切换 macOS 系统深浅色模式
    func toggleSystemAppearance() {
        let script = """
        tell application "System Events"
            tell appearance preferences
                set dark mode to not dark mode
            end tell
        end tell
        """
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        task.arguments = ["-e", script]
        try? task.run()
    }
}
