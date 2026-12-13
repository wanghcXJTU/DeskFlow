import SwiftUI

struct WidgetRootView: View {
    @EnvironmentObject private var store: AppStore
    @Namespace private var tabNamespace
    @State private var themeToast: String? = nil
    @State private var showWeatherPopover: Bool = false
    @State private var cityDraft: String = ""

    var body: some View {
        ZStack {
            // 原生实时高斯模糊毛玻璃底层
            VisualEffectBlur(
                material: .hudWindow,
                blendingMode: .behindWindow,
                state: .active,
                cornerRadius: 24
            )

            // 主题氛围光晕层 + 多主题专属动态特效
            if !store.theme.isChristmas {
                ambientGlowLayer
                    .allowsHitTesting(false)
            }
            if !store.isCompact {
                ThemeAmbientEffectsView(theme: store.theme)
                    .transition(.opacity)
            }

            // 玻璃表面通透质感渐变
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.16),
                            Color.white.opacity(0.03),
                            Color.black.opacity(0.06)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .allowsHitTesting(false)

            // 玻璃折射高光描边
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: store.theme.isChristmas
                            ? [
                                Color(red: 1.0, green: 0.88, blue: 0.62).opacity(0.55),
                                store.theme.primaryAccent.opacity(0.38),
                                Color.white.opacity(0.18)
                            ]
                            : [
                                Color.white.opacity(0.52),
                                store.theme.primaryAccent.opacity(0.28),
                                Color.white.opacity(0.08)
                            ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: store.theme.isChristmas ? 1.05 : 0.9
                )
                .allowsHitTesting(false)

            // 主内容区
            if store.isCompact {
                compactBar
                    .transition(.opacity)
            } else {
                expandedContent
                    .transition(.opacity)
            }

            // 切换主题时的轻盈气泡提示
            if let toast = themeToast, !store.isCompact {
                VStack {
                    Text("主题：\(toast)")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(store.theme.gradient, in: Capsule())
                        .shadow(color: store.theme.primaryAccent.opacity(0.35), radius: 8, y: 3)
                        .padding(.top, 52)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    // MARK: - 氛围光晕层

    private var ambientGlowLayer: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            store.theme.primaryAccent.opacity(store.theme.glowOpacity),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 8,
                        endRadius: 150
                    )
                )
                .frame(width: 260, height: 260)
                .offset(x: -105, y: -155)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            store.theme.secondaryAccent.opacity(store.theme.glowOpacity * 0.9),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 8,
                        endRadius: 140
                    )
                )
                .frame(width: 240, height: 240)
                .offset(x: 115, y: 175)

            if store.theme.isChristmas {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                store.theme.warmGoldAccent.opacity(0.18),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 6,
                            endRadius: 120
                        )
                    )
                    .frame(width: 220, height: 220)
                    .offset(x: 105, y: -155)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: store.theme)
    }

    // MARK: - 迷你胶囊模式

    private var compactBar: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(store.theme.gradient)
                .frame(width: 8, height: 8)

            Text(formattedTime(store.now))
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .monospacedDigit()

            Divider()
                .frame(height: 16)
                .opacity(0.35)

            Button {
                store.toggleTimer()
            } label: {
                HStack(spacing: 5) {
                    Circle()
                        .fill(store.isTimerRunning ? store.pomodoroPhase.accentColor : Color.secondary.opacity(0.45))
                        .frame(width: 7, height: 7)
                    Text(store.formattedRemaining)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .monospacedDigit()
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(Color.primary.opacity(0.08), in: Capsule())
            }
            .buttonStyle(.plain)
            .help(store.isTimerRunning ? "点击暂停专注" : "点击开始专注")

            Button {
                store.activeTab = .todos
                store.isCompact = false
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 11, weight: .semibold))
                    Text("\(store.pendingTodoCount)")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.primary.opacity(0.06), in: Capsule())
            }
            .buttonStyle(.plain)
            .help("展开查看待办")

            Spacer(minLength: 0)

            GlassIconButton(
                icon: "chevron.down",
                isActive: false,
                helpText: "展开面板"
            ) {
                store.isCompact = false
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - 完整面板模式

    private var expandedContent: some View {
        VStack(spacing: 12) {
            headerBar
            segmentedTabBar

            Group {
                switch store.activeTab {
                case .todos:
                    TodosView()
                case .pomodoro:
                    PomodoroView()
                case .notes:
                    NotesView()
                case .clipboard:
                    ClipboardView()
                case .hub:
                    DailyHubView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .padding(.top, store.theme.isChristmas ? 22 : 16)
    }

    private var headerBar: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Text(formattedTime(store.now))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .monospacedDigit()

                    Text(store.theme.isChristmas ? store.christmasBadgeText : store.greetingText)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(store.theme.primaryAccent)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(store.theme.primaryAccent.opacity(0.14), in: Capsule())
                }

                HStack(spacing: 6) {
                    Text(formattedChineseDate(store.now))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)

                    Button {
                        cityDraft = store.weatherCity
                        showWeatherPopover.toggle()
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: store.weather?.symbolName ?? "cloud.sun")
                                .font(.system(size: 10, weight: .semibold))
                                .symbolRenderingMode(.multicolor)
                            Text(store.weather.map { "\($0.tempC)°" } ?? "天气")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .monospacedDigit()
                        }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1.5)
                        .background(Color.primary.opacity(0.06), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .help(store.weather.map { "\($0.city) · \($0.condition) \($0.tempC)°C（点击设置城市或刷新）" } ?? "点击设置天气城市")
                    .popover(isPresented: $showWeatherPopover, arrowEdge: .bottom) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(store.weather.map { "\($0.city) · \($0.condition) \($0.tempC)°C" } ?? "实时天气设置")
                                    .font(.system(size: 12, weight: .semibold))
                                Spacer()
                                Button {
                                    store.refreshWeatherNow()
                                } label: {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 11, weight: .semibold))
                                }
                                .buttonStyle(.plain)
                                .help("立即刷新")
                            }

                            TextField("输入城市（如 北京 / 西安，留空自动定位）", text: $cityDraft)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(size: 12))
                                .frame(width: 220)
                                .onSubmit {
                                    store.setWeatherCity(cityDraft)
                                    showWeatherPopover = false
                                }

                            HStack {
                                Button("自动定位") {
                                    cityDraft = ""
                                    store.setWeatherCity("")
                                    showWeatherPopover = false
                                }
                                .font(.system(size: 11))
                                .buttonStyle(.plain)
                                .foregroundStyle(.secondary)

                                Spacer()

                                Button("保存") {
                                    store.setWeatherCity(cityDraft)
                                    showWeatherPopover = false
                                }
                                .font(.system(size: 11.5, weight: .semibold))
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                            }
                        }
                        .padding(12)
                    }
                }
            }

            Spacer(minLength: 4)

            HStack(spacing: 5) {
                // 主题一键切换按钮
                Button {
                    store.cycleTheme()
                    showThemeToast(store.theme.rawValue)
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.primary.opacity(0.06))
                            .frame(width: 26, height: 26)
                        Circle()
                            .fill(store.theme.gradient)
                            .frame(width: 12, height: 12)
                            .overlay(Circle().strokeBorder(Color.white.opacity(0.65), lineWidth: 1))
                    }
                }
                .buttonStyle(.plain)
                .help("切换主题（当前：\(store.theme.rawValue)\(store.autoDailyTheme ? " · 每日自动" : "")）")

                GlassIconButton(
                    icon: store.layerMode == .floating ? "pin.fill" : "pin",
                    isActive: store.layerMode == .floating,
                    activeColor: store.theme.primaryAccent,
                    helpText: store.layerMode == .floating ? "当前悬浮置顶（点击切回贴桌面）" : "当前贴在桌面（点击切换悬浮置顶）"
                ) {
                    store.layerMode = (store.layerMode == .desktop) ? .floating : .desktop
                }

                GlassIconButton(
                    icon: store.isLocked ? "lock.fill" : "lock.open",
                    isActive: store.isLocked,
                    activeColor: store.theme.secondaryAccent,
                    helpText: store.isLocked ? "位置已锁定（点击解锁拖动）" : "锁定窗口位置（防误拖）"
                ) {
                    store.isLocked.toggle()
                }

                GlassIconButton(
                    icon: "chevron.up",
                    isActive: false,
                    helpText: "收起为迷你胶囊"
                ) {
                    store.isCompact = true
                }
            }
        }
    }

    private var segmentedTabBar: some View {
        HStack(spacing: 3) {
            ForEach(WidgetTab.allCases) { tab in
                let isSelected = store.activeTab == tab
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        store.activeTab = tab
                    }
                    if tab == .hub {
                        store.refreshMetricsNow()
                    }
                } label: {
                    HStack(spacing: 3.5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(isSelected ? store.theme.primaryAccent : .secondary)

                        Text(tab.rawValue)
                            .font(.system(size: 11.5, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)

                        if tab == .todos && store.pendingTodoCount > 0 {
                            Text("\(store.pendingTodoCount)")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(
                                    (isSelected ? store.theme.primaryAccent.opacity(0.22) : Color.primary.opacity(0.08)),
                                    in: Capsule()
                                )
                        }

                        if tab == .pomodoro && (store.isTimerRunning || store.ambientSound != .off) {
                            Circle()
                                .fill(store.isTimerRunning ? store.pomodoroPhase.accentColor : store.theme.secondaryAccent)
                                .frame(width: 5, height: 5)
                        }
                    }
                    .foregroundStyle(isSelected ? .primary : .secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.primary.opacity(0.11))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(
                                            LinearGradient(
                                                colors: [
                                                    Color.white.opacity(0.32),
                                                    store.theme.primaryAccent.opacity(0.25)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 0.7
                                        )
                                )
                                .matchedGeometryEffect(id: "ActiveTabBg", in: tabNamespace)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private func showThemeToast(_ name: String) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
            themeToast = name
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            if themeToast == name {
                withAnimation(.easeOut(duration: 0.25)) {
                    themeToast = nil
                }
            }
        }
    }

    private func formattedTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    private func formattedChineseDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 · EEEE"
        return f.string(from: date)
    }
}

/// 精致的毛玻璃小图标按钮
struct GlassIconButton: View {
    let icon: String
    var isActive: Bool = false
    var activeColor: Color = .accentColor
    var helpText: String = ""
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundStyle(isActive ? activeColor : (isHovering ? .primary : .secondary))
                .frame(width: 26, height: 26)
                .background(
                    Circle()
                        .fill(
                            isActive
                                ? activeColor.opacity(0.16)
                                : (isHovering ? Color.primary.opacity(0.11) : Color.primary.opacity(0.055))
                        )
                )
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(helpText)
    }
}
