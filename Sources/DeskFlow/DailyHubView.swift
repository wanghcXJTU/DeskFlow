import SwiftUI

/// 第四模块：日常中枢（系统状态 + 每日微习惯打卡 + 迷你月历 + 倒数日）
struct DailyHubView: View {
    @EnvironmentObject private var store: AppStore
    @State private var displayedMonth: Date = Date()
    @State private var isAddingCountdown = false
    @State private var newCountdownTitle = ""
    @State private var newCountdownDate = Date().addingTimeInterval(86400 * 7)
    @State private var isAddingHabit = false
    @State private var newHabitTitle = ""
    @State private var newHabitTarget = 3

    private let weekdays = ["一", "二", "三", "四", "五", "六", "日"]

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 10) {
                systemMetricsStrip
                quickSwitchesStrip
                habitsSection
                miniCalendarCard
                countdownSection
            }
            .padding(.bottom, 2)
        }
        .onAppear {
            store.refreshMetricsNow()
        }
    }

    // MARK: - 实时系统状态微卡片（CPU / 内存 / 电池 + 实时网速）

    private var systemMetricsStrip: some View {
        VStack(spacing: 6) {
            HStack(spacing: 7) {
                metricTile(
                    icon: "cpu",
                    label: "CPU",
                    value: "\(Int(store.metrics.cpuUsage * 100))%",
                    progress: store.metrics.cpuUsage,
                    color: store.theme.primaryAccent
                )

                metricTile(
                    icon: "memorychip",
                    label: "内存",
                    value: String(format: "%.1fG", store.metrics.memoryUsedGB),
                    progress: store.metrics.memoryUsage,
                    color: store.theme.secondaryAccent
                )

                if let battery = store.metrics.batteryLevel {
                    metricTile(
                        icon: store.metrics.isCharging ? "battery.100.bolt" : "battery.75",
                        label: store.metrics.isCharging ? "充电中" : "电量",
                        value: "\(battery)%",
                        progress: Double(battery) / 100.0,
                        color: battery <= 20 ? .red : .green
                    )
                }
            }

            // 实时上传/下载网速微条
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 10.5))
                        .foregroundStyle(store.theme.secondaryAccent)
                    Text("下载")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(formatSpeed(store.metrics.downloadBytesPerSec))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                }

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 10.5))
                        .foregroundStyle(store.theme.primaryAccent)
                    Text("上传")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(formatSpeed(store.metrics.uploadBytesPerSec))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private func formatSpeed(_ bytesPerSec: Double) -> String {
        if bytesPerSec >= 1_048_576 {
            return String(format: "%.1f MB/s", bytesPerSec / 1_048_576)
        } else if bytesPerSec >= 1024 {
            return String(format: "%.0f KB/s", bytesPerSec / 1024)
        } else {
            return String(format: "%.0f B/s", max(0, bytesPerSec))
        }
    }

    private func metricTile(icon: String, label: String, value: String, progress: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(color)
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Text(value)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule()
                        .fill(color.opacity(0.85))
                        .frame(width: max(4, geo.size.width * min(1, max(0, progress))))
                        .animation(.easeOut(duration: 0.35), value: progress)
                }
            }
            .frame(height: 3.5)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5)
        )
    }

    // MARK: - Mac 极客快捷开关（防休眠 / 隐藏桌面图标 / 切系统深浅色）

    private var quickSwitchesStrip: some View {
        HStack(spacing: 7) {
            quickSwitchPill(
                icon: store.isKeepAwake ? "cup.and.saucer.fill" : "cup.and.saucer",
                title: store.isKeepAwake ? "防休眠中" : "防休眠",
                isActive: store.isKeepAwake,
                activeColor: .orange,
                helpText: "开启后防止 Mac 屏幕休眠锁屏（咖啡因模式）"
            ) {
                store.toggleKeepAwake()
            }

            quickSwitchPill(
                icon: store.isDesktopHidden ? "eye.slash.fill" : "desktopcomputer",
                title: store.isDesktopHidden ? "图标已隐" : "清桌面",
                isActive: store.isDesktopHidden,
                activeColor: store.theme.primaryAccent,
                helpText: "一键隐藏或恢复 Mac 桌面上的所有图标"
            ) {
                store.toggleDesktopIcons()
            }

            quickSwitchPill(
                icon: "circle.lefthalf.filled",
                title: "切深浅色",
                isActive: false,
                activeColor: store.theme.secondaryAccent,
                helpText: "一键切换 macOS 系统深色/浅色外观"
            ) {
                store.toggleSystemAppearance()
            }
        }
    }

    private func quickSwitchPill(
        icon: String,
        title: String,
        isActive: Bool,
        activeColor: Color,
        helpText: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(isActive ? activeColor : .secondary)
                Text(title)
                    .font(.system(size: 11, weight: isActive ? .semibold : .medium))
                    .foregroundStyle(isActive ? .primary : .secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7.5)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(isActive ? activeColor.opacity(0.18) : Color.primary.opacity(0.055))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(isActive ? activeColor.opacity(0.45) : Color.white.opacity(0.1), lineWidth: 0.6)
            )
        }
        .buttonStyle(.plain)
        .help(helpText)
    }

    // MARK: - 每日微习惯打卡卡片

    private var habitsSection: some View {
        VStack(spacing: 7) {
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "drop.circle.fill")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(store.theme.secondaryAccent)
                    Text("每日微习惯")
                        .font(.system(size: 12, weight: .semibold))
                }

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                        isAddingHabit.toggle()
                    }
                } label: {
                    Image(systemName: isAddingHabit ? "xmark" : "plus")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                        .background(Color.primary.opacity(0.07), in: Circle())
                }
                .buttonStyle(.plain)
                .help(isAddingHabit ? "取消" : "添加微习惯")
            }

            if isAddingHabit {
                HStack(spacing: 6) {
                    TextField("习惯名（如：阅读/背单词）", text: $newHabitTitle)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))

                    Stepper("\(newHabitTarget)次", value: $newHabitTarget, in: 1...20)
                        .font(.system(size: 11, weight: .medium))
                        .controlSize(.small)

                    Button("添加") {
                        store.addHabit(title: newHabitTitle, targetCount: newHabitTarget)
                        newHabitTitle = ""
                        newHabitTarget = 3
                        isAddingHabit = false
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(store.theme.gradient, in: Capsule())
                    .disabled(newHabitTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .transition(.opacity)
            }

            VStack(spacing: 5) {
                ForEach(store.habits) { habit in
                    HabitRowView(habit: habit)
                }
            }
        }
        .padding(11)
        .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6)
        )
    }

    // MARK: - 迷你月历卡片

    private var miniCalendarCard: some View {
        VStack(spacing: 7) {
            HStack {
                Text(monthTitle(displayedMonth))
                    .font(.system(size: 12.5, weight: .semibold))

                Spacer()

                Button {
                    shiftMonth(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 10, weight: .semibold))
                        .frame(width: 20, height: 20)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)

                Button {
                    displayedMonth = Date()
                } label: {
                    Text("今")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(store.theme.primaryAccent)
                        .frame(width: 20, height: 20)
                        .background(store.theme.primaryAccent.opacity(0.14), in: Circle())
                }
                .buttonStyle(.plain)
                .help("回到本月")

                Button {
                    shiftMonth(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .frame(width: 20, height: 20)
                        .background(Color.primary.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
            }

            // 星期表头
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 3) {
                ForEach(weekdays, id: \.self) { wd in
                    Text(wd)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(height: 16)
                }

                ForEach(calendarDays(for: displayedMonth), id: \.id) { cell in
                    if let day = cell.day {
                        Text("\(day)")
                            .font(.system(size: 11, weight: cell.isToday ? .bold : .medium, design: .rounded))
                            .foregroundStyle(cell.isToday ? .white : .primary)
                            .frame(width: 24, height: 22)
                            .background {
                                if cell.isToday {
                                    Circle().fill(store.theme.gradient)
                                }
                            }
                    } else {
                        Color.clear.frame(height: 22)
                    }
                }
            }
        }
        .padding(11)
        .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6)
        )
    }

    // MARK: - 倒数日卡片

    private var countdownSection: some View {
        VStack(spacing: 7) {
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(store.theme.primaryAccent)
                    Text("倒数日")
                        .font(.system(size: 12, weight: .semibold))
                }

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                        isAddingCountdown.toggle()
                    }
                } label: {
                    Image(systemName: isAddingCountdown ? "xmark" : "plus")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                        .background(Color.primary.opacity(0.07), in: Circle())
                }
                .buttonStyle(.plain)
                .help(isAddingCountdown ? "取消" : "添加倒数日")
            }

            if isAddingCountdown {
                VStack(spacing: 7) {
                    TextField("事件名称（如：发薪日 / 旅行）", text: $newCountdownTitle)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 9))

                    HStack {
                        DatePicker("", selection: $newCountdownDate, displayedComponents: .date)
                            .labelsHidden()
                            .datePickerStyle(.compact)
                            .controlSize(.small)

                        Spacer()

                        Button("添加") {
                            store.addCountdown(title: newCountdownTitle, targetDate: newCountdownDate)
                            newCountdownTitle = ""
                            isAddingCountdown = false
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(store.theme.gradient, in: Capsule())
                        .disabled(newCountdownTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                .padding(9)
                .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
                .transition(.opacity)
            }

            ForEach(store.countdowns) { item in
                CountdownRowView(item: item)
            }
        }
        .padding(11)
        .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6)
        )
    }

    // MARK: - 日历辅助计算

    private struct CalendarCell: Identifiable {
        let id: Int
        let day: Int?
        let isToday: Bool
    }

    private func shiftMonth(by value: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = next
        }
    }

    private func monthTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年 M月"
        return f.string(from: date)
    }

    private func calendarDays(for date: Date) -> [CalendarCell] {
        var cal = Calendar.current
        cal.firstWeekday = 2 // 周一开始
        guard let monthInterval = cal.dateInterval(of: .month, for: date),
              let dayRange = cal.range(of: .day, in: .month, for: date) else {
            return []
        }

        let firstWeekday = cal.component(.weekday, from: monthInterval.start)
        let leadingEmpty = (firstWeekday + 5) % 7
        var cells: [CalendarCell] = []
        var idx = 0

        for _ in 0..<leadingEmpty {
            cells.append(CalendarCell(id: idx, day: nil, isToday: false))
            idx += 1
        }

        let todayComps = cal.dateComponents([.year, .month, .day], from: store.now)
        let dispComps = cal.dateComponents([.year, .month], from: date)
        let isSameMonth = (todayComps.year == dispComps.year && todayComps.month == dispComps.month)

        for d in dayRange {
            cells.append(CalendarCell(id: idx, day: d, isToday: isSameMonth && todayComps.day == d))
            idx += 1
        }
        return cells
    }
}

private struct CountdownRowView: View {
    @EnvironmentObject private var store: AppStore
    let item: CountdownItem
    @State private var isHovering = false

    var body: some View {
        let days = store.daysRemaining(to: item.targetDate)
        HStack(spacing: 8) {
            Image(systemName: item.icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(store.theme.primaryAccent)
                .frame(width: 24, height: 24)
                .background(store.theme.primaryAccent.opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .font(.system(size: 12.5, weight: .medium))
                    .lineLimit(1)
                Text(shortDate(item.targetDate))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isHovering {
                Button {
                    store.deleteCountdown(item.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("删除倒数日")
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    if days > 0 {
                        Text("\(days)")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(store.theme.primaryAccent)
                        Text("天")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(.secondary)
                    } else if days == 0 {
                        Text("今天")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(store.theme.gradient, in: Capsule())
                    } else {
                        Text("已过 \(-days) 天")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.primary.opacity(isHovering ? 0.08 : 0.04), in: RoundedRectangle(cornerRadius: 10))
        .onHover { isHovering = $0 }
    }

    private func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy.MM.dd"
        return f.string(from: date)
    }
}

private struct HabitRowView: View {
    @EnvironmentObject private var store: AppStore
    let habit: HabitItem
    @State private var isHovering = false

    private var progress: Double {
        guard habit.targetCount > 0 else { return 0 }
        return min(1.0, Double(habit.currentCount) / Double(habit.targetCount))
    }

    private var isDone: Bool {
        habit.currentCount >= habit.targetCount
    }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isDone ? "checkmark.circle.fill" : habit.icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isDone ? .green : store.theme.secondaryAccent)
                .frame(width: 22, height: 22)
                .background((isDone ? Color.green : store.theme.secondaryAccent).opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(habit.title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(isDone ? .secondary : .primary)
                    Spacer()
                    Text("\(habit.currentCount)/\(habit.targetCount) \(habit.unit)")
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(isDone ? .green : .secondary)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.primary.opacity(0.08))
                        Capsule()
                            .fill(isDone ? AnyShapeStyle(Color.green.opacity(0.85)) : AnyShapeStyle(store.theme.gradient))
                            .frame(width: max(progress > 0 ? 5 : 0, geo.size.width * progress))
                            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: progress)
                    }
                }
                .frame(height: 3.5)
            }

            if isHovering {
                Button {
                    store.deleteHabit(habit.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("删除习惯")
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.primary.opacity(isHovering ? 0.085 : 0.04), in: RoundedRectangle(cornerRadius: 10))
        .contentShape(Rectangle())
        .onTapGesture {
            store.incrementHabit(habit.id)
        }
        .onHover { isHovering = $0 }
        .help("点击打卡 +1（达标后再点可重置）")
    }
}
