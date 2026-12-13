import Foundation
import SwiftUI

/// 顶部 5 大功能标签页
enum WidgetTab: String, CaseIterable, Codable, Identifiable {
    case todos = "待办"
    case pomodoro = "专注"
    case notes = "便签"
    case clipboard = "剪贴"
    case hub = "日常"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .todos: return "checkmark.circle"
        case .pomodoro: return "timer"
        case .notes: return "note.text"
        case .clipboard: return "doc.on.clipboard"
        case .hub: return "sparkles.rectangle.stack"
        }
    }
}

/// 8 套液态玻璃主题配色（含冬日圣诞限定）
enum GlassTheme: String, CaseIterable, Codable, Identifiable {
    case christmas = "冬日圣诞"
    case aurora = "极光流光"
    case sunset = "日落琥珀"
    case sakura = "樱花微醺"
    case emerald = "森系薄荷"
    case cyber = "赛博霓虹"
    case midnight = "星夜曜黑"
    case frost = "纯净霜白"

    var id: String { rawValue }

    var isChristmas: Bool { self == .christmas }
    var prefersDarkGlass: Bool { self == .christmas || self == .cyber || self == .midnight }

    var primaryAccent: Color {
        switch self {
        case .christmas: return Color(red: 0.86, green: 0.22, blue: 0.26)
        case .aurora: return Color(red: 0.49, green: 0.45, blue: 0.98)
        case .sunset: return Color(red: 0.96, green: 0.48, blue: 0.34)
        case .sakura: return Color(red: 0.96, green: 0.48, blue: 0.66)
        case .emerald: return Color(red: 0.16, green: 0.74, blue: 0.58)
        case .cyber: return Color(red: 0.08, green: 0.86, blue: 0.92)
        case .midnight: return Color(red: 0.36, green: 0.64, blue: 0.98)
        case .frost: return Color(red: 0.24, green: 0.52, blue: 0.96)
        }
    }

    var secondaryAccent: Color {
        switch self {
        case .christmas: return Color(red: 0.14, green: 0.58, blue: 0.38)
        case .aurora: return Color(red: 0.20, green: 0.78, blue: 0.95)
        case .sunset: return Color(red: 0.96, green: 0.32, blue: 0.58)
        case .sakura: return Color(red: 0.78, green: 0.56, blue: 0.96)
        case .emerald: return Color(red: 0.30, green: 0.66, blue: 0.94)
        case .cyber: return Color(red: 0.74, green: 0.28, blue: 0.98)
        case .midnight: return Color(red: 0.58, green: 0.42, blue: 0.96)
        case .frost: return Color(red: 0.56, green: 0.72, blue: 0.96)
        }
    }

    var warmGoldAccent: Color {
        Color(red: 0.96, green: 0.76, blue: 0.32)
    }

    var glowOpacity: Double {
        switch self {
        case .christmas: return 0.24
        case .cyber: return 0.28
        case .frost: return 0.14
        case .midnight: return 0.26
        default: return 0.22
        }
    }

    var gradient: LinearGradient {
        if self == .christmas {
            return LinearGradient(
                colors: [primaryAccent, Color(red: 0.94, green: 0.48, blue: 0.30)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        return LinearGradient(
            colors: [primaryAccent, secondaryAccent],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    func next() -> GlassTheme {
        let all = GlassTheme.allCases
        guard let idx = all.firstIndex(of: self) else { return .christmas }
        return all[(idx + 1) % all.count]
    }

    /// 根据当天日期（节日优先，其次周一至周日每日轮换）自动推荐主题
    static func recommended(for date: Date = Date()) -> GlassTheme {
        let cal = Calendar.current
        let month = cal.component(.month, from: date)
        let day = cal.component(.day, from: date)

        // 节日限定优先
        if month == 12 && (10...26).contains(day) {
            return .christmas
        }
        if month == 1 && (1...3).contains(day) {
            return .sunset
        }
        if (month == 2 && day == 14) || (month == 5 && day == 20) {
            return .sakura
        }

        // 周一到周日每天不重样（weekday: 1=周日, 2=周一 ... 7=周六）
        switch cal.component(.weekday, from: date) {
        case 2: return .aurora    // 周一：极光流光
        case 3: return .emerald   // 周二：森系薄荷
        case 4: return .frost     // 周三：纯净霜白
        case 5: return .cyber     // 周四：赛博霓虹
        case 6: return .sunset    // 周五：日落琥珀
        case 7: return .sakura    // 周六：樱花微醺
        default: return .midnight // 周日：星夜曜黑
        }
    }
}

/// 窗口层级模式
enum WindowLayerMode: String, CaseIterable, Codable {
    case desktop = "贴在桌面"
    case floating = "悬浮置顶"
}

/// 玻璃外观风格
enum GlassAppearance: String, CaseIterable, Codable {
    case system = "跟随系统"
    case light = "浅色玻璃"
    case dark = "深色玻璃"
}

/// 氛围白噪音类型
enum AmbientSoundKind: String, CaseIterable, Codable, Identifiable {
    case off = "关闭"
    case rain = "柔雨"
    case wind = "暖风"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .off: return "speaker.slash"
        case .rain: return "cloud.rain"
        case .wind: return "wind"
        }
    }
}

/// 待办筛选
enum TodoFilter: String, CaseIterable, Identifiable {
    case all = "全部"
    case pending = "未完成"
    case completed = "已完成"

    var id: String { rawValue }
}

/// 待办优先级
enum TodoPriority: Int, CaseIterable, Codable {
    case normal = 0
    case medium = 1
    case high = 2

    var label: String {
        switch self {
        case .normal: return "普通"
        case .medium: return "重要"
        case .high: return "紧急"
        }
    }

    var color: Color {
        switch self {
        case .normal: return .secondary.opacity(0.55)
        case .medium: return Color(red: 0.96, green: 0.65, blue: 0.14)
        case .high: return Color(red: 0.94, green: 0.32, blue: 0.31)
        }
    }

    func next() -> TodoPriority {
        switch self {
        case .normal: return .medium
        case .medium: return .high
        case .high: return .normal
        }
    }
}

/// 单条待办
struct TodoItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var isCompleted: Bool = false
    var priority: TodoPriority = .normal
    var createdAt: Date = Date()
}

/// 便签色标
enum NoteColorTag: String, CaseIterable, Codable {
    case blue, purple, amber, green, rose

    var color: Color {
        switch self {
        case .blue: return Color(red: 0.32, green: 0.60, blue: 0.98)
        case .purple: return Color(red: 0.62, green: 0.45, blue: 0.98)
        case .amber: return Color(red: 0.96, green: 0.68, blue: 0.22)
        case .green: return Color(red: 0.24, green: 0.76, blue: 0.56)
        case .rose: return Color(red: 0.95, green: 0.38, blue: 0.52)
        }
    }

    func next() -> NoteColorTag {
        let all = NoteColorTag.allCases
        guard let idx = all.firstIndex(of: self) else { return .blue }
        return all[(idx + 1) % all.count]
    }
}

/// 单张便签
struct NoteItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var content: String
    var colorTag: NoteColorTag = .blue
    var updatedAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id, title, content, colorTag, updatedAt
    }

    init(id: UUID = UUID(), title: String, content: String, colorTag: NoteColorTag = .blue, updatedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.content = content
        self.colorTag = colorTag
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        content = try container.decode(String.self, forKey: .content)
        colorTag = try container.decodeIfPresent(NoteColorTag.self, forKey: .colorTag) ?? .blue
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }
}

/// 倒数日条目
struct CountdownItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var targetDate: Date
    var icon: String = "star.fill"
}

/// 剪贴板历史记录
struct ClipboardEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var content: String
    var copiedAt: Date = Date()
}

/// 常用固定文本片段
struct TextSnippet: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var content: String
    var createdAt: Date = Date()
}

/// 番茄钟阶段
enum PomodoroPhase: String, CaseIterable, Codable, Identifiable {
    case focus = "专注"
    case shortBreak = "短休"
    case longBreak = "长休"

    var id: String { rawValue }

    var defaultMinutes: Int {
        switch self {
        case .focus: return 25
        case .shortBreak: return 5
        case .longBreak: return 15
        }
    }

    var accentColor: Color {
        switch self {
        case .focus: return Color(red: 0.95, green: 0.42, blue: 0.34)
        case .shortBreak: return Color(red: 0.24, green: 0.74, blue: 0.56)
        case .longBreak: return Color(red: 0.32, green: 0.58, blue: 0.96)
        }
    }
}

/// 每日微习惯打卡条目
struct HabitItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var icon: String
    var unit: String
    var targetCount: Int
    var currentCount: Int = 0
}

/// 实时天气快照
struct WeatherSnapshot: Equatable {
    var city: String
    var tempC: Int
    var condition: String
    var symbolName: String
    var updatedAt: Date
}

/// 实时系统指标快照
struct SystemMetrics {
    var cpuUsage: Double = 0.0        // 0...1
    var memoryUsage: Double = 0.0     // 0...1
    var memoryUsedGB: Double = 0.0
    var memoryTotalGB: Double = 16.0
    var batteryLevel: Int? = nil      // 0...100
    var isCharging: Bool = false
    var downloadBytesPerSec: Double = 0
    var uploadBytesPerSec: Double = 0
}

/// 本地持久化状态快照（向后兼容旧版）
struct PersistedState: Codable {
    var todos: [TodoItem]
    var notes: [NoteItem]
    var countdowns: [CountdownItem]?
    var habits: [HabitItem]?
    var clipboardHistory: [ClipboardEntry]?
    var snippets: [TextSnippet]?
    var isClipboardPaused: Bool?
    var selectedNoteId: UUID?
    var activeTab: WidgetTab
    var theme: GlassTheme?
    var autoDailyTheme: Bool?
    var weatherCity: String?
    var layerMode: WindowLayerMode
    var appearance: GlassAppearance
    var opacityLevel: Double
    var isLocked: Bool
    var isCompact: Bool
    var todayFocusCount: Int
    var todayFocusMinutes: Int
    var statsDateString: String
    var windowX: Double?
    var windowY: Double?
}
