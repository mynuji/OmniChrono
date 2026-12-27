import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

// ============================================================================
// OmniChrono README Visual Catalog Generator
// Generates crisp, 2x-supersampled transparent-background PNG previews for
// every customizable color and design option in OmniChrono v1.2.2.
// ============================================================================

let fm = FileManager.default
let outDir = "docs/catalog"
try? fm.createDirectory(atPath: outDir, withIntermediateDirectories: true)

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1.0) -> CGColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    return CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [r, g, b, alpha])!
}

func makeCtx(_ w: Int, _ h: Int) -> CGContext {
    let cs = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(
        data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
        space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high
    // Flip to top-left origin matching Monkey C Dc coordinates
    ctx.translateBy(x: 0, y: CGFloat(h))
    ctx.scaleBy(x: 1, y: -1)
    return ctx
}

func savePNG(_ ctx: CGContext, _ name: String) {
    guard let img = ctx.makeImage() else { return }
    let url = URL(fileURLWithPath: "\(outDir)/\(name).png")
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else { return }
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
}

func drawCircleFill(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ color: CGColor) {
    ctx.setFillColor(color)
    ctx.fillEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
}

func drawCircleStroke(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ lw: CGFloat, _ color: CGColor) {
    ctx.setStrokeColor(color)
    ctx.setLineWidth(lw)
    ctx.strokeEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
}

func drawLine(_ ctx: CGContext, _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ lw: CGFloat, _ color: CGColor, _ cap: CGLineCap = .round) {
    ctx.saveGState()
    ctx.setStrokeColor(color)
    ctx.setLineWidth(lw)
    ctx.setLineCap(cap)
    ctx.move(to: CGPoint(x: x1, y: y1))
    ctx.addLine(to: CGPoint(x: x2, y: y2))
    ctx.strokePath()
    ctx.restoreGState()
}

// Monkey C arc angle convention: 0° = 3 o'clock, 90° = 12 o'clock (CCW positive)
// In top-left flipped CGContext, angle_cg = -deg * pi / 180
func drawMonkeyArc(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ startDeg: CGFloat, _ endDeg: CGFloat, _ clockwise: Bool, _ lw: CGFloat, _ color: CGColor) {
    ctx.saveGState()
    ctx.setStrokeColor(color)
    ctx.setLineWidth(lw)
    ctx.setLineCap(.butt)
    let s = -startDeg * .pi / 180.0
    let e = -endDeg * .pi / 180.0
    // In flipped coordinates, CG clockwise=false corresponds to visual clockwise
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: s, endAngle: e, clockwise: !clockwise)
    ctx.strokePath()
    ctx.restoreGState()
}

func drawCenteredText(_ ctx: CGContext, _ text: String, _ cx: CGFloat, _ cy: CGFloat, _ size: CGFloat, _ color: CGColor, _ weight: String = "HelveticaNeue-Bold") {
    ctx.saveGState()
    // Unflip for CoreText drawing
    ctx.translateBy(x: cx, y: cy)
    ctx.scaleBy(x: 1, y: -1)
    let font = CTFontCreateWithName(weight as CFString, size, nil)
    let attrs: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(rawValue: kCTFontAttributeName as String): font,
        NSAttributedString.Key(rawValue: kCTForegroundColorAttributeName as String): color
    ]
    let attrStr = NSAttributedString(string: text, attributes: attrs)
    let line = CTLineCreateWithAttributedString(attrStr)
    let bounds = CTLineGetBoundsWithOptions(line, .useOpticalBounds)
    let xOff = -bounds.width / 2.0 - bounds.origin.x
    let yOff = -bounds.height / 2.0 - bounds.origin.y
    ctx.textPosition = CGPoint(x: xOff, y: yOff)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

func drawPoly(_ ctx: CGContext, _ pts: [(CGFloat, CGFloat)], _ color: CGColor, _ strokeWidth: CGFloat? = nil) {
    guard pts.count >= 2 else { return }
    ctx.saveGState()
    ctx.move(to: CGPoint(x: pts[0].0, y: pts[0].1))
    for i in 1..<pts.count {
        ctx.addLine(to: CGPoint(x: pts[i].0, y: pts[i].1))
    }
    ctx.closePath()
    if let sw = strokeWidth {
        ctx.setStrokeColor(color)
        ctx.setLineWidth(sw)
        ctx.setLineJoin(.round)
        ctx.strokePath()
    } else {
        ctx.setFillColor(color)
        ctx.fillPath()
    }
    ctx.restoreGState()
}

func drawWatchBase(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ dialHex: UInt32, _ isLight: Bool) {
    // Subtle outer watch case bezel
    drawCircleFill(ctx, cx, cy, r + 4.5, rgb(0x1C212B))
    drawCircleStroke(ctx, cx, cy, r + 3.5, 1.8, rgb(0x475569, 0.75))
    drawCircleFill(ctx, cx, cy, r, rgb(dialHex))
    drawCircleStroke(ctx, cx, cy, r - 0.8, 1.5, rgb(isLight ? 0xB8C2CE : 0x262C36))
}

func rotPt(_ x: CGFloat, _ y: CGFloat, _ ang: CGFloat, _ cx: CGFloat, _ cy: CGFloat) -> (CGFloat, CGFloat) {
    let c = cos(ang), s = sin(ang)
    return (cx + x * c - y * s, cy + x * s + y * c)
}

func drawRotatedTmpl(_ ctx: CGContext, _ tmpl: [CGFloat], _ sx: CGFloat, _ sy: CGFloat, _ ang: CGFloat, _ cx: CGFloat, _ cy: CGFloat, _ col: CGColor, _ shadow: Bool = false) {
    var pts: [(CGFloat, CGFloat)] = []
    var spts: [(CGFloat, CGFloat)] = []
    let n = tmpl.count / 2
    for i in 0..<n {
        let p = rotPt(tmpl[i*2] * sx, tmpl[i*2+1] * sy, ang, cx, cy)
        pts.append(p)
        if shadow { spts.append((p.0 + 2.5, p.1 + 3.5)) }
    }
    if shadow { drawPoly(ctx, spts, rgb(0x000000, 0.36)) }
    drawPoly(ctx, pts, col)
}

// HandRenderer.mc exact normalized templates
let T_H1_L: [CGFloat]     = [-0.55, 0.14, -0.90, -0.18, -0.98, -0.54, -0.52, -0.54, -0.36, -0.14]
let T_H1_R: [CGFloat]     = [ 0.55, 0.14,  0.36, -0.14,  0.52, -0.54,  0.98, -0.54,  0.90, -0.18]
let T_H1_TIP: [CGFloat]   = [-0.98, -0.52, -1.00, -0.78, 0.00, -1.00,  1.00, -0.78,  0.98, -0.52]
let T_H1_LUME: [CGFloat]  = [-0.54, -0.56, -0.56, -0.80, 0.00, -0.94,  0.56, -0.80,  0.54, -0.56]
let T_H2_L: [CGFloat]     = [ 0.00, 0.14, -1.15, -0.08,  0.00, -1.00]
let T_H2_R: [CGFloat]     = [ 0.00, 0.14,  1.15, -0.08,  0.00, -1.00]
let T_H3_SHAFT: [CGFloat] = [-0.56, 0.14, -0.56, -0.88,  0.00, -1.00,  0.56, -0.88,  0.56,  0.14]
let T_H3_MLUME: [CGFloat] = [-0.28, -0.16, -0.28, -0.82, 0.28, -0.82,  0.28, -0.16]
let T_H4_SHAFT: [CGFloat] = [-0.54, 0.14, -0.54, -0.94,  0.54, -0.94,  0.54,  0.14]
let T_H4_MLUME: [CGFloat] = [-0.30, -0.16, -0.30, -0.86, 0.30, -0.86,  0.30, -0.16]
let T_H5_OUT: [CGFloat]   = [-0.45, 0.14, -0.50, -0.28, -1.25, -0.48, -1.15, -0.66, -0.42, -0.82, 0.00, -1.00, 0.42, -0.82, 1.15, -0.66, 1.25, -0.48, 0.50, -0.28, 0.45, 0.14]
let T_H5_LUME: [CGFloat]  = [-0.24, -0.32, -0.82, -0.49, -0.74, -0.64, -0.20, -0.77, 0.20, -0.77, 0.74, -0.64, 0.82, -0.49, 0.24, -0.32]
let T_H6_OUT: [CGFloat]   = [-0.64, 0.14, -0.64, -1.00,  0.64, -1.00,  0.64,  0.14]
let T_H6_LUME: [CGFloat]  = [-0.32, -0.14, -0.32, -0.90, 0.32, -0.90,  0.32, -0.14]
let T_H7_OUT: [CGFloat]   = [-0.68, 0.14, -0.68, -0.74, -0.22, -0.78,  0.00, -1.00, 0.22, -0.78, 0.68, -0.74, 0.68, 0.14]
let T_H7_LUME: [CGFloat]  = [-0.32, -0.14, -0.32, -0.68, 0.32, -0.68,  0.32, -0.14]
let T_H8_HOUT: [CGFloat]  = [-0.52, 0.14, -0.52, -0.66, -1.55, -0.66,  0.00, -1.00, 1.55, -0.66, 0.52, -0.66, 0.52, 0.14]
let T_H8_HLUME: [CGFloat] = [ 0.00, -0.91, -0.96, -0.70, 0.96, -0.70]
let T_H8_MOUT: [CGFloat]  = [-0.54, 0.14, -0.54, -0.74,  0.00, -1.00,  0.54, -0.74, 0.54, 0.14]
let T_H8_MLUME: [CGFloat] = [-0.26, -0.16, -0.26, -0.76, 0.26, -0.76,  0.26, -0.16]

func drawCustomHand(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ ang: CGFloat, _ len: CGFloat, _ halfW: CGFloat, _ style: Int, _ isMin: Bool, _ mLight: CGColor, _ mDark: CGColor, _ lume: CGColor) {
    switch style {
    case 0:
        drawRotatedTmpl(ctx, T_H1_L, halfW, len, ang, cx, cy, mLight, true)
        drawRotatedTmpl(ctx, T_H1_R, halfW, len, ang, cx, cy, mDark, true)
        drawRotatedTmpl(ctx, T_H1_TIP, halfW, len, ang, cx, cy, mLight, true)
        drawRotatedTmpl(ctx, T_H1_LUME, halfW, len, ang, cx, cy, lume, false)
    case 1:
        drawRotatedTmpl(ctx, T_H2_L, halfW, len, ang, cx, cy, mLight, true)
        drawRotatedTmpl(ctx, T_H2_R, halfW, len, ang, cx, cy, mDark, true)
    case 2:
        drawRotatedTmpl(ctx, T_H3_SHAFT, halfW, len, ang, cx, cy, mLight, true)
        if !isMin {
            let p = rotPt(0, -len * 0.62, ang, cx, cy)
            let mr = max(6.0, halfW * 1.52)
            drawCircleFill(ctx, p.0 + 2.5, p.1 + 3.5, mr, rgb(0x000000, 0.36))
            drawCircleFill(ctx, p.0, p.1, mr, mLight)
            drawCircleFill(ctx, p.0, p.1, mr * 0.74, lume)
            let sr = mr * 0.78
            for deg in [0.0, 120.0, 240.0] {
                let a = ang + CGFloat(deg) * .pi / 180.0
                drawLine(ctx, p.0, p.1, p.0 + sin(a) * sr, p.1 - cos(a) * sr, 1.8, mDark)
            }
        } else {
            drawRotatedTmpl(ctx, T_H3_MLUME, halfW, len, ang, cx, cy, lume, false)
        }
    case 3:
        drawRotatedTmpl(ctx, T_H4_SHAFT, halfW, len, ang, cx, cy, mLight, true)
        if !isMin {
            let sy = -len * 0.68
            let sr = halfW * 1.52
            let dOut: [CGFloat] = [0, sy - sr, -sr, sy, 0, sy + sr, sr, sy]
            let dIn: [CGFloat]  = [0, sy - sr*0.68, -sr*0.68, sy, 0, sy + sr*0.68, sr*0.68, sy]
            drawRotatedTmpl(ctx, dOut, 1, 1, ang, cx, cy, mLight, true)
            drawRotatedTmpl(ctx, dIn,  1, 1, ang, cx, cy, lume, false)
        } else {
            drawRotatedTmpl(ctx, T_H4_MLUME, halfW, len, ang, cx, cy, lume, false)
        }
    case 4:
        drawRotatedTmpl(ctx, T_H5_OUT, halfW, len, ang, cx, cy, mLight, true)
        drawRotatedTmpl(ctx, T_H5_LUME, halfW, len, ang, cx, cy, lume, false)
    case 5:
        drawRotatedTmpl(ctx, T_H6_OUT, halfW, len, ang, cx, cy, mLight, true)
        drawRotatedTmpl(ctx, T_H6_LUME, halfW, len, ang, cx, cy, lume, false)
    case 6:
        drawRotatedTmpl(ctx, T_H7_OUT, halfW, len, ang, cx, cy, mLight, true)
        drawRotatedTmpl(ctx, T_H7_LUME, halfW, len, ang, cx, cy, lume, false)
    default:
        if !isMin {
            drawRotatedTmpl(ctx, T_H8_HOUT, halfW, len, ang, cx, cy, mLight, true)
            drawRotatedTmpl(ctx, T_H8_HLUME, halfW, len, ang, cx, cy, lume, false)
        } else {
            drawRotatedTmpl(ctx, T_H8_MOUT, halfW, len, ang, cx, cy, mLight, true)
            drawRotatedTmpl(ctx, T_H8_MLUME, halfW, len, ang, cx, cy, lume, false)
        }
    }
}

func drawSecondHandPreview(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ ang: CGFloat, _ style: Int, _ accent: CGColor, _ isLight: Bool) {
    let sinA = sin(ang), cosA = cos(ang)
    let len = r * 0.93
    let tail = r * 0.25
    let penW: CGFloat = 2.6
    let xTail = cx - sinA * tail, yTail = cy + cosA * tail
    let xTip  = cx + sinA * len,  yTip  = cy - cosA * len

    switch style {
    case 0:
        drawLine(ctx, xTail + 2, yTail + 3, xTip + 2, yTip + 3, penW, rgb(0x000000, 0.35))
        drawLine(ctx, xTail, yTail, xTip, yTip, penW, accent)
    case 1:
        let dotDist = len * 0.72
        let dx = cx + sinA * dotDist, dy = cy - cosA * dotDist
        let dotR = r * 0.068
        drawLine(ctx, xTail + 2, yTail + 3, xTip + 2, yTip + 3, penW, rgb(0x000000, 0.35))
        drawCircleFill(ctx, dx + 2, dy + 3, dotR, rgb(0x000000, 0.35))
        drawLine(ctx, xTail, yTail, xTip, yTip, penW, accent)
        drawCircleFill(ctx, dx, dy, dotR, accent)
        drawCircleFill(ctx, dx, dy, dotR * 0.54, rgb(0xFFFFFF))
    case 2:
        let xNeck = cx + sinA * (len * 0.80), yNeck = cy - cosA * (len * 0.80)
        drawLine(ctx, xTail + 2, yTail + 3, xNeck + 2, yNeck + 3, penW, rgb(0x000000, 0.35))
        drawLine(ctx, xTail, yTail, xNeck, yNeck, penW, accent)
        let arrow: [CGFloat] = [0, -len, -r * 0.068, -len * 0.78, r * 0.068, -len * 0.78]
        drawRotatedTmpl(ctx, arrow, 1, 1, ang, cx, cy, accent, true)
    case 3:
        let xST = cx - sinA * (tail * 0.50), yST = cy + cosA * (tail * 0.50)
        let rx = cx - sinA * (tail * 0.90), ry = cy + cosA * (tail * 0.90)
        let rr = r * 0.072
        drawLine(ctx, xST + 2, yST + 3, xTip + 2, yTip + 3, penW, rgb(0x000000, 0.35))
        drawCircleStroke(ctx, rx + 2, ry + 3, rr, penW, rgb(0x000000, 0.35))
        drawLine(ctx, xST, yST, xTip, yTip, penW, accent)
        drawCircleStroke(ctx, rx, ry, rr, penW, accent)
    case 4:
        let bolt: [CGFloat] = [
            0.00, 0.25, 0.00, -0.14, -0.065, -0.28, 0.065, -0.43,
           -0.065, -0.58, 0.055, -0.73, 0.00, -0.82, 0.00, -1.00
        ]
        var pts: [(CGFloat, CGFloat)] = []
        for i in 0..<(bolt.count/2) {
            pts.append(rotPt(bolt[i*2] * r, bolt[i*2+1] * len, ang, cx, cy))
        }
        for i in 0..<(pts.count - 1) {
            drawLine(ctx, pts[i].0 + 2, pts[i].1 + 3, pts[i+1].0 + 2, pts[i+1].1 + 3, penW, rgb(0x000000, 0.35))
        }
        for i in 0..<(pts.count - 1) {
            drawLine(ctx, pts[i].0, pts[i].1, pts[i+1].0, pts[i+1].1, penW, accent)
        }
    default:
        let xSplit = cx + sinA * (len * 0.68), ySplit = cy - cosA * (len * 0.68)
        let shaftCol = rgb(isLight ? 0x1F2937 : 0xE2E8F0)
        drawLine(ctx, xTail + 2, yTail + 3, xTip + 2, yTip + 3, penW, rgb(0x000000, 0.35))
        drawLine(ctx, xTail, yTail, xSplit, ySplit, penW, shaftCol)
        drawLine(ctx, xSplit, ySplit, xTip, yTip, penW + 1.2, accent)
    }
}

// ============================================================================
// 1. UNIFIED SINGLE COLOR (U0..U8)
// ============================================================================
let uniSpecs: [(String, UInt32, UInt32, UInt32, Bool)] = [
    ("u0", 0x000000, 0x000000, 0x000000, false), // Multi-color
    ("u1", 0xF4F7FA, 0x9CA7B5, 0xB8C2CE, false),
    ("u2", 0xCBD5E1, 0x8692A2, 0x8E9AA8, false),
    ("u3", 0x141923, 0x4B5563, 0x334155, true),  // Charcoal on Polar White
    ("u4", 0xE2C174, 0x9E844C, 0xA6863E, false),
    ("u5", 0xFF7A1A, 0xB8561A, 0xC44E00, false),
    ("u6", 0x38BDF8, 0x2884B0, 0x0284C7, false),
    ("u7", 0x6EE7B7, 0x3A9C78, 0x059669, false),
    ("u8", 0xF85149, 0xAE3834, 0xB91C1C, false)
]

for (idx, u) in uniSpecs.enumerated() {
    let sz = 200
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.45
    let isMulti = (idx == 0)
    let isLight = u.4
    let dialHex: UInt32 = isLight ? 0xF3F5F8 : 0x0B0D11
    let subBgHex: UInt32 = isLight ? 0xDFE5EE : 0x050608
    drawWatchBase(ctx, cx, cy, r, dialHex, isLight)

    let pri = isMulti ? rgb(0xE2E8F0) : rgb(u.1)
    let mut = isMulti ? rgb(0x8C95A2) : rgb(u.2)
    let drk = isMulti ? rgb(0x8F9AA8) : rgb(u.3)
    let acc = isMulti ? rgb(0xFF6600) : rgb(u.1)
    let ringC = isMulti ? rgb(0x5D6674) : rgb(u.2)

    // 12 hour ticks
    for h in 0..<12 {
        let ang = CGFloat(h) * 30.0 * .pi / 180.0
        let isCard = (h % 3 == 0)
        let rIn = r * (isCard ? 0.87 : 0.90)
        let rOut = r * 0.965
        let col = (h == 0) ? acc : pri
        drawLine(ctx, cx + sin(ang)*rIn, cy - cos(ang)*rIn, cx + sin(ang)*rOut, cy - cos(ang)*rOut, isCard ? 2.6 : 1.6, col)
    }

    // 12h top arc
    drawMonkeyArc(ctx, cx, cy, r * 0.83, 144, 62, true, 3.6, isMulti ? rgb(0x2ED573) : pri)
    drawMonkeyArc(ctx, cx, cy, r * 0.83, 58, 36, true, 2.0, isMulti ? rgb(0x4E5664) : drk)
    drawCenteredText(ctx, "MON 27", cx, cy - r * 0.50, 11.5, pri)
    // Weather icon + temp
    if isMulti {
        drawCircleFill(ctx, cx - 14, cy - r * 0.34, 4.5, rgb(0xF5B731))
    } else {
        drawCircleFill(ctx, cx - 14, cy - r * 0.34, 4.0, pri)
    }
    drawCenteredText(ctx, "18°", cx + 7, cy - r * 0.34, 11.0, pri)

    // 3 subdials
    let sr = r * 0.305
    let off = r * 0.495
    let subs: [(CGFloat, CGFloat)] = [(cx - off, cy), (cx + off, cy), (cx, cy + off)]
    for (si, sp) in subs.enumerated() {
        drawCircleFill(ctx, sp.0, sp.1, sr, rgb(subBgHex))
        drawCircleStroke(ctx, sp.0, sp.1, sr, 2.0, ringC)
        if si == 0 {
            drawMonkeyArc(ctx, sp.0, sp.1, sr * 0.80, 225, 355, true, 2.5, isMulti ? rgb(0x38B2D8) : pri)
            drawCenteredText(ctx, "84", sp.0, sp.1 - 2, 11.5, pri)
            drawCenteredText(ctx, "4h", sp.0, sp.1 + 10, 8.5, mut)
        } else if si == 1 {
            drawMonkeyArc(ctx, sp.0, sp.1, sr * 0.80, 150, 55, true, 2.3, isMulti ? rgb(0x9A64D8) : pri)
            drawCenteredText(ctx, "68", sp.0, sp.1 - 3, 11.5, pri)
            // mini sparkline
            let ys: [CGFloat] = [9, 6, 10, 5, 8, 4, 7]
            for i in 0..<(ys.count-1) {
                let x1 = sp.0 - 12 + CGFloat(i) * 4.0
                let x2 = x1 + 4.0
                let c = (i >= 4) ? (isMulti ? rgb(0xB8561E) : pri) : mut
                drawLine(ctx, x1, sp.1 + ys[i], x2, sp.1 + ys[i+1], 1.5, c)
            }
        } else {
            drawMonkeyArc(ctx, sp.0, sp.1, sr * 0.80, 200, 355, true, 2.2, isMulti ? rgb(0xB8561E) : pri)
            drawCenteredText(ctx, "7,842", sp.0, sp.1 - 4, 9.5, pri)
            drawCenteredText(ctx, "07:12", sp.0, sp.1 + 11, 7.5, isMulti ? rgb(0xE8B84A) : mut)
        }
    }

    // 7:30 dual time & 4:30 battery
    drawCenteredText(ctx, "NYC", cx - r * 0.48, cy + r * 0.44, 7.5, mut)
    drawCenteredText(ctx, "09:10", cx - r * 0.48, cy + r * 0.54, 8.5, pri)
    drawCenteredText(ctx, "86%", cx + r * 0.48, cy + r * 0.50, 9.0, pri)

    // Hands
    let hrAng: CGFloat = -55.0 * .pi / 180.0
    let mnAng: CGFloat =  60.0 * .pi / 180.0
    let scAng: CGFloat = 148.0 * .pi / 180.0
    drawCustomHand(ctx, cx, cy, hrAng, r * 0.56, r * 0.068, 0, false, pri, drk, isMulti ? rgb(0xC8F4A4) : pri)
    drawCustomHand(ctx, cx, cy, mnAng, r * 0.82, r * 0.056, 0, true,  pri, drk, isMulti ? rgb(0xC8F4A4) : pri)
    drawSecondHandPreview(ctx, cx, cy, r, scAng, 0, acc, isLight)
    drawCircleFill(ctx, cx, cy, 4.8, mut)
    drawCircleFill(ctx, cx, cy, 3.2, acc)
    drawCircleFill(ctx, cx, cy, 1.4, rgb(0x181A1E))

    savePNG(ctx, u.0)
}

// ============================================================================
// 2. DIAL BACKGROUND COLORS (D1..D8)
// ============================================================================
let dialSpecs: [(String, UInt32, UInt32, Bool)] = [
    ("d1", 0xF3F5F8, 0xDFE5EE, true),
    ("d2", 0xE7E0D0, 0xD4CBB6, true),
    ("d3", 0xD4E4F2, 0xBFD3E6, true),
    ("d4", 0x434A54, 0x323841, false),
    ("d5", 0x0F1F3D, 0x081326, false),
    ("d6", 0x0D291E, 0x071B13, false),
    ("d7", 0x2F111A, 0x1E0910, false),
    ("d8", 0x0B0D11, 0x050608, false)
]

for d in dialSpecs {
    let sz = 180
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.44
    drawWatchBase(ctx, cx, cy, r, d.1, d.3)

    let tickC = rgb(d.3 ? 0x334155 : 0xCBD5E1, 0.75)
    let ringC = rgb(d.3 ? 0x64748B : 0x5D6674, 0.90)
    for h in 0..<12 {
        let ang = CGFloat(h) * 30.0 * .pi / 180.0
        let isCard = (h % 3 == 0)
        let rIn = r * (isCard ? 0.87 : 0.91)
        drawLine(ctx, cx + sin(ang)*rIn, cy - cos(ang)*rIn, cx + sin(ang)*r*0.96, cy - cos(ang)*r*0.96, isCard ? 2.4 : 1.4, tickC)
    }
    let sr = r * 0.295, off = r * 0.49
    for sp in [(cx - off, cy), (cx + off, cy), (cx, cy + off)] {
        drawCircleFill(ctx, sp.0, sp.1, sr, rgb(d.2))
        drawCircleStroke(ctx, sp.0, sp.1, sr, 2.0, ringC)
    }
    // Subtle center pivot hint
    drawCircleFill(ctx, cx, cy, 4.0, rgb(d.3 ? 0x334155 : 0x94A3B8))
    savePNG(ctx, d.0)
}

// ============================================================================
// 3. INDEX / NUMERAL DESIGNS (I1..I8) — Exact DialRenderer.mc Geometry
// ============================================================================
let romans = ["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"]
let flieger = ["60","05","10","15","20","25","30","35","40","45","50","55"]

for styleId in 0..<8 {
    let sz = 220
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.45
    drawWatchBase(ctx, cx, cy, r, 0x0B0D11, false)

    // Faint subdial ghost rings for authentic context
    let sr = r * 0.30, off = r * 0.495
    for sp in [(cx - off, cy), (cx + off, cy), (cx, cy + off)] {
        drawCircleFill(ctx, sp.0, sp.1, sr, rgb(0x06080B))
        drawCircleStroke(ctx, sp.0, sp.1, sr, 1.2, rgb(0x28303D))
    }

    let idxCol = rgb(0xD6DFEB)
    let accCol = rgb(0xFF6600)
    let minTick = rgb(0x525B68)

    // 1) 60-minute ticks / railroad
    if styleId != 7 {
        if styleId == 3 {
            drawCircleStroke(ctx, cx, cy, r * 0.968, 1.0, minTick)
            drawCircleStroke(ctx, cx, cy, r * 0.920, 1.0, minTick)
        }
        for i in 0..<60 {
            let isHour = (i % 5 == 0)
            let rad = (CGFloat(i) * 6.0 - 90.0) * .pi / 180.0
            let cA = cos(rad), sA = sin(rad)
            if styleId == 3 {
                let rIn = r * 0.920, rOut = r * 0.968
                drawLine(ctx, cx + cA*rIn, cy + sA*rIn, cx + cA*rOut, cy + sA*rOut, isHour ? 2.0 : 1.0, isHour ? idxCol : minTick, .butt)
            } else if !isHour || styleId == 1 || styleId == 5 {
                let rIn = r * (isHour ? 0.916 : 0.938), rOut = r * 0.972
                drawLine(ctx, cx + cA*rIn, cy + sA*rIn, cx + cA*rOut, cy + sA*rOut, isHour ? 2.0 : 1.0, isHour ? idxCol : minTick, .butt)
            }
        }
    }

    // 2) 12 hour markers
    for h in 0..<12 {
        let is12 = (h == 0)
        let isCard = (h % 3 == 0)
        let ang = CGFloat(h) * 30.0 * .pi / 180.0
        let col = is12 ? accCol : idxCol

        switch styleId {
        case 0: // I1 Baton Classic
            if is12 {
                drawRotatedTmpl(ctx, [0, -r*0.865, -r*0.048, -r*0.970, r*0.048, -r*0.970], 1, 1, ang, cx, cy, col)
            } else {
                let hw = r * (isCard ? 0.020 : 0.013)
                let top = -r * 0.968, bot = top + r * (isCard ? 0.095 : 0.072)
                drawRotatedTmpl(ctx, [-hw, top, hw, top, hw, bot, -hw, bot], 1, 1, ang, cx, cy, col)
            }
        case 1: // I2 Arabic Full
            let txt = is12 ? "12" : "\(h)"
            let nr = r * ((h == 3 || h == 6 || h == 9) ? 0.855 : (is12 ? 0.840 : 0.822))
            let fs: CGFloat = (h == 3 || h == 6 || h == 9) ? 12.0 : 14.5
            drawCenteredText(ctx, txt, cx + sin(ang)*nr, cy - cos(ang)*nr, fs, col)
        case 2: // I3 Cardinal 12/3/6/9
            if isCard {
                let txt = is12 ? "12" : "\(h)"
                let nr = r * (is12 ? 0.850 : 0.862)
                drawCenteredText(ctx, txt, cx + sin(ang)*nr, cy - cos(ang)*nr, is12 ? 15.5 : 13.0, col)
            } else {
                let hw = r * 0.014
                drawRotatedTmpl(ctx, [-hw, -r*0.966, hw, -r*0.966, hw, -r*0.892, -hw, -r*0.892], 1, 1, ang, cx, cy, col)
            }
        case 3: // I4 Roman Classic
            let nr = r * ((h == 3 || h == 6 || h == 9) ? 0.840 : (is12 ? 0.825 : 0.808))
            let fs: CGFloat = (h == 3 || h == 6 || h == 9) ? 10.5 : 12.5
            drawCenteredText(ctx, romans[h], cx + sin(ang)*nr, cy - cos(ang)*nr, fs, col, "Georgia-Bold")
        case 4: // I5 Diver Luminescent
            if is12 {
                drawRotatedTmpl(ctx, [0, -r*0.850, -r*0.062, -r*0.968, r*0.062, -r*0.968], 1, 1, ang, cx, cy, col)
            } else if isCard {
                let hw = r * 0.026
                drawRotatedTmpl(ctx, [-hw, -r*0.965, hw, -r*0.965, hw, -r*0.878, -hw, -r*0.878], 1, 1, ang, cx, cy, col)
            } else {
                drawCircleFill(ctx, cx + sin(ang)*r*0.912, cy - cos(ang)*r*0.912, r * 0.036, col)
            }
        case 5: // I6 Pilot Flieger
            if is12 {
                drawRotatedTmpl(ctx, [0, -r*0.966, -r*0.048, -r*0.876, r*0.048, -r*0.876], 1, 1, 0, cx, cy, col)
                drawCircleFill(ctx, cx - r*0.080, cy - r*0.915, r * 0.019, col)
                drawCircleFill(ctx, cx + r*0.080, cy - r*0.915, r * 0.019, col)
            } else {
                let nr = r * ((h == 3 || h == 6 || h == 9) ? 0.850 : 0.818)
                drawCenteredText(ctx, flieger[h], cx + sin(ang)*nr, cy - cos(ang)*nr, 11.0, col)
            }
        case 6: // I7 Sport Wedge
            let wOut = r * (isCard ? 0.028 : 0.021)
            let wIn  = r * (isCard ? 0.011 : 0.006)
            let topY = -r * 0.970, botY = topY + r * (isCard ? 0.100 : 0.082)
            drawRotatedTmpl(ctx, [-wOut, topY, wOut, topY, wIn, botY, -wIn, botY], 1, 1, ang, cx, cy, col)
        default: // I8 Modern Minimal
            if isCard {
                let hw = r * 0.015
                drawRotatedTmpl(ctx, [-hw, -r*0.955, hw, -r*0.955, hw, -r*0.885, -hw, -r*0.885], 1, 1, ang, cx, cy, col)
            } else {
                drawCircleFill(ctx, cx + sin(ang)*r*0.922, cy - cos(ang)*r*0.922, r * 0.022, col)
            }
        }
    }

    // Subtle central label badge (I1..I8)
    drawCenteredText(ctx, "I\(styleId + 1)", cx, cy, 18.0, rgb(0x64748B, 0.55))
    savePNG(ctx, "i\(styleId + 1)")
}

// ============================================================================
// 4. INDEX COLORS (IC1..IC8)
// ============================================================================
let idxColSpecs: [(String, UInt32, Bool)] = [
    ("ic1", 0xFFFFFF, false),
    ("ic2", 0xC6CFDC, false),
    ("ic3", 0x14181F, true), // Carbon Black shown on Polar White
    ("ic4", 0xD8B264, false),
    ("ic5", 0xFF6600, false),
    ("ic6", 0x00BFFF, false),
    ("ic7", 0xB4EE96, false),
    ("ic8", 0xFF3B30, false)
]

for ic in idxColSpecs {
    let sz = 140
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.43
    drawWatchBase(ctx, cx, cy, r, ic.2 ? 0xF3F5F8 : 0x0B0D11, ic.2)
    let col = rgb(ic.1)
    let mut = rgb(ic.2 ? 0x64748B : 0x475569)
    for i in 0..<24 {
        let ang = CGFloat(i) * 15.0 * .pi / 180.0
        let isHour = (i % 2 == 0)
        let rIn = r * (isHour ? 0.72 : 0.84)
        let rOut = r * 0.94
        drawLine(ctx, cx + sin(ang)*rIn, cy - cos(ang)*rIn, cx + sin(ang)*rOut, cy - cos(ang)*rOut, isHour ? 3.8 : 1.4, isHour ? col : mut, .butt)
    }
    drawCenteredText(ctx, "12", cx, cy, 24.0, col)
    savePNG(ctx, ic.0)
}

// ============================================================================
// 5. SUBDIAL BORDER RING COLORS (SR1..SR8)
// ============================================================================
let srSpecs: [(String, UInt32, Bool)] = [
    ("sr1", 0x5D6674, false),
    ("sr2", 0xCFD8E3, false),
    ("sr3", 0x181C24, true), // Matte Black (Panda) on Polar White
    ("sr4", 0xCFA358, false),
    ("sr5", 0xFF6600, false),
    ("sr6", 0x00BFFF, false),
    ("sr7", 0x2ED573, false),
    ("sr8", 0xE53935, false)
]

for sr in srSpecs {
    let sz = 140
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.43
    drawWatchBase(ctx, cx, cy, r, sr.2 ? 0xF3F5F8 : 0x0B0D11, sr.2)
    let subR = r * 0.72
    drawCircleFill(ctx, cx, cy, subR, rgb(sr.2 ? 0xDFE5EE : 0x050608))
    drawCircleStroke(ctx, cx, cy, subR * 0.90, 1.2, rgb(sr.2 ? 0xC4CDD8 : 0x1A2028))
    drawCircleStroke(ctx, cx, cy, subR, 5.0, rgb(sr.1))
    drawMonkeyArc(ctx, cx, cy, subR * 0.76, 225, 350, true, 3.2, rgb(sr.1, 0.75))
    drawCenteredText(ctx, "84", cx, cy, 22.0, rgb(sr.2 ? 0x111827 : 0xCBD5E1))
    savePNG(ctx, sr.0)
}

// ============================================================================
// 6. TEXT COLORS (T0..T7)
// ============================================================================
let txtSpecs: [(String, UInt32, Bool, Bool)] = [
    ("t0", 0x000000, false, true), // Auto Contrast split
    ("t1", 0xF4F7FA, false, false),
    ("t2", 0x141923, true,  false),
    ("t3", 0xAEB6C2, false, false),
    ("t4", 0xE0BE74, false, false),
    ("t5", 0xFF7A1A, false, false),
    ("t6", 0x38BDF8, false, false),
    ("t7", 0x34D399, false, false)
]

for t in txtSpecs {
    let w = 170, h = 92
    let ctx = makeCtx(w, h)
    let rect = CGRect(x: 4, y: 4, width: CGFloat(w - 8), height: CGFloat(h - 8))
    let path = CGPath(roundedRect: rect, cornerWidth: 16, cornerHeight: 16, transform: nil)
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    if t.3 {
        // Auto Contrast split dark / light
        ctx.setFillColor(rgb(0x0F131A))
        ctx.fill(CGRect(x: 0, y: 0, width: CGFloat(w)/2, height: CGFloat(h)))
        ctx.setFillColor(rgb(0xF3F5F8))
        ctx.fill(CGRect(x: CGFloat(w)/2, y: 0, width: CGFloat(w)/2, height: CGFloat(h)))
        drawCenteredText(ctx, "Aa", CGFloat(w) * 0.27, CGFloat(h) * 0.42, 22, rgb(0xF4F7FA))
        drawCenteredText(ctx, "DARK", CGFloat(w) * 0.27, CGFloat(h) * 0.72, 10, rgb(0x94A3B8))
        drawCenteredText(ctx, "Aa", CGFloat(w) * 0.73, CGFloat(h) * 0.42, 22, rgb(0x141923))
        drawCenteredText(ctx, "LIGHT", CGFloat(w) * 0.73, CGFloat(h) * 0.72, 10, rgb(0x475569))
    } else {
        ctx.setFillColor(rgb(t.2 ? 0xF3F5F8 : 0x0F131A))
        ctx.fill(rect)
        drawCenteredText(ctx, "MON 27", CGFloat(w) / 2, CGFloat(h) * 0.36, 17, rgb(t.1))
        drawCenteredText(ctx, "18° · 86%", CGFloat(w) / 2, CGFloat(h) * 0.68, 13.5, rgb(t.1, 0.86))
    }
    ctx.restoreGState()
    ctx.addPath(path)
    ctx.setStrokeColor(rgb(0x475569, 0.65))
    ctx.setLineWidth(1.6)
    ctx.strokePath()
    savePNG(ctx, t.0)
}

// ============================================================================
// 7. HOUR & MINUTE HAND DESIGNS (H1..H8) — Exact HandRenderer.mc Geometry
// ============================================================================
for styleId in 0..<8 {
    let sz = 220
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.45
    drawWatchBase(ctx, cx, cy, r, 0x0B0D11, false)

    // Subtle dark hour ticks
    for h in 0..<12 {
        let ang = CGFloat(h) * 30.0 * .pi / 180.0
        let isCard = (h % 3 == 0)
        drawLine(ctx, cx + sin(ang)*r*0.88, cy - cos(ang)*r*0.88, cx + sin(ang)*r*0.95, cy - cos(ang)*r*0.95, isCard ? 2.2 : 1.2, rgb(0x374151))
    }

    let hrAng: CGFloat = -55.0 * .pi / 180.0
    let mnAng: CGFloat =  60.0 * .pi / 180.0
    let mLight = rgb(0xE2E8F0)
    let mDark  = rgb(0x8F9AA8)
    let lume   = rgb(0xC8F4A4)

    drawCustomHand(ctx, cx, cy, hrAng, r * 0.62, r * 0.088, styleId, false, mLight, mDark, lume)
    drawCustomHand(ctx, cx, cy, mnAng, r * 0.87, r * 0.070, styleId, true,  mLight, mDark, lume)

    // Center cap
    drawCircleFill(ctx, cx, cy, 7.0, rgb(0x8A929C))
    drawCircleFill(ctx, cx, cy, 4.6, rgb(0xFF6600))
    drawCircleFill(ctx, cx, cy, 2.0, rgb(0x181A1E))

    savePNG(ctx, "h\(styleId + 1)")
}

// ============================================================================
// 8. HAND COLORS (HC0..HC9)
// ============================================================================
let hcSpecs: [(String, UInt32, UInt32, Bool, Bool)] = [
    ("hc0", 0xE2E8F0, 0x8F9AA8, false, true), // Auto split
    ("hc1", 0xE2E8F0, 0x8F9AA8, false, false),
    ("hc2", 0xFFFFFF, 0xCBD5E1, false, false),
    ("hc3", 0x2D3748, 0x111827, true,  false), // Carbon Black on Polar White
    ("hc4", 0x3B82F6, 0x1D4ED8, false, false),
    ("hc5", 0xE6C275, 0xAD8330, false, false),
    ("hc6", 0xE5A992, 0xB06D54, false, false),
    ("hc7", 0xFF7A1A, 0xC84D00, false, false),
    ("hc8", 0x38BDF8, 0x0284C7, false, false),
    ("hc9", 0xFF453A, 0xB91C1C, false, false)
]

for hc in hcSpecs {
    let sz = 140
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.43
    if hc.4 {
        drawWatchBase(ctx, cx, cy, r, 0x0B0D11, false)
        ctx.saveGState()
        ctx.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
        ctx.clip()
        ctx.setFillColor(rgb(0xF3F5F8))
        ctx.fill(CGRect(x: cx, y: cy - r, width: r, height: r * 2))
        ctx.restoreGState()
        // Left silver hand on dark, right dark hand on light
        drawCustomHand(ctx, cx, cy, -45 * .pi / 180, r * 0.78, r * 0.13, 1, false, rgb(0xE2E8F0), rgb(0x8F9AA8), rgb(0xC8F4A4))
        drawCustomHand(ctx, cx, cy,  45 * .pi / 180, r * 0.78, r * 0.13, 1, true,  rgb(0x263040), rgb(0x111827), rgb(0xC8F4A4))
    } else {
        drawWatchBase(ctx, cx, cy, r, hc.3 ? 0xF3F5F8 : 0x0B0D11, hc.3)
        drawCustomHand(ctx, cx, cy, -48 * .pi / 180, r * 0.66, r * 0.14, 1, false, rgb(hc.1), rgb(hc.2), rgb(0xC8F4A4))
        drawCustomHand(ctx, cx, cy,  52 * .pi / 180, r * 0.85, r * 0.12, 1, true,  rgb(hc.1), rgb(hc.2), rgb(0xC8F4A4))
    }
    drawCircleFill(ctx, cx, cy, 5.2, rgb(0x8A929C))
    drawCircleFill(ctx, cx, cy, 2.2, rgb(0x181A1E))
    savePNG(ctx, hc.0)
}

// ============================================================================
// 9. SECOND HAND DESIGNS (S1..S6)
// ============================================================================
for styleId in 0..<6 {
    let sz = 220
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.45
    drawWatchBase(ctx, cx, cy, r, 0x0B0D11, false)

    for h in 0..<12 {
        let ang = CGFloat(h) * 30.0 * .pi / 180.0
        let isCard = (h % 3 == 0)
        drawLine(ctx, cx + sin(ang)*r*0.88, cy - cos(ang)*r*0.88, cx + sin(ang)*r*0.95, cy - cos(ang)*r*0.95, isCard ? 2.2 : 1.2, rgb(0x374151))
    }
    // Muted ghost hour/min hands for contrast
    drawCustomHand(ctx, cx, cy, -55 * .pi / 180, r * 0.56, r * 0.068, 1, false, rgb(0x334155, 0.55), rgb(0x1E293B, 0.55), rgb(0x334155))
    drawCustomHand(ctx, cx, cy, 130 * .pi / 180, r * 0.78, r * 0.056, 1, true,  rgb(0x334155, 0.55), rgb(0x1E293B, 0.55), rgb(0x334155))

    let secAng: CGFloat = 38.0 * .pi / 180.0
    drawSecondHandPreview(ctx, cx, cy, r, secAng, styleId, rgb(0xFF6600), false)

    drawCircleFill(ctx, cx, cy, 6.2, rgb(0x8A929C))
    drawCircleFill(ctx, cx, cy, 4.0, rgb(0xFF6600))
    drawCircleFill(ctx, cx, cy, 1.8, rgb(0x181A1E))
    savePNG(ctx, "s\(styleId + 1)")
}

// ============================================================================
// 10. SECOND HAND COLORS (SC1..SC8)
// ============================================================================
let scSpecs: [(String, UInt32, Bool)] = [
    ("sc1", 0xFF6600, false),
    ("sc2", 0x00BFFF, false),
    ("sc3", 0x00FF66, false),
    ("sc4", 0xFF3333, false),
    ("sc5", 0xFFFFFF, false),
    ("sc6", 0xD8B264, false),
    ("sc7", 0xFFB800, false),
    ("sc8", 0x14181F, true) // Carbon Black on Polar White
]

for sc in scSpecs {
    let sz = 140
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.43
    drawWatchBase(ctx, cx, cy, r, sc.2 ? 0xF3F5F8 : 0x0B0D11, sc.2)
    for h in 0..<12 {
        let ang = CGFloat(h) * 30.0 * .pi / 180.0
        drawLine(ctx, cx + sin(ang)*r*0.87, cy - cos(ang)*r*0.87, cx + sin(ang)*r*0.95, cy - cos(ang)*r*0.95, 1.4, rgb(sc.2 ? 0x94A3B8 : 0x334155))
    }
    drawSecondHandPreview(ctx, cx, cy, r, 38 * .pi / 180, 2, rgb(sc.1), sc.2)
    drawCircleFill(ctx, cx, cy, 5.4, rgb(sc.2 ? 0x475569 : 0x8A929C))
    drawCircleFill(ctx, cx, cy, 3.6, rgb(sc.1))
    drawCircleFill(ctx, cx, cy, 1.5, rgb(0x181A1E))
    savePNG(ctx, sc.0)
}

// ============================================================================
// 11. DEDICATED AMOLED AOD STYLES (A1..A5)
// ============================================================================
func drawAodHollowHand(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ ang: CGFloat, _ len: CGFloat, _ hw: CGFloat, _ shape: String, _ col: CGColor, _ tipCol: CGColor?) {
    let tmpl: [CGFloat]
    if shape == "dauphine" {
        tmpl = [0, len*0.12, -hw*1.05, -len*0.08, 0, -len, hw*1.05, -len*0.08]
    } else if shape == "baton" {
        tmpl = [-hw*0.65, 0, -hw*0.65, -len, hw*0.65, -len, hw*0.65, 0]
    } else {
        tmpl = [-hw*0.50, 0, -hw*0.85, -len*0.18, -hw*0.95, -len*0.76, 0, -len, hw*0.95, -len*0.76, hw*0.85, -len*0.18, hw*0.50, 0]
    }
    var pts: [(CGFloat, CGFloat)] = []
    for i in 0..<(tmpl.count/2) { pts.append(rotPt(tmpl[i*2], tmpl[i*2+1], ang, cx, cy)) }
    drawPoly(ctx, pts, col, 1.5)
    if let tc = tipCol {
        let tip: [CGFloat] = [-hw*0.50, -len*0.62, -hw*0.52, -len*0.80, 0, -len*0.94, hw*0.52, -len*0.80, hw*0.50, -len*0.62]
        var tpts: [(CGFloat, CGFloat)] = []
        for i in 0..<(tip.count/2) { tpts.append(rotPt(tip[i*2], tip[i*2+1], ang, cx, cy)) }
        drawPoly(ctx, tpts, tc, 1.3)
    }
}

for st in 0..<5 {
    let sz = 200
    let ctx = makeCtx(sz, sz)
    let cx = CGFloat(sz) / 2, cy = CGFloat(sz) / 2, r = CGFloat(sz) * 0.45
    // Pure black AMOLED bezel
    drawCircleFill(ctx, cx, cy, r + 4.5, rgb(0x181C24))
    drawCircleStroke(ctx, cx, cy, r + 3.5, 1.5, rgb(0x334155, 0.8))
    drawCircleFill(ctx, cx, cy, r, rgb(0x000000))

    var shape = "sword"
    var hrCol = rgb(0x808A98), mnCol = rgb(0x909AA8), capCol = rgb(0x9E5824)
    var tipCol: CGColor? = nil

    if st == 0 {
        // A1. Dress Minimal
        for h in 0..<12 {
            let a = CGFloat(h) * 30.0 * .pi / 180.0
            if h == 0 {
                drawLine(ctx, cx - 3, cy - r*0.95, cx - 3, cy - r*0.85, 1.6, rgb(0xC26D2E))
                drawLine(ctx, cx + 3, cy - r*0.95, cx + 3, cy - r*0.85, 1.6, rgb(0xC26D2E))
            } else if h % 3 == 0 {
                drawLine(ctx, cx + sin(a)*r*0.87, cy - cos(a)*r*0.87, cx + sin(a)*r*0.95, cy - cos(a)*r*0.95, 1.6, rgb(0x6E7888))
            } else {
                drawCircleFill(ctx, cx + sin(a)*r*0.92, cy - cos(a)*r*0.92, 1.6, rgb(0x525C6A))
            }
        }
        drawCenteredText(ctx, "MON 27", cx, cy - r*0.44, 11.0, rgb(0x828D9C))
        drawCenteredText(ctx, "NYC 09:10", cx, cy + r*0.46, 10.0, rgb(0x6E798A))
        shape = "dauphine"
        hrCol = rgb(0x8E99A8); mnCol = rgb(0xA4AFBE); capCol = rgb(0xC26D2E)
    } else if st == 1 {
        // A2. Night Lume Pilot
        for h in 0..<12 {
            let a = CGFloat(h) * 30.0 * .pi / 180.0
            if h == 0 {
                drawPoly(ctx, [(cx, cy - r*0.95), (cx - r*0.055, cy - r*0.84), (cx + r*0.055, cy - r*0.84)], rgb(0x68BE78), 1.5)
            } else if h % 3 == 0 {
                drawLine(ctx, cx + sin(a)*r*0.86, cy - cos(a)*r*0.86, cx + sin(a)*r*0.95, cy - cos(a)*r*0.95, 1.6, rgb(0x569666))
            } else {
                drawCircleStroke(ctx, cx + sin(a)*r*0.91, cy - cos(a)*r*0.91, 2.2, 1.2, rgb(0x467652))
            }
        }
        drawCenteredText(ctx, "MON 27", cx, cy - r*0.44, 11.0, rgb(0x6BA878))
        drawLine(ctx, cx - r*0.16, cy + r*0.34, cx + r*0.16, cy + r*0.34, 1.2, rgb(0x365E42))
        drawCenteredText(ctx, "NYC 09:10", cx, cy + r*0.47, 10.0, rgb(0x698D74))
        shape = "sword"
        hrCol = rgb(0x7B8D82); mnCol = rgb(0x8CA194); tipCol = rgb(0x68BE78); capCol = rgb(0x68BE78)
    } else if st == 2 {
        // A3. Bauhaus Ring
        drawCircleStroke(ctx, cx, cy, r * 0.95, 1.2, rgb(0x343D4A))
        for h in 0..<12 {
            let a = CGFloat(h) * 30.0 * .pi / 180.0
            if h % 3 == 0 {
                let lbl = (h == 0) ? "12" : "\(h)"
                drawCenteredText(ctx, lbl, cx + sin(a)*r*0.83, cy - cos(a)*r*0.83, 11.5, rgb(h == 0 ? 0xB4995E : 0x6D788A))
            } else {
                drawLine(ctx, cx + sin(a)*r*0.89, cy - cos(a)*r*0.89, cx + sin(a)*r*0.95, cy - cos(a)*r*0.95, 1.3, rgb(0x4C5666))
            }
        }
        drawCenteredText(ctx, "MON", cx - r*0.45, cy - 7, 9.5, rgb(0x6E7A8C))
        drawCenteredText(ctx, "27",  cx - r*0.45, cy + 7, 10.5, rgb(0x909CAE))
        drawCenteredText(ctx, "NYC", cx + r*0.45, cy - 7, 9.5, rgb(0xA48B54))
        drawCenteredText(ctx, "09:10", cx + r*0.45, cy + 7, 10.0, rgb(0x909CAE))
        shape = "baton"
        hrCol = rgb(0xB4995E); mnCol = rgb(0x9EA9BA); capCol = rgb(0xB4995E)
    } else if st == 3 {
        // A4. Vintage Amber
        let cardRom = [0: "XII", 3: "III", 6: "VI", 9: "IX"]
        for h in 0..<12 {
            let a = CGFloat(h) * 30.0 * .pi / 180.0
            if let rom = cardRom[h] {
                drawCenteredText(ctx, rom, cx + sin(a)*r*0.84, cy - cos(a)*r*0.84, 11.0, rgb(h == 0 ? 0xC48136 : 0x8A5C2C), "Georgia-Bold")
            } else {
                drawLine(ctx, cx + sin(a)*r*0.89, cy - cos(a)*r*0.89, cx + sin(a)*r*0.95, cy - cos(a)*r*0.95, 1.3, rgb(0x694622))
            }
        }
        drawCenteredText(ctx, "MON 27", cx, cy - r*0.44, 11.0, rgb(0xAE7333))
        drawCenteredText(ctx, "NYC 09:10", cx, cy + r*0.46, 10.0, rgb(0x91612C))
        shape = "sword"
        hrCol = rgb(0xB47735); mnCol = rgb(0xCA883E); capCol = rgb(0xCA883E)
    } else {
        // A5. Tactical Radar (Default)
        for h in 0..<12 {
            let isCard = (h % 3 == 0)
            let a = CGFloat(h) * 30.0 * .pi / 180.0
            let rIn = r * (isCard ? 0.86 : 0.90)
            let col = (h == 0) ? rgb(0x3DB2D8) : rgb(isCard ? 0x62768A : 0x445262)
            drawLine(ctx, cx + sin(a)*rIn, cy - cos(a)*rIn, cx + sin(a)*r*0.95, cy - cos(a)*r*0.95, isCard ? 1.8 : 1.2, col)
        }
        drawMonkeyArc(ctx, cx, cy, r * 0.64, 122, 58, true, 1.4, rgb(0x38697E))
        drawMonkeyArc(ctx, cx, cy, r * 0.64, 238, 302, false, 1.4, rgb(0x38697E))
        drawCenteredText(ctx, "MON 27", cx, cy - r*0.45, 11.0, rgb(0x84A0B4))
        drawCenteredText(ctx, "NYC · 09:10", cx, cy + r*0.46, 10.0, rgb(0x669CB6))
        shape = "sword"
        hrCol = rgb(0x889AA8); mnCol = rgb(0x9EB4C4); capCol = rgb(0x3DB2D8)
    }

    drawAodHollowHand(ctx, cx, cy, -55 * .pi / 180, r * 0.58, r * 0.056, shape, hrCol, tipCol)
    drawAodHollowHand(ctx, cx, cy,  60 * .pi / 180, r * 0.84, r * 0.048, shape, mnCol, tipCol)
    drawCircleStroke(ctx, cx, cy, 3.8, 1.5, capCol)
    savePNG(ctx, "a\(st + 1)")
}

print("Generated README visual catalog in \(outDir)/")
