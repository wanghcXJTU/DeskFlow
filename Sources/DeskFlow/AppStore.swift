import AppKit
import Combine
import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    static let shared = AppStore()

    // MARK: - 视图与窗口偏好
    @Published var activeTab: WidgetTab = .todos { didSet { scheduleSave() } }
    @Published var theme: GlassTheme = .christmas {
        didSet {
            onWindowConfigChanged?()
            scheduleSave()
        }
    }
    @Published var autoDailyTheme: Bool = true {
        didSet {
            if autoDailyTheme {
                applyDailyRecommendedTheme()
            }
            onWindowConfigChanged?()
            scheduleSave()
        }
    }
    @Published var layerMode: WindowLayerMode = .desktop {
        didSet {
            onWindowConfigChanged?()
            scheduleSave()
        }
    }
    @Published var appearance: GlassAppearance = .system {
        didSet {
            onWindowConfigChanged?()
            scheduleSave()
        }
    }
    @Published var opacityLevel: Double = 0.94 {
        didSet {
            onWindowConfigChanged?()
            scheduleSave()
        }
    }
    @Published var isLocked: Bool = false {
        didSet {
            onWindowConfigChanged?()
            scheduleSave()
        }
    }
    @Published var isCompact: Bool = false {
        didSet {
            onCompactModeChanged?(isCompact)
            scheduleSave()
        }
    }

    // MARK: - 待办数据
    @Published var todos: [TodoItem] = [] { didSet { scheduleSave() } }

    // MARK: - 便签数据
    @Published var notes: [NoteItem] = [] { didSet { scheduleSave() } }
    @Published var selectedNoteId: UUID? { didSet { scheduleSave() } }

    // MARK: - 倒数日与微习惯数据
    @Published var countdowns: [CountdownItem] = [] { didSet { scheduleSave() } }
    @Published var habits: [HabitItem] = [] { didSet { scheduleSave() } }

    // MARK: - 剪贴板历史与常用片段
    @Published var clipboardHistory: [ClipboardEntry] = [] { didSet { scheduleSave() } }
    @Published var snippets: [TextSnippet] = [] { didSet { scheduleSave() } }
    @Published var isClipboardPaused: Bool = false { didSet { scheduleSave() } }

    // MARK: - 番茄钟与白噪音状态
    @Published var pomodoroPhase: PomodoroPhase = .focus
    @Published var phaseTotalSeconds: Int = 25 * 60
    @Published var remainingSeconds: Int = 25 * 60
    @Published var isTimerRunning: Bool = false
    @Published var todayFocusCount: Int = 0 { didSet { scheduleSave() } }
    @Published var todayFocusMinutes: Int = 0 { didSet { scheduleSave() } }
    @Published var lastFinishedMessage: String? = nil
    @Published var ambientSound: AmbientSoundKind = .off {
        didSet { soundEngine.update(kind: ambientSound, volume: ambientVolume) }
    }
    @Published var ambientVolume: Double = 0.26 {
        didSet { soundEngine.update(kind: ambientSound, volume: ambientVolume) }
    }

    // MARK: - 实时时钟、天气、极客开关与系统指标
    @Published var now: Date = Date()
    @Published var metrics: SystemMetrics = SystemMetrics()
    @Published var weather: WeatherSnapshot? = nil
    @Published var weatherCity: String = "" { didSet { scheduleSave() } }
    @Published var focusedTodoId: UUID? = nil
    @Published var isKeepAwake: Bool = false
    @Published var isDesktopHidden: Bool = false

    // 窗口位置
    var windowX: Double?
    var windowY: Double?

    // 窗口联动回调
    var onWindowConfigChanged: (() -> Void)?
    var onCompactModeChanged: ((Bool) -> Void)?
    var onStatusBarUpdate: (() -> Void)?

    private let soundEngine = AmbientSoundEngine()
    private let systemMonitor = SystemMonitor()
    private let weatherService = WeatherService()
    private let quickActions = MacQuickActions()
    private var clockTimer: Timer?
    private var metricsTimer: Timer?
    private var weatherTimer: Timer?
    private var pomodoroTimer: Timer?
    private var clipboardTimer: Timer?
    private var lastPasteboardChangeCount: Int = NSPasteboard.general.changeCount
    private var saveWorkItem: DispatchWorkItem?
    private var statsDateString: String = AppStore.currentDateKey()

    private init() {
        loadState()
        if autoDailyTheme {
            theme = GlassTheme.recommended(for: Date())
        }
        metrics = systemMonitor.sample()
        isDesktopHidden = quickActions.isDesktopIconsHidden()
        startClock()
        startMetricsPolling()
        startClipboardMonitoring()
        startWeatherPolling()
    }

    // MARK: - 计算属性

    var pendingTodoCount: Int {
        todos.filter { !$0.isCompleted }.count
    }

    var completedTodoCount: Int {
        todos.filter { $0.isCompleted }.count
    }

    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: now)
        switch hour {
        case 5..<11: return "早安"
        case 11..<14: return "午安"
        case 14..<18: return "下午好"
        case 18..<23: return "晚上好"
        default: return "夜深了"
        }
    }

    var christmasBadgeText: String {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day], from: now)
        guard let year = comps.year, let month = comps.month, let day = comps.day else {
            return "🎄 冬日圣诞"
        }
        if month == 12 && day == 24 { return "🎄 平安夜快乐" }
        if month == 12 && day == 25 { return "🎄 圣诞快乐" }
        if let xmas = cal.date(from: DateComponents(year: year, month: 12, day: 25)) {
            let diff = daysRemaining(to: xmas)
            if diff > 0 && diff <= 60 {
                return "❄️ 圣诞倒数 \(diff) 天"
            }
        }
        return "🎄 冬日圣诞"
    }

    var pomodoroProgress: Double {
        guard phaseTotalSeconds > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(phaseTotalSeconds))
    }

    var formattedRemaining: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var currentNote: NoteItem? {
        if let id = selectedNoteId, let note = notes.first(where: { $0.id == id }) {
            return note
        }
        return notes.first
    }

    var currentNoteBinding: Binding<String> {
        Binding(
            get: { [weak self] in
                guard let self else { return "" }
                return self.currentNote?.content ?? ""
            },
            set: { [weak self] newValue in
                guard let self else { return }
                if let id = self.selectedNoteId,
                   let idx = self.notes.firstIndex(where: { $0.id == id }) {
                    self.notes[idx].content = newValue
                    self.notes[idx].updatedAt = Date()
                } else if !self.notes.isEmpty {
                    self.notes[0].content = newValue
                    self.notes[0].updatedAt = Date()
                    self.selectedNoteId = self.notes[0].id
                }
            }
        )
    }

    // MARK: - 主题切换

    func cycleTheme() {
        autoDailyTheme = false
        withAnimation(.easeInOut(duration: 0.35)) {
            theme = theme.next()
        }
    }

    func selectManualTheme(_ newTheme: GlassTheme) {
        autoDailyTheme = false
        withAnimation(.easeInOut(duration: 0.35)) {
            theme = newTheme
        }
    }

    func applyDailyRecommendedTheme() {
        let recommended = GlassTheme.recommended(for: now)
        if theme != recommended {
            withAnimation(.easeInOut(duration: 0.45)) {
                theme = recommended
            }
        }
    }

    // MARK: - 每日微习惯打卡

    func incrementHabit(_ id: UUID) {
        guard let idx = habits.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
            if habits[idx].currentCount >= habits[idx].targetCount {
                habits[idx].currentCount = 0
            } else {
                habits[idx].currentCount += 1
            }
        }
    }

    func addHabit(title: String, targetCount: Int = 1, unit: String = "次", icon: String = "checkmark.seal.fill") {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let item = HabitItem(title: trimmed, icon: icon, unit: unit, targetCount: max(1, targetCount))
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            habits.append(item)
        }
    }

    func deleteHabit(_ id: UUID) {
        withAnimation(.easeOut(duration: 0.18)) {
            habits.removeAll { $0.id == id }
        }
    }

    // MARK: - 实时天气刷新

    func setWeatherCity(_ city: String) {
        weatherCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        refreshWeatherNow()
    }

    func refreshWeatherNow() {
        let city = weatherCity
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let snapshot = await self.weatherService.fetchCurrentWeather(customCity: city) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    self.weather = snapshot
                }
            }
        }
    }

    private func startWeatherPolling() {
        refreshWeatherNow()
        weatherTimer?.invalidate()
        weatherTimer = Timer.scheduledTimer(withTimeInterval: 1800.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshWeatherNow()
            }
        }
        if let timer = weatherTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    // MARK: - 待办操作

    func addTodo(title: String, priority: TodoPriority = .normal) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let item = TodoItem(title: trimmed, priority: priority)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            todos.insert(item, at: 0)
        }
    }

    func toggleTodo(_ id: UUID) {
        guard let idx = todos.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
            todos[idx].isCompleted.toggle()
        }
    }

    func cyclePriority(_ id: UUID) {
        guard let idx = todos.firstIndex(where: { $0.id == id }) else { return }
        todos[idx].priority = todos[idx].priority.next()
    }

    func updateTodoTitle(_ id: UUID, title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = todos.firstIndex(where: { $0.id == id }) else { return }
        todos[idx].title = trimmed
    }

    func focusTodoInPomodoro(_ id: UUID) {
        focusedTodoId = id
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            activeTab = .pomodoro
        }
    }

    var focusedTodo: TodoItem? {
        guard let id = focusedTodoId else { return nil }
        return todos.first(where: { $0.id == id })
    }

    func deleteTodo(_ id: UUID) {
        if focusedTodoId == id { focusedTodoId = nil }
        withAnimation(.easeOut(duration: 0.2)) {
            todos.removeAll { $0.id == id }
        }
    }

    func clearCompletedTodos() {
        withAnimation(.easeOut(duration: 0.2)) {
            todos.removeAll { $0.isCompleted }
        }
    }

    // MARK: - 便签操作

    func addNote() {
        let index = notes.count + 1
        let colors = NoteColorTag.allCases
        let tag = colors[notes.count % colors.count]
        let note = NoteItem(title: "便签 \(index)", content: "", colorTag: tag)
        notes.append(note)
        selectedNoteId = note.id
    }

    func deleteCurrentNote() {
        guard notes.count > 1, let id = selectedNoteId else { return }
        notes.removeAll { $0.id == id }
        selectedNoteId = notes.first?.id
    }

    func renameCurrentNote(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let id = selectedNoteId ?? notes.first?.id,
              let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[idx].title = trimmed
    }

    func cycleCurrentNoteColor() {
        guard let id = selectedNoteId ?? notes.first?.id,
              let idx = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[idx].colorTag = notes[idx].colorTag.next()
    }

    func appendToCurrentNote(_ snippet: String) {
        let current = currentNoteBinding.wrappedValue
        let prefix = (current.isEmpty || current.hasSuffix("\n")) ? "" : "\n"
        currentNoteBinding.wrappedValue = current + prefix + snippet
    }

    func copyCurrentNote() {
        let text = currentNoteBinding.wrappedValue
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    // MARK: - 倒数日操作

    func addCountdown(title: String, targetDate: Date, icon: String = "star.fill") {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let item = CountdownItem(title: trimmed, targetDate: targetDate, icon: icon)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            countdowns.append(item)
            countdowns.sort { $0.targetDate < $1.targetDate }
        }
    }

    func deleteCountdown(_ id: UUID) {
        withAnimation(.easeOut(duration: 0.2)) {
            countdowns.removeAll { $0.id == id }
        }
    }

    func daysRemaining(to date: Date) -> Int {
        let cal = Calendar.current
        let startToday = cal.startOfDay(for: now)
        let startTarget = cal.startOfDay(for: date)
        return cal.dateComponents([.day], from: startToday, to: startTarget).day ?? 0
    }

    // MARK: - 剪贴板与常用片段操作

    func copyTextToPasteboard(_ text: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
        // 同步记录当前 changeCount，避免内部复制触发重复插入
        lastPasteboardChangeCount = pb.changeCount
    }

    func deleteClipboardEntry(_ id: UUID) {
        withAnimation(.easeOut(duration: 0.18)) {
            clipboardHistory.removeAll { $0.id == id }
        }
    }

    func clearClipboardHistory() {
        withAnimation(.easeOut(duration: 0.2)) {
            clipboardHistory.removeAll()
        }
    }

    func pinHistoryToSnippet(_ entry: ClipboardEntry) {
        let firstLine = entry.content
            .components(separatedBy: .newlines)
            .first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "常用片段"
        let title = String(firstLine.prefix(14))
        addSnippet(title: title.isEmpty ? "常用片段" : title, content: entry.content)
    }

    func addSnippet(title: String, content: String) {
        let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedContent.isEmpty else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalTitle = trimmedTitle.isEmpty ? String(trimmedContent.prefix(12)) : trimmedTitle
        let item = TextSnippet(title: finalTitle, content: trimmedContent)
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            snippets.insert(item, at: 0)
        }
    }

    func deleteSnippet(_ id: UUID) {
        withAnimation(.easeOut(duration: 0.18)) {
            snippets.removeAll { $0.id == id }
        }
    }

    private func startClipboardMonitoring() {
        lastPasteboardChangeCount = NSPasteboard.general.changeCount
        clipboardTimer?.invalidate()
        clipboardTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.pollPasteboard()
            }
        }
        if let timer = clipboardTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func pollPasteboard() {
        let pb = NSPasteboard.general
        guard pb.changeCount != lastPasteboardChangeCount else { return }
        lastPasteboardChangeCount = pb.changeCount

        guard !isClipboardPaused else { return }
        guard let raw = pb.string(forType: .string) else { return }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, raw.count <= 10_000 else { return }

        // 去重并置顶
        clipboardHistory.removeAll { $0.content == raw }
        clipboardHistory.insert(ClipboardEntry(content: raw, copiedAt: Date()), at: 0)
        if clipboardHistory.count > 25 {
            clipboardHistory = Array(clipboardHistory.prefix(25))
        }
    }

    // MARK: - Mac 极客快捷开关

    func toggleKeepAwake() {
        isKeepAwake = quickActions.toggleKeepAwake()
    }

    func toggleDesktopIcons() {
        isDesktopHidden = quickActions.toggleDesktopIcons()
    }

    func toggleSystemAppearance() {
        quickActions.toggleSystemAppearance()
    }

    func shutdownQuickActions() {
        quickActions.disableKeepAwake()
        isKeepAwake = false
    }

    // MARK: - 数据备份导出与导入恢复

    func exportBackup(to url: URL) throws {
        let snapshot = makeSnapshot()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(snapshot)
        try data.write(to: url, options: .atomic)
    }

    func importBackup(from url: URL) throws {
        let data = try Data(contentsOf: url)
        let state = try JSONDecoder().decode(PersistedState.self, from: data)
        applyLoadedState(state)
        saveStateNow()
    }

    // MARK: - 番茄钟操作

    func selectPhase(_ phase: PomodoroPhase) {
        pauseTimer()
        pomodoroPhase = phase
        phaseTotalSeconds = phase.defaultMinutes * 60
        remainingSeconds = phaseTotalSeconds
        lastFinishedMessage = nil
        onStatusBarUpdate?()
    }

    func adjustMinutes(by delta: Int) {
        guard !isTimerRunning else { return }
        let currentMins = max(1, phaseTotalSeconds / 60)
        let nextMins = min(90, max(1, currentMins + delta))
        phaseTotalSeconds = nextMins * 60
        remainingSeconds = phaseTotalSeconds
    }

    func toggleTimer() {
        if isTimerRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }

    func startTimer() {
        guard !isTimerRunning else { return }
        if remainingSeconds <= 0 {
            remainingSeconds = phaseTotalSeconds
        }
        lastFinishedMessage = nil
        isTimerRunning = true
        onStatusBarUpdate?()

        pomodoroTimer?.invalidate()
        pomodoroTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tickPomodoro()
            }
        }
        if let timer = pomodoroTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    func pauseTimer() {
        isTimerRunning = false
        pomodoroTimer?.invalidate()
        pomodoroTimer = nil
        onStatusBarUpdate?()
    }

    func resetTimer() {
        pauseTimer()
        remainingSeconds = phaseTotalSeconds
        lastFinishedMessage = nil
        onStatusBarUpdate?()
    }

    func shutdownAudio() {
        soundEngine.stop()
    }

    private func tickPomodoro() {
        guard remainingSeconds > 1 else {
            remainingSeconds = 0
            completePhase()
            return
        }
        remainingSeconds -= 1
        onStatusBarUpdate?()
    }

    private func completePhase() {
        pauseTimer()
        refreshDailyStatsIfNeeded()

        NSSound(named: NSSound.Name("Glass"))?.play()

        if pomodoroPhase == .focus {
            todayFocusCount += 1
            todayFocusMinutes += max(1, phaseTotalSeconds / 60)
            lastFinishedMessage = "太棒了！完成一次专注，休息一下吧"
            let nextPhase: PomodoroPhase = (todayFocusCount % 4 == 0) ? .longBreak : .shortBreak
            pomodoroPhase = nextPhase
            phaseTotalSeconds = nextPhase.defaultMinutes * 60
            remainingSeconds = phaseTotalSeconds
        } else {
            lastFinishedMessage = "休息结束，准备开始下一轮专注"
            pomodoroPhase = .focus
            phaseTotalSeconds = PomodoroPhase.focus.defaultMinutes * 60
            remainingSeconds = phaseTotalSeconds
        }
        onStatusBarUpdate?()
    }

    // MARK: - 窗口坐标记录

    func updateWindowPosition(x: Double, y: Double) {
        windowX = x
        windowY = y
        scheduleSave()
    }

    // MARK: - 实时时钟与系统采样

    private func startClock() {
        clockTimer?.invalidate()
        clockTimer = Timer.scheduledTimer(withTimeInterval: 15.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.now = Date()
                self.refreshDailyStatsIfNeeded()
            }
        }
        if let timer = clockTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func startMetricsPolling() {
        metricsTimer?.invalidate()
        metricsTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                // 仅在展开且切到「日常」页时高频刷新，平时极省资源
                if !self.isCompact && self.activeTab == .hub {
                    self.metrics = self.systemMonitor.sample()
                }
            }
        }
        if let timer = metricsTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    func refreshMetricsNow() {
        metrics = systemMonitor.sample()
    }

    private func refreshDailyStatsIfNeeded() {
        let today = AppStore.currentDateKey()
        if statsDateString != today {
            statsDateString = today
            todayFocusCount = 0
            todayFocusMinutes = 0
            for idx in habits.indices {
                habits[idx].currentCount = 0
            }
            if autoDailyTheme {
                applyDailyRecommendedTheme()
            }
        }
    }

    private static func currentDateKey() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }

    // MARK: - 持久化存储

    private var stateFileURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("DeskFlow", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir.appendingPathComponent("state.json")
    }

    private func scheduleSave() {
        saveWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            Task { @MainActor [weak self] in
                self?.saveStateNow()
            }
        }
        saveWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: item)
    }

    private func makeSnapshot() -> PersistedState {
        PersistedState(
            todos: todos,
            notes: notes,
            countdowns: countdowns,
            habits: habits,
            clipboardHistory: clipboardHistory,
            snippets: snippets,
            isClipboardPaused: isClipboardPaused,
            selectedNoteId: selectedNoteId,
            activeTab: activeTab,
            theme: theme,
            autoDailyTheme: autoDailyTheme,
            weatherCity: weatherCity,
            layerMode: layerMode,
            appearance: appearance,
            opacityLevel: opacityLevel,
            isLocked: isLocked,
            isCompact: isCompact,
            todayFocusCount: todayFocusCount,
            todayFocusMinutes: todayFocusMinutes,
            statsDateString: statsDateString,
            windowX: windowX,
            windowY: windowY
        )
    }

    func saveStateNow() {
        let snapshot = makeSnapshot()
        if let data = try? JSONEncoder().encode(snapshot) {
            try? data.write(to: stateFileURL, options: .atomic)
        }
    }

    private func loadState() {
        guard let data = try? Data(contentsOf: stateFileURL),
              let state = try? JSONDecoder().decode(PersistedState.self, from: data) else {
            seedDefaultData()
            return
        }
        applyLoadedState(state)
    }

    private func applyLoadedState(_ state: PersistedState) {
        todos = state.todos
        notes = state.notes.isEmpty ? [NoteItem(title: "随手记", content: "", colorTag: .blue)] : state.notes
        countdowns = state.countdowns ?? defaultCountdowns()
        habits = state.habits ?? defaultHabits()
        clipboardHistory = state.clipboardHistory ?? []
        snippets = state.snippets ?? defaultSnippets()
        isClipboardPaused = state.isClipboardPaused ?? false
        selectedNoteId = state.selectedNoteId ?? notes.first?.id
        activeTab = state.activeTab
        weatherCity = state.weatherCity ?? ""
        autoDailyTheme = state.autoDailyTheme ?? true
        theme = autoDailyTheme ? GlassTheme.recommended(for: Date()) : (state.theme ?? .christmas)
        layerMode = state.layerMode
        appearance = state.appearance
        opacityLevel = state.opacityLevel
        isLocked = state.isLocked
        isCompact = state.isCompact
        statsDateString = state.statsDateString
        todayFocusCount = state.todayFocusCount
        todayFocusMinutes = state.todayFocusMinutes
        windowX = state.windowX
        windowY = state.windowY
        refreshDailyStatsIfNeeded()
    }

    private func defaultCountdowns() -> [CountdownItem] {
        let cal = Calendar.current
        let year = cal.component(.year, from: Date())
        let nextNewYear = cal.date(from: DateComponents(year: year + 1, month: 1, day: 1)) ?? Date().addingTimeInterval(86400 * 20)
        let weekend = Date().addingTimeInterval(86400 * 5)
        return [
            CountdownItem(title: "\(year + 1) 元旦", targetDate: nextNewYear, icon: "sparkles"),
            CountdownItem(title: "小目标检查日", targetDate: weekend, icon: "flag.fill")
        ]
    }

    private func defaultHabits() -> [HabitItem] {
        [
            HabitItem(title: "喝水", icon: "drop.fill", unit: "杯", targetCount: 8),
            HabitItem(title: "起身拉伸", icon: "figure.walk", unit: "次", targetCount: 3),
            HabitItem(title: "护眼远眺", icon: "eye.fill", unit: "次", targetCount: 4)
        ]
    }

    private func defaultSnippets() -> [TextSnippet] {
        [
            TextSnippet(title: "会议回复模板", content: "收到，我这边确认一下后同步给你～"),
            TextSnippet(title: "常用邮箱（示例）", content: "your.name@example.com")
        ]
    }

    private func seedDefaultData() {
        todos = [
            TodoItem(title: "点击顶部调色盘，试试 5 套液态玻璃主题", priority: .medium),
            TodoItem(title: "打开「专注」听轻柔雨声白噪音", priority: .high),
            TodoItem(title: "切到「日常」查看月历、倒数日与系统状态", priority: .normal)
        ]
        let defaultNote = NoteItem(
            title: "随手记",
            content: "欢迎来到 DeskFlow 2.0 ✨\n\n- [ ] 点击上方彩点可切换便签颜色\n- [ ] 底部支持一键插入清单和时间戳",
            colorTag: .purple
        )
        notes = [defaultNote]
        selectedNoteId = defaultNote.id
        countdowns = defaultCountdowns()
        habits = defaultHabits()
        snippets = defaultSnippets()
    }
}
