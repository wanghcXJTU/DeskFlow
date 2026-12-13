import SwiftUI

/// 多主题专属动态氛围背景层（樱花飘落 / 丝绸极光 / 暖金星尘 / 赛博微光）
struct ThemeAmbientEffectsView: View {
    let theme: GlassTheme

    var body: some View {
        Group {
            switch theme {
            case .christmas:
                ChristmasOverlayView()
            case .sakura:
                SakuraPetalsOverlay()
            case .aurora:
                AuroraRibbonOverlay()
            case .sunset:
                SunsetStardustOverlay()
            case .cyber:
                CyberGridOverlay()
            default:
                EmptyView()
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 樱花微醺：缓缓旋转飘落的淡粉花瓣

private struct SakuraPetalsOverlay: View {
    private struct Petal {
        let seedX: Double
        let speed: Double
        let size: Double
        let driftAmp: Double
        let phase: Double
        let opacity: Double
    }

    private let petals: [Petal] = (0..<16).map { i in
        let d = Double(i)
        return Petal(
            seedX: fmod(d * 0.413 + 0.08, 1.0),
            speed: 14.0 + fmod(d * 5.7, 14.0),
            size: 5.5 + fmod(d * 1.4, 4.0),
            driftAmp: 12.0 + fmod(d * 4.3, 14.0),
            phase: d * 1.73,
            opacity: 0.30 + fmod(d * 0.13, 0.35)
        )
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for p in petals {
                    let y = (t * p.speed + p.phase * 55.0)
                        .truncatingRemainder(dividingBy: Double(size.height) + 30.0) - 15.0
                    let x = p.seedX * Double(size.width) + sin(t * 0.7 + p.phase) * p.driftAmp
                    let angle = Angle(radians: t * 0.9 + p.phase)

                    context.drawLayer { layer in
                        layer.translateBy(x: x, y: y)
                        layer.rotate(by: angle)
                        layer.opacity = p.opacity
                        let rect = CGRect(x: -p.size * 0.65, y: -p.size * 0.36, width: p.size * 1.3, height: p.size * 0.72)
                        layer.fill(
                            Path(ellipseIn: rect),
                            with: .color(Color(red: 1.0, green: 0.68, blue: 0.80))
                        )
                    }
                }
            }
        }
    }
}

// MARK: - 极光流光：顶部丝绸极光波带

private struct AuroraRibbonOverlay: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let w = size.width
                let h = size.height

                func drawWave(yBase: CGFloat, amp: CGFloat, speed: Double, color: Color, opacity: Double) {
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: 0))
                    path.addLine(to: CGPoint(x: 0, y: yBase))
                    let steps = 28
                    for i in 0...steps {
                        let ratio = CGFloat(i) / CGFloat(steps)
                        let x = ratio * w
                        let wave = sin(Double(ratio) * 4.2 + t * speed) * Double(amp)
                        let wave2 = cos(Double(ratio) * 2.5 - t * speed * 0.7) * Double(amp * 0.5)
                        path.addLine(to: CGPoint(x: x, y: yBase + CGFloat(wave + wave2)))
                    }
                    path.addLine(to: CGPoint(x: w, y: 0))
                    path.closeSubpath()

                    context.opacity = opacity
                    context.fill(
                        path,
                        with: .linearGradient(
                            Gradient(colors: [color.opacity(0.65), color.opacity(0.0)]),
                            startPoint: CGPoint(x: w * 0.3, y: 0),
                            endPoint: CGPoint(x: w * 0.7, y: yBase + amp + 40)
                        )
                    )
                }

                drawWave(yBase: h * 0.24, amp: 16, speed: 0.55, color: Color(red: 0.22, green: 0.86, blue: 0.96), opacity: 0.28)
                drawWave(yBase: h * 0.32, amp: 20, speed: -0.42, color: Color(red: 0.52, green: 0.42, blue: 0.98), opacity: 0.22)
            }
        }
    }
}

// MARK: - 日落琥珀：缓缓上升的暖金星尘微粒

private struct SunsetStardustOverlay: View {
    private struct Spark {
        let seedX: Double
        let speed: Double
        let radius: Double
        let phase: Double
    }

    private let sparks: [Spark] = (0..<20).map { i in
        let d = Double(i)
        return Spark(
            seedX: fmod(d * 0.347 + 0.06, 0.92) + 0.04,
            speed: 10.0 + fmod(d * 4.3, 12.0),
            radius: 1.2 + fmod(d * 0.77, 2.0),
            phase: d * 1.93
        )
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for s in sparks {
                    let rawY = (t * s.speed + s.phase * 45.0)
                        .truncatingRemainder(dividingBy: Double(size.height) + 20.0)
                    let y = Double(size.height) + 10.0 - rawY
                    let x = s.seedX * Double(size.width) + sin(t * 0.8 + s.phase) * 7.0
                    let twinkle = 0.22 + 0.48 * (0.5 + 0.5 * sin(t * 2.1 + s.phase))

                    let rect = CGRect(x: x - s.radius, y: y - s.radius, width: s.radius * 2, height: s.radius * 2)
                    context.opacity = twinkle
                    context.fill(Path(ellipseIn: rect), with: .color(Color(red: 1.0, green: 0.84, blue: 0.46)))
                }
            }
        }
    }
}

// MARK: - 赛博霓虹：深空微网格 + 扫描微光

private struct CyberGridOverlay: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.07, blue: 0.16).opacity(0.62),
                    Color(red: 0.09, green: 0.05, blue: 0.18).opacity(0.50)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, size in
                    let step: CGFloat = 28
                    var grid = Path()
                    var x: CGFloat = step
                    while x < size.width {
                        grid.move(to: CGPoint(x: x, y: 0))
                        grid.addLine(to: CGPoint(x: x, y: size.height))
                        x += step
                    }
                    var y: CGFloat = step
                    while y < size.height {
                        grid.move(to: CGPoint(x: 0, y: y))
                        grid.addLine(to: CGPoint(x: size.width, y: y))
                        y += step
                    }
                    context.opacity = 0.06
                    context.stroke(grid, with: .color(Color(red: 0.10, green: 0.90, blue: 0.96)), lineWidth: 0.6)

                    // 极柔和霓虹扫描带
                    let scanY = CGFloat((t * 36.0).truncatingRemainder(dividingBy: Double(size.height) + 120.0)) - 60.0
                    let scanRect = CGRect(x: 0, y: scanY - 36, width: size.width, height: 72)
                    context.opacity = 0.12
                    context.fill(
                        Path(scanRect),
                        with: .linearGradient(
                            Gradient(colors: [.clear, Color(red: 0.08, green: 0.88, blue: 0.96), .clear]),
                            startPoint: CGPoint(x: 0, y: scanRect.minY),
                            endPoint: CGPoint(x: 0, y: scanRect.maxY)
                        )
                    )
                }
            }
        }
    }
}
