import SwiftUI

struct PomodoroView: View {
    @EnvironmentObject private var store: AppStore
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 12) {
            // 阶段切换胶囊
            HStack(spacing: 6) {
                ForEach(PomodoroPhase.allCases) { phase in
                    let isSelected = store.pomodoroPhase == phase
                    Button {
                        store.selectPhase(phase)
                    } label: {
                        Text(phase.rawValue)
                            .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                            .foregroundStyle(isSelected ? .primary : .secondary)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(isSelected ? phase.accentColor.opacity(0.22) : Color.primary.opacity(0.05))
                            )
                            .overlay(
                                Capsule()
                                    .strokeBorder(
                                        isSelected ? phase.accentColor.opacity(0.48) : Color.clear,
                                        lineWidth: 0.75
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            // 当前聚焦的待办联动微胶囊
            if let focused = store.focusedTodo {
                HStack(spacing: 6) {
                    Button {
                        store.toggleTodo(focused.id)
                    } label: {
                        Image(systemName: focused.isCompleted ? "checkmark.circle.fill" : "target")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(focused.isCompleted ? .green : store.pomodoroPhase.accentColor)
                    }
                    .buttonStyle(.plain)
                    .help("勾选完成该任务")

                    Text(focused.title)
                        .font(.system(size: 11.5, weight: .medium))
                        .strikethrough(focused.isCompleted)
                        .foregroundStyle(focused.isCompleted ? .secondary : .primary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    Button {
                        store.focusedTodoId = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("取消任务联动")
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(store.pomodoroPhase.accentColor.opacity(0.12), in: Capsule())
            }

            // 双层光晕环形表盘
            ZStack {
                if store.isTimerRunning {
                    Circle()
                        .fill(store.pomodoroPhase.accentColor.opacity(pulse ? 0.16 : 0.06))
                        .frame(width: 170, height: 170)
                        .scaleEffect(pulse ? 1.05 : 0.96)
                        .blur(radius: 10)
                        .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: pulse)
                }

                Circle()
                    .stroke(Color.primary.opacity(0.08), lineWidth: 9)

                Circle()
                    .trim(from: 0, to: max(0.008, store.pomodoroProgress))
                    .stroke(
                        AngularGradient(
                            colors: [
                                store.pomodoroPhase.accentColor.opacity(0.6),
                                store.pomodoroPhase.accentColor,
                                store.theme.secondaryAccent.opacity(0.85)
                            ],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 9, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.45), value: store.pomodoroProgress)

                VStack(spacing: 4) {
                    Text(store.formattedRemaining)
                        .font(.system(size: 36, weight: .semibold, design: .rounded))
                        .monospacedDigit()

                    Text(store.isTimerRunning ? "正在\(store.pomodoroPhase.rawValue)中" : "准备\(store.pomodoroPhase.rawValue)")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 154, height: 154)
            .onAppear { pulse = true }

            // 微调或完成提示
            if let message = store.lastFinishedMessage {
                Text(message)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(store.pomodoroPhase.accentColor)
                    .lineLimit(1)
            } else {
                HStack(spacing: 12) {
                    Button {
                        store.adjustMinutes(by: -5)
                    } label: {
                        Text("-5m")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(store.isTimerRunning ? .quaternary : .secondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Color.primary.opacity(0.06), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isTimerRunning)

                    Button {
                        store.adjustMinutes(by: 5)
                    } label: {
                        Text("+5m")
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .foregroundStyle(store.isTimerRunning ? .quaternary : .secondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Color.primary.opacity(0.06), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isTimerRunning)
                }
            }

            // 控制按钮区
            HStack(spacing: 12) {
                Button {
                    store.resetTimer()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 36, height: 36)
                        .background(Color.primary.opacity(0.07), in: Circle())
                }
                .buttonStyle(.plain)
                .help("重置计时")

                Button {
                    store.toggleTimer()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: store.isTimerRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 12.5, weight: .bold))
                        Text(store.isTimerRunning ? "暂停" : "开始专注")
                            .font(.system(size: 13.5, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 28)
                    .frame(height: 36)
                    .background(
                        LinearGradient(
                            colors: [store.pomodoroPhase.accentColor, store.pomodoroPhase.accentColor.opacity(0.82)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: Capsule()
                    )
                    .shadow(color: store.pomodoroPhase.accentColor.opacity(0.35), radius: 8, y: 3)
                }
                .buttonStyle(.plain)
            }

            // 原生氛围白噪音卡片
            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "waveform")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(store.ambientSound == .off ? .secondary : store.theme.secondaryAccent)
                    Text("专注白噪音")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)

                    Spacer()

                    ForEach(AmbientSoundKind.allCases) { kind in
                        let active = store.ambientSound == kind
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                store.ambientSound = kind
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: kind.icon)
                                    .font(.system(size: 10))
                                Text(kind.rawValue)
                                    .font(.system(size: 11, weight: active ? .semibold : .medium))
                            }
                            .foregroundStyle(active ? .primary : .secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule()
                                    .fill(active ? store.theme.secondaryAccent.opacity(0.22) : Color.primary.opacity(0.05))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                if store.ambientSound != .off {
                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.1")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                        Slider(value: $store.ambientVolume, in: 0.05...0.75)
                            .controlSize(.mini)
                            .tint(store.theme.secondaryAccent)
                        Image(systemName: "speaker.wave.3")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                    .transition(.opacity)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            // 今日专注统计
            HStack {
                HStack(spacing: 4) {
                    ForEach(0..<4, id: \.self) { idx in
                        let filled = store.todayFocusCount > 0 && (store.todayFocusCount % 4 == 0 ? true : idx < store.todayFocusCount % 4)
                        Circle()
                            .fill(filled ? store.pomodoroPhase.accentColor : Color.primary.opacity(0.14))
                            .frame(width: 6, height: 6)
                    }
                }
                Spacer()
                Text("今日 \(store.todayFocusCount) 次 · 累计 \(store.todayFocusMinutes) 分钟")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
        }
    }
}
