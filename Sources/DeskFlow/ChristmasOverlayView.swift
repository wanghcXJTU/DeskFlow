import SwiftUI

/// 圣诞限定沉浸背景层：冬夜极光雪幕 + 繁星 + 底部雪坡松树剪影 + 冰晶/散景飘雪 + 顶部暖光灯串
struct ChristmasOverlayView: View {
    private struct Flake {
        let seedX: Double
        let speed: Double
        let radius: Double
        let driftAmp: Double
        let driftFreq: Double
        let phase: Double
        let opacity: Double
        let isCrystal: Bool
    }

    private struct Star {
        let x: Double
        let y: Double
        let size: Double
        let phase: Double
    }

    // 32 颗错落景深雪花（含 6 片精致六角冰晶）
    private let flakes: [Flake] = (0..<32).map { i in
        let d = Double(i)
        let crystal = (i % 5 == 0)
        return Flake(
            seedX: fmod(d * 0.371 + 0.09, 1.0),
            speed: crystal ? (11.0 + fmod(d * 4.1, 9.0)) : (15.0 + fmod(d * 6.7, 19.0)),
            radius: crystal ? (4.6 + fmod(d * 0.9, 2.2)) : (1.2 + fmod(d * 1.13, 2.5)),
            driftAmp: 7.0 + fmod(d * 3.7, 13.0),
            driftFreq: 0.42 + fmod(d * 0.17, 0.65),
            phase: d * 1.87,
            opacity: crystal ? 0.55 : (0.28 + fmod(d * 0.19, 0.52)),
            isCrystal: crystal
        )
    }

    // 上半部分微弱繁星
    private let stars: [Star] = (0..<16).map { i in
        let d = Double(i)
        return Star(
            x: fmod(d * 0.293 + 0.07, 0.92) + 0.04,
            y: fmod(d * 0.187 + 0.05, 0.34) + 0.04,
            size: 1.0 + fmod(d * 0.63, 1.5),
            phase: d * 2.1
        )
    }

    private let bulbColors: [Color] = [
        Color(red: 1.00, green: 0.36, blue: 0.36),
        Color(red: 1.00, green: 0.84, blue: 0.38),
        Color(red: 0.24, green: 0.88, blue: 0.58),
        Color(red: 1.00, green: 0.84, blue: 0.38),
        Color(red: 1.00, green: 0.36, blue: 0.36),
        Color(red: 0.24, green: 0.88, blue: 0.58),
        Color(red: 1.00, green: 0.84, blue: 0.38),
        Color(red: 1.00, green: 0.36, blue: 0.36)
    ]

    var body: some View {
        ZStack {
            // 1. 冬夜暮色半透明渐变纱幕（保持通透毛玻璃同时让雪花与彩灯立体出彩）
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0.07, green: 0.13, blue: 0.22).opacity(0.62), location: 0.0),
                    .init(color: Color(red: 0.14, green: 0.10, blue: 0.18).opacity(0.42), location: 0.45),
                    .init(color: Color(red: 0.16, green: 0.08, blue: 0.11).opacity(0.46), location: 0.78),
                    .init(color: Color(red: 0.06, green: 0.14, blue: 0.14).opacity(0.58), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // 2. 温暖壁炉红金 + 极光冷杉绿柔和氛围光斑
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.92, green: 0.28, blue: 0.30).opacity(0.28), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 165
                    )
                )
                .frame(width: 280, height: 280)
                .offset(x: -110, y: -120)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.14, green: 0.68, blue: 0.46).opacity(0.26), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 160
                    )
                )
                .frame(width: 280, height: 280)
                .offset(x: 115, y: 180)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.99, green: 0.78, blue: 0.36).opacity(0.22), .clear],
                        center: .center,
                        startRadius: 8,
                        endRadius: 130
                    )
                )
                .frame(width: 240, height: 240)
                .offset(x: 95, y: -175)

            // 3. 动态画布：繁星 + 底部雪坡松树剪影 + 飘雪 + 顶部呼吸暖光灯串
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, size in
                    drawStars(context: &context, size: size, t: t)
                    drawWinterLandscape(context: &context, size: size, t: t)
                    drawSnowflakes(context: &context, size: size, t: t)
                    drawFairyLights(context: &context, size: size, t: t)
                }
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - 繁星微闪

    private func drawStars(context: inout GraphicsContext, size: CGSize, t: Double) {
        for s in stars {
            let twinkle = 0.25 + 0.65 * (0.5 + 0.5 * sin(t * 1.6 + s.phase))
            let rect = CGRect(
                x: s.x * size.width - s.size / 2,
                y: s.y * size.height - s.size / 2,
                width: s.size,
                height: s.size
            )
            context.opacity = twinkle * 0.75
            context.fill(Path(ellipseIn: rect), with: .color(Color(red: 1.0, green: 0.96, blue: 0.85)))
        }
        context.opacity = 1.0
    }

    // MARK: - 底部优雅雪坡与圣诞松树剪影

    private func drawWinterLandscape(context: inout GraphicsContext, size: CGSize, t: Double) {
        let w = size.width
        let h = size.height

        // 远景柔和雪丘
        var backHill = Path()
        backHill.move(to: CGPoint(x: 0, y: h))
        backHill.addLine(to: CGPoint(x: 0, y: h - 52))
        backHill.addQuadCurve(
            to: CGPoint(x: w, y: h - 42),
            control: CGPoint(x: w * 0.42, y: h - 86)
        )
        backHill.addLine(to: CGPoint(x: w, y: h))
        backHill.closeSubpath()
        context.opacity = 0.14
        context.fill(backHill, with: .color(.white))

        // 错落圣诞松树剪影（右侧 3 棵，左侧 1 棵，层次轻盈不压内容）
        drawPineTree(context: &context, baseX: w - 42, baseY: h - 22, height: 58, width: 32, alpha: 0.28, hasStar: true, t: t)
        drawPineTree(context: &context, baseX: w - 74, baseY: h - 18, height: 40, width: 24, alpha: 0.20, hasStar: false, t: t)
        drawPineTree(context: &context, baseX: w - 16, baseY: h - 14, height: 34, width: 20, alpha: 0.18, hasStar: false, t: t)
        drawPineTree(context: &context, baseX: 34, baseY: h - 18, height: 42, width: 24, alpha: 0.20, hasStar: false, t: t)

        // 近景绵软雪坡
        var frontHill = Path()
        frontHill.move(to: CGPoint(x: 0, y: h))
        frontHill.addLine(to: CGPoint(x: 0, y: h - 26))
        frontHill.addQuadCurve(
            to: CGPoint(x: w, y: h - 30),
            control: CGPoint(x: w * 0.65, y: h - 50)
        )
        frontHill.addLine(to: CGPoint(x: w, y: h))
        frontHill.closeSubpath()
        context.opacity = 0.18
        context.fill(frontHill, with: .color(.white))
        context.opacity = 1.0
    }

    private func drawPineTree(
        context: inout GraphicsContext,
        baseX: CGFloat,
        baseY: CGFloat,
        height: CGFloat,
        width: CGFloat,
        alpha: Double,
        hasStar: Bool,
        t: Double
    ) {
        let topY = baseY - height
        let layers = 3
        var tree = Path()

        for layer in 0..<layers {
            let ratioTop = CGFloat(layer) * 0.26
            let ratioBot = ratioTop + 0.48
            let yTop = topY + height * ratioTop
            let yBot = min(baseY, topY + height * ratioBot)
            let halfW = (width * 0.5) * (0.58 + CGFloat(layer) * 0.24)

            tree.move(to: CGPoint(x: baseX, y: yTop))
            tree.addLine(to: CGPoint(x: baseX - halfW, y: yBot))
            tree.addLine(to: CGPoint(x: baseX + halfW, y: yBot))
            tree.closeSubpath()
        }

        context.opacity = alpha
        context.fill(tree, with: .color(Color(red: 0.16, green: 0.52, blue: 0.36)))

        // 树顶香槟金微闪星星
        if hasStar {
            let glow = 0.6 + 0.4 * sin(t * 2.4)
            let starCenter = CGPoint(x: baseX, y: topY - 2)
            let glowRect = CGRect(x: starCenter.x - 8, y: starCenter.y - 8, width: 16, height: 16)
            context.opacity = 0.35 * glow
            context.fill(Path(ellipseIn: glowRect), with: .color(Color(red: 1.0, green: 0.85, blue: 0.40)))

            let coreRect = CGRect(x: starCenter.x - 2.3, y: starCenter.y - 2.3, width: 4.6, height: 4.6)
            context.opacity = 0.92 * glow
            context.fill(Path(ellipseIn: coreRect), with: .color(Color(red: 1.0, green: 0.92, blue: 0.62)))
        }
    }

    // MARK: - 飘雪（散景圆雪 + 六角冰晶）

    private func drawSnowflakes(context: inout GraphicsContext, size: CGSize, t: Double) {
        for flake in flakes {
            let y = (t * flake.speed + flake.phase * 52.0)
                .truncatingRemainder(dividingBy: Double(size.height) + 28.0) - 14.0
            let xBase = flake.seedX * Double(size.width)
            let x = xBase + sin(t * flake.driftFreq + flake.phase) * flake.driftAmp

            if flake.isCrystal {
                let angle = t * 0.45 + flake.phase
                var crystal = Path()
                for arm in 0..<6 {
                    let a = angle + Double(arm) * (.pi / 3.0)
                    let dx = cos(a) * flake.radius
                    let dy = sin(a) * flake.radius
                    crystal.move(to: CGPoint(x: x, y: y))
                    crystal.addLine(to: CGPoint(x: x + dx, y: y + dy))
                }
                context.opacity = flake.opacity
                context.stroke(crystal, with: .color(.white), lineWidth: 0.9)
            } else {
                let rect = CGRect(
                    x: x - flake.radius,
                    y: y - flake.radius,
                    width: flake.radius * 2,
                    height: flake.radius * 2
                )
                context.opacity = flake.opacity
                context.fill(Path(ellipseIn: rect), with: .color(.white))
            }
        }
        context.opacity = 1.0
    }

    // MARK: - 顶部弧形呼吸暖光灯串

    private func drawFairyLights(context: inout GraphicsContext, size: CGSize, t: Double) {
        let w = size.width
        let yStart: CGFloat = 5
        let sag: CGFloat = 8.5

        var wire = Path()
        wire.move(to: CGPoint(x: 22, y: yStart))
        wire.addQuadCurve(
            to: CGPoint(x: w - 22, y: yStart),
            control: CGPoint(x: w / 2, y: yStart + sag * 2)
        )
        context.opacity = 0.34
        context.stroke(wire, with: .color(.white), lineWidth: 0.9)

        let count = bulbColors.count
        for idx in 0..<count {
            let u = CGFloat(idx + 1) / CGFloat(count + 1)
            let p0 = CGPoint(x: 22, y: yStart)
            let p1 = CGPoint(x: w / 2, y: yStart + sag * 2)
            let p2 = CGPoint(x: w - 22, y: yStart)

            let inv = 1 - u
            let bx = inv * inv * p0.x + 2 * inv * u * p1.x + u * u * p2.x
            let by = inv * inv * p0.y + 2 * inv * u * p1.y + u * u * p2.y

            let twinkle = 0.62 + 0.38 * sin(t * 2.2 + Double(idx) * 1.1)
            let color = bulbColors[idx]

            // 外层大暖晕
            let outerR: CGFloat = 13
            let outerRect = CGRect(x: bx - outerR, y: by - outerR + 2, width: outerR * 2, height: outerR * 2)
            context.opacity = 0.22 * twinkle
            context.fill(Path(ellipseIn: outerRect), with: .color(color))

            // 内层光晕
            let innerR: CGFloat = 6.5
            let innerRect = CGRect(x: bx - innerR, y: by - innerR + 2, width: innerR * 2, height: innerR * 2)
            context.opacity = 0.42 * twinkle
            context.fill(Path(ellipseIn: innerRect), with: .color(color))

            // 灯珠本体
            let bulbR: CGFloat = 2.8
            let bulbRect = CGRect(x: bx - bulbR, y: by - bulbR + 2, width: bulbR * 2, height: bulbR * 2)
            context.opacity = 0.96 * twinkle
            context.fill(Path(ellipseIn: bulbRect), with: .color(color))

            // 灯芯高光
            let dotRect = CGRect(x: bx - 1.0, y: by + 0.8, width: 2.0, height: 2.0)
            context.opacity = 0.92 * twinkle
            context.fill(Path(ellipseIn: dotRect), with: .color(.white))
        }
        context.opacity = 1.0
    }
}
