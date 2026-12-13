import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count > 1 else {
    fputs("Usage: generate_icon <output.png>\n", stderr)
    exit(1)
}

let outputPath = CommandLine.arguments[1]
let size: CGFloat = 1024
let rect = CGRect(x: 0, y: 0, width: size, height: size)

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: Int(size),
    pixelsHigh: Int(size),
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
), let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else {
    exit(1)
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = nsCtx
let ctx = nsCtx.cgContext

// 圆角底座（macOS 标准内边距）
let iconRect = rect.insetBy(dx: 84, dy: 84)
let bgPath = CGPath(roundedRect: iconRect, cornerWidth: 190, cornerHeight: 190, transform: nil)

ctx.saveGState()
ctx.addPath(bgPath)
ctx.clip()

// 极光深邃底色渐变
let colorSpace = CGColorSpaceCreateDeviceRGB()
let bgColors = [
    CGColor(red: 0.14, green: 0.16, blue: 0.34, alpha: 1.0),
    CGColor(red: 0.32, green: 0.25, blue: 0.68, alpha: 1.0),
    CGColor(red: 0.14, green: 0.56, blue: 0.78, alpha: 1.0)
] as CFArray
if let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.52, 1.0]) {
    ctx.drawLinearGradient(
        bgGradient,
        start: CGPoint(x: iconRect.minX, y: iconRect.maxY),
        end: CGPoint(x: iconRect.maxX, y: iconRect.minY),
        options: []
    )
}

// 柔和极光光斑
let orbColors = [
    CGColor(red: 0.56, green: 0.45, blue: 1.0, alpha: 0.55),
    CGColor(red: 0.56, green: 0.45, blue: 1.0, alpha: 0.0)
] as CFArray
if let orbGrad = CGGradient(colorsSpace: colorSpace, colors: orbColors, locations: [0.0, 1.0]) {
    ctx.drawRadialGradient(
        orbGrad,
        startCenter: CGPoint(x: 340, y: 740),
        startRadius: 20,
        endCenter: CGPoint(x: 340, y: 740),
        endRadius: 420,
        options: []
    )
}

let orb2Colors = [
    CGColor(red: 0.22, green: 0.90, blue: 0.88, alpha: 0.48),
    CGColor(red: 0.22, green: 0.90, blue: 0.88, alpha: 0.0)
] as CFArray
if let orb2Grad = CGGradient(colorsSpace: colorSpace, colors: orb2Colors, locations: [0.0, 1.0]) {
    ctx.drawRadialGradient(
        orb2Grad,
        startCenter: CGPoint(x: 720, y: 290),
        startRadius: 10,
        endCenter: CGPoint(x: 720, y: 290),
        endRadius: 360,
        options: []
    )
}

// 内部半透明玻璃卡片（3 个桌面小组件模块意象）
func drawGlassTile(_ r: CGRect, radius: CGFloat, alpha: CGFloat) {
    let p = CGPath(roundedRect: r, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.saveGState()
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: alpha))
    ctx.addPath(p)
    ctx.fillPath()
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.42))
    ctx.setLineWidth(4)
    ctx.addPath(p)
    ctx.strokePath()
    ctx.restoreGState()
}

// 顶部宽卡片（待办/时钟）
drawGlassTile(CGRect(x: 214, y: 548, width: 596, height: 224), radius: 54, alpha: 0.24)
// 左下卡片（番茄钟）
drawGlassTile(CGRect(x: 214, y: 234, width: 278, height: 278), radius: 54, alpha: 0.20)
// 右下卡片（便签/日常）
drawGlassTile(CGRect(x: 532, y: 234, width: 278, height: 278), radius: 54, alpha: 0.20)

// 顶部卡片内的极简线条（待办意象）
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.92))
ctx.addPath(CGPath(ellipseIn: CGRect(x: 274, y: 668, width: 46, height: 46), transform: nil))
ctx.fillPath()
ctx.addPath(CGPath(roundedRect: CGRect(x: 348, y: 678, width: 320, height: 26), cornerWidth: 13, cornerHeight: 13, transform: nil))
ctx.fillPath()

ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.56))
ctx.addPath(CGPath(ellipseIn: CGRect(x: 274, y: 594, width: 46, height: 46), transform: nil))
ctx.fillPath()
ctx.addPath(CGPath(roundedRect: CGRect(x: 348, y: 604, width: 220, height: 26), cornerWidth: 13, cornerHeight: 13, transform: nil))
ctx.fillPath()

// 左下卡片内的发光番茄钟圆环
let ringCenter = CGPoint(x: 353, y: 373)
ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.24))
ctx.setLineWidth(24)
ctx.addArc(center: ringCenter, radius: 74, startAngle: 0, endAngle: .pi * 2, clockwise: false)
ctx.strokePath()

ctx.setStrokeColor(CGColor(red: 1, green: 0.62, blue: 0.48, alpha: 0.96))
ctx.setLineCap(.round)
ctx.setLineWidth(24)
ctx.addArc(center: ringCenter, radius: 74, startAngle: .pi * 0.5, endAngle: -.pi * 0.85, clockwise: true)
ctx.strokePath()

// 右下卡片内的极简星芒/卡片条
ctx.setFillColor(CGColor(red: 0.52, green: 0.95, blue: 0.88, alpha: 0.95))
ctx.addPath(CGPath(roundedRect: CGRect(x: 584, y: 414, width: 174, height: 34), cornerWidth: 17, cornerHeight: 17, transform: nil))
ctx.fillPath()
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.72))
ctx.addPath(CGPath(roundedRect: CGRect(x: 584, y: 350, width: 132, height: 26), cornerWidth: 13, cornerHeight: 13, transform: nil))
ctx.fillPath()
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.45))
ctx.addPath(CGPath(roundedRect: CGRect(x: 584, y: 294, width: 156, height: 26), cornerWidth: 13, cornerHeight: 13, transform: nil))
ctx.fillPath()

ctx.restoreGState()

// 外框细腻玻璃高光
ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.38))
ctx.setLineWidth(6)
ctx.addPath(bgPath)
ctx.strokePath()

NSGraphicsContext.restoreGraphicsState()

if let pngData = rep.representation(using: .png, properties: [:]) {
    try pngData.write(to: URL(fileURLWithPath: outputPath))
}
