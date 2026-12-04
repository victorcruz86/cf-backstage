// Generates Resources/AppIcon.icns: a comedy mask and a tragedy mask on a
// theater-curtain background. Everything is drawn with Core Graphics, so the
// artwork is original (SF Symbols may not be used in app icons).
//
// Usage: swift scripts/make-icon.swift <output.iconset>
//        iconutil -c icns <output.iconset> -o Resources/AppIcon.icns

import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// MARK: - Helpers

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

func gradient(_ colors: [CGColor]) -> CGGradient {
    CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors as CFArray, locations: nil)!
}

/// Almond-shaped eye from `a` to `b`. `outer` and `inner` are the control-point
/// offsets (perpendicular, in mask units) of the two edges.
func eye(_ path: CGMutablePath, from a: CGPoint, to b: CGPoint, outer: CGFloat, inner: CGFloat) {
    let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    path.move(to: a)
    path.addQuadCurve(to: b, control: CGPoint(x: mid.x, y: mid.y - outer))
    path.addQuadCurve(to: a, control: CGPoint(x: mid.x, y: mid.y - inner))
    path.closeSubpath()
}

enum Expression { case comedy, tragedy }

/// A mask in a unit box (width 1, height ~1.15, y pointing down), with the
/// eyes and mouth as holes when filled with the even-odd rule.
func maskPath(_ expression: Expression) -> CGPath {
    let path = CGMutablePath()

    // Face outline: wide forehead, rounded chin.
    path.move(to: CGPoint(x: 0.5, y: 0.0))
    path.addCurve(to: CGPoint(x: 1.0, y: 0.2), control1: CGPoint(x: 0.78, y: 0.0), control2: CGPoint(x: 1.0, y: 0.06))
    path.addCurve(to: CGPoint(x: 0.5, y: 1.15), control1: CGPoint(x: 1.0, y: 0.74), control2: CGPoint(x: 0.78, y: 1.15))
    path.addCurve(to: CGPoint(x: 0.0, y: 0.2), control1: CGPoint(x: 0.22, y: 1.15), control2: CGPoint(x: 0.0, y: 0.74))
    path.addCurve(to: CGPoint(x: 0.5, y: 0.0), control1: CGPoint(x: 0.0, y: 0.06), control2: CGPoint(x: 0.22, y: 0.0))
    path.closeSubpath()

    switch expression {
    case .comedy:
        // Happy eyes: crescents bowed upward.
        eye(path, from: CGPoint(x: 0.16, y: 0.42), to: CGPoint(x: 0.42, y: 0.42), outer: 0.17, inner: 0.06)
        eye(path, from: CGPoint(x: 0.58, y: 0.42), to: CGPoint(x: 0.84, y: 0.42), outer: 0.17, inner: 0.06)
        // Wide smile.
        path.move(to: CGPoint(x: 0.2, y: 0.66))
        path.addQuadCurve(to: CGPoint(x: 0.8, y: 0.66), control: CGPoint(x: 0.5, y: 1.08))
        path.addQuadCurve(to: CGPoint(x: 0.2, y: 0.66), control: CGPoint(x: 0.5, y: 0.8))
        path.closeSubpath()
    case .tragedy:
        // Sad eyes: crescents bowed downward, inner ends raised.
        eye(path, from: CGPoint(x: 0.16, y: 0.46), to: CGPoint(x: 0.42, y: 0.38), outer: -0.15, inner: -0.04)
        eye(path, from: CGPoint(x: 0.58, y: 0.38), to: CGPoint(x: 0.84, y: 0.46), outer: -0.15, inner: -0.04)
        // Frown.
        path.move(to: CGPoint(x: 0.26, y: 0.92))
        path.addQuadCurve(to: CGPoint(x: 0.74, y: 0.92), control: CGPoint(x: 0.5, y: 0.6))
        path.addQuadCurve(to: CGPoint(x: 0.26, y: 0.92), control: CGPoint(x: 0.5, y: 0.76))
        path.closeSubpath()
    }
    return path
}

/// Draws a mask of the given width centred at `center`, rotated by `degrees`.
/// `unit` is the number of device pixels per icon unit.
func drawMask(_ ctx: CGContext, _ expression: Expression, center: CGPoint, width: CGFloat,
              degrees: CGFloat, colors: [CGColor], unit: CGFloat) {
    let height = width * 1.15
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    ctx.rotate(by: degrees * .pi / 180)
    ctx.translateBy(x: -width / 2, y: -height / 2)
    ctx.scaleBy(x: width, y: width)

    let path = maskPath(expression)

    // Soft drop shadow under the mask. Shadow metrics are in device pixels
    // (they ignore the CTM), and device space has y pointing up.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -18 * unit), blur: 40 * unit,
                  color: color(0x000000, 0.45))
    ctx.addPath(path)
    ctx.setFillColor(color(0x000000))
    ctx.fillPath(using: .evenOdd)
    ctx.restoreGState()

    // Gradient fill clipped to the mask (holes included).
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip(using: .evenOdd)
    ctx.drawLinearGradient(gradient(colors), start: CGPoint(x: 0.2, y: 0), end: CGPoint(x: 0.8, y: 1.15), options: [])
    ctx.restoreGState()

    // Thin rim to separate the masks where they overlap.
    ctx.addPath(path)
    ctx.setStrokeColor(color(0x000000, 0.18))
    ctx.setLineWidth(6 / width)
    ctx.strokePath()

    ctx.restoreGState()
}

// MARK: - Icon

/// Renders the icon at `size` pixels, using Apple's macOS icon grid
/// (an 824-unit rounded square inside a 1024-unit canvas).
func renderIcon(size: Int) -> CGImage {
    let ctx = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    let unit = CGFloat(size) / 1024
    // Work in 1024-unit coordinates with y pointing down.
    ctx.translateBy(x: 0, y: CGFloat(size))
    ctx.scaleBy(x: unit, y: -unit)

    let body = CGRect(x: 100, y: 100, width: 824, height: 824)
    let bodyPath = CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil)

    // Body shadow.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12 * unit), blur: 28 * unit, color: color(0x000000, 0.35))
    ctx.addPath(bodyPath)
    ctx.setFillColor(color(0x3A0A1E))
    ctx.fillPath()
    ctx.restoreGState()

    // Curtain background: deep crimson with vertical folds.
    ctx.saveGState()
    ctx.addPath(bodyPath)
    ctx.clip()
    ctx.drawLinearGradient(gradient([color(0xA3203F), color(0x5E0E28), color(0x2B0716)]),
                           start: CGPoint(x: 512, y: 100), end: CGPoint(x: 512, y: 924), options: [])
    let folds = 7
    let foldWidth = body.width / CGFloat(folds)
    for i in 0..<folds {
        let x = body.minX + CGFloat(i) * foldWidth
        ctx.drawLinearGradient(
            gradient([color(0x000000, 0.0), color(0x000000, 0.28), color(0x000000, 0.0)]),
            start: CGPoint(x: x, y: 0), end: CGPoint(x: x + foldWidth, y: 0), options: []
        )
    }
    // Spotlight glow behind the masks.
    ctx.drawRadialGradient(
        gradient([color(0xFFD9A0, 0.38), color(0xFFD9A0, 0.0)]),
        startCenter: CGPoint(x: 512, y: 500), startRadius: 0,
        endCenter: CGPoint(x: 512, y: 500), endRadius: 380, options: []
    )
    ctx.restoreGState()

    // Tragedy behind, comedy in front.
    drawMask(ctx, .tragedy, center: CGPoint(x: 400, y: 470), width: 360, degrees: -16,
             colors: [color(0xF4F6FB), color(0xAEB7CC)], unit: unit)
    drawMask(ctx, .comedy, center: CGPoint(x: 615, y: 545), width: 380, degrees: 14,
             colors: [color(0xFFE08A), color(0xF0A12B)], unit: unit)

    return ctx.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) {
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else { fatalError("Could not write \(url.path)") }
}

// MARK: - Main

guard CommandLine.arguments.count == 2 else {
    print("Usage: swift make-icon.swift <output.iconset>")
    exit(1)
}
let output = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 1 ? "" : "@2x"
        let name = "icon_\(points)x\(points)\(suffix).png"
        writePNG(renderIcon(size: points * scale), to: output.appendingPathComponent(name))
    }
}
print("Wrote \(output.path)")
