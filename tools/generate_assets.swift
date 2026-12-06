#!/usr/bin/env swift
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

// ============================================================================
// RunnerChrono970 High-Precision Asset Generator
// Renders 4x supersampled photorealistic watch dial, skeleton metallic hands,
// soft drop-shadow layers, and weather icons for all Connect IQ resolutions.
// ============================================================================

struct TargetSpec {
    let folder: String
    let width: Int
    let height: Int
    let isMIP: Bool
    let isMonochrome: Bool
}

let targets: [TargetSpec] = [
    // Base default (454x454 AMOLED - FR970 / Fenix 8 47mm / FR965)
    TargetSpec(folder: "resources/drawables", width: 454, height: 454, isMIP: false, isMonochrome: false),
    // Round AMOLED
    TargetSpec(folder: "resources-round-454x454/drawables", width: 454, height: 454, isMIP: false, isMonochrome: false),
    TargetSpec(folder: "resources-round-416x416/drawables", width: 416, height: 416, isMIP: false, isMonochrome: false),
    TargetSpec(folder: "resources-round-390x390/drawables", width: 390, height: 390, isMIP: false, isMonochrome: false),
    TargetSpec(folder: "resources-round-360x360/drawables", width: 360, height: 360, isMIP: false, isMonochrome: false),
    // Round MIP (64-color)
    TargetSpec(folder: "resources-round-280x280/drawables", width: 280, height: 280, isMIP: true, isMonochrome: false),
    TargetSpec(folder: "resources-round-260x260/drawables", width: 260, height: 260, isMIP: true, isMonochrome: false),
    TargetSpec(folder: "resources-round-240x240/drawables", width: 240, height: 240, isMIP: true, isMonochrome: false),
    TargetSpec(folder: "resources-round-218x218/drawables", width: 218, height: 218, isMIP: true, isMonochrome: false),
    // Rectangular AMOLED
    TargetSpec(folder: "resources-rectangle-320x360/drawables", width: 320, height: 360, isMIP: false, isMonochrome: false),
    TargetSpec(folder: "resources-rectangle-448x486/drawables", width: 448, height: 486, isMIP: false, isMonochrome: false),
    // Instinct Solar / E 176x176 (mapped via monkey.jungle)
    TargetSpec(folder: "resources-176x176/drawables", width: 176, height: 176, isMIP: true, isMonochrome: true),
]

let colorSpace = CGColorSpaceCreateDeviceRGB()

func rgba(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    return CGColor(colorSpace: colorSpace, components: [r / 255.0, g / 255.0, b / 255.0, a])!
}

func makeContext(width: Int, height: Int) -> CGContext {
    let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high
    // Flip to top-left origin (+x right, +y down) to match Garmin Dc coordinates!
    ctx.translateBy(x: 0, y: CGFloat(height))
    ctx.scaleBy(x: 1, y: -1)
    return ctx
}

func downsample(_ image: CGImage, toWidth w: Int, height h: Int) -> CGImage {
    let ctx = CGContext(
        data: nil,
        width: w,
        height: h,
        bitsPerComponent: 8,
        bytesPerRow: w * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    return ctx.makeImage()!
}

func savePNG(_ image: CGImage, to path: String) {
    let url = URL(fileURLWithPath: path)
    let dir = url.deletingLastPathComponent()
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("Failed to create image destination: \(path)")
    }
    CGImageDestinationAddImage(dest, image, nil)
    if !CGImageDestinationFinalize(dest) {
        fatalError("Failed to finalize PNG: \(path)")
    }
}

// Draw centered text in flipped (top-left origin) context
func drawCenteredText(
    _ ctx: CGContext,
    text: String,
    center: CGPoint,
    fontSize: CGFloat,
    weight: CTFontSymbolicTraits = [],
    color: CGColor,
    angle: CGFloat = 0,
    fontName: String = "HelveticaNeue-Medium",
    tracking: CGFloat = 0
) {
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
    let attrs: [CFString: Any] = [
        kCTFontAttributeName: font,
        kCTForegroundColorAttributeName: color,
        kCTKernAttributeName: tracking
    ]
    let attrStr = CFAttributedStringCreate(nil, text as CFString, attrs as CFDictionary)!
    let line = CTLineCreateWithAttributedString(attrStr)
    var ascent: CGFloat = 0
    var descent: CGFloat = 0
    var leading: CGFloat = 0
    let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))

    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    if angle != 0 {
        ctx.rotate(by: angle)
    }
    // Unflip Y locally for CoreText
    ctx.scaleBy(x: 1, y: -1)
    ctx.textPosition = CGPoint(x: -width / 2.0, y: -(ascent - descent) / 2.0)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

// Draw curved text along bottom arc (e.g. GARMIN at 6 o'clock)
func drawCurvedBottomText(
    _ ctx: CGContext,
    text: String,
    cx: CGFloat,
    cy: CGFloat,
    radius: CGFloat,
    fontSize: CGFloat,
    color: CGColor,
    angularSpread: CGFloat,
    fontName: String = "HelveticaNeue-Bold"
) {
    let chars = Array(text)
    let count = chars.count
    guard count > 0 else { return }
    // Center at bottom (pi/2 in screen coords where +y is down -> 6 o'clock)
    // Left-to-right reading along bottom means angle goes from (pi/2 + spread/2) down to (pi/2 - spread/2)
    let startAngle = CGFloat.pi / 2.0 + angularSpread / 2.0
    let step = count > 1 ? angularSpread / CGFloat(count - 1) : 0
    for i in 0..<count {
        let a = startAngle - CGFloat(i) * step
        let px = cx + cos(a) * radius
        let py = cy + sin(a) * radius
        let rot = a - CGFloat.pi / 2.0
        drawCenteredText(
            ctx,
            text: String(chars[i]),
            center: CGPoint(x: px, y: py),
            fontSize: fontSize,
            color: color,
            angle: rot,
            fontName: fontName
        )
    }
}

// Draw linear gradient clipped to current path
func fillLinearGradient(
    _ ctx: CGContext,
    colors: [CGColor],
    locations: [CGFloat],
    start: CGPoint,
    end: CGPoint
) {
    let grad = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: locations)!
    ctx.drawLinearGradient(grad, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
}

func fillRadialGradient(
    _ ctx: CGContext,
    colors: [CGColor],
    locations: [CGFloat],
    center: CGPoint,
    startR: CGFloat,
    endR: CGFloat
) {
    let grad = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: locations)!
    ctx.drawRadialGradient(
        grad,
        startCenter: center, startRadius: startR,
        endCenter: center, endRadius: endR,
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
}

// ============================================================================
// 1. DIAL BACKGROUND RENDERER
// ============================================================================
func renderDialBackground(spec: TargetSpec) -> CGImage {
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(spec.width) * ss)
    let sh = Int(CGFloat(spec.height) * ss)
    let ctx = makeContext(width: sw, height: sh)

    let cx = CGFloat(sw) / 2.0
    let cy = CGFloat(sh) / 2.0
    let R = min(CGFloat(sw), CGFloat(sh)) / 2.0

    // Pure black background
    ctx.setFillColor(rgba(0, 0, 0))
    ctx.fill(CGRect(x: 0, y: 0, width: sw, height: sh))

    // Clip to circular dial face
    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: cx - R, y: cy - R, width: R * 2, height: R * 2))
    ctx.clip()

    // 1A. Deep dark charcoal dial base gradient
    fillRadialGradient(
        ctx,
        colors: [rgba(28, 30, 34), rgba(18, 20, 23), rgba(11, 12, 14)],
        locations: [0.0, 0.68, 1.0],
        center: CGPoint(x: cx - R * 0.10, y: cy - R * 0.14),
        startR: 0,
        endR: R * 1.05
    )

    // 1B. Concentric guilloche grooves across main dial (0.05R .. 0.875R)
    if !spec.isMonochrome {
        let grooveStep = R * (spec.width >= 360 ? 0.0115 : 0.018)
        var r = grooveStep * 3
        while r < R * 0.872 {
            // Subtle dark groove + fine brushed highlight edge
            ctx.setStrokeColor(rgba(6, 7, 8, 0.65))
            ctx.setLineWidth(grooveStep * 0.45)
            ctx.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
            ctx.strokePath()

            let rHi = r + grooveStep * 0.42
            ctx.setStrokeColor(rgba(44, 48, 54, 0.34))
            ctx.setLineWidth(grooveStep * 0.30)
            ctx.addEllipse(in: CGRect(x: cx - rHi, y: cy - rHi, width: rHi * 2, height: rHi * 2))
            ctx.strokePath()

            r += grooveStep
        }

        // Subtle diagonal metallic brushed sheen (10:30 <-> 4:30)
        ctx.saveGState()
        ctx.setBlendMode(.screen)
        fillLinearGradient(
            ctx,
            colors: [
                rgba(255, 255, 255, 0.00),
                rgba(210, 220, 235, 0.045),
                rgba(255, 255, 255, 0.00),
                rgba(200, 210, 225, 0.035),
                rgba(255, 255, 255, 0.00)
            ],
            locations: [0.0, 0.28, 0.50, 0.74, 1.0],
            start: CGPoint(x: cx - R, y: cy - R),
            end: CGPoint(x: cx + R, y: cy + R)
        )
        ctx.restoreGState()
    }

    // 1C. Outer Chapter Ring (0.878R .. 1.00R)
    ctx.saveGState()
    let outerRingPath = CGMutablePath()
    outerRingPath.addEllipse(in: CGRect(x: cx - R, y: cy - R, width: R * 2, height: R * 2))
    outerRingPath.addEllipse(in: CGRect(x: cx - R * 0.878, y: cy - R * 0.878, width: R * 1.756, height: R * 1.756))
    ctx.addPath(outerRingPath)
    ctx.clip(using: .evenOdd)
    fillRadialGradient(
        ctx,
        colors: [rgba(14, 16, 19), rgba(22, 24, 28), rgba(9, 10, 12)],
        locations: [0.87, 0.94, 1.0],
        center: CGPoint(x: cx, y: cy),
        startR: 0,
        endR: R
    )
    ctx.restoreGState()

    // Subtle metallic lip separating main dial and chapter ring
    ctx.setStrokeColor(rgba(52, 56, 64, 0.8))
    ctx.setLineWidth(R * 0.005)
    ctx.addEllipse(in: CGRect(x: cx - R * 0.878, y: cy - R * 0.878, width: R * 1.756, height: R * 1.756))
    ctx.strokePath()

    // Subtle dark outer vignette near bezel edge
    ctx.setStrokeColor(rgba(0, 0, 0, 0.85))
    ctx.setLineWidth(R * 0.020)
    ctx.addEllipse(in: CGRect(x: cx - R * 0.992, y: cy - R * 0.992, width: R * 1.984, height: R * 1.984))
    ctx.strokePath()

    // 1D. Outer Chapter Ring Ticks + 5-Minute Numbers (full symmetrical 05..60 incl. 30)
    let subDiv = spec.width >= 360 ? 5 : 2
    let totalTicks = 60 * subDiv
    for i in 0..<totalTicks {
        let deg = Double(i) * (360.0 / Double(totalTicks)) // 0 = 12 o'clock
        // Skip tight gap around 5-minute numbers (every 30°, ±4.7°)
        let rem30 = deg.truncatingRemainder(dividingBy: 30.0)
        let dist30 = min(rem30, 30.0 - rem30)
        if dist30 < 4.7 { continue }

        let isMinTick = (i % subDiv == 0)
        let rad = CGFloat(deg * .pi / 180.0)
        let sinA = sin(rad)
        let cosA = cos(rad)

        let rOut = R * 0.985
        let rIn = isMinTick ? R * 0.908 : R * 0.935
        ctx.setStrokeColor(isMinTick ? rgba(138, 144, 154, 0.92) : rgba(82, 87, 96, 0.70))
        ctx.setLineWidth(isMinTick ? R * 0.0075 : R * 0.0042)
        ctx.move(to: CGPoint(x: cx + sinA * rIn, y: cy - cosA * rIn))
        ctx.addLine(to: CGPoint(x: cx + sinA * rOut, y: cy - cosA * rOut))
        ctx.strokePath()
    }

    // 5-minute chapter ring numbers (full 60, 05, 10, ..., 30, ..., 55)
    let chapterLabels = ["60", "05", "10", "15", "20", "25", "30", "35", "40", "45", "50", "55"]
    for idx in 0..<12 {
        let label = chapterLabels[idx]
        let rad = CGFloat(idx) * (.pi / 6.0)
        let rNum = R * 0.942
        let px = cx + sin(rad) * rNum
        let py = cy - cos(rad) * rNum
        // Rotate tangentially; bottom half (4..8 o'clock) flipped upright for natural readability
        var textAngle = rad
        if idx >= 4 && idx <= 8 {
            textAngle = rad - .pi
        }
        drawCenteredText(
            ctx,
            text: label,
            center: CGPoint(x: px, y: py),
            fontSize: R * 0.068,
            color: rgba(154, 160, 170, 0.95),
            angle: textAngle,
            fontName: "HelveticaNeue-Medium"
        )
    }

    // 1E. Top Weekly Distance Slim Static Recessed Track (10:12 to 1:48 => -54° to +54° from 12 o'clock)
    let arcR = R * 0.844
    let arcStart = -CGFloat.pi / 2.0 - CGFloat(54.0 * .pi / 180.0)
    let arcEnd   = -CGFloat.pi / 2.0 + CGFloat(54.0 * .pi / 180.0)
    ctx.saveGState()
    ctx.setStrokeColor(rgba(20, 22, 26, 0.90))
    ctx.setLineWidth(R * 0.022)
    ctx.setLineCap(.butt)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: arcR, startAngle: arcStart, endAngle: arcEnd, clockwise: false)
    ctx.strokePath()
    ctx.restoreGState()

    // 1F. Applied 3D Metallic Hour Baton Indices (full 12-hour horological balance!)
    // 12 o'clock: classic 3D faceted inverted triangle chronograph marker above slim top arc
    draw12TriangleMarker(ctx, cx: cx, cy: cy, R: R, innerR: R * 0.866, outerR: R * 0.898, halfW: R * 0.023)
    // 2, 4, 5, 7, 8, 10 o'clock: full applied batons
    for h in [2, 4, 5, 7, 8, 10] {
        let angle = CGFloat(h) * (.pi / 6.0)
        drawAppliedBaton(ctx, cx: cx, cy: cy, R: R, angle: angle, innerR: R * 0.730, outerR: R * 0.856, halfW: R * 0.0155)
    }
    // 11 & 1 o'clock: cleanly tucked just inside the slim top weekly distance arc
    for h in [1, 11] {
        let angle = CGFloat(h) * (.pi / 6.0)
        drawAppliedBaton(ctx, cx: cx, cy: cy, R: R, angle: angle, innerR: R * 0.720, outerR: R * 0.806, halfW: R * 0.0145)
    }
    // 3 & 9 o'clock: balanced applied batons cleanly outside the left/right subdials
    drawAppliedBaton(ctx, cx: cx, cy: cy, R: R, angle: .pi / 2.0, innerR: R * 0.760, outerR: R * 0.858, halfW: R * 0.0150)
    drawAppliedBaton(ctx, cx: cx, cy: cy, R: R, angle: 3.0 * .pi / 2.0, innerR: R * 0.760, outerR: R * 0.858, halfW: R * 0.0150)
    // 6 o'clock: balanced applied baton between 6h subdial and chapter ring "30"
    drawAppliedBaton(ctx, cx: cx, cy: cy, R: R, angle: .pi, innerR: R * 0.778, outerR: R * 0.864, halfW: R * 0.0150)

    // 1G. Three Recessed Chronograph Subdials
    let sub9 = CGPoint(x: cx - R * 0.440, y: cy + R * 0.005)
    let sub3 = CGPoint(x: cx + R * 0.440, y: cy + R * 0.005)
    let sub6 = CGPoint(x: cx,             y: cy + R * 0.455)
    let subR = R * 0.290

    // 9 o'clock: Brushed Metallic Titanium Silver Bezel Subdial (Body Battery)
    drawSubdial9(ctx, center: sub9, outerR: subR, dialR: R)

    // 3 o'clock: Dark Gunmetal Beveled Subdial (Heart Rate + VO2 MAX)
    drawSubdial3(ctx, center: sub3, outerR: subR, dialR: R)

    // 6 o'clock: Dark Gunmetal Beveled Subdial (Steps + Sunset)
    drawSubdial6(ctx, center: sub6, outerR: subR, dialR: R)

    ctx.restoreGState() // end circular clip

    let hiRes = ctx.makeImage()!
    return downsample(hiRes, toWidth: spec.width, height: spec.height)
}

func draw12TriangleMarker(
    _ ctx: CGContext,
    cx: CGFloat, cy: CGFloat, R: CGFloat,
    innerR: CGFloat, outerR: CGFloat, halfW: CGFloat
) {
    let tri = CGMutablePath()
    tri.move(to: CGPoint(x: cx - halfW, y: cy - outerR))
    tri.addLine(to: CGPoint(x: cx + halfW, y: cy - outerR))
    tri.addLine(to: CGPoint(x: cx,         y: cy - innerR))
    tri.closeSubpath()

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: R * 0.004, height: R * 0.010), blur: R * 0.012, color: rgba(0, 0, 0, 0.85))
    ctx.addPath(tri)
    ctx.setFillColor(rgba(190, 196, 206))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(tri)
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(244, 248, 242), rgba(206, 214, 218), rgba(140, 148, 158)],
        locations: [0.0, 0.55, 1.0],
        start: CGPoint(x: cx - halfW, y: cy - outerR),
        end: CGPoint(x: cx + halfW, y: cy - innerR)
    )
    ctx.restoreGState()
}

func drawAppliedBaton(
    _ ctx: CGContext,
    cx: CGFloat, cy: CGFloat, R: CGFloat,
    angle: CGFloat, innerR: CGFloat, outerR: CGFloat, halfW: CGFloat
) {
    ctx.saveGState()
    ctx.translateBy(x: cx, y: cy)
    ctx.rotate(by: angle)

    let len = outerR - innerR
    let yTop = -outerR
    let rect = CGRect(x: -halfW, y: yTop, width: halfW * 2, height: len)
    let cornerR = halfW * 0.45

    // Drop shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: R * 0.006, height: R * 0.012), blur: R * 0.016, color: rgba(0, 0, 0, 0.88))
    let outerPath = CGPath(roundedRect: rect, cornerWidth: cornerR, cornerHeight: cornerR, transform: nil)
    ctx.addPath(outerPath)
    ctx.setFillColor(rgba(120, 126, 134))
    ctx.fillPath()
    ctx.restoreGState()

    // Brushed metallic bevel outer body
    ctx.saveGState()
    ctx.addPath(outerPath)
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(220, 225, 232), rgba(145, 152, 162), rgba(90, 96, 105), rgba(180, 186, 196)],
        locations: [0.0, 0.35, 0.72, 1.0],
        start: CGPoint(x: -halfW, y: yTop),
        end: CGPoint(x: halfW, y: yTop + len)
    )
    ctx.restoreGState()

    // Bright luminous inner inlay
    let inset = halfW * 0.28
    let innerRect = rect.insetBy(dx: inset, dy: inset)
    let innerPath = CGPath(roundedRect: innerRect, cornerWidth: cornerR * 0.5, cornerHeight: cornerR * 0.5, transform: nil)
    ctx.saveGState()
    ctx.addPath(innerPath)
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(242, 246, 240), rgba(212, 222, 214), rgba(188, 198, 192)],
        locations: [0.0, 0.55, 1.0],
        start: CGPoint(x: -halfW, y: yTop),
        end: CGPoint(x: halfW, y: yTop + len)
    )
    ctx.restoreGState()

    ctx.restoreGState()
}

// 9 o'clock Subdial: Unified Dark Gunmetal Bezel (matching 3h & 6h) + Lightning Badge
func drawSubdial9(_ ctx: CGContext, center: CGPoint, outerR: CGFloat, dialR: CGFloat) {
    let bezelInnerR = outerR * 0.905
    drawGunmetalBezel(ctx, center: center, outerR: outerR, innerR: bezelInnerR, dialR: dialR)

    // Recessed Dark Subdial Cavity
    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: center.x - bezelInnerR, y: center.y - bezelInnerR, width: bezelInnerR * 2, height: bezelInnerR * 2))
    ctx.clip()

    fillRadialGradient(
        ctx,
        colors: [rgba(26, 29, 34), rgba(17, 19, 23), rgba(10, 11, 14)],
        locations: [0.0, 0.72, 1.0],
        center: CGPoint(x: center.x, y: center.y - bezelInnerR * 0.10),
        startR: 0,
        endR: bezelInnerR * 1.08
    )

    // Recessed inner shadow ring under bezel
    ctx.setStrokeColor(rgba(0, 0, 0, 0.72))
    ctx.setLineWidth(outerR * 0.065)
    ctx.addEllipse(in: CGRect(x: center.x - bezelInnerR, y: center.y - bezelInnerR, width: bezelInnerR * 2, height: bezelInnerR * 2))
    ctx.strokePath()

    // Dark recessed gauge track for Body Battery arc (r = 0.815 * outerR)
    let trackR = outerR * 0.815
    ctx.setStrokeColor(rgba(34, 38, 44, 0.95))
    ctx.setLineWidth(outerR * 0.068)
    ctx.addEllipse(in: CGRect(x: center.x - trackR, y: center.y - trackR, width: trackR * 2, height: trackR * 2))
    ctx.strokePath()

    // Subtle ticks inside the gauge track
    for i in 0..<24 {
        let a = CGFloat(i) * (.pi * 2.0 / 24.0)
        let isMajor = (i % 6 == 0)
        let r1 = outerR * (isMajor ? 0.690 : 0.730)
        let r2 = outerR * 0.770
        ctx.setStrokeColor(isMajor ? rgba(104, 110, 120, 0.65) : rgba(60, 66, 74, 0.50))
        ctx.setLineWidth(dialR * (isMajor ? 0.0045 : 0.003))
        ctx.move(to: CGPoint(x: center.x + sin(a) * r1, y: center.y - cos(a) * r1))
        ctx.addLine(to: CGPoint(x: center.x + sin(a) * r2, y: center.y - cos(a) * r2))
        ctx.strokePath()
    }

    // (Lightning icon is now drawn dynamically beside the Body Battery number)
    ctx.restoreGState()
}

func drawLightningBadge(_ ctx: CGContext, center: CGPoint, size: CGFloat) {
    // Shield / circle background with metallic sheen
    ctx.saveGState()
    let r = size
    ctx.addEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(148, 154, 164), rgba(92, 98, 108)],
        locations: [0.0, 1.0],
        start: CGPoint(x: center.x - r, y: center.y - r),
        end: CGPoint(x: center.x + r, y: center.y + r)
    )
    ctx.restoreGState()

    // Dark lightning bolt cutout inside badge
    let bolt = CGMutablePath()
    bolt.move(to: CGPoint(x: center.x + size * 0.12, y: center.y - size * 0.62))
    bolt.addLine(to: CGPoint(x: center.x - size * 0.42, y: center.y + size * 0.06))
    bolt.addLine(to: CGPoint(x: center.x - size * 0.02, y: center.y + size * 0.06))
    bolt.addLine(to: CGPoint(x: center.x - size * 0.16, y: center.y + size * 0.64))
    bolt.addLine(to: CGPoint(x: center.x + size * 0.42, y: center.y - size * 0.08))
    bolt.addLine(to: CGPoint(x: center.x + size * 0.02, y: center.y - size * 0.08))
    bolt.closeSubpath()
    ctx.setFillColor(rgba(18, 22, 28))
    ctx.addPath(bolt)
    ctx.fillPath()
}

// Helper for dark gunmetal beveled bezel (used by 3 o'clock & 6 o'clock subdials)
func drawGunmetalBezel(_ ctx: CGContext, center: CGPoint, outerR: CGFloat, innerR: CGFloat, dialR: CGFloat) {
    // Drop shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: dialR * 0.010, height: dialR * 0.018), blur: dialR * 0.032, color: rgba(0, 0, 0, 0.90))
    ctx.setFillColor(rgba(14, 16, 20))
    ctx.fillEllipse(in: CGRect(x: center.x - outerR, y: center.y - outerR, width: outerR * 2, height: outerR * 2))
    ctx.restoreGState()

    // Gunmetal metallic ring
    ctx.saveGState()
    let ring = CGMutablePath()
    ring.addEllipse(in: CGRect(x: center.x - outerR, y: center.y - outerR, width: outerR * 2, height: outerR * 2))
    ring.addEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))
    ctx.addPath(ring)
    ctx.clip(using: .evenOdd)
    fillLinearGradient(
        ctx,
        colors: [
            rgba(74, 79, 87),
            rgba(34, 37, 42),
            rgba(17, 19, 22),
            rgba(62, 67, 75),
            rgba(88, 94, 102)
        ],
        locations: [0.0, 0.28, 0.52, 0.78, 1.0],
        start: CGPoint(x: center.x - outerR, y: center.y - outerR),
        end: CGPoint(x: center.x + outerR, y: center.y + outerR)
    )
    ctx.restoreGState()

    // Crisp rim highlights
    ctx.setStrokeColor(rgba(96, 102, 112, 0.34))
    ctx.setLineWidth(dialR * 0.004)
    ctx.addEllipse(in: CGRect(x: center.x - outerR * 0.99, y: center.y - outerR * 0.99, width: outerR * 1.98, height: outerR * 1.98))
    ctx.strokePath()

    ctx.setStrokeColor(rgba(12, 14, 18, 0.95))
    ctx.setLineWidth(dialR * 0.005)
    ctx.addEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))
    ctx.strokePath()
}

// 3 o'clock Subdial: Heart Rate + Area Graph + VO2 MAX slot
func drawSubdial3(_ ctx: CGContext, center: CGPoint, outerR: CGFloat, dialR: CGFloat) {
    let innerR = outerR * 0.905
    drawGunmetalBezel(ctx, center: center, outerR: outerR, innerR: innerR, dialR: dialR)

    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))
    ctx.clip()

    fillRadialGradient(
        ctx,
        colors: [rgba(26, 29, 34), rgba(16, 18, 22), rgba(10, 11, 14)],
        locations: [0.0, 0.74, 1.0],
        center: CGPoint(x: center.x, y: center.y - innerR * 0.10),
        startR: 0,
        endR: innerR * 1.08
    )

    // Subtle inner depth shadow
    ctx.setStrokeColor(rgba(0, 0, 0, 0.70))
    ctx.setLineWidth(outerR * 0.065)
    ctx.addEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))
    ctx.strokePath()

    // Subtle chart horizontal reference lines in lower half
    ctx.setStrokeColor(rgba(54, 58, 66, 0.35))
    ctx.setLineWidth(dialR * 0.003)
    for frac in [0.12, 0.34, 0.56] as [CGFloat] {
        let y = center.y + innerR * frac
        ctx.move(to: CGPoint(x: center.x - innerR * 0.78, y: y))
        ctx.addLine(to: CGPoint(x: center.x + innerR * 0.78, y: y))
        ctx.strokePath()
    }

    // Perimeter scale ticks (skip upper-right VO2 MAX arc 12°..74°)
    for i in 0..<36 {
        let deg = Double(i) * 10.0
        if deg >= 10.0 && deg <= 76.0 { continue }
        let a = CGFloat(deg * .pi / 180.0)
        let isMajor = (i % 3 == 0)
        let r1 = innerR * (isMajor ? 0.85 : 0.90)
        let r2 = innerR * 0.96
        ctx.setStrokeColor(isMajor ? rgba(116, 122, 132, 0.65) : rgba(70, 76, 84, 0.50))
        ctx.setLineWidth(dialR * (isMajor ? 0.0045 : 0.003))
        ctx.move(to: CGPoint(x: center.x + sin(a) * r1, y: center.y - cos(a) * r1))
        ctx.addLine(to: CGPoint(x: center.x + sin(a) * r2, y: center.y - cos(a) * r2))
        ctx.strokePath()
    }

    // Subtle warm-orange accent micro-arc along upper-right rim for VO2 MAX badge
    ctx.setStrokeColor(rgba(210, 96, 36, 0.28))
    ctx.setLineWidth(dialR * 0.007)
    ctx.addArc(
        center: center,
        radius: innerR * 0.91,
        startAngle: -CGFloat.pi / 2.0 + CGFloat(14.0 * .pi / 180.0),
        endAngle: -CGFloat.pi / 2.0 + CGFloat(72.0 * .pi / 180.0),
        clockwise: false
    )
    ctx.strokePath()

    ctx.restoreGState()
}

// 6 o'clock Subdial: Steps + Sunset
func drawSubdial6(_ ctx: CGContext, center: CGPoint, outerR: CGFloat, dialR: CGFloat) {
    let innerR = outerR * 0.905
    drawGunmetalBezel(ctx, center: center, outerR: outerR, innerR: innerR, dialR: dialR)

    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))
    ctx.clip()

    fillRadialGradient(
        ctx,
        colors: [rgba(28, 31, 36), rgba(18, 20, 24), rgba(10, 12, 15)],
        locations: [0.0, 0.72, 1.0],
        center: CGPoint(x: center.x, y: center.y - innerR * 0.10),
        startR: 0,
        endR: innerR * 1.08
    )

    // Subtle inner depth shadow
    ctx.setStrokeColor(rgba(0, 0, 0, 0.70))
    ctx.setLineWidth(outerR * 0.065)
    ctx.addEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))
    ctx.strokePath()

    // Perimeter fine ticks (60 ticks, finer along top half like tachometer)
    for i in 0..<40 {
        let a = CGFloat(i) * (.pi * 2.0 / 40.0)
        let isMajor = (i % 5 == 0)
        let r1 = innerR * (isMajor ? 0.84 : 0.895)
        let r2 = innerR * 0.96
        ctx.setStrokeColor(isMajor ? rgba(136, 142, 152, 0.75) : rgba(74, 80, 88, 0.55))
        ctx.setLineWidth(dialR * (isMajor ? 0.005 : 0.003))
        ctx.move(to: CGPoint(x: center.x + sin(a) * r1, y: center.y - cos(a) * r1))
        ctx.addLine(to: CGPoint(x: center.x + sin(a) * r2, y: center.y - cos(a) * r2))
        ctx.strokePath()
    }

    // Subtle dark recessed step arc track on upper/side perimeter (from 8 o'clock clockwise to 4 o'clock)
    ctx.setStrokeColor(rgba(40, 44, 50, 0.85))
    ctx.setLineWidth(outerR * 0.055)
    ctx.addArc(
        center: center,
        radius: innerR * 0.89,
        startAngle: CGFloat(145.0 * .pi / 180.0),
        endAngle: CGFloat(35.0 * .pi / 180.0),
        clockwise: false
    )
    ctx.strokePath()

    // (Scale labels "0" and dynamic step goal e.g. "10k" are drawn in RunnerChronoView.mc)
    // Warm muted Sunset Icon centered above sunset time
    drawSunsetIcon(ctx, center: CGPoint(x: center.x, y: center.y + innerR * 0.25), size: outerR * 0.150)

    ctx.restoreGState()
}

func drawSunsetIcon(_ ctx: CGContext, center: CGPoint, size: CGFloat) {
    // Horizon line
    ctx.setStrokeColor(rgba(176, 134, 46, 0.88))
    ctx.setLineWidth(size * 0.16)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: center.x - size * 1.10, y: center.y + size * 0.25))
    ctx.addLine(to: CGPoint(x: center.x + size * 1.10, y: center.y + size * 0.25))
    ctx.strokePath()

    // Half sun dome above horizon
    ctx.saveGState()
    ctx.addArc(
        center: CGPoint(x: center.x, y: center.y + size * 0.22),
        radius: size * 0.52,
        startAngle: .pi,
        endAngle: 0,
        clockwise: false
    )
    ctx.closePath()
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(208, 174, 72), rgba(182, 114, 28)],
        locations: [0.0, 1.0],
        start: CGPoint(x: center.x, y: center.y - size * 0.35),
        end: CGPoint(x: center.x, y: center.y + size * 0.25)
    )
    ctx.restoreGState()

    // Sun rays
    ctx.setStrokeColor(rgba(196, 158, 56, 0.86))
    ctx.setLineWidth(size * 0.13)
    for deg in [-150.0, -120.0, -90.0, -60.0, -30.0] {
        let a = CGFloat(deg * .pi / 180.0)
        let r1 = size * 0.72
        let r2 = size * 1.02
        ctx.move(to: CGPoint(x: center.x + cos(a) * r1, y: center.y + size * 0.22 + sin(a) * r1))
        ctx.addLine(to: CGPoint(x: center.x + cos(a) * r2, y: center.y + size * 0.22 + sin(a) * r2))
        ctx.strokePath()
    }
}

// ============================================================================
// 2. METALLIC SKELETON WATCH HANDS + SOFT DROP SHADOW BITMAPS
// ============================================================================
// Exact normalized hand proportions (MUST match constants in RunnerChronoView.mc!)
// Hour hand:   tip = 0.56R, tail = 0.08R (circular hub collar), pad = 0.03R, halfW = 0.062R
//   pivotRatioY = (0.56 + 0.03) / (0.56 + 0.08 + 0.06) = 0.59 / 0.70 = 0.8428571
// Minute hand: tip = 0.82R, tail = 0.08R (circular hub collar), pad = 0.03R, halfW = 0.050R
//   pivotRatioY = (0.82 + 0.03) / (0.82 + 0.08 + 0.06) = 0.85 / 0.96 = 0.8854167

struct HandGeometry {
    let tipRatio: CGFloat
    let tailRatio: CGFloat
    let padRatio: CGFloat
    let halfWRatio: CGFloat
    let lumeStartRatio: CGFloat
}

let hourGeo = HandGeometry(tipRatio: 0.56, tailRatio: 0.08, padRatio: 0.03, halfWRatio: 0.062, lumeStartRatio: 0.50)
let minGeo  = HandGeometry(tipRatio: 0.82, tailRatio: 0.08, padRatio: 0.03, halfWRatio: 0.050, lumeStartRatio: 0.55)

func buildHandPaths(cx: CGFloat, cy: CGFloat, R: CGFloat, g: HandGeometry) -> (outer: CGPath, cutout: CGPath, lume: CGPath, hub: CGPath) {
    let L = R * g.tipRatio
    let W = R * g.halfWRatio

    // Outer sword-skeleton silhouette terminating smoothly at circular pivot collar
    let outer = CGMutablePath()
    outer.move(to: CGPoint(x: cx - W * 0.54, y: cy))                   // pivot left
    outer.addLine(to: CGPoint(x: cx - W * 0.88, y: cy - L * 0.16))     // shoulder left
    outer.addLine(to: CGPoint(x: cx - W * 1.00, y: cy - L * 0.78))     // widest upper left
    outer.addLine(to: CGPoint(x: cx - W * 0.22, y: cy - L * 0.985))    // chamfered sword tip left
    outer.addLine(to: CGPoint(x: cx,            y: cy - L))            // sharp apex
    outer.addLine(to: CGPoint(x: cx + W * 0.22, y: cy - L * 0.985))    // chamfered sword tip right
    outer.addLine(to: CGPoint(x: cx + W * 1.00, y: cy - L * 0.78))     // widest upper right
    outer.addLine(to: CGPoint(x: cx + W * 0.88, y: cy - L * 0.16))     // shoulder right
    outer.addLine(to: CGPoint(x: cx + W * 0.54, y: cy))                // pivot right
    outer.closeSubpath()

    // True hollow transparent skeleton cutout (from above hub to lume bridge)
    let cutBottom = cy - L * 0.16
    let cutTop    = cy - L * (g.lumeStartRatio - 0.04)
    let cutout = CGMutablePath()
    cutout.move(to: CGPoint(x: cx - W * 0.36, y: cutBottom))
    cutout.addLine(to: CGPoint(x: cx - W * 0.52, y: cutTop))
    cutout.addLine(to: CGPoint(x: cx + W * 0.52, y: cutTop))
    cutout.addLine(to: CGPoint(x: cx + W * 0.36, y: cutBottom))
    cutout.closeSubpath()

    // Luminous Super-LumiNova sword tip inlay
    let lumeBottom = cy - L * (g.lumeStartRatio + 0.03)
    let lumeShoulder = cy - L * 0.80
    let lumeApex = cy - L * 0.945
    let lume = CGMutablePath()
    lume.move(to: CGPoint(x: cx - W * 0.54, y: lumeBottom))
    lume.addLine(to: CGPoint(x: cx - W * 0.58, y: lumeShoulder))
    lume.addLine(to: CGPoint(x: cx,            y: lumeApex))
    lume.addLine(to: CGPoint(x: cx + W * 0.58, y: lumeShoulder))
    lume.addLine(to: CGPoint(x: cx + W * 0.54, y: lumeBottom))
    lume.closeSubpath()

    // Circular metallic boss around pivot
    let hubR = R * 0.068
    let hub = CGPath(ellipseIn: CGRect(x: cx - hubR, y: cy - hubR, width: hubR * 2, height: hubR * 2), transform: nil)

    return (outer, cutout, lume, hub)
}

func renderHand(spec: TargetSpec, geo: HandGeometry, isShadow: Bool) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let R = D / 2.0

    // Compute exact integer target dimensions (must be even width for crisp symmetry)
    let maxHalfW = max(geo.halfWRatio, 0.074)
    let targetW = max(14, Int(ceil(R * (maxHalfW * 2.0 + geo.padRatio * 2.4) / 2.0)) * 2)
    let targetH = max(24, Int(ceil(R * (geo.tipRatio + geo.tailRatio + geo.padRatio * 2.0))))

    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(targetW) * ss)
    let sh = Int(CGFloat(targetH) * ss)
    let sR = R * ss
    let cx = CGFloat(sw) / 2.0
    let pivotRatioY = (geo.tipRatio + geo.padRatio) / (geo.tipRatio + geo.tailRatio + geo.padRatio * 2.0)
    let cy = CGFloat(sh) * pivotRatioY

    let ctx = makeContext(width: sw, height: sh)
    let paths = buildHandPaths(cx: cx, cy: cy, R: sR, g: geo)

    // Combined body (outer + circular hub) with true hollow cutout via even-odd rule
    let bodyWithHole = CGMutablePath()
    bodyWithHole.addPath(paths.outer)
    bodyWithHole.addPath(paths.cutout)

    if isShadow {
        // Render soft Gaussian shadow silhouette with true transparent hole (stronger depth separation)
        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: sR * 0.024, color: rgba(0, 0, 0, 0.82))
        ctx.setFillColor(rgba(0, 0, 0, 0.68))
        ctx.addPath(bodyWithHole)
        ctx.fillPath(using: .evenOdd)
        ctx.addPath(paths.hub)
        ctx.fillPath()
        ctx.restoreGState()

        // Punch out cutout cleanly so shadow doesn't darken inside hollow hole excessively
        ctx.saveGState()
        ctx.setBlendMode(.clear)
        ctx.addPath(paths.cutout)
        ctx.fillPath()
        ctx.restoreGState()

        let hiRes = ctx.makeImage()!
        return downsample(hiRes, toWidth: targetW, height: targetH)
    }

    // --- METALLIC 3D HAND RENDERING ---
    // 1. Left & right faceted metallic body (classic luxury watch 2-facet sheen!)
    ctx.saveGState()
    ctx.addPath(bodyWithHole)
    ctx.clip(using: .evenOdd)

    // Base brushed steel vertical gradient
    fillLinearGradient(
        ctx,
        colors: [rgba(232, 236, 242), rgba(188, 194, 204), rgba(132, 138, 148), rgba(170, 176, 186)],
        locations: [0.0, 0.35, 0.75, 1.0],
        start: CGPoint(x: cx, y: cy - sR * geo.tipRatio),
        end: CGPoint(x: cx, y: cy + sR * geo.tailRatio)
    )

    // Left facet brighter specular highlight
    ctx.saveGState()
    ctx.clip(to: CGRect(x: 0, y: 0, width: cx, height: CGFloat(sh)))
    fillLinearGradient(
        ctx,
        colors: [rgba(248, 250, 255, 0.55), rgba(215, 220, 228, 0.25)],
        locations: [0.0, 1.0],
        start: CGPoint(x: cx - sR * geo.halfWRatio, y: cy - sR * geo.tipRatio),
        end: CGPoint(x: cx, y: cy + sR * geo.tailRatio)
    )
    ctx.restoreGState()

    // Right facet darker gunmetal bevel
    ctx.saveGState()
    ctx.clip(to: CGRect(x: cx, y: 0, width: CGFloat(sw) - cx, height: CGFloat(sh)))
    fillLinearGradient(
        ctx,
        colors: [rgba(90, 96, 106, 0.42), rgba(50, 54, 62, 0.55)],
        locations: [0.0, 1.0],
        start: CGPoint(x: cx, y: cy - sR * geo.tipRatio),
        end: CGPoint(x: cx + sR * geo.halfWRatio, y: cy + sR * geo.tailRatio)
    )
    ctx.restoreGState()
    ctx.restoreGState()

    // 2. Circular metallic boss at pivot
    let hubR = sR * 0.068
    ctx.saveGState()
    ctx.addPath(paths.hub)
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(226, 230, 236), rgba(136, 142, 152), rgba(74, 78, 86)],
        locations: [0.0, 0.52, 1.0],
        start: CGPoint(x: cx - hubR, y: cy - hubR),
        end: CGPoint(x: cx + hubR, y: cy + hubR)
    )
    ctx.restoreGState()

    // Dark outline around outer hand & cutout edges for crisp metallic definition
    ctx.setStrokeColor(rgba(24, 28, 34, 0.85))
    ctx.setLineWidth(sR * 0.0065)
    ctx.addPath(paths.outer)
    ctx.strokePath()

    ctx.setStrokeColor(rgba(30, 34, 40, 0.90))
    ctx.setLineWidth(sR * 0.0055)
    ctx.addPath(paths.cutout)
    ctx.strokePath()

    // 3. Super-LumiNova Pale Green Luminous Tip Inlay
    ctx.saveGState()
    ctx.addPath(paths.lume)
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(232, 252, 206), rgba(196, 232, 158), rgba(170, 212, 134)],
        locations: [0.0, 0.55, 1.0],
        start: CGPoint(x: cx - sR * geo.halfWRatio * 0.5, y: cy - sR * geo.tipRatio),
        end: CGPoint(x: cx + sR * geo.halfWRatio * 0.5, y: cy - sR * geo.tipRatio * geo.lumeStartRatio)
    )
    ctx.restoreGState()

    // Crisp hairline recess around lume inlay
    ctx.setStrokeColor(rgba(48, 56, 46, 0.78))
    ctx.setLineWidth(sR * 0.0045)
    ctx.addPath(paths.lume)
    ctx.strokePath()

    let hiRes = ctx.makeImage()!
    return downsample(hiRes, toWidth: targetW, height: targetH)
}

// ============================================================================
// 3. WEATHER ICONS (Crisp Miniature Bitmaps)
// ============================================================================
enum WeatherIconKind: String, CaseIterable {
    case sun = "wx_sun"
    case partly = "wx_partly"
    case cloud = "wx_cloud"
    case rain = "wx_rain"
    case snow = "wx_snow"
}

func renderWeatherIcon(spec: TargetSpec, kind: WeatherIconKind) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let w = max(14, Int(round(D * 0.072)))
    let h = max(12, Int(round(D * 0.056)))
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(w) * ss)
    let sh = Int(CGFloat(h) * ss)
    let ctx = makeContext(width: sw, height: sh)
    let fw = CGFloat(sw)
    let fh = CGFloat(sh)

    func drawSun(center: CGPoint, r: CGFloat) {
        // Rays
        ctx.setStrokeColor(rgba(255, 204, 54))
        ctx.setLineWidth(r * 0.24)
        ctx.setLineCap(.round)
        for i in 0..<8 {
            let a = CGFloat(i) * (.pi / 4.0)
            ctx.move(to: CGPoint(x: center.x + cos(a) * r * 1.28, y: center.y + sin(a) * r * 1.28))
            ctx.addLine(to: CGPoint(x: center.x + cos(a) * r * 1.68, y: center.y + sin(a) * r * 1.68))
            ctx.strokePath()
        }
        // Disc
        ctx.saveGState()
        ctx.addEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        ctx.clip()
        fillLinearGradient(
            ctx,
            colors: [rgba(255, 228, 96), rgba(246, 166, 28)],
            locations: [0.0, 1.0],
            start: CGPoint(x: center.x, y: center.y - r),
            end: CGPoint(x: center.x, y: center.y + r)
        )
        ctx.restoreGState()
    }

    func drawCloud(x: CGFloat, y: CGFloat, scale: CGFloat, dark: Bool = false) {
        let p = CGMutablePath()
        let baseH = scale * 0.34
        let rect = CGRect(x: x - scale * 0.48, y: y - baseH * 0.2, width: scale * 0.96, height: baseH)
        p.addRoundedRect(in: rect, cornerWidth: baseH * 0.5, cornerHeight: baseH * 0.5)
        p.addEllipse(in: CGRect(x: x - scale * 0.36, y: y - scale * 0.34, width: scale * 0.44, height: scale * 0.44))
        p.addEllipse(in: CGRect(x: x - scale * 0.08, y: y - scale * 0.44, width: scale * 0.50, height: scale * 0.50))

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: scale * 0.04), blur: scale * 0.06, color: rgba(0, 0, 0, 0.55))
        ctx.setFillColor(dark ? rgba(168, 178, 192) : rgba(235, 240, 246))
        ctx.addPath(p)
        ctx.fillPath()
        ctx.restoreGState()

        ctx.saveGState()
        ctx.addPath(p)
        ctx.clip()
        fillLinearGradient(
            ctx,
            colors: dark ? [rgba(205, 214, 226), rgba(132, 144, 160)] : [rgba(250, 252, 255), rgba(188, 198, 210)],
            locations: [0.0, 1.0],
            start: CGPoint(x: x, y: y - scale * 0.46),
            end: CGPoint(x: x, y: y + baseH)
        )
        ctx.restoreGState()
    }

    switch kind {
    case .sun:
        drawSun(center: CGPoint(x: fw * 0.50, y: fh * 0.50), r: fh * 0.27)
    case .partly:
        drawSun(center: CGPoint(x: fw * 0.62, y: fh * 0.37), r: fh * 0.20)
        drawCloud(x: fw * 0.44, y: fh * 0.65, scale: fw * 0.72)
    case .cloud:
        drawCloud(x: fw * 0.50, y: fh * 0.60, scale: fw * 0.80, dark: false)
    case .rain:
        drawCloud(x: fw * 0.50, y: fh * 0.48, scale: fw * 0.76, dark: true)
        ctx.setStrokeColor(rgba(78, 184, 255))
        ctx.setLineWidth(fh * 0.075)
        ctx.setLineCap(.round)
        for dx in [-0.20, 0.0, 0.20] as [CGFloat] {
            let rx = fw * (0.50 + dx)
            ctx.move(to: CGPoint(x: rx + fw * 0.03, y: fh * 0.72))
            ctx.addLine(to: CGPoint(x: rx - fw * 0.04, y: fh * 0.90))
            ctx.strokePath()
        }
    case .snow:
        drawCloud(x: fw * 0.50, y: fh * 0.48, scale: fw * 0.76, dark: true)
        ctx.setFillColor(rgba(220, 240, 255))
        let dr = fh * 0.068
        for (dx, dy) in [(-0.20, 0.80), (0.0, 0.86), (0.20, 0.80)] as [(CGFloat, CGFloat)] {
            ctx.fillEllipse(in: CGRect(x: fw * (0.5 + dx) - dr, y: fh * dy - dr, width: dr * 2, height: dr * 2))
        }
    }

    let hiRes = ctx.makeImage()!
    return downsample(hiRes, toWidth: w, height: h)
}

// ============================================================================
// 3B. BLUETOOTH DISCONNECTED ICON (Crisp Miniature Rune + Slash)
// ============================================================================
func renderBluetoothOffIcon(spec: TargetSpec) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let w = max(12, Int(round(D * 0.044)))
    let h = max(14, Int(round(D * 0.052)))
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(w) * ss)
    let sh = Int(CGFloat(h) * ss)
    let ctx = makeContext(width: sw, height: sh)

    let fw = CGFloat(sw)
    let fh = CGFloat(sh)
    let cx = fw * 0.50
    let cy = fh * 0.50
    let rx = fw * 0.27
    let ry = fh * 0.38

    // Crisp silver-blue Bluetooth rune (ᛒ) so the shape is unmistakably Bluetooth
    ctx.setStrokeColor(rgba(168, 178, 192, 0.95))
    ctx.setLineWidth(fw * 0.095)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)

    let rune = CGMutablePath()
    rune.move(to: CGPoint(x: cx - rx * 0.90, y: cy - ry * 0.45))
    rune.addLine(to: CGPoint(x: cx + rx, y: cy + ry * 0.45))
    rune.addLine(to: CGPoint(x: cx, y: cy + ry))
    rune.addLine(to: CGPoint(x: cx, y: cy - ry))
    rune.addLine(to: CGPoint(x: cx + rx, y: cy - ry * 0.45))
    rune.addLine(to: CGPoint(x: cx - rx * 0.90, y: cy + ry * 0.45))
    ctx.addPath(rune)
    ctx.strokePath()

    // Thin crisp warning orange-red diagonal disconnect slash
    ctx.setStrokeColor(rgba(10, 12, 16, 0.95))
    ctx.setLineWidth(fw * 0.14)
    ctx.move(to: CGPoint(x: fw * 0.14, y: fh * 0.15))
    ctx.addLine(to: CGPoint(x: fw * 0.86, y: fh * 0.85))
    ctx.strokePath()

    ctx.setStrokeColor(rgba(232, 86, 52, 1.0))
    ctx.setLineWidth(fw * 0.085)
    ctx.move(to: CGPoint(x: fw * 0.14, y: fh * 0.15))
    ctx.addLine(to: CGPoint(x: fw * 0.86, y: fh * 0.85))
    ctx.strokePath()

    let hiRes = ctx.makeImage()!
    return downsample(hiRes, toWidth: w, height: h)
}

// ============================================================================
// 3C. MICRO DATA ICONS (Runner, Bolt, Red Heart, Footprints)
// ============================================================================
func renderRunIcon(spec: TargetSpec) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let s = max(10, Int(round(D * 0.035)))
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(s) * ss)
    let ctx = makeContext(width: sw, height: sw)
    let f = CGFloat(sw)

    // Head
    ctx.setFillColor(rgba(225, 134, 62, 0.96))
    let headR = f * 0.115
    ctx.fillEllipse(in: CGRect(x: f * 0.60 - headR, y: f * 0.19 - headR, width: headR * 2, height: headR * 2))

    // Dynamic running stick silhouette
    ctx.setStrokeColor(rgba(225, 134, 62, 0.96))
    ctx.setLineWidth(f * 0.105)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)

    // Torso
    ctx.move(to: CGPoint(x: f * 0.54, y: f * 0.34))
    ctx.addLine(to: CGPoint(x: f * 0.44, y: f * 0.60))
    ctx.strokePath()
    // Forward & trailing arms
    ctx.move(to: CGPoint(x: f * 0.24, y: f * 0.44))
    ctx.addLine(to: CGPoint(x: f * 0.40, y: f * 0.36))
    ctx.addLine(to: CGPoint(x: f * 0.54, y: f * 0.38))
    ctx.addLine(to: CGPoint(x: f * 0.72, y: f * 0.48))
    ctx.addLine(to: CGPoint(x: f * 0.82, y: f * 0.40))
    ctx.strokePath()
    // Stride legs
    ctx.move(to: CGPoint(x: f * 0.44, y: f * 0.60))
    ctx.addLine(to: CGPoint(x: f * 0.64, y: f * 0.70))
    ctx.addLine(to: CGPoint(x: f * 0.74, y: f * 0.88))
    ctx.strokePath()
    ctx.move(to: CGPoint(x: f * 0.44, y: f * 0.60))
    ctx.addLine(to: CGPoint(x: f * 0.28, y: f * 0.74))
    ctx.addLine(to: CGPoint(x: f * 0.16, y: f * 0.82))
    ctx.strokePath()

    return downsample(ctx.makeImage()!, toWidth: s, height: s)
}

func renderBoltIcon(spec: TargetSpec) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let w = max(10, Int(round(D * 0.032)))
    let h = max(14, Int(round(D * 0.046)))
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(w) * ss)
    let sh = Int(CGFloat(h) * ss)
    let ctx = makeContext(width: sw, height: sh)
    let fw = CGFloat(sw)
    let fh = CGFloat(sh)

    let bolt = CGMutablePath()
    bolt.move(to: CGPoint(x: fw * 0.62, y: fh * 0.06))
    bolt.addLine(to: CGPoint(x: fw * 0.14, y: fh * 0.54))
    bolt.addLine(to: CGPoint(x: fw * 0.48, y: fh * 0.54))
    bolt.addLine(to: CGPoint(x: fw * 0.34, y: fh * 0.94))
    bolt.addLine(to: CGPoint(x: fw * 0.86, y: fh * 0.44))
    bolt.addLine(to: CGPoint(x: fw * 0.52, y: fh * 0.44))
    bolt.closeSubpath()

    ctx.saveGState()
    ctx.addPath(bolt)
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(110, 212, 236), rgba(56, 162, 194)],
        locations: [0.0, 1.0],
        start: CGPoint(x: fw * 0.5, y: 0),
        end: CGPoint(x: fw * 0.5, y: fh)
    )
    ctx.restoreGState()

    return downsample(ctx.makeImage()!, toWidth: w, height: h)
}

func renderHeartIcon(spec: TargetSpec) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let w = max(12, Int(round(D * 0.038)))
    let h = max(11, Int(round(D * 0.035)))
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(w) * ss)
    let sh = Int(CGFloat(h) * ss)
    let ctx = makeContext(width: sw, height: sh)
    let fw = CGFloat(sw)
    let fh = CGFloat(sh)

    let heart = CGMutablePath()
    heart.move(to: CGPoint(x: fw * 0.50, y: fh * 0.88))
    heart.addCurve(
        to: CGPoint(x: fw * 0.08, y: fh * 0.34),
        control1: CGPoint(x: fw * 0.22, y: fh * 0.68),
        control2: CGPoint(x: fw * 0.08, y: fh * 0.50)
    )
    heart.addCurve(
        to: CGPoint(x: fw * 0.50, y: fh * 0.26),
        control1: CGPoint(x: fw * 0.08, y: fh * 0.12),
        control2: CGPoint(x: fw * 0.36, y: fh * 0.08)
    )
    heart.addCurve(
        to: CGPoint(x: fw * 0.92, y: fh * 0.34),
        control1: CGPoint(x: fw * 0.64, y: fh * 0.08),
        control2: CGPoint(x: fw * 0.92, y: fh * 0.12)
    )
    heart.addCurve(
        to: CGPoint(x: fw * 0.50, y: fh * 0.88),
        control1: CGPoint(x: fw * 0.92, y: fh * 0.50),
        control2: CGPoint(x: fw * 0.78, y: fh * 0.68)
    )
    heart.closeSubpath()

    ctx.saveGState()
    ctx.addPath(heart)
    ctx.clip()
    fillLinearGradient(
        ctx,
        colors: [rgba(224, 64, 64), rgba(164, 34, 34)],
        locations: [0.0, 1.0],
        start: CGPoint(x: fw * 0.5, y: fh * 0.10),
        end: CGPoint(x: fw * 0.5, y: fh * 0.90)
    )
    ctx.restoreGState()

    return downsample(ctx.makeImage()!, toWidth: w, height: h)
}

func renderStepsIcon(spec: TargetSpec) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let w = max(12, Int(round(D * 0.038)))
    let h = max(14, Int(round(D * 0.044)))
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(w) * ss)
    let sh = Int(CGFloat(h) * ss)
    let ctx = makeContext(width: sw, height: sh)
    let fw = CGFloat(sw)
    let fh = CGFloat(sh)

    func drawFoot(cx: CGFloat, cy: CGFloat, tilt: CGFloat) {
        ctx.saveGState()
        ctx.translateBy(x: cx, y: cy)
        ctx.rotate(by: tilt)
        ctx.setFillColor(rgba(164, 174, 188, 0.94))
        // Forefoot sole
        ctx.fillEllipse(in: CGRect(x: -fw * 0.13, y: -fh * 0.24, width: fw * 0.26, height: fh * 0.26))
        // Heel pad
        ctx.fillEllipse(in: CGRect(x: -fw * 0.10, y: fh * 0.05, width: fw * 0.20, height: fh * 0.16))
        ctx.restoreGState()
    }

    // Left footprint (slightly higher) & right footprint (slightly lower)
    drawFoot(cx: fw * 0.30, cy: fh * 0.40, tilt: -0.10)
    drawFoot(cx: fw * 0.70, cy: fh * 0.62, tilt: 0.10)

    return downsample(ctx.makeImage()!, toWidth: w, height: h)
}

// ============================================================================
// 3D. FAMOUS WATCHMAKER BRAND EMBLEMS (GARMIN, ROLEX, SEIKO, OMEGA, TUDOR)
// ============================================================================
enum BrandKind: String, CaseIterable {
    case garmin = "brand_garmin"
    case rolex  = "brand_rolex"
    case seiko  = "brand_seiko"
    case omega  = "brand_omega"
    case tudor  = "brand_tudor"
}

func renderBrandEmblem(spec: TargetSpec, kind: BrandKind) -> CGImage {
    let D = CGFloat(min(spec.width, spec.height))
    let w = max(60, Int(round(D * 0.285)))
    let h = max(16, Int(round(D * 0.070)))
    let ss: CGFloat = 4.0
    let sw = Int(CGFloat(w) * ss)
    let sh = Int(CGFloat(h) * ss)
    let ctx = makeContext(width: sw, height: sh)
    let fw = CGFloat(sw)
    let fh = CGFloat(sh)

    let silver = rgba(186, 194, 204, 0.96)
    let gold   = rgba(212, 184, 114, 0.96)

    switch kind {
    case .garmin:
        // Small metallic blue-silver Garmin delta triangle above crisp wide-tracked GARMIN
        let tri = CGMutablePath()
        let tx = fw * 0.50
        tri.move(to: CGPoint(x: tx, y: fh * 0.04))
        tri.addLine(to: CGPoint(x: tx + fh * 0.20, y: fh * 0.34))
        tri.addLine(to: CGPoint(x: tx - fh * 0.20, y: fh * 0.34))
        tri.closeSubpath()
        ctx.saveGState()
        ctx.addPath(tri)
        ctx.clip()
        fillLinearGradient(
            ctx,
            colors: [rgba(96, 182, 232), rgba(44, 126, 186)],
            locations: [0.0, 1.0],
            start: CGPoint(x: tx, y: fh * 0.04),
            end: CGPoint(x: tx, y: fh * 0.34)
        )
        ctx.restoreGState()
        drawCenteredText(
            ctx, text: "GARMIN",
            center: CGPoint(x: fw * 0.50, y: fh * 0.70),
            fontSize: fh * 0.48,
            color: silver,
            fontName: "HelveticaNeue-Bold",
            tracking: fh * 0.08
        )

    case .rolex:
        // Iconic 5-point crown above refined serif ROLEX
        let cx = fw * 0.50
        let baseY = fh * 0.42
        let crown = CGMutablePath()
        crown.move(to: CGPoint(x: cx - fh * 0.20, y: baseY))
        crown.addLine(to: CGPoint(x: cx - fh * 0.27, y: fh * 0.14))
        crown.addLine(to: CGPoint(x: cx - fh * 0.12, y: fh * 0.28))
        crown.addLine(to: CGPoint(x: cx - fh * 0.13, y: fh * 0.09))
        crown.addLine(to: CGPoint(x: cx - fh * 0.04, y: fh * 0.26))
        crown.addLine(to: CGPoint(x: cx,            y: fh * 0.06))
        crown.addLine(to: CGPoint(x: cx + fh * 0.04, y: fh * 0.26))
        crown.addLine(to: CGPoint(x: cx + fh * 0.13, y: fh * 0.09))
        crown.addLine(to: CGPoint(x: cx + fh * 0.12, y: fh * 0.28))
        crown.addLine(to: CGPoint(x: cx + fh * 0.27, y: fh * 0.14))
        crown.addLine(to: CGPoint(x: cx + fh * 0.20, y: baseY))
        crown.closeSubpath()
        ctx.setFillColor(gold)
        ctx.addPath(crown)
        ctx.fillPath()
        // 5 tiny crown pearls
        let pr = fh * 0.032
        for pt in [
            CGPoint(x: cx - fh * 0.27, y: fh * 0.13),
            CGPoint(x: cx - fh * 0.13, y: fh * 0.08),
            CGPoint(x: cx,            y: fh * 0.05),
            CGPoint(x: cx + fh * 0.13, y: fh * 0.08),
            CGPoint(x: cx + fh * 0.27, y: fh * 0.13)
        ] {
            ctx.fillEllipse(in: CGRect(x: pt.x - pr, y: pt.y - pr, width: pr * 2, height: pr * 2))
        }
        drawCenteredText(
            ctx, text: "ROLEX",
            center: CGPoint(x: fw * 0.50, y: fh * 0.74),
            fontSize: fh * 0.48,
            color: silver,
            fontName: "TimesNewRomanPS-BoldMT",
            tracking: fh * 0.10
        )

    case .seiko:
        // Classic bold flared-serif SEIKO wordmark
        drawCenteredText(
            ctx, text: "SEIKO",
            center: CGPoint(x: fw * 0.50, y: fh * 0.52),
            fontSize: fh * 0.62,
            color: silver,
            fontName: "Georgia-Bold",
            tracking: fh * 0.12
        )

    case .omega:
        // Iconic Greek Omega symbol above OMEGA wordmark
        drawCenteredText(
            ctx, text: "Ω",
            center: CGPoint(x: fw * 0.50, y: fh * 0.24),
            fontSize: fh * 0.44,
            color: silver,
            fontName: "TimesNewRomanPS-BoldMT"
        )
        drawCenteredText(
            ctx, text: "OMEGA",
            center: CGPoint(x: fw * 0.50, y: fh * 0.72),
            fontSize: fh * 0.46,
            color: silver,
            fontName: "HelveticaNeue-Medium",
            tracking: fh * 0.12
        )

    case .tudor:
        // Classic metallic shield above TUDOR wordmark
        let cx = fw * 0.50
        let shield = CGMutablePath()
        shield.move(to: CGPoint(x: cx - fh * 0.16, y: fh * 0.06))
        shield.addLine(to: CGPoint(x: cx + fh * 0.16, y: fh * 0.06))
        shield.addLine(to: CGPoint(x: cx + fh * 0.15, y: fh * 0.26))
        shield.addQuadCurve(to: CGPoint(x: cx, y: fh * 0.40), control: CGPoint(x: cx + fh * 0.12, y: fh * 0.36))
        shield.addQuadCurve(to: CGPoint(x: cx - fh * 0.15, y: fh * 0.26), control: CGPoint(x: cx - fh * 0.12, y: fh * 0.36))
        shield.closeSubpath()
        ctx.setFillColor(silver)
        ctx.addPath(shield)
        ctx.fillPath()
        drawCenteredText(
            ctx, text: "TUDOR",
            center: CGPoint(x: fw * 0.50, y: fh * 0.73),
            fontSize: fh * 0.46,
            color: silver,
            fontName: "HelveticaNeue-Bold",
            tracking: fh * 0.11
        )
    }

    return downsample(ctx.makeImage()!, toWidth: w, height: h)
}

// ============================================================================
// 4. WRITE DRAWABLES.XML PER RESOLUTION FOLDER
// ============================================================================
func writeDrawablesXML(spec: TargetSpec, includeLauncherIcon: Bool) {
    let ditheringAttr = spec.isMIP ? "" : " dithering=\"none\""
    // drawBitmap2 + AffineTransform requires non-paletted direct color bitmaps
    let handAttrs = spec.isMIP ? "" : " dithering=\"none\" automaticPalette=\"false\""
    var lines: [String] = ["<drawables>"]
    if includeLauncherIcon {
        lines.append("    <bitmap id=\"LauncherIcon\" filename=\"launcher_icon.png\" />")
    }
    lines.append("    <bitmap id=\"DialBg\" filename=\"dial_bg.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"HandHour\" filename=\"hand_hour.png\"\(handAttrs) />")
    lines.append("    <bitmap id=\"HandMin\" filename=\"hand_min.png\"\(handAttrs) />")
    lines.append("    <bitmap id=\"HandHourShadow\" filename=\"hand_hour_shadow.png\"\(handAttrs) />")
    lines.append("    <bitmap id=\"HandMinShadow\" filename=\"hand_min_shadow.png\"\(handAttrs) />")
    lines.append("    <bitmap id=\"WxSun\" filename=\"wx_sun.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"WxPartly\" filename=\"wx_partly.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"WxCloud\" filename=\"wx_cloud.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"WxRain\" filename=\"wx_rain.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"WxSnow\" filename=\"wx_snow.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"BtOff\" filename=\"bt_off.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"IcRun\" filename=\"ic_run.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"IcBolt\" filename=\"ic_bolt.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"IcHeart\" filename=\"ic_heart.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"IcSteps\" filename=\"ic_steps.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"BrandGarmin\" filename=\"brand_garmin.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"BrandRolex\" filename=\"brand_rolex.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"BrandSeiko\" filename=\"brand_seiko.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"BrandOmega\" filename=\"brand_omega.png\"\(ditheringAttr) />")
    lines.append("    <bitmap id=\"BrandTudor\" filename=\"brand_tudor.png\"\(ditheringAttr) />")
    lines.append("</drawables>\n")

    let xml = lines.joined(separator: "\n")
    let outPath = "\(spec.folder)/drawables.xml"
    try! xml.write(toFile: outPath, atomically: false, encoding: .utf8)
}

// ============================================================================
// 5. PREVIEW COMPOSITE (454x454 mock matching reference time 10:09:35)
// ============================================================================
func renderPreviewComposite(dial: CGImage, hrHand: CGImage, minHand: CGImage, hrShadow: CGImage, minShadow: CGImage, wxIcon: CGImage, outPath: String) {
    let W = dial.width
    let H = dial.height
    let cx = CGFloat(W) / 2.0
    let cy = CGFloat(H) / 2.0
    let R = min(cx, cy)

    let ctx = makeContext(width: W, height: H)
    // Draw dial (unflip for CGImage draw)
    ctx.saveGState()
    ctx.translateBy(x: 0, y: CGFloat(H))
    ctx.scaleBy(x: 1, y: -1)
    ctx.draw(dial, in: CGRect(x: 0, y: 0, width: W, height: H))
    ctx.restoreGState()

    // Mock dynamic weekly orange arc (32.4 / 40 km = 81%)
    let arcR = R * 0.848
    let startA = -CGFloat.pi / 2.0 - CGFloat(54.0 * .pi / 180.0)
    let sweepA = CGFloat(108.0 * 0.81 * .pi / 180.0)
    ctx.setStrokeColor(rgba(255, 106, 20))
    ctx.setLineWidth(R * 0.030)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: arcR, startAngle: startA, endAngle: startA + sweepA, clockwise: false)
    ctx.strokePath()

    // Mock dynamic text overlays
    drawCenteredText(ctx, text: "32.4 km / 40 km", center: CGPoint(x: cx, y: cy - R * 0.745), fontSize: R * 0.088, color: rgba(215, 220, 228), fontName: "HelveticaNeue")
    drawCenteredText(ctx, text: "SUN 06 DEC", center: CGPoint(x: cx, y: cy - R * 0.565), fontSize: R * 0.130, color: rgba(244, 247, 250), fontName: "HelveticaNeue-Medium")

    // Weather icon + 14°C
    ctx.saveGState()
    let wxX = cx - R * 0.24
    let wxY = cy - R * 0.435
    ctx.translateBy(x: wxX, y: wxY + CGFloat(wxIcon.height) / 2.0)
    ctx.scaleBy(x: 1, y: -1)
    ctx.draw(wxIcon, in: CGRect(x: 0, y: 0, width: wxIcon.width, height: wxIcon.height))
    ctx.restoreGState()
    drawCenteredText(ctx, text: "14°C", center: CGPoint(x: cx + R * 0.08, y: cy - R * 0.425), fontSize: R * 0.125, color: rgba(242, 246, 250), fontName: "HelveticaNeue-Medium")
    drawCenteredText(ctx, text: "체감 12°C", center: CGPoint(x: cx, y: cy - R * 0.295), fontSize: R * 0.084, color: rgba(206, 212, 220), fontName: "AppleSDGothicNeo-Regular")
    drawCenteredText(ctx, text: "(구름조금)", center: CGPoint(x: cx, y: cy - R * 0.205), fontSize: R * 0.076, color: rgba(176, 184, 194), fontName: "AppleSDGothicNeo-Regular")

    // 9h Subdial mock
    let sub9 = CGPoint(x: cx - R * 0.440, y: cy + R * 0.005)
    let subR = R * 0.290
    ctx.setStrokeColor(rgba(218, 226, 236))
    ctx.setLineWidth(subR * 0.082)
    ctx.addArc(center: sub9, radius: subR * 0.785, startAngle: -CGFloat.pi / 2.0, endAngle: -CGFloat.pi / 2.0 + CGFloat.pi * 2.0 * 0.78, clockwise: false)
    ctx.strokePath()
    drawCenteredText(ctx, text: "78", center: CGPoint(x: sub9.x, y: sub9.y - subR * 0.02), fontSize: subR * 0.42, color: rgba(248, 250, 252), fontName: "HelveticaNeue-Bold")
    drawCenteredText(ctx, text: "BODY BATT", center: CGPoint(x: sub9.x, y: sub9.y + subR * 0.24), fontSize: subR * 0.17, color: rgba(185, 192, 202), fontName: "HelveticaNeue-Medium")
    drawCenteredText(ctx, text: "18h RECOV", center: CGPoint(x: sub9.x, y: sub9.y + subR * 0.44), fontSize: subR * 0.175, color: rgba(226, 232, 240), fontName: "HelveticaNeue-Medium")

    // 3h Subdial mock + shaded HR chart
    let sub3 = CGPoint(x: cx + R * 0.440, y: cy + R * 0.005)
    drawCenteredText(ctx, text: "72 bpm", center: CGPoint(x: sub3.x, y: sub3.y - subR * 0.22), fontSize: subR * 0.30, color: rgba(248, 250, 252), fontName: "HelveticaNeue-Bold")
    drawCenteredText(ctx, text: "VO2 54", center: CGPoint(x: sub3.x + subR * 0.32, y: sub3.y - subR * 0.52), fontSize: subR * 0.15, color: rgba(255, 126, 52), fontName: "HelveticaNeue-Bold")

    let sampleHR: [CGFloat] = [56, 58, 62, 60, 68, 74, 72, 80, 86, 78, 70, 68, 66, 94, 76, 72]
    let gx = sub3.x - subR * 0.66
    let gw = subR * 1.32
    let gy = sub3.y + subR * 0.56
    let gh = subR * 0.52
    let areaPath = CGMutablePath()
    areaPath.move(to: CGPoint(x: gx, y: gy))
    for i in 0..<sampleHR.count {
        let px = gx + gw * CGFloat(i) / CGFloat(sampleHR.count - 1)
        let py = gy - ((sampleHR[i] - 50) / 50.0) * gh
        areaPath.addLine(to: CGPoint(x: px, y: py))
    }
    areaPath.addLine(to: CGPoint(x: gx + gw, y: gy))
    areaPath.closeSubpath()
    ctx.setFillColor(rgba(165, 175, 190, 0.32))
    ctx.addPath(areaPath)
    ctx.fillPath()

    ctx.setLineWidth(1.6)
    for i in 0..<(sampleHR.count - 1) {
        let x1 = gx + gw * CGFloat(i) / CGFloat(sampleHR.count - 1)
        let y1 = gy - ((sampleHR[i] - 50) / 50.0) * gh
        let x2 = gx + gw * CGFloat(i + 1) / CGFloat(sampleHR.count - 1)
        let y2 = gy - ((sampleHR[i + 1] - 50) / 50.0) * gh
        ctx.setStrokeColor(i >= sampleHR.count - 4 ? rgba(255, 118, 42) : rgba(208, 216, 226))
        ctx.move(to: CGPoint(x: x1, y: y1))
        ctx.addLine(to: CGPoint(x: x2, y: y2))
        ctx.strokePath()
    }

    // 4:30 Battery Corner mock
    let bx = cx + R * 0.48
    let by = cy + R * 0.44
    drawCenteredText(ctx, text: "9d", center: CGPoint(x: bx + R * 0.05, y: by - R * 0.03), fontSize: R * 0.095, color: rgba(242, 246, 250), fontName: "HelveticaNeue-Medium")
    drawCenteredText(ctx, text: "(85%)", center: CGPoint(x: bx - R * 0.03, y: by + R * 0.075), fontSize: R * 0.080, color: rgba(185, 192, 202), fontName: "HelveticaNeue")
    ctx.setFillColor(rgba(46, 139, 255))
    ctx.fillEllipse(in: CGRect(x: bx + R * 0.115, y: by + R * 0.050, width: R * 0.052, height: R * 0.052))

    // 6h Subdial mock
    let sub6 = CGPoint(x: cx, y: cy + R * 0.455)
    drawCenteredText(ctx, text: "8,432", center: CGPoint(x: sub6.x, y: sub6.y - subR * 0.22), fontSize: subR * 0.38, color: rgba(248, 250, 252), fontName: "HelveticaNeue-Bold")
    drawCenteredText(ctx, text: "↓17:14", center: CGPoint(x: sub6.x, y: sub6.y + subR * 0.50), fontSize: subR * 0.24, color: rgba(235, 240, 246), fontName: "HelveticaNeue-Medium")
    drawCenteredText(ctx, text: "일몰", center: CGPoint(x: sub6.x, y: sub6.y + subR * 0.72), fontSize: subR * 0.17, color: rgba(168, 176, 186), fontName: "AppleSDGothicNeo-Regular")

    // Helper to draw rotated hand matching Garmin drawBitmap2
    func drawRotated(_ bmp: CGImage, angle: CGFloat, pivotRatioY: CGFloat, dx: CGFloat = 0, dy: CGFloat = 0) {
        let bw = CGFloat(bmp.width)
        let bh = CGFloat(bmp.height)
        let px = bw / 2.0
        let py = bh * pivotRatioY
        ctx.saveGState()
        ctx.translateBy(x: cx + dx, y: cy + dy)
        ctx.rotate(by: angle)
        ctx.translateBy(x: -px, y: -py)
        ctx.translateBy(x: 0, y: bh)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(bmp, in: CGRect(x: 0, y: 0, width: bw, height: bh))
        ctx.restoreGState()
    }

    // 10:09:35 angles (matches reference photo!)
    let hourA = (10.0 + 9.0 / 60.0) * (.pi / 6.0)
    let minA  = (9.0 + 35.0 / 60.0) * (.pi / 30.0)
    let secA  = 35.0 * (.pi / 30.0)

    let hourPivot = (hourGeo.tipRatio + hourGeo.padRatio) / (hourGeo.tipRatio + hourGeo.tailRatio + hourGeo.padRatio * 2.0)
    let minPivot  = (minGeo.tipRatio + minGeo.padRatio) / (minGeo.tipRatio + minGeo.tailRatio + minGeo.padRatio * 2.0)

    drawRotated(hrShadow, angle: hourA, pivotRatioY: hourPivot, dx: R * 0.016, dy: R * 0.026)
    drawRotated(hrHand,   angle: hourA, pivotRatioY: hourPivot)
    drawRotated(minShadow, angle: minA, pivotRatioY: minPivot, dx: R * 0.020, dy: R * 0.032)
    drawRotated(minHand,   angle: minA, pivotRatioY: minPivot)

    // Vector orange second hand + 3D center hub
    ctx.setStrokeColor(rgba(255, 102, 0))
    ctx.setLineWidth(R * 0.015)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: cx - sin(secA) * R * 0.22, y: cy + cos(secA) * R * 0.22))
    ctx.addLine(to: CGPoint(x: cx + sin(secA) * R * 0.88, y: cy - cos(secA) * R * 0.88))
    ctx.strokePath()

    ctx.setFillColor(rgba(130, 136, 146))
    ctx.fillEllipse(in: CGRect(x: cx - R * 0.052, y: cy - R * 0.052, width: R * 0.104, height: R * 0.104))
    ctx.setFillColor(rgba(255, 102, 0))
    ctx.fillEllipse(in: CGRect(x: cx - R * 0.036, y: cy - R * 0.036, width: R * 0.072, height: R * 0.072))
    ctx.setFillColor(rgba(24, 26, 30))
    ctx.fillEllipse(in: CGRect(x: cx - R * 0.015, y: cy - R * 0.015, width: R * 0.030, height: R * 0.030))

    savePNG(ctx.makeImage()!, to: outPath)
}

// ============================================================================
// 4B. PRECISION BMFONT GENERATOR (.fnt + .png + fonts.xml) PER RESOLUTION
// ============================================================================
struct FontSpec {
    let id: String
    let fileBase: String
    let sizeRatio: CGFloat
    let minPx: CGFloat
    let latinFont: String
    let koreanFont: String
    let charset: [Unicode.Scalar]
}

func buildCharset(extra: String) -> [Unicode.Scalar] {
    var set = Set<UInt32>()
    for v in 32...126 { set.insert(UInt32(v)) }
    set.insert(0x00B0) // ° degree symbol
    for c in extra.unicodeScalars { set.insert(c.value) }
    return set.sorted().compactMap { Unicode.Scalar($0) }
}

let fontSpecs: [FontSpec] = [
    FontSpec(
        id: "FontMicro", fileBase: "font_micro",
        sizeRatio: 0.062, minPx: 9,
        latinFont: "HelveticaNeue-Medium", koreanFont: "AppleSDGothicNeo-Medium",
        charset: buildCharset(extra: "바디배터리회복시간일월화수목금토ボディ電池回復身体电量恢复서울도쿄오사카타이베이홍콩베이징상하이싱가포르쿠알라마닐라발리자카르타방콕하노이호치민델리두바이도하이스탄불카이로요하네스아테네베를린파리로마마드리드취리히프라하빈암스텔런던리스본상파울루뉴욕토론토시카고멕시코샌프란밴쿠버하와이괌시드니멜버른오클랜드")
    ),
    FontSpec(
        id: "FontSmall", fileBase: "font_small",
        sizeRatio: 0.080, minPx: 11,
        latinFont: "HelveticaNeue-Medium", koreanFont: "AppleSDGothicNeo-Medium",
        charset: buildCharset(extra: "바디배터리회복시간일월화수목금토")
    ),
    FontSpec(
        id: "FontMedium", fileBase: "font_medium",
        sizeRatio: 0.112, minPx: 13,
        latinFont: "HelveticaNeue-Bold", koreanFont: "AppleSDGothicNeo-Bold",
        charset: buildCharset(extra: "일월화수목금토日月火水木金土")
    )
]

struct GlyphInfo {
    let scalar: Unicode.Scalar
    let font: CTFont
    let line: CTLine
    let inkRect: CGRect
    let xadvance: Int
    var x: Int = 0
    var y: Int = 0
    var w: Int = 0
    var h: Int = 0
    var xoffset: Int = 0
    var yoffset: Int = 0
}

func selectFontForScalar(_ scalar: Unicode.Scalar, candidates: [CTFont]) -> CTFont {
    var utf16 = Array(String(scalar).utf16)
    var glyphs = Array(repeating: CGGlyph(0), count: utf16.count)
    for f in candidates {
        if CTFontGetGlyphsForCharacters(f, &utf16, &glyphs, utf16.count) && glyphs[0] != 0 {
            return f
        }
    }
    return candidates.last!
}

func generateBMFont(spec: TargetSpec, fspec: FontSpec, fontFolder: String) {
    let R = CGFloat(min(spec.width, spec.height)) / 2.0
    let pxSize = max(fspec.minPx, (R * fspec.sizeRatio).rounded())

    let primaryFont  = CTFontCreateWithName(fspec.latinFont as CFString, pxSize, nil)
    let koreanFont   = CTFontCreateWithName(fspec.koreanFont as CFString, pxSize, nil)
    let japaneseFont = CTFontCreateWithName("HiraginoSans-W5" as CFString, pxSize, nil)
    let chineseFont  = CTFontCreateWithName("PingFangSC-Medium" as CFString, pxSize, nil)
    let fontChain    = [primaryFont, koreanFont, japaneseFont, chineseFont]

    // Measure metrics across primary + CJK fonts
    let asc = ceil(max(CTFontGetAscent(primaryFont), CTFontGetAscent(koreanFont)))
    let desc = ceil(max(CTFontGetDescent(primaryFont), CTFontGetDescent(koreanFont)))
    let base = Int(asc) + 1
    let lineHeight = Int(asc + desc) + 2

    // Scratch 1x1 context for CTLineGetImageBounds
    let measureCtx = CGContext(
        data: nil, width: 1, height: 1,
        bitsPerComponent: 8, bytesPerRow: 4,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!

    var glyphs: [GlyphInfo] = []
    let pad = 1

    for sc in fspec.charset {
        let f = selectFontForScalar(sc, candidates: fontChain)
        let attrs: [CFString: Any] = [
            kCTFontAttributeName: f,
            kCTForegroundColorAttributeName: rgba(255, 255, 255)
        ]
        let astr = CFAttributedStringCreate(nil, String(sc) as CFString, attrs as CFDictionary)!
        let ctLine = CTLineCreateWithAttributedString(astr)
        let adv = CGFloat(CTLineGetTypographicBounds(ctLine, nil, nil, nil))
        let bounds = CTLineGetImageBounds(ctLine, measureCtx)

        var gi = GlyphInfo(
            scalar: sc,
            font: f,
            line: ctLine,
            inkRect: bounds,
            xadvance: max(1, Int(adv.rounded()))
        )

        if bounds.width > 0.01 && bounds.height > 0.01 {
            let minX = Int(floor(bounds.minX)) - pad
            let maxX = Int(ceil(bounds.maxX)) + pad
            let minY = Int(floor(bounds.minY)) - pad
            let maxY = Int(ceil(bounds.maxY)) + pad
            gi.w = maxX - minX
            gi.h = maxY - minY
            gi.xoffset = minX
            // In CoreText, +y is up from baseline; in BMFont, yoffset is down from top of line
            gi.yoffset = base - maxY
        }
        glyphs.append(gi)
    }

    // Shelf-pack into PNG atlas
    let atlasW = pxSize >= 22 ? 512 : 256
    let spacing = 2
    var curX = spacing
    var curY = spacing
    var rowH = 0

    for i in 0..<glyphs.count {
        if glyphs[i].w == 0 || glyphs[i].h == 0 { continue }
        if curX + glyphs[i].w + spacing > atlasW {
            curX = spacing
            curY += rowH + spacing
            rowH = 0
        }
        glyphs[i].x = curX
        glyphs[i].y = curY
        curX += glyphs[i].w + spacing
        rowH = max(rowH, glyphs[i].h)
    }
    let rawH = max(16, curY + rowH + spacing)
    let atlasH = ((rawH + 3) / 4) * 4

    // Render white glyphs on pure black opaque background (Connect IQ standard BMFont)
    let ctx = CGContext(
        data: nil,
        width: atlasW,
        height: atlasH,
        bitsPerComponent: 8,
        bytesPerRow: atlasW * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.setFillColor(rgba(0, 0, 0, 1.0))
    ctx.fill(CGRect(x: 0, y: 0, width: atlasW, height: atlasH))
    ctx.setAllowsAntialiasing(!spec.isMonochrome)
    ctx.setShouldAntialias(!spec.isMonochrome)
    ctx.setAllowsFontSmoothing(false)
    ctx.setShouldSmoothFonts(false)

    for g in glyphs {
        if g.w == 0 || g.h == 0 { continue }
        // In unflipped CGContext (+y UP), pixel row y from top corresponds to (atlasH - y)
        // Baseline inside this glyph cell is at distance (base - g.yoffset) below cell top g.y
        let baselineFromTop = CGFloat(g.y + base - g.yoffset)
        let drawX = CGFloat(g.x - g.xoffset)
        let drawY = CGFloat(atlasH) - baselineFromTop
        ctx.textPosition = CGPoint(x: drawX, y: drawY)
        CTLineDraw(g.line, ctx)
    }

    let pngName = "\(fspec.fileBase).png"
    let fntName = "\(fspec.fileBase).fnt"
    savePNG(ctx.makeImage()!, to: "\(fontFolder)/\(pngName)")

    // Emit AngelCode BMFont text descriptor
    var fntLines: [String] = []
    fntLines.append("info face=\"\(fspec.id)\" size=\(Int(pxSize)) bold=0 italic=0 charset=\"\" unicode=1 stretchH=100 smooth=1 aa=\(spec.isMonochrome ? 0 : 1) padding=0,0,0,0 spacing=2,2 outline=0")
    fntLines.append("common lineHeight=\(lineHeight) base=\(base) scaleW=\(atlasW) scaleH=\(atlasH) pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4")
    fntLines.append("page id=0 file=\"\(pngName)\"")
    fntLines.append("chars count=\(glyphs.count)")
    for g in glyphs {
        fntLines.append("char id=\(g.scalar.value) x=\(g.x) y=\(g.y) width=\(g.w) height=\(g.h) xoffset=\(g.xoffset) yoffset=\(g.yoffset) xadvance=\(g.xadvance) page=0 chnl=15")
    }
    let fntText = fntLines.joined(separator: "\n") + "\n"
    try! fntText.write(toFile: "\(fontFolder)/\(fntName)", atomically: false, encoding: .utf8)
}

func generateFontsForTarget(spec: TargetSpec) {
    let fontFolder = spec.folder.replacingOccurrences(of: "/drawables", with: "/fonts")
    try? FileManager.default.createDirectory(atPath: fontFolder, withIntermediateDirectories: true)

    let aaAttr = spec.isMonochrome ? "" : " antialias=\"true\""
    var xmlLines = ["<fonts>"]
    for fs in fontSpecs {
        generateBMFont(spec: spec, fspec: fs, fontFolder: fontFolder)
        xmlLines.append("    <font id=\"\(fs.id)\" filename=\"\(fs.fileBase).fnt\"\(aaAttr) />")
    }
    xmlLines.append("</fonts>\n")
    try! xmlLines.joined(separator: "\n").write(toFile: "\(fontFolder)/fonts.xml", atomically: false, encoding: .utf8)
}

// ============================================================================
// MAIN EXECUTION
// ============================================================================
let cwd = FileManager.default.currentDirectoryPath
print("Generating RunnerChrono970 assets in: \(cwd)")

var previewImages: (CGImage, CGImage, CGImage, CGImage, CGImage, CGImage)? = nil

for spec in targets {
    let dial = renderDialBackground(spec: spec)
    let hrHand = renderHand(spec: spec, geo: hourGeo, isShadow: false)
    let minHand = renderHand(spec: spec, geo: minGeo, isShadow: false)
    let hrShadow = renderHand(spec: spec, geo: hourGeo, isShadow: true)
    let minShadow = renderHand(spec: spec, geo: minGeo, isShadow: true)

    savePNG(dial, to: "\(spec.folder)/dial_bg.png")
    savePNG(hrHand, to: "\(spec.folder)/hand_hour.png")
    savePNG(minHand, to: "\(spec.folder)/hand_min.png")
    savePNG(hrShadow, to: "\(spec.folder)/hand_hour_shadow.png")
    savePNG(minShadow, to: "\(spec.folder)/hand_min_shadow.png")

    var partlyIcon: CGImage? = nil
    for kind in WeatherIconKind.allCases {
        let icon = renderWeatherIcon(spec: spec, kind: kind)
        savePNG(icon, to: "\(spec.folder)/\(kind.rawValue).png")
        if kind == .partly { partlyIcon = icon }
    }
    let btOffIcon = renderBluetoothOffIcon(spec: spec)
    savePNG(btOffIcon, to: "\(spec.folder)/bt_off.png")
    savePNG(renderRunIcon(spec: spec), to: "\(spec.folder)/ic_run.png")
    savePNG(renderBoltIcon(spec: spec), to: "\(spec.folder)/ic_bolt.png")
    savePNG(renderHeartIcon(spec: spec), to: "\(spec.folder)/ic_heart.png")
    savePNG(renderStepsIcon(spec: spec), to: "\(spec.folder)/ic_steps.png")
    for bk in BrandKind.allCases {
        savePNG(renderBrandEmblem(spec: spec, kind: bk), to: "\(spec.folder)/\(bk.rawValue).png")
    }

    let isBase = (spec.folder == "resources/drawables")
    writeDrawablesXML(spec: spec, includeLauncherIcon: isBase)
    generateFontsForTarget(spec: spec)

    if spec.folder == "resources-round-454x454/drawables", let wx = partlyIcon {
        previewImages = (dial, hrHand, minHand, hrShadow, minShadow, wx)
    }

    print("  ✓ \(spec.folder) (\(spec.width)x\(spec.height)) — hands + 4 custom fonts generated")
}

if let p = previewImages {
    let previewPath = "/Volumes/DATA/igi.kang/.gemini/antigravity/brain/bff94ca3-a068-4d69-8882-83f0f2c445b7/scratch/preview_454.png"
    renderPreviewComposite(dial: p.0, hrHand: p.1, minHand: p.2, hrShadow: p.3, minShadow: p.4, wxIcon: p.5, outPath: previewPath)
    print("  ✓ Preview saved to \(previewPath)")
}
print("Done!")
