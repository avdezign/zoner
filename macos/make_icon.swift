import AppKit
import CoreGraphics
import Foundation

// Renders a crisp 1024x1024 macOS app icon for ZONER (Modern Arcade Qix)
let size = 1024
let rect = CGRect(x: 0, y: 0, width: size, height: size)

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: size,
    pixelsHigh: size,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else {
    fatalError("Failed to create bitmap")
}

NSGraphicsContext.saveGraphicsState()
let nsCtx = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.current = nsCtx
let ctx = nsCtx.cgContext

// Clear transparent canvas
ctx.clear(rect)

// macOS Big Sur+ squircle bounds (standard ~824x824 inset inside 1024x1024)
let inset: CGFloat = 96
let tileRect = rect.insetBy(dx: inset, dy: inset)
let cornerRadius: CGFloat = 188
let tilePath = CGPath(roundedRect: tileRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

// Outer subtle drop shadow
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 36, color: NSColor(calibratedRed: 0, green: 0, blue: 0, alpha: 0.55).cgColor)
ctx.addPath(tilePath)
ctx.setFillColor(NSColor(calibratedRed: 0.03, green: 0.05, blue: 0.13, alpha: 1.0).cgColor)
ctx.fillPath()
ctx.restoreGState()

// Clip inside tile
ctx.saveGState()
ctx.addPath(tilePath)
ctx.clip()

// Deep cosmic background gradient
let colorSpace = CGColorSpaceCreateDeviceRGB()
let bgColors = [
    CGColor(red: 0.09, green: 0.12, blue: 0.30, alpha: 1.0),
    CGColor(red: 0.03, green: 0.05, blue: 0.13, alpha: 1.0),
    CGColor(red: 0.02, green: 0.02, blue: 0.07, alpha: 1.0)
] as CFArray
if let bgGrad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.55, 1.0]) {
    ctx.drawLinearGradient(
        bgGrad,
        start: CGPoint(x: 512, y: 940),
        end: CGPoint(x: 512, y: 80),
        options: []
    )
}

// Subtle cyber coordinate grid
ctx.setStrokeColor(CGColor(red: 0.22, green: 0.91, blue: 1.0, alpha: 0.12))
ctx.setLineWidth(2)
let step: CGFloat = 64
for x in stride(from: tileRect.minX, through: tileRect.maxX, by: step) {
    ctx.move(to: CGPoint(x: x, y: tileRect.minY))
    ctx.addLine(to: CGPoint(x: x, y: tileRect.maxY))
}
for y in stride(from: tileRect.minY, through: tileRect.maxY, by: step) {
    ctx.move(to: CGPoint(x: tileRect.minX, y: y))
    ctx.addLine(to: CGPoint(x: tileRect.maxX, y: y))
}
ctx.strokePath()

// Claimed neon territory blocks (bottom-left cyan + top-right magenta/gold)
let fastZone = CGRect(x: tileRect.minX + 66, y: tileRect.minY + 66, width: 320, height: 220)
ctx.setFillColor(CGColor(red: 0.08, green: 0.32, blue: 0.55, alpha: 0.65))
ctx.fill(fastZone)

let slowZone = CGRect(x: tileRect.maxX - 310, y: tileRect.maxY - 270, width: 244, height: 204)
ctx.setFillColor(CGColor(red: 0.48, green: 0.14, blue: 0.36, alpha: 0.65))
ctx.fill(slowZone)

// Glowing inner playfield border frame
let arenaRect = tileRect.insetBy(dx: 66, dy: 66)
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 28, color: CGColor(red: 0.22, green: 0.91, blue: 1.0, alpha: 0.9))
ctx.setStrokeColor(CGColor(red: 0.28, green: 0.93, blue: 1.0, alpha: 1.0))
ctx.setLineWidth(12)
ctx.stroke(arenaRect)
ctx.restoreGState()

// Claimed zone inner perimeter seams
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 18, color: CGColor(red: 1.0, green: 0.75, blue: 0.23, alpha: 0.85))
ctx.setStrokeColor(CGColor(red: 1.0, green: 0.75, blue: 0.23, alpha: 0.95))
ctx.setLineWidth(8)
ctx.stroke(slowZone)
ctx.restoreGState()

ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 18, color: CGColor(red: 0.22, green: 0.91, blue: 1.0, alpha: 0.85))
ctx.setStrokeColor(CGColor(red: 0.28, green: 0.93, blue: 1.0, alpha: 0.95))
ctx.setLineWidth(8)
ctx.stroke(fastZone)
ctx.restoreGState()

// Iconic swirling neon Qix ribbon lines in the center!
let ribbonCount = 14
for i in 0..<ribbonCount {
    let t = CGFloat(i) / CGFloat(ribbonCount - 1)
    let angle = -0.55 + t * 1.35
    let cx: CGFloat = 512 + cos(t * 2.2) * 35
    let cy: CGFloat = 520 + sin(t * 2.6) * 28
    let halfLen: CGFloat = 215 - abs(t - 0.5) * 40
    let ax = cx - cos(angle) * halfLen
    let ay = cy - sin(angle) * halfLen
    let bx = cx + cos(angle) * halfLen
    let by = cy + sin(angle) * halfLen

    let hue = 0.52 + t * 0.36 // cyan -> violet -> magenta
    let color = NSColor(calibratedHue: hue.truncatingRemainder(dividingBy: 1.0), saturation: 0.95, brightness: 1.0, alpha: 0.25 + t * 0.75)

    ctx.saveGState()
    ctx.setLineCap(.round)
    ctx.setShadow(offset: .zero, blur: 20, color: color.cgColor)
    ctx.setStrokeColor(color.cgColor)
    ctx.setLineWidth(6 + t * 10)
    ctx.move(to: CGPoint(x: ax, y: ay))
    ctx.addLine(to: CGPoint(x: bx, y: by))
    ctx.strokePath()
    ctx.restoreGState()
}

// White-hot leading Qix vector bar
ctx.saveGState()
ctx.setLineCap(.round)
ctx.setShadow(offset: .zero, blur: 26, color: CGColor(red: 1.0, green: 0.24, blue: 0.67, alpha: 1.0))
ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.setLineWidth(14)
let leadAngle: CGFloat = 0.80
let lcx: CGFloat = 512 + cos(2.2) * 35
let lcy: CGFloat = 520 + sin(2.6) * 28
ctx.move(to: CGPoint(x: lcx - cos(leadAngle) * 195, y: lcy - sin(leadAngle) * 195))
ctx.addLine(to: CGPoint(x: lcx + cos(leadAngle) * 195, y: lcy + sin(leadAngle) * 195))
ctx.strokePath()
ctx.restoreGState()

// Glowing Player Diamond Marker at corner of claimed zone
let mx = fastZone.maxX
let my = fastZone.maxY
let mr: CGFloat = 40
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 30, color: CGColor(red: 0.22, green: 0.91, blue: 1.0, alpha: 1.0))
ctx.beginPath()
ctx.move(to: CGPoint(x: mx, y: my + mr))
ctx.addLine(to: CGPoint(x: mx + mr, y: my))
ctx.addLine(to: CGPoint(x: mx, y: my - mr))
ctx.addLine(to: CGPoint(x: mx - mr, y: my))
ctx.closePath()
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.fillPath()
ctx.restoreGState()

// Sleek border rim highlight on squircle
ctx.restoreGState()
ctx.addPath(tilePath)
ctx.setStrokeColor(CGColor(red: 0.45, green: 0.85, blue: 1.0, alpha: 0.38))
ctx.setLineWidth(6)
ctx.strokePath()

NSGraphicsContext.restoreGraphicsState()

let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon_1024.png"
if let png = rep.representation(using: .png, properties: [:]) {
    try png.write(to: URL(fileURLWithPath: outPath))
    print("Generated icon PNG at \(outPath)")
}
