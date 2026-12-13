import AppKit
import SwiftUI

/// 原生 macOS 实时毛玻璃材质视图
struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    var blendingMode: NSVisualEffectView.BlendingMode = .behindWindow
    var state: NSVisualEffectView.State = .active
    var cornerRadius: CGFloat = 24

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = state
        view.wantsLayer = true
        view.layer?.cornerRadius = cornerRadius
        view.layer?.masksToBounds = true
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.state = state
        nsView.layer?.cornerRadius = cornerRadius
    }
}

/// 可贴桌面 / 可悬浮的无边框原生面板（支持单击即响应 + 键盘输入）
final class DesktopPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        acceptsMouseMovedEvents = true
        ignoresMouseEvents = false
        isMovableByWindowBackground = true
    }

    /// 首次左键点击即刻激活窗口焦点，保证按钮和输入框单击即可响应
    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown {
            if !NSApp.isActive {
                NSApp.activate(ignoringOtherApps: true)
            }
            if !isKeyWindow {
                makeKey()
            }
        }
        super.sendEvent(event)
    }

    func applyConfig(store: AppStore) {
        isMovableByWindowBackground = !store.isLocked
        alphaValue = CGFloat(store.opacityLevel)

        switch store.appearance {
        case .system:
            // 圣诞、赛博霓虹、星夜曜黑默认启用通透深色玻璃，让光影特效立体出彩
            appearance = store.theme.prefersDarkGlass ? NSAppearance(named: .vibrantDark) : nil
        case .light:
            appearance = NSAppearance(named: .vibrantLight)
        case .dark:
            appearance = NSAppearance(named: .vibrantDark)
        }

        switch store.layerMode {
        case .desktop:
            // 位于桌面图标层之上、普通应用窗口之下：不遮挡日常工作，且 100% 可点击交互
            let desktopInteractiveLevel = Int(CGWindowLevelForKey(.desktopIconWindow)) + 1
            level = NSWindow.Level(rawValue: desktopInteractiveLevel)
            collectionBehavior = [.canJoinAllSpaces, .ignoresCycle]
        case .floating:
            level = .floating
            collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        }
    }
}
