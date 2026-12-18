import Foundation
import AppKit
import ImageIO
import UniformTypeIdentifiers
import CoreText
import CoreGraphics

// =============================================================================
// Tang Mu (影智 XBOT) X1 New Upgrade — v5.0 Keynote-Native Video Renderer
// Directly inspired by Tang Mu's real Keynote decks:
//   - 洛可可大会内容1207.key (Slide 10 Geometric Rising Mountains, Slide 14 Circles,
//     Slide 27/30 Full-Bleed Atmospheric Hero + Floating Aurora Typography, Slide 32 Pillars)
//   - 影智科技2026-12.key (Slide 08 3-Circle Brain/Cerebellum/Body Architecture,
//     Slide 09 Flame-to-Cobalt Gradient Pillars, Slide 12 Clean Comparison Matrix,
//     Slide 36 Concentric Orbital Flywheel)
//   - S04 Fix: Shrunk 360° badge relocated cleanly to upper-right ceiling negative space
//     so the rotating X1 robot is 100% UNOBSTRUCTED!
// Strictly preserves ALL v4.0 Engineering & Visual Iron Rules:
//   - Bottom IP Dock: 唐沐｜影智XBOT·创始人&CEO
//   - ZERO top-left 影智xbot watermark, ZERO pure white stage
//   - ZERO ctx.setShadow, withUnifiedAlpha + rect.integral everywhere
//   - Clamped drawCoverImage, scrim: .none on split-screen host face
// =============================================================================

let W: Int = 1080
let H: Int = 1920
let WF: CGFloat = 1080.0
let HF: CGFloat = 1920.0
let FPS: Double = 30.0
let TOTAL_FRAMES: Int = 2338

let PROJ = "/Users/a1/.gemini/antigravity/scratch/tangmu_x1_upgrade"
let STILLS = "\(PROJ)/build/stills"
let FRAMES_DIR = "\(PROJ)/build/frames"
let OUT_FRAMES = "\(PROJ)/build/out_frames_v5"

let csRGB = CGColorSpaceCreateDeviceRGB()

func rgba(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    CGColor(colorSpace: csRGB, components: [r/255.0, g/255.0, b/255.0, a])!
}

// MARK: - Unified DesignTokens v5.0 (Keynote Palette)
enum DesignTokens {
    static let canvasBlack = rgba(0, 0, 0)
    static let glassFill   = rgba(16, 20, 28, 0.86)
    static let glassStroke = rgba(255, 255, 255, 0.15)
    static let glassTopHi  = rgba(255, 255, 255, 0.22)

    static let white  = rgba(255, 255, 255)
    static let silver = rgba(207, 216, 227)
    static let muted  = rgba(133, 147, 166)
    static let dim    = rgba(92, 106, 126)
    static let mint   = rgba(57, 255, 176)
    static let cyan   = rgba(36, 229, 196)
    static let cobalt = rgba(17, 137, 230)
    static let coral  = rgba(244, 108, 84)
    static let redHot = rgba(242, 59, 0)
    static let gold   = rgba(248, 224, 104)
    static let amber  = rgba(245, 176, 48)
    static let emerald = rgba(48, 178, 76)

    static let gradAurora = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(57, 255, 176), rgba(36, 229, 196), rgba(17, 137, 230)] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )!
    static let gradFlame = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(242, 59, 0), rgba(144, 76, 136), rgba(20, 52, 255)] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )!
    static let gradPillarSafe = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(16, 185, 148, 0.92), rgba(17, 118, 218, 0.92), rgba(14, 34, 96, 0.96)] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )!
    static let gradPillarRisk = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(220, 52, 24, 0.90), rgba(124, 24, 36, 0.92), rgba(28, 14, 22, 0.96)] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )!
    static let gradPipe = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(242, 59, 0), rgba(162, 68, 148), rgba(26, 86, 245)] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!

    static let scrimBottom = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(0, 0, 0, 0.04), rgba(5, 8, 14, 0.64), rgba(4, 6, 11, 0.95)] as CFArray,
        locations: [0.10, 0.62, 1.0]
    )!
    static let scrimBottomLight = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(0, 0, 0, 0.0), rgba(0, 0, 0, 0.0), rgba(4, 6, 11, 0.84)] as CFArray,
        locations: [0.0, 0.78, 1.0]
    )!
    static let scrimCrimson = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(214, 34, 18, 0.90), rgba(168, 20, 26, 0.56), rgba(10, 12, 18, 0.12)] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )!
    static let scrimTeal = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(5, 32, 28, 0.92), rgba(8, 22, 38, 0.54), rgba(0, 0, 0, 0.14)] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )!
    static let scrimCobalt = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(8, 18, 40, 0.90), rgba(12, 26, 56, 0.52), rgba(0, 0, 0, 0.12)] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )!

    static let rPill: CGFloat = 999
    static let rSM: CGFloat   = 16
    static let rMD: CGFloat   = 24
    static let pillPadX: CGFloat = 30

    static func clamp01(_ x: Double) -> Double { min(max(x, 0.0), 1.0) }
    static func clamp01(_ x: CGFloat) -> CGFloat { min(max(x, 0.0), 1.0) }
    static func easeStage(_ x: Double) -> CGFloat { let t = clamp01(x); return CGFloat(1.0 - pow(1.0 - t, 4.0)) }
    static func easeSnap(_ x: Double) -> CGFloat  { let t = clamp01(x); return CGFloat(1.0 - pow(1.0 - t, 3.0)) }
    static func easeInOut(_ x: Double) -> CGFloat {
        let t = clamp01(x); return CGFloat(t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2)
    }
}

func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }
func tdRect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect { CGRect(x: x, y: HF - y - h, width: w, height: h) }
func tdY(_ y: CGFloat) -> CGFloat { HF - y }
func ctFont(_ name: String, _ size: CGFloat) -> CTFont { CTFontCreateWithName(name as CFString, size, nil) }

// MARK: - Thread-Safe JPEG Sequence Reader
class FrameSeqReader {
    let dir: String
    let count: Int
    let loop: Bool
    init(name: String, loop: Bool = true) {
        self.dir = "\(FRAMES_DIR)/\(name)"
        self.loop = loop
        let files = (try? FileManager.default.contentsOfDirectory(atPath: self.dir))?.filter { $0.hasSuffix(".jpg") } ?? []
        self.count = max(files.count, 1)
    }
    func frame(at index: Int) -> CGImage? {
        let clamped = loop ? (max(0, index) % count) : min(max(0, index), count - 1)
        let path = String(format: "%@/%05d.jpg", dir, clamped + 1)
        guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(src, 0, nil)
    }
}

func loadImage(_ path: String) -> CGImage {
    guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        fatalError("Failed to load image: \(path)")
    }
    return cg
}

func saveJPEG(_ img: CGImage, to path: String, quality: CGFloat = 0.93) {
    let url = URL(fileURLWithPath: path) as CFURL
    guard let dest = CGImageDestinationCreateWithURL(url, UTType.jpeg.identifier as CFString, 1, nil) else { return }
    CGImageDestinationAddImage(dest, img, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
    CGImageDestinationFinalize(dest)
}

// MARK: - CoreGraphics Primitives (100% Thread-Safe, ZERO setShadow!)
func roundedPath(_ rect: CGRect, radius: CGFloat) -> CGPath {
    let r = min(radius, min(rect.width, rect.height) * 0.5)
    return CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
}

func withUnifiedAlpha(_ ctx: CGContext, alpha: CGFloat, _ body: () -> Void) {
    if alpha >= 0.999 {
        body()
    } else if alpha > 0.005 {
        ctx.saveGState()
        ctx.setAlpha(alpha)
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        body()
        ctx.endTransparencyLayer()
        ctx.restoreGState()
    }
}

func drawCoverImage(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0, focusX: CGFloat = 0.5, focusY: CGFloat = 0.5, cornerRadius: CGFloat = 0) {
    ctx.saveGState()
    if cornerRadius > 0 {
        ctx.addPath(roundedPath(rect, radius: cornerRadius))
        ctx.clip()
    } else {
        ctx.clip(to: rect)
    }
    let iw = CGFloat(img.width), ih = CGFloat(img.height)
    let scale = max(rect.width / iw, rect.height / ih) * max(1.0, zoom)
    let dw = iw * scale, dh = ih * scale
    let rawDX = rect.midX - dw * focusX
    let rawDY = rect.midY - dh * (1.0 - focusY)
    let dx = min(rect.minX, max(rect.maxX - dw, rawDX))
    let dy = min(rect.minY, max(rect.maxY - dh, rawDY))
    ctx.interpolationQuality = .high
    ctx.draw(img, in: CGRect(x: dx, y: dy, width: dw, height: dh))
    ctx.restoreGState()
}

func drawLinearGradientRect(_ ctx: CGContext, rect: CGRect, radius: CGFloat, gradient: CGGradient, angleDeg: CGFloat) {
    ctx.saveGState()
    ctx.addPath(radius > 0 ? roundedPath(rect, radius: radius) : CGPath(rect: rect, transform: nil))
    ctx.clip()
    let start: CGPoint
    let end: CGPoint
    if abs(angleDeg - 135) < 1.0 {
        start = CGPoint(x: rect.minX, y: rect.maxY); end = CGPoint(x: rect.maxX, y: rect.minY)
    } else if abs(angleDeg - 180) < 1.0 {
        start = CGPoint(x: rect.midX, y: rect.maxY); end = CGPoint(x: rect.midX, y: rect.minY)
    } else if abs(angleDeg - 0) < 1.0 || abs(angleDeg - 90) < 1.0 {
        start = CGPoint(x: rect.minX, y: rect.midY); end = CGPoint(x: rect.maxX, y: rect.midY)
    } else {
        let rad = angleDeg * .pi / 180.0
        let dx = cos(rad) * rect.width * 0.60, dy = sin(rad) * rect.height * 0.60
        start = CGPoint(x: rect.midX - dx, y: rect.midY + dy); end = CGPoint(x: rect.midX + dx, y: rect.midY - dy)
    }
    ctx.drawLinearGradient(gradient, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
}

enum ScrimStyle { case none, bottom, bottomLight, crimson, teal, cobalt }

func drawScrim(_ ctx: CGContext, in rect: CGRect, radius: CGFloat, style: ScrimStyle) {
    if style == .none { return }
    ctx.saveGState()
    ctx.addPath(radius > 0 ? roundedPath(rect, radius: radius) : CGPath(rect: rect, transform: nil))
    ctx.clip()
    switch style {
    case .none: break
    case .bottom:
        ctx.drawLinearGradient(DesignTokens.scrimBottom, start: CGPoint(x: rect.midX, y: rect.maxY),
                               end: CGPoint(x: rect.midX, y: rect.minY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    case .bottomLight:
        ctx.drawLinearGradient(DesignTokens.scrimBottomLight, start: CGPoint(x: rect.midX, y: rect.maxY),
                               end: CGPoint(x: rect.midX, y: rect.minY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    case .crimson:
        ctx.drawLinearGradient(DesignTokens.scrimCrimson, start: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.25),
                               end: CGPoint(x: rect.maxX, y: rect.maxY - rect.height * 0.15), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    case .teal:
        ctx.drawLinearGradient(DesignTokens.scrimTeal, start: CGPoint(x: rect.minX, y: rect.minY),
                               end: CGPoint(x: rect.maxX, y: rect.maxY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    case .cobalt:
        ctx.drawLinearGradient(DesignTokens.scrimCobalt, start: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.2),
                               end: CGPoint(x: rect.maxX, y: rect.maxY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    ctx.restoreGState()
}

func drawGlassBorder(_ ctx: CGContext, rect: CGRect, radius: CGFloat, stroke: CGColor = DesignTokens.glassStroke, lineWidth: CGFloat = 1.5, topHighlight: Bool = true) {
    let ir = rect.integral.insetBy(dx: lineWidth * 0.5, dy: lineWidth * 0.5)
    let r = max(0, radius - lineWidth * 0.5)
    ctx.saveGState()
    ctx.addPath(roundedPath(ir, radius: r))
    ctx.setStrokeColor(stroke)
    ctx.setLineWidth(lineWidth)
    ctx.strokePath()
    if topHighlight {
        let inset = min(r, ir.width * 0.25)
        let yTop = ir.maxY - 0.5
        ctx.move(to: CGPoint(x: ir.minX + inset, y: yTop))
        ctx.addLine(to: CGPoint(x: ir.maxX - inset, y: yTop))
        ctx.setStrokeColor(DesignTokens.glassTopHi)
        ctx.setLineWidth(1.2)
        ctx.strokePath()
    }
    ctx.restoreGState()
}

// MARK: - Text Primitives
struct TextSpan {
    let text: String
    let fontName: String
    let size: CGFloat
    let color: CGColor
    let tracking: CGFloat
    init(_ text: String, font: String = "PingFangSC-Semibold", size: CGFloat = 44, color: CGColor = DesignTokens.white, tracking: CGFloat = 0) {
        self.text = text; self.fontName = font; self.size = size; self.color = color; self.tracking = tracking
    }
}

func makeAttributedString(_ spans: [TextSpan]) -> NSAttributedString {
    let m = NSMutableAttributedString()
    for s in spans {
        m.append(NSAttributedString(string: s.text, attributes: [
            .font: ctFont(s.fontName, s.size),
            .foregroundColor: s.color,
            .kern: s.tracking
        ]))
    }
    return m
}

func measureTextSpans(_ spans: [TextSpan]) -> CGSize {
    let line = CTLineCreateWithAttributedString(makeAttributedString(spans))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &a, &d, &l))
    return CGSize(width: w, height: a + d)
}

enum TextAlign { case left, center, right }

@discardableResult
func drawTextSpans(_ ctx: CGContext, spans: [TextSpan], x: CGFloat, yTop: CGFloat, align: TextAlign = .left, outlineShadow: Bool = false) -> CGSize {
    let line = CTLineCreateWithAttributedString(makeAttributedString(spans))
    var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
    let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
    let baselineY = HF - yTop - ascent
    var drawX = x
    if align == .center { drawX = x - width / 2.0 }
    else if align == .right { drawX = x - width }
    ctx.saveGState()
    ctx.textMatrix = .identity
    if outlineShadow {
        let darkSpans = spans.map { TextSpan($0.text, font: $0.fontName, size: $0.size, color: rgba(0, 0, 0, 0.84), tracking: $0.tracking) }
        let darkLine = CTLineCreateWithAttributedString(makeAttributedString(darkSpans))
        for (ox, oy) in [(0.0, -2.5), (-1.5, -1.5), (1.5, -1.5), (0.0, 1.5)] {
            ctx.textPosition = CGPoint(x: drawX + CGFloat(ox), y: baselineY + CGFloat(oy))
            CTLineDraw(darkLine, ctx)
        }
    }
    ctx.textPosition = CGPoint(x: drawX, y: baselineY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return CGSize(width: width, height: ascent + descent)
}

@discardableResult
func drawCenteredInBox(_ ctx: CGContext, spans: [TextSpan], boxRect: CGRect, x: CGFloat, align: TextAlign = .left) -> CGFloat {
    let line = CTLineCreateWithAttributedString(makeAttributedString(spans))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let width = CGFloat(CTLineGetTypographicBounds(line, &a, &d, &l))
    let imgBounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    let baselineY = boxRect.midY - imgBounds.midY
    var drawX = x
    if align == .center { drawX = x - width / 2.0 }
    else if align == .right { drawX = x - width }
    ctx.saveGState()
    ctx.textMatrix = .identity
    ctx.textPosition = CGPoint(x: drawX, y: baselineY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return width
}

@discardableResult
func drawAuroraGradientSpans(_ ctx: CGContext, spans: [TextSpan], x: CGFloat, yTop: CGFloat, align: TextAlign = .center, revealProgress: CGFloat = 1.0) -> CGSize {
    let whiteSpans = spans.map { TextSpan($0.text, font: $0.fontName, size: $0.size, color: DesignTokens.white, tracking: $0.tracking) }
    let line = CTLineCreateWithAttributedString(makeAttributedString(whiteSpans))
    var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
    let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
    let height = ascent + descent
    let pad: CGFloat = 20
    let mw = max(Int(ceil(width + pad * 2)), 4)
    let mh = max(Int(ceil(height + pad * 2)), 4)
    let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
    guard let maskCtx = CGContext(data: nil, width: mw, height: mh, bitsPerComponent: 8, bytesPerRow: mw * 4,
                                  space: csRGB, bitmapInfo: bitmapInfo.rawValue) else { return .zero }
    maskCtx.setAllowsAntialiasing(true)
    maskCtx.setShouldSmoothFonts(true)
    maskCtx.textMatrix = .identity
    maskCtx.textPosition = CGPoint(x: pad, y: pad + descent)
    CTLineDraw(line, maskCtx)
    guard let textMaskImg = maskCtx.makeImage() else { return .zero }

    var drawX = x
    if align == .center { drawX = x - width / 2.0 }
    else if align == .right { drawX = x - width }
    let targetRect = CGRect(x: drawX - pad, y: HF - yTop - height - pad, width: CGFloat(mw), height: CGFloat(mh))

    ctx.saveGState()
    if revealProgress < 1.0 {
        let clipW = targetRect.width * DesignTokens.clamp01(revealProgress)
        ctx.clip(to: CGRect(x: targetRect.minX, y: targetRect.minY, width: clipW, height: targetRect.height))
    }
    ctx.clip(to: targetRect, mask: textMaskImg)
    ctx.drawLinearGradient(DesignTokens.gradAurora,
                           start: CGPoint(x: drawX, y: targetRect.midY),
                           end: CGPoint(x: drawX + width, y: targetRect.midY),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
    return CGSize(width: width, height: height)
}

func drawHollowVerticalWatermark(_ ctx: CGContext, text: String, xLeft: CGFloat, yTop: CGFloat, fontSize: CGFloat = 108, strokeColor: CGColor = rgba(255, 255, 255, 0.14), strokeWidth: CGFloat = 1.6) {
    var curY = yTop
    let step = fontSize * 1.12
    for ch in Array(text) {
        let attr = NSAttributedString(string: String(ch), attributes: [
            .font: ctFont("PingFangSC-Semibold", fontSize),
            .strokeColor: strokeColor,
            .strokeWidth: strokeWidth,
            .foregroundColor: rgba(0, 0, 0, 0)
        ])
        let line = CTLineCreateWithAttributedString(attr)
        var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
        _ = CTLineGetTypographicBounds(line, &a, &d, &l)
        ctx.saveGState()
        ctx.textMatrix = .identity
        ctx.textPosition = CGPoint(x: xLeft, y: HF - curY - a)
        CTLineDraw(line, ctx)
        ctx.restoreGState()
        curY += step
    }
}

// MARK: - Unified Obsidian Stage + Keynote Full-Bleed Backdrop Helper
func drawObsidianStage(_ ctx: CGContext, radialGlow: Bool = false, bgWord: String? = nil, sectionTag: String? = nil, bgTexture: CGImage? = nil, bgAlpha: CGFloat = 0.18) {
    ctx.setFillColor(DesignTokens.canvasBlack)
    ctx.fill(CGRect(x: 0, y: 0, width: WF, height: HF))

    if let tex = bgTexture {
        let texRect = tdRect(0, 0, WF, 1140)
        ctx.saveGState()
        ctx.setAlpha(bgAlpha)
        drawCoverImage(ctx, tex, in: texRect, zoom: 1.05)
        ctx.restoreGState()
        let fadeOut = CGGradient(colorsSpace: csRGB, colors: [rgba(0, 0, 0, 0.34), rgba(0, 0, 0, 0.14), rgba(0, 0, 0, 1.0)] as CFArray, locations: [0.0, 0.36, 1.0])!
        ctx.saveGState(); ctx.clip(to: texRect)
        ctx.drawLinearGradient(fadeOut, start: CGPoint(x: WF * 0.5, y: texRect.maxY), end: CGPoint(x: WF * 0.5, y: texRect.minY), options: [])
        ctx.restoreGState()
    }

    if radialGlow {
        let g = CGGradient(colorsSpace: csRGB,
                           colors: [rgba(18, 108, 100, 0.28), rgba(8, 32, 44, 0.14), rgba(0, 0, 0, 0.0)] as CFArray,
                           locations: [0.0, 0.44, 1.0])!
        ctx.drawRadialGradient(g, startCenter: CGPoint(x: WF * 0.5, y: tdY(880)), startRadius: 0,
                               endCenter: CGPoint(x: WF * 0.5, y: tdY(880)), endRadius: 720,
                               options: [.drawsBeforeStartLocation])
    } else {
        let gTop = CGGradient(colorsSpace: csRGB, colors: [rgba(14, 62, 76, 0.22), rgba(0, 0, 0, 0.0)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawRadialGradient(gTop, startCenter: CGPoint(x: 840, y: tdY(280)), startRadius: 0,
                               endCenter: CGPoint(x: 840, y: tdY(280)), endRadius: 680, options: [.drawsBeforeStartLocation])
        let gBot = CGGradient(colorsSpace: csRGB, colors: [rgba(12, 48, 42, 0.16), rgba(0, 0, 0, 0.0)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawRadialGradient(gBot, startCenter: CGPoint(x: 200, y: tdY(1480)), startRadius: 0,
                               endCenter: CGPoint(x: 200, y: tdY(1480)), endRadius: 620, options: [.drawsBeforeStartLocation])
        ctx.saveGState()
        ctx.setFillColor(rgba(255, 255, 255, 0.065))
        var y: CGFloat = 44
        while y < HF {
            var x: CGFloat = 44
            while x < WF {
                ctx.fillEllipse(in: CGRect(x: x - 1.2, y: y - 1.2, width: 2.4, height: 2.4))
                x += 48
            }
            y += 48
        }
        ctx.restoreGState()
    }

    if let tag = sectionTag {
        drawTextSpans(ctx, spans: [TextSpan(tag, font: "HelveticaNeue-Medium", size: 20, color: rgba(255, 255, 255, 0.30), tracking: 3.6)],
                      x: 48, yTop: 146, align: .left)
        let lineR = tdRect(48, 178, 340, 1.2)
        let lg = CGGradient(colorsSpace: csRGB, colors: [rgba(57, 255, 176, 0.36), rgba(255, 255, 255, 0.0)] as CFArray, locations: [0.0, 1.0])!
        ctx.saveGState(); ctx.clip(to: lineR)
        ctx.drawLinearGradient(lg, start: CGPoint(x: lineR.minX, y: lineR.midY), end: CGPoint(x: lineR.maxX, y: lineR.midY), options: [])
        ctx.restoreGState()
    }

    if let word = bgWord {
        drawHollowVerticalWatermark(ctx, text: word, xLeft: 18, yTop: 420, fontSize: 112,
                                    strokeColor: rgba(255, 255, 255, radialGlow ? 0.14 : 0.075), strokeWidth: 1.5)
    }
}

// KEYNOTE SCREENSHOT 3 STYLE: Full-Bleed Atmospheric Hero Photo/Video seamlessly faded into #000000 top & bottom!
func drawFullBleedCinematicStage(_ ctx: CGContext, img: CGImage, yTop: CGFloat, height: CGFloat, zoom: CGFloat = 1.04, focusX: CGFloat = 0.5, focusY: CGFloat = 0.45) {
    ctx.setFillColor(DesignTokens.canvasBlack)
    ctx.fill(CGRect(x: 0, y: 0, width: WF, height: HF))
    let r = tdRect(0, yTop, WF, height)
    drawCoverImage(ctx, img, in: r, zoom: zoom, focusX: focusX, focusY: focusY)

    // Seamless cinematic obsidian vignette top, bottom, and gentle left/right atmosphere
    ctx.saveGState()
    ctx.clip(to: r)
    let gTop = CGGradient(colorsSpace: csRGB, colors: [rgba(0, 0, 0, 1.0), rgba(0, 0, 0, 0.52), rgba(0, 0, 0, 0.0)] as CFArray, locations: [0.0, 0.45, 1.0])!
    ctx.drawLinearGradient(gTop, start: CGPoint(x: WF * 0.5, y: r.maxY), end: CGPoint(x: WF * 0.5, y: r.maxY - 260), options: [])
    let gBot = CGGradient(colorsSpace: csRGB, colors: [rgba(0, 0, 0, 0.0), rgba(0, 0, 0, 0.72), rgba(0, 0, 0, 1.0)] as CFArray, locations: [0.0, 0.52, 1.0])!
    ctx.drawLinearGradient(gBot, start: CGPoint(x: WF * 0.5, y: r.minY + 340), end: CGPoint(x: WF * 0.5, y: r.minY), options: [])
    ctx.restoreGState()
}

// MARK: - Core Components
func drawC1AutoPill(_ ctx: CGContext, primary: String, secondary: String? = nil, xLeft: CGFloat = 48, yTop: CGFloat = 216, progress: CGFloat = 1.0) {
    var spans: [TextSpan] = [
        TextSpan(primary, font: "PingFangSC-Semibold", size: 30, color: DesignTokens.white, tracking: 0.8)
    ]
    if let sec = secondary, !sec.isEmpty {
        spans.append(TextSpan("  ·  ", font: "PingFangSC-Regular", size: 30, color: rgba(255, 255, 255, 0.36)))
        spans.append(TextSpan(sec, font: "PingFangSC-Medium", size: 30, color: DesignTokens.silver, tracking: 0.6))
    }
    let sz = measureTextSpans(spans)
    let dotArea: CGFloat = 30
    let boxW = min(740, ceil(sz.width) + DesignTokens.pillPadX * 2 + dotArea)
    let boxH: CGFloat = 62
    let slideX = round(lerp(-36, 0, progress))
    let rect = tdRect(xLeft + slideX, yTop, boxW, boxH).integral

    withUnifiedAlpha(ctx, alpha: progress) {
        ctx.addPath(roundedPath(rect, radius: DesignTokens.rPill))
        ctx.setFillColor(DesignTokens.glassFill)
        ctx.fillPath()
        drawGlassBorder(ctx, rect: rect, radius: DesignTokens.rPill)
        let cx = rect.minX + DesignTokens.pillPadX + 6.5, cy = rect.midY
        ctx.setFillColor(rgba(57, 255, 176, 0.28))
        ctx.fillEllipse(in: CGRect(x: cx - 12, y: cy - 12, width: 24, height: 24))
        ctx.setFillColor(DesignTokens.mint)
        ctx.fillEllipse(in: CGRect(x: cx - 6.5, y: cy - 6.5, width: 13, height: 13))
        drawCenteredInBox(ctx, spans: spans, boxRect: rect, x: rect.minX + DesignTokens.pillPadX + dotArea, align: .left)
    }
}

func drawC3FloatTopic(_ ctx: CGContext, thumb: CGImage, eyebrow: String, title: String, yTop: CGFloat, progress: CGFloat = 1.0) {
    let eyeSpans   = [TextSpan(eyebrow, font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.mint, tracking: 3.0)]
    let titleSpans = [TextSpan(title, font: "PingFangSC-Semibold", size: 44, color: DesignTokens.white, tracking: 1.5)]
    let textColW = max(measureTextSpans(eyeSpans).width, measureTextSpans(titleSpans).width)
    let thumbSize: CGFloat = 96
    let boxW = ceil(min(920, thumbSize + ceil(textColW) + 86))
    let boxH: CGFloat = 128
    let xLeft = round((WF - boxW) * 0.5)
    let dy = round(lerp(-24, 0, progress))
    let rect = tdRect(xLeft, yTop + dy, boxW, boxH).integral

    withUnifiedAlpha(ctx, alpha: progress) {
        ctx.addPath(roundedPath(rect, radius: DesignTokens.rMD))
        ctx.setFillColor(rgba(12, 16, 24, 0.92))
        ctx.fillPath()
        drawGlassBorder(ctx, rect: rect, radius: DesignTokens.rMD)
        let thumbRect = tdRect(xLeft + 16, yTop + dy + 16, thumbSize, thumbSize).integral
        drawCoverImage(ctx, thumb, in: thumbRect, zoom: 1.08, focusY: 0.45, cornerRadius: DesignTokens.rSM)
        drawGlassBorder(ctx, rect: thumbRect, radius: DesignTokens.rSM, stroke: rgba(255, 255, 255, 0.22), lineWidth: 1.2, topHighlight: false)
        let textX = xLeft + 16 + thumbSize + 24
        drawTextSpans(ctx, spans: eyeSpans, x: textX, yTop: yTop + dy + 22, align: .left)
        drawAuroraGradientSpans(ctx, spans: titleSpans, x: textX, yTop: yTop + dy + 54, align: .left)
    }
}

func drawC4BottomIPDock(_ ctx: CGContext, alpha: CGFloat = 1.0) {
    ctx.saveGState()
    ctx.setAlpha(alpha)
    ctx.setFillColor(DesignTokens.canvasBlack)
    ctx.fill(tdRect(0, 1620, WF, 300))

    let hairline = CGGradient(
        colorsSpace: csRGB,
        colors: [rgba(255,255,255,0.0), rgba(255,255,255,0.22), rgba(57,255,176,0.40), rgba(255,255,255,0.22), rgba(255,255,255,0.0)] as CFArray,
        locations: [0.0, 0.24, 0.50, 0.76, 1.0]
    )!
    let lineRect = tdRect(42, 1619, WF - 84, 2.0)
    ctx.saveGState(); ctx.clip(to: lineRect)
    ctx.drawLinearGradient(hairline, start: CGPoint(x: lineRect.minX, y: lineRect.midY),
                           end: CGPoint(x: lineRect.maxX, y: lineRect.midY), options: [])
    ctx.restoreGState()

    let spans: [TextSpan] = [
        TextSpan("唐沐", font: "PingFangSC-Semibold", size: 30, color: DesignTokens.white, tracking: 1.0),
        TextSpan("  ｜  ", font: "PingFangSC-Ultralight", size: 28, color: rgba(255, 255, 255, 0.32)),
        TextSpan("影智", font: "PingFangSC-Medium", size: 28, color: DesignTokens.silver, tracking: 0.6),
        TextSpan("XBOT", font: "HelveticaNeue-Bold", size: 29, color: DesignTokens.coral, tracking: 0.8),
        TextSpan("· 创始人&CEO", font: "PingFangSC-Regular", size: 27, color: DesignTokens.muted, tracking: 0.4)
    ]
    let capW = ceil(measureTextSpans(spans).width) + 72
    let capH: CGFloat = 62
    let capRect = tdRect((WF - capW) * 0.5, 1620 - capH * 0.5, capW, capH).integral

    let capGrad = CGGradient(colorsSpace: csRGB, colors: [rgba(28, 34, 46, 0.96), rgba(11, 14, 20, 0.98)] as CFArray, locations: [0.0, 1.0])!
    drawLinearGradientRect(ctx, rect: capRect, radius: DesignTokens.rPill, gradient: capGrad, angleDeg: 180)
    drawGlassBorder(ctx, rect: capRect, radius: DesignTokens.rPill, stroke: rgba(255, 255, 255, 0.17), lineWidth: 1.4, topHighlight: true)
    drawCenteredInBox(ctx, spans: spans, boxRect: capRect, x: WF * 0.5, align: .center)
    ctx.restoreGState()
}

func drawBentoMediaCard(_ ctx: CGContext, img: CGImage, rect: CGRect, radius: CGFloat = DesignTokens.rMD,
                        scrim: ScrimStyle = .bottom, zoom: CGFloat = 1.0, focusX: CGFloat = 0.5, focusY: CGFloat = 0.5,
                        liveBadge: String? = nil, liveIsRed: Bool = false, indexBadge: String? = nil) {
    let r = rect.integral
    drawCoverImage(ctx, img, in: r, zoom: zoom, focusX: focusX, focusY: focusY, cornerRadius: radius)
    drawScrim(ctx, in: r, radius: radius, style: scrim)
    drawGlassBorder(ctx, rect: r, radius: radius)

    let yTop = HF - r.maxY
    if let badge = liveBadge {
        let bSpans = [TextSpan(badge, font: "PingFangSC-Semibold", size: 22, color: DesignTokens.white, tracking: 0.8)]
        let dotSpace: CGFloat = 22
        let bW = ceil(measureTextSpans(bSpans).width) + 34 + dotSpace
        let bH: CGFloat = 40
        let bRect = tdRect(r.minX + 20, yTop + 20, bW, bH).integral
        ctx.saveGState()
        ctx.addPath(roundedPath(bRect, radius: DesignTokens.rPill))
        ctx.setFillColor(rgba(6, 10, 16, 0.78))
        ctx.fillPath()
        drawGlassBorder(ctx, rect: bRect, radius: DesignTokens.rPill, stroke: rgba(255, 255, 255, 0.18), lineWidth: 1.0, topHighlight: false)
        if liveIsRed {
            ctx.setFillColor(DesignTokens.coral)
            ctx.fillEllipse(in: CGRect(x: bRect.minX + 14, y: bRect.midY - 5, width: 10, height: 10))
        } else {
            let tri = CGMutablePath()
            tri.move(to: CGPoint(x: bRect.minX + 15, y: bRect.midY + 6))
            tri.addLine(to: CGPoint(x: bRect.minX + 15, y: bRect.midY - 6))
            tri.addLine(to: CGPoint(x: bRect.minX + 26, y: bRect.midY))
            tri.closeSubpath()
            ctx.setFillColor(DesignTokens.mint); ctx.addPath(tri); ctx.fillPath()
        }
        drawCenteredInBox(ctx, spans: bSpans, boxRect: bRect, x: bRect.minX + 16 + dotSpace, align: .left)
        ctx.restoreGState()
    }

    if let idx = indexBadge {
        let iSpans = [TextSpan(idx, font: "DINCondensed-Bold", size: 28, color: rgba(255, 255, 255, 0.88), tracking: 1.0)]
        let iW = ceil(measureTextSpans(iSpans).width) + 26
        let iH: CGFloat = 38
        let iRect = tdRect(r.maxX - 20 - iW, yTop + 20, iW, iH).integral
        ctx.saveGState()
        ctx.addPath(roundedPath(iRect, radius: 10))
        ctx.setFillColor(rgba(0, 0, 0, 0.54))
        ctx.fillPath()
        drawGlassBorder(ctx, rect: iRect, radius: 10, stroke: rgba(255, 255, 255, 0.18), lineWidth: 1.0, topHighlight: false)
        drawCenteredInBox(ctx, spans: iSpans, boxRect: iRect, x: iRect.midX, align: .center)
        ctx.restoreGState()
    }
}

func drawCircularPIP(_ ctx: CGContext, hostImg: CGImage, progress: CGFloat = 1.0, cx: CGFloat = 922, cyTop: CGFloat = 290, diameter: CGFloat = 204) {
    let sc = max(0.01, lerp(0.55, 1.0, progress))
    let r = (diameter * 0.5) * sc
    let outer = tdRect(cx - r, cyTop - r, r * 2, r * 2).integral
    let inner = outer.insetBy(dx: 5.0 * sc, dy: 5.0 * sc)
    withUnifiedAlpha(ctx, alpha: progress) {
        ctx.saveGState()
        ctx.addEllipse(in: outer); ctx.clip()
        ctx.drawLinearGradient(DesignTokens.gradAurora, start: CGPoint(x: outer.minX, y: outer.maxY),
                               end: CGPoint(x: outer.maxX, y: outer.minY), options: [])
        ctx.restoreGState()
        drawCoverImage(ctx, hostImg, in: inner, zoom: 1.38, focusX: 0.44, focusY: 0.40, cornerRadius: inner.width * 0.5)
    }
}

func drawHostStudio(_ ctx: CGContext, hostImg: CGImage, zoom: CGFloat = 1.12, bottomScrimAlpha: CGFloat = 0.72) {
    let stage = tdRect(0, 0, WF, 1620)
    drawCoverImage(ctx, hostImg, in: stage, zoom: zoom, focusX: 0.45, focusY: 0.42)
    ctx.saveGState()
    ctx.clip(to: stage)
    let vig = CGGradient(colorsSpace: csRGB, colors: [rgba(0, 0, 0, 0.0), rgba(0, 0, 0, 0.40)] as CFArray, locations: [0.55, 1.0])!
    ctx.drawRadialGradient(vig, startCenter: CGPoint(x: 540, y: tdY(780)), startRadius: 0,
                           endCenter: CGPoint(x: 540, y: tdY(780)), endRadius: 960, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    let fade = CGGradient(colorsSpace: csRGB, colors: [rgba(0, 0, 0, 0.0), rgba(0, 0, 0, bottomScrimAlpha)] as CFArray, locations: [0.0, 1.0])!
    ctx.drawLinearGradient(fade, start: CGPoint(x: 540, y: tdY(1080)), end: CGPoint(x: 540, y: tdY(1620)), options: [.drawsAfterEndLocation])
    ctx.restoreGState()
}

// KEYNOTE SCREENSHOT 2 VECTOR PRIMITIVE: Faceted Geometric Rising Mountain Peak (Left bright facet + Right shaded facet + Snow cap!)
func drawKeynoteMountain(_ ctx: CGContext, apexX: CGFloat, baseYTop: CGFloat, peakH: CGFloat, halfW: CGFloat,
                         leftColor: CGColor, rightColor: CGColor, snowColor: CGColor) {
    let yBase = tdY(baseYTop)
    let yApex = tdY(baseYTop - peakH)
    let snowH = peakH * 0.24
    let snowW = halfW * 0.24

    // Left sunlit facet
    let pL = CGMutablePath()
    pL.move(to: CGPoint(x: apexX - halfW, y: yBase))
    pL.addLine(to: CGPoint(x: apexX, y: yApex))
    pL.addLine(to: CGPoint(x: apexX, y: yBase))
    pL.closeSubpath()
    ctx.setFillColor(leftColor); ctx.addPath(pL); ctx.fillPath()

    // Right shadow facet
    let pR = CGMutablePath()
    pR.move(to: CGPoint(x: apexX, y: yBase))
    pR.addLine(to: CGPoint(x: apexX, y: yApex))
    pR.addLine(to: CGPoint(x: apexX + halfW, y: yBase))
    pR.closeSubpath()
    ctx.setFillColor(rightColor); ctx.addPath(pR); ctx.fillPath()

    // Crisp snow-bright apex cap
    let pS = CGMutablePath()
    pS.move(to: CGPoint(x: apexX, y: yApex))
    pS.addLine(to: CGPoint(x: apexX - snowW, y: yApex - snowH))
    pS.addLine(to: CGPoint(x: apexX - snowW * 0.35, y: yApex - snowH * 0.82))
    pS.addLine(to: CGPoint(x: apexX, y: yApex - snowH * 1.08))
    pS.addLine(to: CGPoint(x: apexX + snowW * 0.35, y: yApex - snowH * 0.85))
    pS.addLine(to: CGPoint(x: apexX + snowW, y: yApex - snowH))
    pS.closeSubpath()
    ctx.setFillColor(snowColor); ctx.addPath(pS); ctx.fillPath()
}

// MARK: - Subtitles (White + Partial #39FFB0 Mint Highlight)
struct SubCue { let start: Double; let end: Double; let text: String }

let SUBTITLES: [SubCue] = [
    SubCue(start: 0.066,  end: 0.633,  text: "年底了"),
    SubCue(start: 0.633,  end: 1.533,  text: "跟大家随口唠唠"),
    SubCue(start: 1.533,  end: 3.000,  text: "我们最近[X1]"),
    SubCue(start: 3.000,  end: 4.300,  text: "都在[忙些啥]"),
    SubCue(start: 4.300,  end: 5.033,  text: "其实也没啥"),
    SubCue(start: 5.033,  end: 6.300,  text: "[惊天动地]的大事"),
    SubCue(start: 6.300,  end: 7.233,  text: "就是天天在"),
    SubCue(start: 7.233,  end: 9.333,  text: "[实验室]和[现场]两头跑"),
    SubCue(start: 9.333,  end: 11.200, text: "先说我们的[机器人本体]吧"),
    SubCue(start: 11.200, end: 12.066, text: "那这一轮我们"),
    SubCue(start: 12.066, end: 13.566, text: "把它的[腰]和[胳膊]"),
    SubCue(start: 13.566, end: 14.733, text: "都做了[升级]"),
    SubCue(start: 14.733, end: 16.133, text: "我们加了[腰部电机]"),
    SubCue(start: 16.133, end: 18.366, text: "现在能够[360度旋转]了"),
    SubCue(start: 18.366, end: 20.000, text: "伸手能够东西的范围"),
    SubCue(start: 20.000, end: 21.133, text: "[整个大了一圈]"),
    SubCue(start: 21.133, end: 22.133, text: "然后胳膊也换成了"),
    SubCue(start: 22.133, end: 23.266, text: "[带抱闸]的"),
    SubCue(start: 23.266, end: 24.533, text: "注意是[带抱闸]的"),
    SubCue(start: 24.533, end: 25.666, text: "[人形谐波臂]"),
    SubCue(start: 25.666, end: 27.000, text: "关键是它[更稳]"),
    SubCue(start: 27.000, end: 28.566, text: "即使[突然间断电]"),
    SubCue(start: 28.566, end: 29.900, text: "它也能[稳稳托住]"),
    SubCue(start: 29.900, end: 31.366, text: "而不会突然间断电"),
    SubCue(start: 31.366, end: 32.300, text: "没有抱闸把"),
    SubCue(start: 32.300, end: 33.733, text: "[整个机械臂砸下来]"),
    SubCue(start: 33.733, end: 35.066, text: "然后把[设备砸坏]"),
    SubCue(start: 35.066, end: 36.200, text: "或者把[桌面砸坏]"),
    SubCue(start: 36.200, end: 37.733, text: "那[安全性]其实更强"),
    SubCue(start: 37.733, end: 38.533, text: "[软件这边]呢"),
    SubCue(start: 38.533, end: 40.000, text: "其实才是最近我们"),
    SubCue(start: 40.000, end: 41.400, text: "[死磕具身智能]的地方"),
    SubCue(start: 41.400, end: 43.333, text: "像[语音]让它抓一个东西"),
    SubCue(start: 43.333, end: 44.100, text: "[人带一遍]"),
    SubCue(start: 44.100, end: 45.400, text: "让它[跟着学动作]"),
    SubCue(start: 45.400, end: 46.933, text: "这些功能都[开发完了]"),
    SubCue(start: 46.933, end: 48.533, text: "这里面的门道跟以前"),
    SubCue(start: 48.533, end: 50.100, text: "[写死程序]的自动化"),
    SubCue(start: 50.100, end: 51.000, text: "[完全不一样]"),
    SubCue(start: 51.000, end: 52.666, text: "比如说[通用抓取]"),
    SubCue(start: 52.666, end: 53.933, text: "以前换个东西"),
    SubCue(start: 53.933, end: 55.166, text: "就得重新去调"),
    SubCue(start: 55.166, end: 56.666, text: "它的[坐标改代码]"),
    SubCue(start: 56.666, end: 58.266, text: "那就是[写死]的一个东西"),
    SubCue(start: 58.266, end: 59.233, text: "现在是临时"),
    SubCue(start: 59.233, end: 60.333, text: "跟它说一句[抓什么]"),
    SubCue(start: 60.333, end: 61.600, text: "它就可以[自动识别]"),
    SubCue(start: 61.600, end: 63.266, text: "自己判断它的[位姿]"),
    SubCue(start: 63.266, end: 64.000, text: "[伸手去抓]"),
    SubCue(start: 64.000, end: 65.500, text: "还有[示教学习]"),
    SubCue(start: 65.500, end: 66.300, text: "[不用敲代码]"),
    SubCue(start: 66.300, end: 67.100, text: "[人带一遍]"),
    SubCue(start: 67.100, end: 68.133, text: "它就能够把动作"),
    SubCue(start: 68.133, end: 69.333, text: "[整个复刻下来]"),
    SubCue(start: 69.333, end: 70.266, text: "就像物理世界里面"),
    SubCue(start: 70.266, end: 71.033, text: "[带徒弟]一样"),
    SubCue(start: 71.033, end: 72.766, text: "那具体跑出来啥效果"),
    SubCue(start: 72.766, end: 73.900, text: "我先[卖个关子]"),
    SubCue(start: 73.900, end: 74.700, text: "等[调顺了]"),
    SubCue(start: 74.700, end: 75.733, text: "直接拍我们"),
    SubCue(start: 75.733, end: 77.433, text: "[落地现场的视频]"),
    SubCue(start: 77.433, end: 78.000, text: "[给你们看]")
]

func parseHighlightedSpans(_ raw: String) -> [TextSpan] {
    var spans: [TextSpan] = []
    var cur = ""
    var inB = false
    for ch in raw {
        if ch == "[" {
            if !cur.isEmpty { spans.append(TextSpan(cur, size: 48, color: DesignTokens.white, tracking: 1.2)); cur = "" }
            inB = true
        } else if ch == "]" {
            if !cur.isEmpty { spans.append(TextSpan(cur, size: 51, color: DesignTokens.mint, tracking: 1.5)); cur = "" }
            inB = false
        } else { cur.append(ch) }
    }
    if !cur.isEmpty {
        spans.append(TextSpan(cur, size: inB ? 51 : 48, color: inB ? DesignTokens.mint : DesignTokens.white, tracking: 1.2))
    }
    return spans
}

func drawSubtitleAt(_ ctx: CGContext, t: Double, yTop: CGFloat = 1498) {
    guard let cue = SUBTITLES.first(where: { t >= $0.start && t < $0.end }) else { return }
    let p = DesignTokens.easeSnap((t - cue.start) / 0.11)
    ctx.saveGState()
    ctx.setAlpha(p)
    drawTextSpans(ctx, spans: parseHighlightedSpans(cue.text), x: WF * 0.5, yTop: yTop + lerp(8, 0, p),
                  align: .center, outlineShadow: true)
    ctx.restoreGState()
}

// MARK: - Preloaded Assets
let seqHost     = FrameSeqReader(name: "host", loop: false)
let seqX1New1   = FrameSeqReader(name: "clip_x1_new1")
let seqX1New2   = FrameSeqReader(name: "clip_x1_new2")
let seqTalkX1   = FrameSeqReader(name: "clip_talk_x1")
let seqMocap    = FrameSeqReader(name: "clip_mocap")
let seqRDLab    = FrameSeqReader(name: "clip_rd_lab")
let seqX1Live   = FrameSeqReader(name: "clip_x1_live")

let imgX1Upper    = loadImage("\(STILLS)/x1_upper.jpg")
let imgX1Upper2   = loadImage("\(STILLS)/x1_upper2.jpg")
let imgX1Lower    = loadImage("\(STILLS)/x1_lower.jpg")
let imgX1Glow     = loadImage("\(STILLS)/x1_glow.jpg")
let imgX1Face     = loadImage("\(STILLS)/x1_face.jpg")
let imgX1Biz      = loadImage("\(STILLS)/x1_biz.jpg")
let imgX1Crowd    = loadImage("\(STILLS)/x1_crowd.jpg")
let imgRDSim      = loadImage("\(STILLS)/k_rd_sim.jpg")
let imgVision     = loadImage("\(STILLS)/k_vision.jpg")
let imgRDLabStill = loadImage("\(STILLS)/rd_lab_still.jpg")
let imgMocapStill = loadImage("\(STILLS)/mocap_still.jpg")
let imgX1NewStill = loadImage("\(STILLS)/x1_new_still.jpg")
let imgTalkStill  = loadImage("\(STILLS)/talk_x1_still.jpg")

// MARK: - 15 Fresh Keynote-Native Scenes

// S01 (0.00–4.30): Studio Hook + Clean Keynote Topic Pill
func renderS01(_ ctx: CGContext, host: CGImage, t: Double) {
    let z = lerp(1.10, 1.15, CGFloat(t / 4.30))
    drawHostStudio(ctx, hostImg: host, zoom: z, bottomScrimAlpha: 0.72)
    if t >= 1.53 {
        let p = DesignTokens.easeStage((t - 1.53) / 0.34)
        drawC3FloatTopic(ctx, thumb: imgX1Face, eyebrow: "XBOT X1 · YEAR-END UPDATE", title: "X1 年底硬核新升级", yTop: 214, progress: p)
    }
    drawSubtitleAt(ctx, t: t, yTop: 1384)
    drawC4BottomIPDock(ctx)
}

// S02 (4.30–9.33): Studio + Minimalist Keynote Accent-Bar Dual Photo Strips
func renderS02(_ ctx: CGContext, host: CGImage, t: Double) {
    let lt = t - 4.30
    let z: CGFloat = t < 7.50 ? 1.12 : 1.16
    drawHostStudio(ctx, hostImg: host, zoom: z, bottomScrimAlpha: 0.86)

    let p1 = DesignTokens.easeStage((t - 6.50) / 0.34)
    if p1 > 0.01 {
        let dy1 = round(lerp(32, 0, p1))
        let r1 = tdRect(48, 970 + dy1, 476, 370)
        withUnifiedAlpha(ctx, alpha: p1) {
            drawBentoMediaCard(ctx, img: imgRDLabStill, rect: r1, radius: DesignTokens.rSM, scrim: .bottom,
                               zoom: lerp(1.03, 1.09, CGFloat(lt / 5.0)), focusY: 0.35)
            // Keynote signature top thin gradient bar
            drawLinearGradientRect(ctx, rect: tdRect(48, 970 + dy1, 476, 6), radius: 3, gradient: DesignTokens.gradAurora, angleDeg: 0)
            drawTextSpans(ctx, spans: [TextSpan("01  R&D LAB", font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.mint, tracking: 2.6)], x: 74, yTop: 1188 + dy1)
            drawTextSpans(ctx, spans: [TextSpan("实验室死磕", font: "PingFangSC-Semibold", size: 40)], x: 74, yTop: 1222 + dy1)
            drawTextSpans(ctx, spans: [TextSpan("本体硬件与具身大脑联调", font: "PingFangSC-Regular", size: 25, color: DesignTokens.silver)], x: 74, yTop: 1280 + dy1)
        }
    }

    let p2 = DesignTokens.easeStage((t - 7.75) / 0.34)
    if p2 > 0.01 {
        let dy2 = round(lerp(32, 0, p2))
        let r2 = tdRect(556, 970 + dy2, 476, 370)
        withUnifiedAlpha(ctx, alpha: p2) {
            drawBentoMediaCard(ctx, img: imgX1Biz, rect: r2, radius: DesignTokens.rSM, scrim: .bottom,
                               zoom: lerp(1.03, 1.09, CGFloat(max(0, t - 7.75) / 2.0)), focusY: 0.50)
            drawLinearGradientRect(ctx, rect: tdRect(556, 970 + dy2, 476, 6), radius: 3, gradient: DesignTokens.gradFlame, angleDeg: 0)
            drawTextSpans(ctx, spans: [TextSpan("02  ON-SITE", font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.coral, tracking: 2.6)], x: 582, yTop: 1188 + dy2)
            drawTextSpans(ctx, spans: [TextSpan("商业现场实测", font: "PingFangSC-Semibold", size: 40)], x: 582, yTop: 1222 + dy2)
            drawTextSpans(ctx, spans: [TextSpan("真实门店场景持续验证", font: "PingFangSC-Regular", size: 25, color: DesignTokens.silver)], x: 582, yTop: 1280 + dy2)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1424)
    drawC4BottomIPDock(ctx)
}

// S03 (9.33–14.73): KEYNOTE SCREENSHOT 3 STYLE — Full-Bleed Cinematic New X1 Video + Floating Aurora Typography (ZERO heavy boxes!)
func renderS03(_ ctx: CGContext, host: CGImage, t: Double, f: Int) {
    let lt = t - 9.33
    let localF = (f - Int(9.33 * FPS)) % 112
    let vidFrame = seqX1New1.frame(at: localF) ?? imgX1NewStill
    // Full-bleed atmospheric X1 real video cleanly vignetted into pure obsidian top & bottom!
    drawFullBleedCinematicStage(ctx, img: vidFrame, yTop: 220, height: 1080, zoom: lerp(1.02, 1.08, CGFloat(lt / 5.4)), focusX: 0.50, focusY: 0.40)

    // Left dark subtle gradient scrim in lower half so Keynote floating text pops with zero box!
    let lowFade = CGGradient(colorsSpace: csRGB, colors: [rgba(0,0,0,0.0), rgba(0,0,0,0.82), rgba(0,0,0,1.0)] as CFArray, locations: [0.0, 0.55, 1.0])!
    ctx.drawLinearGradient(lowFade, start: CGPoint(x: 540, y: tdY(940)), end: CGPoint(x: 540, y: tdY(1440)), options: [.drawsAfterEndLocation])

    drawTextSpans(ctx, spans: [TextSpan("01 // HARDWARE EVOLUTION", font: "HelveticaNeue-Medium", size: 21, color: rgba(255,255,255,0.48), tracking: 3.6)], x: 56, yTop: 174)
    drawCircularPIP(ctx, hostImg: host, progress: DesignTokens.easeSnap(lt / 0.28), cx: 936, cyTop: 280, diameter: 196)

    // Direct homage to Screenshot 3 ("XBOT CUBE" bold+light aurora gradient + crisp thin subtitle + hairline spec!)
    let p = DesignTokens.easeStage(lt / 0.38)
    let dy = round(lerp(28, 0, p))
    withUnifiedAlpha(ctx, alpha: p) {
        drawAuroraGradientSpans(ctx, spans: [
            TextSpan("XBOT ", font: "HelveticaNeue-Bold", size: 84, tracking: 2.0),
            TextSpan("X1", font: "HelveticaNeue-UltraLight", size: 84, tracking: 3.0)
        ], x: 56, yTop: 1068 + dy, align: .left)
        drawTextSpans(ctx, spans: [TextSpan("机器人本体全面升级", font: "PingFangSC-Regular", size: 46, color: DesignTokens.white, tracking: 2.0)], x: 56, yTop: 1172 + dy, outlineShadow: true)

        // Thin Keynote spec separator line (Screenshot 3 style: "20度电池 | 16平方占地面积")
        let pSpec = DesignTokens.easeStage((t - 12.06) / 0.34)
        if pSpec > 0.01 {
            let lineR = tdRect(56, 1252 + dy, 460 * pSpec, 2.0)
            drawLinearGradientRect(ctx, rect: lineR, radius: 1, gradient: DesignTokens.gradAurora, angleDeg: 0)
            drawTextSpans(ctx, spans: [
                TextSpan("360° 腰部旋转电机", font: "PingFangSC-Medium", size: 30, color: DesignTokens.mint, tracking: 1.0),
                TextSpan("   |   ", font: "PingFangSC-Ultralight", size: 28, color: rgba(255,255,255,0.38)),
                TextSpan("带抱闸人形谐波臂", font: "PingFangSC-Medium", size: 30, color: DesignTokens.silver, tracking: 1.0)
            ], x: 56, yTop: 1278 + dy, outlineShadow: true)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1478)
}

// S04 (14.73–21.13): Dual Split Screen — FIXED per User Screenshot 1 (Small 360° Badge in Top-Right Ceiling, ZERO Robot Obstruction!)
func renderS04(_ ctx: CGContext, host: CGImage, t: Double, f: Int) {
    let lt = t - 14.73
    drawObsidianStage(ctx, bgWord: "全域作业", sectionTag: "02 // 360° WAIST MOTOR", bgTexture: imgX1Lower, bgAlpha: 0.20)
    drawC1AutoPill(ctx, primary: "腰部电机", secondary: "360° 全向旋转", xLeft: 48, yTop: 214, progress: DesignTokens.easeSnap(lt / 0.24))

    let pSplit = DesignTokens.easeStage(lt / 0.34)
    let leftSlide  = round(lerp(-48, 0, pSplit))
    let rightSlide = round(lerp(48, 0, pSplit))
    let leftRect  = tdRect(48 + leftSlide, 408, 476, 890)
    let rightRect = tdRect(556 + rightSlide, 408, 476, 890)
    let vidNew2 = seqX1New2.frame(at: f - Int(14.73 * FPS)) ?? imgX1NewStill

    withUnifiedAlpha(ctx, alpha: pSplit) {
        // Host face 100% BRIGHT & UNMASKED
        drawBentoMediaCard(ctx, img: host, rect: leftRect, radius: DesignTokens.rMD, scrim: .none,
                           zoom: 1.08, focusX: 0.43, focusY: 0.41, liveBadge: "唐沐 · 现场拆解", liveIsRed: false)
        // Right split: shift focus slightly left (0.28) so rotating X1 robot is prominently framed in middle-left of right card!
        drawBentoMediaCard(ctx, img: vidNew2, rect: rightRect, radius: DesignTokens.rMD, scrim: .bottomLight,
                           zoom: lerp(1.03, 1.09, CGFloat(lt / 6.4)), focusX: 0.28, focusY: 0.48, liveBadge: "X1 新机实拍", liveIsRed: true)
        drawTextSpans(ctx, spans: [TextSpan("伸手覆盖半径整整大一圈", font: "PingFangSC-Semibold", size: 25, color: DesignTokens.silver)],
                      x: 582 + rightSlide, yTop: 1236)
    }

    // EXACT USER SCREENSHOT 1 FIX: Compact 212px circular 360° badge cleanly docked in UPPER-RIGHT ceiling space!
    // Leaves 100% of the rotating X1 robot completely unobstructed!
    let pMag = DesignTokens.easeStage((lt - 0.50) / 0.36)
    if pMag > 0.01 {
        let sc = lerp(0.55, 1.0, pMag)
        let dia: CGFloat = round(212 * sc)
        let cx: CGFloat = 910, cy: CGFloat = 534
        let outer = tdRect(cx - dia * 0.5, cy - dia * 0.5, dia, dia).integral
        let inner = outer.insetBy(dx: round(5 * sc), dy: round(5 * sc))
        withUnifiedAlpha(ctx, alpha: pMag) {
            ctx.saveGState()
            ctx.addEllipse(in: outer); ctx.clip()
            ctx.drawLinearGradient(DesignTokens.gradAurora, start: CGPoint(x: outer.minX, y: outer.maxY),
                                   end: CGPoint(x: outer.maxX, y: outer.minY), options: [])
            ctx.restoreGState()

            ctx.saveGState()
            ctx.addEllipse(in: inner); ctx.clip()
            let bg = CGGradient(colorsSpace: csRGB, colors: [rgba(20, 38, 56), rgba(6, 11, 18)] as CFArray, locations: [0.0, 1.0])!
            ctx.drawRadialGradient(bg, startCenter: CGPoint(x: inner.midX, y: inner.midY + 24), startRadius: 0,
                                   endCenter: CGPoint(x: inner.midX, y: inner.midY), endRadius: dia * 0.52, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            let deg = Int(round(lerp(180, 360, DesignTokens.easeStage((lt - 0.55) / 0.78))))
            drawTextSpans(ctx, spans: [TextSpan("WAIST MOTOR", font: "HelveticaNeue-Bold", size: 15 * sc, color: DesignTokens.mint, tracking: 1.8)],
                          x: cx, yTop: cy - 64 * sc, align: .center)
            drawTextSpans(ctx, spans: [
                TextSpan("\(deg)", font: "DINCondensed-Bold", size: 74 * sc, color: DesignTokens.white),
                TextSpan("°", font: "PingFangSC-Semibold", size: 38 * sc, color: DesignTokens.gold)
            ], x: cx, yTop: cy - 42 * sc, align: .center)
            drawTextSpans(ctx, spans: [TextSpan("全向旋转", font: "PingFangSC-Medium", size: 19 * sc, color: DesignTokens.silver)],
                          x: cx, yTop: cy + 36 * sc, align: .center)
            ctx.restoreGState()
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1434)
}

// S05 (21.13–25.67): KEYNOTE EDITORIAL CALLOUT PIN ARCHITECTURE (Full-bleed dark hardware visual + hairline pin stems + italic H1/H2/H3!)
func renderS05(_ ctx: CGContext, host: CGImage, t: Double, f: Int) {
    let lt = t - 21.13
    // Full-bleed dark studio industrial X1 arm/torso photo cleanly melted into obsidian!
    drawFullBleedCinematicStage(ctx, img: imgX1Upper, yTop: 340, height: 740, zoom: lerp(1.04, 1.10, CGFloat(lt / 4.5)), focusX: 0.50, focusY: 0.50)

    drawTextSpans(ctx, spans: [TextSpan("03 // HARMONIC ACTUATOR", font: "HelveticaNeue-Medium", size: 20, color: rgba(255,255,255,0.40), tracking: 3.6)], x: 48, yTop: 146)
    drawCircularPIP(ctx, hostImg: host, progress: DesignTokens.easeSnap(lt / 0.28), cx: 936, cyTop: 266, diameter: 196)

    // Keynote Centered/Left Aurora Header (Screenshot 2 typography aesthetic)
    let pH = DesignTokens.easeStage(lt / 0.34)
    withUnifiedAlpha(ctx, alpha: pH) {
        drawAuroraGradientSpans(ctx, spans: [TextSpan("带抱闸 · 人形谐波臂", font: "PingFangSC-Semibold", size: 62, tracking: 2.0)], x: 48, yTop: 210, align: .left)
        drawTextSpans(ctx, spans: [TextSpan("从工业级传动到底层安全兜底，双臂全面换代", font: "PingFangSC-Regular", size: 28, color: DesignTokens.silver)], x: 48, yTop: 292)
    }

    // 3 Keynote Vertical Pin-Stem Callouts rising from the dark space below the hardware image (Screenshot 2 Pin Style!)
    let pins: [(Double, CGFloat, String, String, String, CGColor)] = [
        (0.25, 190, "H1", "人形谐波臂", "高刚性·柔顺拟人", DesignTokens.mint),
        (0.85, 540, "H2", "机械抱闸",   "断电瞬时物理锁止", DesignTokens.gold),
        (1.60, 890, "H3", "稳态作业",   "抗冲击·零下坠",   DesignTokens.cobalt)
    ]
    for pin in pins {
        let pp = DesignTokens.easeStage((lt - pin.0) / 0.42)
        if pp <= 0.01 { continue }
        withUnifiedAlpha(ctx, alpha: pp) {
            let x = pin.1
            // Vertical hairline stem from image hardware zone down to callout block
            let stemTopY: CGFloat = 930
            let stemBotY: CGFloat = 1110
            let curBot = lerp(stemTopY, stemBotY, pp)
            ctx.saveGState()
            ctx.setStrokeColor(rgba(255, 255, 255, 0.36)); ctx.setLineWidth(1.6)
            ctx.move(to: CGPoint(x: x, y: tdY(stemTopY)))
            ctx.addLine(to: CGPoint(x: x, y: tdY(curBot)))
            ctx.strokePath()
            // Glowing anchor dot on hardware
            ctx.setFillColor(rgba(57, 255, 176, 0.26)); ctx.fillEllipse(in: tdRect(x - 16, stemTopY - 16, 32, 32))
            ctx.setFillColor(pin.5); ctx.fillEllipse(in: tdRect(x - 7, stemTopY - 7, 14, 14))
            ctx.restoreGState()

            // Keynote italic index + crisp title + subtext
            drawTextSpans(ctx, spans: [TextSpan(pin.2, font: "HelveticaNeue-LightItalic", size: 58, color: pin.5)], x: x, yTop: 1126, align: .center)
            drawTextSpans(ctx, spans: [TextSpan(pin.3, font: "PingFangSC-Semibold", size: 34, color: DesignTokens.white)], x: x, yTop: 1202, align: .center)
            drawTextSpans(ctx, spans: [TextSpan(pin.4, font: "PingFangSC-Regular", size: 24, color: DesignTokens.silver)], x: x, yTop: 1252, align: .center)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1478)
}

// S06 (25.67–32.30): Host Studio + Clean Keynote Horizontal Status Strips (Light, Editorial, Zero Heavy Boxes)
func renderS06(_ ctx: CGContext, host: CGImage, t: Double) {
    let z: CGFloat = t < 29.90 ? 1.12 : 1.17
    drawHostStudio(ctx, hostImg: host, zoom: z, bottomScrimAlpha: 0.84)

    let p1 = DesignTokens.easeStage((t - 27.00) / 0.34)
    if p1 > 0.01 {
        let dy1 = round(lerp(24, 0, p1))
        let r1 = tdRect(72, 1118 + dy1, 936, 92).integral
        withUnifiedAlpha(ctx, alpha: p1) {
            ctx.addPath(roundedPath(r1, radius: DesignTokens.rSM))
            ctx.setFillColor(rgba(10, 26, 26, 0.90)); ctx.fillPath()
            drawGlassBorder(ctx, rect: r1, radius: DesignTokens.rSM, stroke: rgba(57, 255, 176, 0.50), lineWidth: 1.5)
            // Left vertical accent bar
            drawLinearGradientRect(ctx, rect: tdRect(72, 1118 + dy1, 8, 92), radius: 4, gradient: DesignTokens.gradAurora, angleDeg: 180)
            drawCenteredInBox(ctx, spans: [
                TextSpan("✓  X1 带抱闸", font: "PingFangSC-Semibold", size: 32, color: DesignTokens.mint),
                TextSpan("   ｜   突然断电依然稳稳托住，零下坠", font: "PingFangSC-Medium", size: 29, color: DesignTokens.white)
            ], boxRect: r1, x: 108, align: .left)
        }
    }

    let p2 = DesignTokens.easeStage((t - 30.50) / 0.34)
    if p2 > 0.01 {
        let dy2 = round(lerp(24, 0, p2))
        let r2 = tdRect(72, 1232 + dy2, 936, 92).integral
        withUnifiedAlpha(ctx, alpha: p2) {
            ctx.addPath(roundedPath(r2, radius: DesignTokens.rSM))
            ctx.setFillColor(rgba(36, 12, 16, 0.90)); ctx.fillPath()
            drawGlassBorder(ctx, rect: r2, radius: DesignTokens.rSM, stroke: rgba(244, 108, 84, 0.55), lineWidth: 1.5)
            drawLinearGradientRect(ctx, rect: tdRect(72, 1232 + dy2, 8, 92), radius: 4, gradient: DesignTokens.gradFlame, angleDeg: 180)
            drawCenteredInBox(ctx, spans: [
                TextSpan("×  传统无抱闸", font: "PingFangSC-Semibold", size: 32, color: DesignTokens.coral),
                TextSpan("   ｜   断电整臂砸落，损毁设备与桌面", font: "PingFangSC-Medium", size: 29, color: rgba(255, 224, 218))
            ], boxRect: r2, x: 108, align: .left)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1416)
    drawC4BottomIPDock(ctx)
}

// S07 (32.30–37.73): KEYNOTE VERTICAL GRADIENT PILLARS (Homage to 洛可可 Slide 32 & 影智科技 Slide 09!)
func renderS07(_ ctx: CGContext, host: CGImage, t: Double, f: Int) {
    let lt = t - 32.30
    drawObsidianStage(ctx, bgWord: "安全底线", sectionTag: "04 // FAIL-SAFE ARCHITECTURE", bgTexture: imgX1Glow, bgAlpha: 0.17)
    drawCircularPIP(ctx, hostImg: host, progress: 1.0, cx: 932, cyTop: 268, diameter: 196)

    drawTextSpans(ctx, spans: [TextSpan("FAIL-SAFE HARDWARE", font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.mint, tracking: 3.0)], x: 48, yTop: 204)
    drawAuroraGradientSpans(ctx, spans: [TextSpan("商业级安全性对比", font: "PingFangSC-Semibold", size: 52)], x: 48, yTop: 242, align: .left)

    let p = DesignTokens.easeStage(lt / 0.36)
    let dy = round(lerp(30, 0, p))
    withUnifiedAlpha(ctx, alpha: p) {
        // Left Vertical Gradient Pillar: Risk (Keynote Coral -> Deep Crimson)
        let rL = tdRect(48, 412 + dy, 472, 520).integral
        drawLinearGradientRect(ctx, rect: rL, radius: DesignTokens.rMD, gradient: DesignTokens.gradPillarRisk, angleDeg: 180)
        drawGlassBorder(ctx, rect: rL, radius: DesignTokens.rMD, stroke: rgba(255, 140, 120, 0.35), lineWidth: 1.4)
        drawTextSpans(ctx, spans: [TextSpan("无抱闸方案", font: "PingFangSC-Regular", size: 28, color: rgba(255,255,255,0.85))], x: 284, yTop: 454 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("失控砸落", font: "PingFangSC-Semibold", size: 60, color: DesignTokens.white)], x: 284, yTop: 500 + dy, align: .center)
        ctx.setFillColor(rgba(255,255,255,0.26)); ctx.fill(tdRect(114, 594 + dy, 340, 1.5))
        drawTextSpans(ctx, spans: [TextSpan("突然断电整臂下坠", font: "PingFangSC-Medium", size: 28, color: rgba(255,230,224))], x: 284, yTop: 632 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("极易砸坏周边设备", font: "PingFangSC-Medium", size: 28, color: rgba(255,230,224))], x: 284, yTop: 704 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("砸毁吧台与桌面", font: "PingFangSC-Medium", size: 28, color: rgba(255,230,224))], x: 284, yTop: 776 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("商业现场隐患大", font: "PingFangSC-Regular", size: 25, color: rgba(255,190,180))], x: 284, yTop: 848 + dy, align: .center)

        // Right Vertical Gradient Pillar: X1 Brake (Keynote Aurora Mint -> Cobalt Blue)
        let rR = tdRect(560, 412 + dy, 472, 520).integral
        drawLinearGradientRect(ctx, rect: rR, radius: DesignTokens.rMD, gradient: DesignTokens.gradPillarSafe, angleDeg: 180)
        drawGlassBorder(ctx, rect: rR, radius: DesignTokens.rMD, stroke: rgba(57, 255, 176, 0.55), lineWidth: 1.8)
        drawTextSpans(ctx, spans: [TextSpan("XBOT X1 升级", font: "HelveticaNeue-Bold", size: 26, color: DesignTokens.gold, tracking: 1.4)], x: 796, yTop: 454 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("稳稳托住", font: "PingFangSC-Semibold", size: 60, color: DesignTokens.white)], x: 796, yTop: 500 + dy, align: .center)
        ctx.setFillColor(rgba(255,255,255,0.34)); ctx.fill(tdRect(626, 594 + dy, 340, 1.5))
        drawTextSpans(ctx, spans: [TextSpan("断电瞬时机械抱闸", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.white)], x: 796, yTop: 632 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("零下坠保护设备", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.white)], x: 796, yTop: 704 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("安全守护桌面与人", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.white)], x: 796, yTop: 776 + dy, align: .center)
        drawTextSpans(ctx, spans: [TextSpan("工业级商业交付标准", font: "PingFangSC-Semibold", size: 26, color: DesignTokens.gold)], x: 796, yTop: 848 + dy, align: .center)
    }

    // Bottom sleek panoramic live steady-arm clip
    let pBot = DesignTokens.easeStage((lt - 0.18) / 0.34)
    let bdy = round(lerp(22, 0, pBot))
    let vidSteady = seqX1New2.frame(at: 210 + (f - Int(32.30 * FPS))) ?? imgX1NewStill
    withUnifiedAlpha(ctx, alpha: pBot) {
        drawBentoMediaCard(ctx, img: vidSteady, rect: tdRect(48, 962 + bdy, 984, 396), radius: DesignTokens.rMD, scrim: .bottom,
                           zoom: lerp(1.02, 1.07, CGFloat(lt / 5.4)), focusY: 0.40, liveBadge: "SAFE TEST · 实验室稳态验证", liveIsRed: false)
    }

    drawSubtitleAt(ctx, t: t, yTop: 1478)
}

// S08 (37.73–41.40): KEYNOTE SCREENSHOT 2 HOMAGE — Geometric Rising Faceted Mountains ("跨越四阶，死磕具身智能")!
func renderS08(_ ctx: CGContext, t: Double) {
    let lt = t - 37.73
    drawObsidianStage(ctx, radialGlow: true, bgWord: nil, sectionTag: "05 // EMBODIED AI BREAKTHROUGH")

    let pHead = DesignTokens.easeStage(lt / 0.36)
    withUnifiedAlpha(ctx, alpha: pHead) {
        drawAuroraGradientSpans(ctx, spans: [TextSpan("死磕 · 具身智能", font: "PingFangSC-Semibold", size: 78, tracking: 3.0)],
                                x: WF * 0.5, yTop: 268, align: .center, revealProgress: DesignTokens.easeStage(lt / 0.45))
        drawTextSpans(ctx, spans: [TextSpan("从硬件本体到软件大脑，每一阶跃迁都面向真实落地", font: "PingFangSC-Regular", size: 30, color: DesignTokens.silver, tracking: 0.8)],
                      x: WF * 0.5, yTop: 376, align: .center)
    }

    // 4 Rising Faceted Keynote Geometric Mountains (EXACT aesthetic of User Screenshot 2: Mint -> Cyan -> Electric Blue!)
    let baseYTop: CGFloat = 1344
    struct PeakSpec {
        let code: String; let title: String; let sub: String
        let apexX: CGFloat; let maxH: CGFloat; let halfW: CGFloat
        let colL: CGColor; let colR: CGColor; let snow: CGColor; let delay: Double
    }
    let peaks: [PeakSpec] = [
        PeakSpec(code: "S1", title: "本体升级", sub: "360°腰+抱闸臂", apexX: 174, maxH: 255, halfW: 165,
                 colL: rgba(34, 214, 186), colR: rgba(15, 108, 96), snow: rgba(204, 250, 240), delay: 0.06),
        PeakSpec(code: "S2", title: "通用抓取", sub: "语音识别位姿",   apexX: 418, maxH: 375, halfW: 185,
                 colL: rgba(24, 198, 214), colR: rgba(12, 98, 122), snow: rgba(206, 246, 255), delay: 0.16),
        PeakSpec(code: "S3", title: "示教学习", sub: "零代码带徒弟",   apexX: 662, maxH: 505, halfW: 205,
                 colL: rgba(18, 168, 232), colR: rgba(12, 86, 138), snow: rgba(212, 242, 255), delay: 0.28),
        PeakSpec(code: "S4", title: "商业落地", sub: "真实场景闭环",   apexX: 906, maxH: 645, halfW: 225,
                 colL: rgba(12, 136, 248), colR: rgba(12, 68, 136), snow: rgba(220, 242, 255), delay: 0.40)
    ]

    for pk in peaks {
        let mp = DesignTokens.easeStage((lt - pk.delay) / 0.56)
        if mp <= 0.01 { continue }
        let curH = max(12, pk.maxH * mp)
        let apexYTop = baseYTop - curH

        drawKeynoteMountain(ctx, apexX: pk.apexX, baseYTop: baseYTop, peakH: curH, halfW: pk.halfW,
                            leftColor: pk.colL, rightColor: pk.colR, snowColor: pk.snow)

        // Vertical Keynote pin stem rising from snow peak to label block!
        let labelYTop: CGFloat = 532 + (pk.code == "S1" ? 96 : (pk.code == "S2" ? 64 : (pk.code == "S3" ? 32 : 0)))
        withUnifiedAlpha(ctx, alpha: mp) {
            ctx.saveGState()
            ctx.setStrokeColor(rgba(255, 255, 255, 0.34)); ctx.setLineWidth(1.5)
            ctx.move(to: CGPoint(x: pk.apexX, y: tdY(apexYTop - 22)))
            ctx.addLine(to: CGPoint(x: pk.apexX, y: tdY(labelYTop + 148)))
            ctx.strokePath()
            ctx.setFillColor(pk.colL)
            ctx.fillEllipse(in: tdRect(pk.apexX - 7, apexYTop - 29, 14, 14))
            ctx.restoreGState()

            drawTextSpans(ctx, spans: [TextSpan(pk.code, font: "HelveticaNeue-LightItalic", size: 54, color: pk.colL)], x: pk.apexX, yTop: labelYTop, align: .center)
            drawTextSpans(ctx, spans: [TextSpan(pk.title, font: "PingFangSC-Semibold", size: 32, color: DesignTokens.white)], x: pk.apexX, yTop: labelYTop + 66, align: .center)
            drawTextSpans(ctx, spans: [TextSpan(pk.sub, font: "PingFangSC-Regular", size: 22, color: DesignTokens.silver)], x: pk.apexX, yTop: labelYTop + 110, align: .center)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1486)
}

// S09 (41.40–46.93): KEYNOTE 3-CIRCLE ARCHITECTURE DIAGRAM (Homage to 影智科技 Slide 08 一脑多形 & 洛可可 Slide 14!)
func renderS09(_ ctx: CGContext, host: CGImage, t: Double, f: Int) {
    let lt = t - 41.40
    drawObsidianStage(ctx, bgWord: nil, sectionTag: "06 // SOFTWARE ARCHITECTURE", bgTexture: imgRDSim, bgAlpha: 0.14)
    drawCircularPIP(ctx, hostImg: host, progress: DesignTokens.easeSnap(lt / 0.28), cx: 932, cyTop: 266, diameter: 196)

    drawTextSpans(ctx, spans: [TextSpan("CORE CAPABILITIES · READY", font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.mint, tracking: 3.0)], x: 48, yTop: 204)
    drawAuroraGradientSpans(ctx, spans: [TextSpan("软件大脑 · 两大能力已打通", font: "PingFangSC-Semibold", size: 48)], x: 48, yTop: 242, align: .left)

    // Top Half: Sleek voice interaction live clip with X1
    let pVid = DesignTokens.easeStage(lt / 0.34)
    let vidTalk = seqTalkX1.frame(at: f - Int(41.40 * FPS)) ?? imgTalkStill
    withUnifiedAlpha(ctx, alpha: pVid) {
        drawBentoMediaCard(ctx, img: vidTalk, rect: tdRect(48, 392, 984, 496), radius: DesignTokens.rMD, scrim: .bottom,
                           zoom: lerp(1.02, 1.07, CGFloat(lt / 5.5)), focusY: 0.44, liveBadge: "LIVE · 唐沐与 X1 语音交互", liveIsRed: true)
        drawTextSpans(ctx, spans: [TextSpan("已开发完成 · 语音指令抓取 + 人带一遍学动作", font: "PingFangSC-Semibold", size: 30, color: DesignTokens.white)], x: 80, yTop: 822)
    }

    // Bottom Half: Keynote Slide 08 Iconic 3 Glowing Color-Coded Circles with Dashed Orbital Connectors!
    let cy: CGFloat = 1134
    let rCirc: CGFloat = 126
    let circles: [(Double, CGFloat, String, String, String, CGColor)] = [
        (0.15, 206, "语音交互", "通用抓取", "听懂指令直达目标", DesignTokens.redHot),
        (0.65, 540, "示教学习", "动作复刻", "人带一遍零代码学", DesignTokens.amber),
        (1.25, 874, "X1 本体", "具身闭环", "全流程自主执行",   DesignTokens.emerald)
    ]

    // Connecting glowing arrows between circles
    let pConn = DesignTokens.easeStage((lt - 0.80) / 0.45)
    if pConn > 0.01 {
        ctx.saveGState()
        ctx.setAlpha(pConn * 0.72)
        ctx.setStrokeColor(DesignTokens.mint); ctx.setLineWidth(2.6)
        ctx.setLineDash(phase: 0, lengths: [8, 6])
        for xPair in [(342.0, 404.0), (676.0, 738.0)] {
            ctx.move(to: CGPoint(x: CGFloat(xPair.0), y: tdY(cy)))
            ctx.addLine(to: CGPoint(x: CGFloat(xPair.1), y: tdY(cy)))
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    for c in circles {
        let cp = DesignTokens.easeStage((lt - c.0) / 0.40)
        if cp <= 0.01 { continue }
        let sc = lerp(0.70, 1.0, cp)
        let rr = rCirc * sc
        withUnifiedAlpha(ctx, alpha: cp) {
            // Outer thin dashed orbit ring (Keynote Slide 08 signature!)
            ctx.saveGState()
            ctx.setStrokeColor(rgba(255, 255, 255, 0.28)); ctx.setLineWidth(1.6)
            ctx.setLineDash(phase: 0, lengths: [6, 6])
            ctx.strokeEllipse(in: tdRect(c.1 - rr - 14, cy - rr - 14, (rr + 14) * 2, (rr + 14) * 2))
            ctx.restoreGState()

            // Solid vibrant Keynote circle
            ctx.setFillColor(c.5)
            ctx.fillEllipse(in: tdRect(c.1 - rr, cy - rr, rr * 2, rr * 2))

            drawTextSpans(ctx, spans: [TextSpan(c.2, font: "PingFangSC-Semibold", size: 38 * sc, color: DesignTokens.white)], x: c.1, yTop: cy - 46 * sc, align: .center)
            drawTextSpans(ctx, spans: [TextSpan("“\(c.3)”", font: "PingFangSC-Medium", size: 25 * sc, color: rgba(255,255,255,0.92))], x: c.1, yTop: cy + 8 * sc, align: .center)
            drawTextSpans(ctx, spans: [TextSpan(c.4, font: "PingFangSC-Regular", size: 23, color: DesignTokens.silver)], x: c.1, yTop: cy + rCirc + 30, align: .center)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1482)
}

// S10 (46.93–51.00): Clean Studio Breathing Beat ("完全不一样")
func renderS10(_ ctx: CGContext, host: CGImage, t: Double) {
    let lt = t - 46.93
    drawHostStudio(ctx, hostImg: host, zoom: lerp(1.14, 1.20, CGFloat(lt / 4.07)), bottomScrimAlpha: 0.72)
    drawSubtitleAt(ctx, t: t, yTop: 1384)
    drawC4BottomIPDock(ctx)
}

// S11 (51.00–58.27): KEYNOTE SLIDE 12 COMPARISON MATRIX + GRADIENT PIPELINE BAR ("写死程序 → 通用抓取")
func renderS11(_ ctx: CGContext, host: CGImage, t: Double) {
    let lt = t - 51.00
    drawObsidianStage(ctx, bgWord: nil, sectionTag: "07 // PARADIGM SHIFT", bgTexture: imgRDSim, bgAlpha: 0.16)
    drawCircularPIP(ctx, hostImg: host, progress: 1.0, cx: 932, cyTop: 266, diameter: 196)

    drawTextSpans(ctx, spans: [TextSpan("FROM HARDCODED TO EMBODIED", font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.mint, tracking: 2.8)], x: 48, yTop: 204)
    drawAuroraGradientSpans(ctx, spans: [TextSpan("告别写死 · 走向通用抓取", font: "PingFangSC-Semibold", size: 50)], x: 48, yTop: 242, align: .left)

    // Keynote Slide 12 Clean Editorial Matrix Card (Zero bulky imagery, crystal-clear -> transformation rows!)
    let pCard = DesignTokens.easeStage(lt / 0.36)
    let dy = round(lerp(28, 0, pCard))
    let tableR = tdRect(48, 412 + dy, 984, 706).integral
    withUnifiedAlpha(ctx, alpha: pCard) {
        ctx.addPath(roundedPath(tableR, radius: DesignTokens.rMD))
        ctx.setFillColor(rgba(16, 20, 29, 0.90)); ctx.fillPath()
        drawGlassBorder(ctx, rect: tableR, radius: DesignTokens.rMD)

        // Column headers
        drawTextSpans(ctx, spans: [TextSpan("传统自动化（写死程序）", font: "PingFangSC-Medium", size: 28, color: DesignTokens.muted)], x: 92, yTop: 458 + dy)
        drawTextSpans(ctx, spans: [TextSpan("X1 具身通用抓取", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.mint)], x: 988, yTop: 458 + dy, align: .right)
        ctx.setFillColor(rgba(255, 255, 255, 0.14)); ctx.fill(tdRect(84, 514 + dy, 912, 1.5))

        let rows: [(Double, String, String)] = [
            (0.20, "换个物品重调坐标", "语音一句话直接下令"),
            (1.60, "每次变动都要改代码", "零改代码即时泛化"),
            (3.10, "位置固定写死轨迹",   "视觉自动识别判断位姿"),
            (4.60, "场景受限僵硬执行",   "自主规划伸手精准抓取")
        ]
        for (idx, row) in rows.enumerated() {
            let rp = DesignTokens.easeStage((lt - row.0) / 0.42)
            let ry: CGFloat = 556 + CGFloat(idx) * 134 + dy
            let active = (lt >= row.0)
            ctx.saveGState(); ctx.setAlpha(active ? max(0.35, rp) : 0.25)
            // Subtle highlight band on latest active row
            if active && (idx == rows.count - 1 || lt < rows[idx + 1].0) {
                let bandR = tdRect(72, ry - 18, 936, 94).integral
                ctx.addPath(roundedPath(bandR, radius: 14))
                ctx.setFillColor(rgba(57, 255, 176, 0.11)); ctx.fillPath()
            }
            drawTextSpans(ctx, spans: [TextSpan(row.1, font: "PingFangSC-Regular", size: 30, color: DesignTokens.silver)], x: 92, yTop: ry + 8)
            drawTextSpans(ctx, spans: [TextSpan("→", font: "HelveticaNeue-Bold", size: 34, color: DesignTokens.amber)], x: 540, yTop: ry + 4, align: .center)
            drawTextSpans(ctx, spans: [TextSpan(row.2, font: "PingFangSC-Semibold", size: 32, color: active ? DesignTokens.mint : DesignTokens.white)], x: 988, yTop: ry + 6, align: .right)
            if idx < rows.count - 1 {
                ctx.setFillColor(rgba(255, 255, 255, 0.08)); ctx.fill(tdRect(84, ry + 88, 912, 1.0))
            }
            ctx.restoreGState()
        }
    }

    // Keynote Slide 11 Signature Horizontal Coral-to-Cobalt Gradient Pipeline Bar at bottom!
    let pPipe = DesignTokens.easeStage((lt - 0.50) / 0.45)
    if pPipe > 0.01 {
        let pipeR = tdRect(48, 1172, 984, 86).integral
        withUnifiedAlpha(ctx, alpha: pPipe) {
            drawLinearGradientRect(ctx, rect: pipeR, radius: DesignTokens.rSM, gradient: DesignTokens.gradPipe, angleDeg: 0)
            drawGlassBorder(ctx, rect: pipeR, radius: DesignTokens.rSM, stroke: rgba(255,255,255,0.28), lineWidth: 1.2, topHighlight: true)
            drawCenteredInBox(ctx, spans: [
                TextSpan("语音指令", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.white),
                TextSpan("   →   ", font: "HelveticaNeue-Bold", size: 28, color: rgba(255,255,255,0.68)),
                TextSpan("视觉感知", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.white),
                TextSpan("   →   ", font: "HelveticaNeue-Bold", size: 28, color: rgba(255,255,255,0.68)),
                TextSpan("位姿判断", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.white),
                TextSpan("   →   ", font: "HelveticaNeue-Bold", size: 28, color: rgba(255,255,255,0.68)),
                TextSpan("自主抓取", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.gold)
            ], boxRect: pipeR, x: WF * 0.5, align: .center)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1476)
}

// S12 (58.27–64.00): KEYNOTE CONCENTRIC ORBITAL FLYWHEEL + 3-PANEL VISUAL STRIP (Homage to 影智科技 Slide 36 & Slide 10!)
func renderS12(_ ctx: CGContext, host: CGImage, t: Double) {
    let lt = t - 58.27
    drawObsidianStage(ctx, bgWord: nil, sectionTag: "08 // GENERAL GRASPING LOOP", bgTexture: imgVision, bgAlpha: 0.14)
    drawCircularPIP(ctx, hostImg: host, progress: 1.0, cx: 932, cyTop: 266, diameter: 196)

    drawTextSpans(ctx, spans: [TextSpan("GENERAL GRASPING · CLOSED LOOP", font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.mint, tracking: 2.8)], x: 48, yTop: 204)
    drawAuroraGradientSpans(ctx, spans: [TextSpan("通用抓取 · 三步自主闭环", font: "PingFangSC-Semibold", size: 50)], x: 48, yTop: 242, align: .left)

    let activeIdx: Int = (t < 60.33) ? 0 : ((t < 62.40) ? 1 : 2)

    // Upper Half: Keynote Slide 36 Concentric Orbital Flywheel Diagram!
    let cx: CGFloat = 540, cy: CGFloat = 656
    let centerCG = CGPoint(x: cx, y: tdY(cy))
    ctx.saveGState()
    // Outer soft dashed orbit ring
    ctx.setStrokeColor(rgba(255, 255, 255, 0.16)); ctx.setLineWidth(2.0)
    ctx.setLineDash(phase: 0, lengths: [8, 8])
    ctx.strokeEllipse(in: tdRect(cx - 216, cy - 216, 432, 432))
    ctx.setLineDash(phase: 0, lengths: [])

    // Sweeping active aurora arc rotating with stage progress
    let sweepEnd = .pi * 0.5 - (.pi * 2.0 * min(1.0, lt / 5.2))
    ctx.setStrokeColor(DesignTokens.mint); ctx.setLineWidth(4.5); ctx.setLineCap(.round)
    ctx.addArc(center: centerCG, radius: 216, startAngle: .pi * 0.5, endAngle: CGFloat(sweepEnd), clockwise: true)
    ctx.strokePath()

    // Glowing Center Core Circle ("X1 VLA 具身闭环")
    let coreR = tdRect(cx - 122, cy - 122, 244, 244)
    ctx.addEllipse(in: coreR)
    ctx.setFillColor(rgba(14, 28, 42, 0.96)); ctx.fillPath()
    ctx.setStrokeColor(rgba(57, 255, 176, 0.55)); ctx.setLineWidth(2.5)
    ctx.strokeEllipse(in: coreR)
    ctx.restoreGState()

    drawTextSpans(ctx, spans: [TextSpan("X1 VLA", font: "HelveticaNeue-Bold", size: 32, color: DesignTokens.mint, tracking: 2.0)], x: cx, yTop: cy - 42, align: .center)
    drawTextSpans(ctx, spans: [TextSpan("实时自主决策", font: "PingFangSC-Semibold", size: 28, color: DesignTokens.white)], x: cx, yTop: cy + 4, align: .center)

    // 3 Orbiting Stage Nodes (Top, Left-Bottom, Right-Bottom)
    let stageNodes: [(Int, CGFloat, CGFloat, String, String)] = [
        (0, 224, 506, "01 · 语音指令", "临时说一句抓什么"),
        (1, 856, 506, "02 · 视觉位姿", "自动识别与空间定位"),
        (2, 540, 916, "03 · 伸手抓取", "双臂自主避障抓取")
    ]
    for sn in stageNodes {
        let isAct = (sn.0 == activeIdx)
        let pillR = tdRect(sn.1 - 160, sn.2 - 44, 320, 88).integral
        ctx.saveGState(); ctx.setAlpha(isAct ? 1.0 : 0.46)
        if isAct {
            drawLinearGradientRect(ctx, rect: pillR, radius: DesignTokens.rSM, gradient: sn.0 == 2 ? DesignTokens.gradFlame : DesignTokens.gradPillarSafe, angleDeg: 0)
            drawGlassBorder(ctx, rect: pillR, radius: DesignTokens.rSM, stroke: rgba(255,255,255,0.45), lineWidth: 1.6)
        } else {
            ctx.addPath(roundedPath(pillR, radius: DesignTokens.rSM))
            ctx.setFillColor(rgba(16, 22, 32, 0.90)); ctx.fillPath()
            drawGlassBorder(ctx, rect: pillR, radius: DesignTokens.rSM)
        }
        drawTextSpans(ctx, spans: [TextSpan(sn.3, font: "PingFangSC-Semibold", size: 28, color: isAct ? DesignTokens.white : DesignTokens.mint)], x: sn.1, yTop: sn.2 - 32, align: .center)
        drawTextSpans(ctx, spans: [TextSpan(sn.4, font: "PingFangSC-Regular", size: 22, color: isAct ? rgba(255,255,255,0.92) : DesignTokens.silver)], x: sn.1, yTop: sn.2 + 6, align: .center)
        ctx.restoreGState()
    }

    // Lower Half: Keynote Slide 10 3-Column Visual Perception Strip (each column illuminates when active!)
    let panels: [(Int, CGImage, String, String)] = [
        (0, imgTalkStill,  "01 语音输入", "自然语言即指令"),
        (1, imgVision,     "02 视觉分割", "实时位姿估计"),
        (2, imgX1NewStill, "03 双臂执行", "自适应精准抓取")
    ]
    for pn in panels {
        let isAct = (pn.0 == activeIdx)
        let x = 48 + CGFloat(pn.0) * 336
        let r = tdRect(x, 1020, 312, 332)
        ctx.saveGState(); ctx.setAlpha(isAct ? 1.0 : 0.44)
        drawBentoMediaCard(ctx, img: pn.1, rect: r, radius: DesignTokens.rSM, scrim: .bottom, zoom: isAct ? 1.08 : 1.02, focusY: 0.42)
        if isAct {
            drawLinearGradientRect(ctx, rect: tdRect(x, 1020, 312, 6), radius: 3, gradient: DesignTokens.gradAurora, angleDeg: 0)
            drawGlassBorder(ctx, rect: r, radius: DesignTokens.rSM, stroke: DesignTokens.mint, lineWidth: 2.2, topHighlight: false)
        }
        drawTextSpans(ctx, spans: [TextSpan(pn.2, font: "PingFangSC-Semibold", size: 28, color: isAct ? DesignTokens.mint : DesignTokens.white)], x: x + 20, yTop: 1266)
        drawTextSpans(ctx, spans: [TextSpan(pn.3, font: "PingFangSC-Regular", size: 22, color: DesignTokens.silver)], x: x + 20, yTop: 1306)
        ctx.restoreGState()
    }

    drawSubtitleAt(ctx, t: t, yTop: 1478)
}

// S13 (64.00–71.03): KEYNOTE SLIDE 13 TEACHING PARADIGM (Full-Width Borderless Live Mirroring + Clean Hairline Spec + Mentorship Strip)
func renderS13(_ ctx: CGContext, host: CGImage, t: Double, f: Int) {
    let lt = t - 64.00
    drawObsidianStage(ctx, bgWord: nil, sectionTag: "09 // IMITATION LEARNING", bgTexture: imgRDSim, bgAlpha: 0.14)
    drawCircularPIP(ctx, hostImg: host, progress: 1.0, cx: 932, cyTop: 266, diameter: 196)

    drawTextSpans(ctx, spans: [TextSpan("ZERO-CODE TEACHING", font: "HelveticaNeue-Bold", size: 22, color: DesignTokens.mint, tracking: 3.0)], x: 48, yTop: 204)
    drawAuroraGradientSpans(ctx, spans: [TextSpan("示教学习 · 人带一遍就会", font: "PingFangSC-Semibold", size: 50)], x: 48, yTop: 242, align: .left)

    let fMocap = seqMocap.frame(at: f - Int(64.00 * FPS)) ?? imgMocapStill
    let fLab   = seqRDLab.frame(at: f - Int(64.00 * FPS)) ?? imgRDLabStill
    let p1 = DesignTokens.easeStage(lt / 0.34)
    let p2 = DesignTokens.easeStage((lt - 0.18) / 0.34)

    // Top Full-Width Cinematic Strip (Human Barista + XBOT Mirroring) — minimal hairline accent, clean editorial text below!
    withUnifiedAlpha(ctx, alpha: p1) {
        let r1 = tdRect(48, 392, 984, 360)
        drawBentoMediaCard(ctx, img: fMocap, rect: r1, radius: DesignTokens.rSM, scrim: .bottom, zoom: lerp(1.01, 1.05, CGFloat(lt / 7.0)), focusY: 0.48, liveBadge: "MOTION MIRROR · 动作实时复刻", liveIsRed: true)
        drawTextSpans(ctx, spans: [
            TextSpan("01  ", font: "HelveticaNeue-LightItalic", size: 38, color: DesignTokens.mint),
            TextSpan("人带一遍 · 动作轨迹完整复刻", font: "PingFangSC-Semibold", size: 36, color: DesignTokens.white)
        ], x: 76, yTop: 688)
    }

    // Bottom Full-Width Strip (Tang Mu & Engineers in R&D Lab)
    withUnifiedAlpha(ctx, alpha: p2) {
        let r2 = tdRect(48, 782, 984, 386)
        drawBentoMediaCard(ctx, img: fLab, rect: r2, radius: DesignTokens.rSM, scrim: .bottom, zoom: lerp(1.01, 1.05, CGFloat(lt / 7.0)), focusY: 0.365, liveBadge: "R&D LAB · 零代码现场示教")
        drawTextSpans(ctx, spans: [
            TextSpan("02  ", font: "HelveticaNeue-LightItalic", size: 38, color: DesignTokens.gold),
            TextSpan("不用敲代码 · 分钟级习得新技能", font: "PingFangSC-Semibold", size: 36, color: DesignTokens.white)
        ], x: 76, yTop: 1104)
    }

    // Bottom Keynote Coral-to-Cobalt Mentorship Quote Strip
    let p3 = DesignTokens.easeStage((t - 69.33) / 0.34)
    if p3 > 0.01 {
        let r3 = tdRect(48, 1212 + round(lerp(20, 0, p3)), 984, 114).integral
        withUnifiedAlpha(ctx, alpha: p3) {
            drawLinearGradientRect(ctx, rect: r3, radius: DesignTokens.rSM, gradient: DesignTokens.gradFlame, angleDeg: 0)
            drawGlassBorder(ctx, rect: r3, radius: DesignTokens.rSM, stroke: rgba(255, 255, 255, 0.30), lineWidth: 1.5)
            drawCenteredInBox(ctx, spans: [
                TextSpan("MENTORSHIP  ·  ", font: "HelveticaNeue-Bold", size: 26, color: DesignTokens.gold, tracking: 2.0),
                TextSpan("就像物理世界里带徒弟一样", font: "PingFangSC-Semibold", size: 38, color: DesignTokens.white)
            ], boxRect: r3, x: WF * 0.5, align: .center)
        }
    }

    drawSubtitleAt(ctx, t: t, yTop: 1478)
}

// S14 (71.03–74.70): Clean Studio Suspense Beat ("先卖个关子")
func renderS14(_ ctx: CGContext, host: CGImage, t: Double) {
    let lt = t - 71.03
    drawHostStudio(ctx, hostImg: host, zoom: lerp(1.13, 1.19, CGFloat(lt / 3.67)), bottomScrimAlpha: 0.72)
    drawSubtitleAt(ctx, t: t, yTop: 1384)
    drawC4BottomIPDock(ctx)
}

// S15 (74.70–78.00): KEYNOTE SCREENSHOT 3 CLOSING HERO — Full-Bleed Atmospheric X1 Live Crowd + Floating Aurora Typography!
func renderS15(_ ctx: CGContext, t: Double, f: Int) {
    let lt = t - 74.70
    let vidLive = seqX1Live.frame(at: f - Int(74.70 * FPS)) ?? imgX1Crowd
    drawFullBleedCinematicStage(ctx, img: vidLive, yTop: 140, height: 1080, zoom: lerp(1.02, 1.09, CGFloat(lt / 3.3)), focusX: 0.50, focusY: 0.42)

    // Smooth dark theatrical lower negative space for bold closing Keynote reveal
    let lowFade = CGGradient(colorsSpace: csRGB, colors: [rgba(0,0,0,0.0), rgba(0,0,0,0.82), rgba(0,0,0,1.0)] as CFArray, locations: [0.0, 0.48, 1.0])!
    ctx.drawLinearGradient(lowFade, start: CGPoint(x: 540, y: tdY(720)), end: CGPoint(x: 540, y: tdY(1220)), options: [.drawsAfterEndLocation])

    let p = DesignTokens.easeStage(lt / 0.38)
    let dy = round(lerp(24, 0, p))
    withUnifiedAlpha(ctx, alpha: p) {
        drawTextSpans(ctx, spans: [TextSpan("XBOT X1 · COMING SOON", font: "HelveticaNeue-Bold", size: 24, color: DesignTokens.mint, tracking: 5.2)],
                      x: WF * 0.5, yTop: 846 + dy, align: .center)
        drawAuroraGradientSpans(ctx, spans: [
            TextSpan("落地", font: "PingFangSC-Ultralight", size: 112, tracking: 2.0),
            TextSpan("现场见", font: "PingFangSC-Semibold", size: 116, tracking: 2.0)
        ], x: WF * 0.5, yTop: 906 + dy, align: .center, revealProgress: DesignTokens.easeStage(lt / 0.52))

        let divW: CGFloat = 320 * p
        drawLinearGradientRect(ctx, rect: tdRect((WF - divW) * 0.5, 1068 + dy, divW, 3.5), radius: 2, gradient: DesignTokens.gradAurora, angleDeg: 0)
        drawTextSpans(ctx, spans: [TextSpan("等调顺了 · 直接拍真实落地现场给你们看", font: "PingFangSC-Regular", size: 33, color: DesignTokens.silver, tracking: 1.4)],
                      x: WF * 0.5, yTop: 1110 + dy, align: .center)
    }

    drawSubtitleAt(ctx, t: t, yTop: 1486)
}

// MARK: - Master Dispatcher
func renderFrame(_ ctx: CGContext, f: Int) {
    let t = Double(f) / FPS
    let host = seqHost.frame(at: f) ?? imgX1NewStill
    if t < 4.30       { renderS01(ctx, host: host, t: t) }
    else if t < 9.33  { renderS02(ctx, host: host, t: t) }
    else if t < 14.73 { renderS03(ctx, host: host, t: t, f: f) }
    else if t < 21.13 { renderS04(ctx, host: host, t: t, f: f) }
    else if t < 25.67 { renderS05(ctx, host: host, t: t, f: f) }
    else if t < 32.30 { renderS06(ctx, host: host, t: t) }
    else if t < 37.73 { renderS07(ctx, host: host, t: t, f: f) }
    else if t < 41.40 { renderS08(ctx, t: t) }
    else if t < 46.93 { renderS09(ctx, host: host, t: t, f: f) }
    else if t < 51.00 { renderS10(ctx, host: host, t: t) }
    else if t < 58.27 { renderS11(ctx, host: host, t: t) }
    else if t < 64.00 { renderS12(ctx, host: host, t: t) }
    else if t < 71.03 { renderS13(ctx, host: host, t: t, f: f) }
    else if t < 74.70 { renderS14(ctx, host: host, t: t) }
    else              { renderS15(ctx, t: t, f: f) }
}

// MARK: - Multi-Core Parallel Entrypoint
let fm = FileManager.default
try? fm.createDirectory(atPath: OUT_FRAMES, withIntermediateDirectories: true)

let t0 = Date()
let workers = max(4, ProcessInfo.processInfo.activeProcessorCount)
let chunkSize = (TOTAL_FRAMES + workers - 1) / workers

DispatchQueue.concurrentPerform(iterations: workers) { w in
    let startF = w * chunkSize
    let endF = min(TOTAL_FRAMES, startF + chunkSize)
    if startF >= endF { return }
    let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
    guard let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4,
                              space: csRGB, bitmapInfo: bitmapInfo.rawValue) else { return }
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.setShouldSmoothFonts(true)

    for f in startF..<endF {
        autoreleasepool {
            renderFrame(ctx, f: f)
            if let img = ctx.makeImage() {
                saveJPEG(img, to: String(format: "%@/%05d.jpg", OUT_FRAMES, f + 1), quality: 0.92)
            }
        }
    }
}

let elapsed = Date().timeIntervalSince(t0)
print(String(format: "Rendered X1 Upgrade v5.0 Keynote-Native %d frames in %.2fs (%.1f fps) using %d threads -> %@",
             TOTAL_FRAMES, elapsed, Double(TOTAL_FRAMES) / elapsed, workers, OUT_FRAMES))
