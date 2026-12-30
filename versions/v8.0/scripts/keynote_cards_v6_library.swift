import Foundation
import AppKit
import ImageIO
import UniformTypeIdentifiers
import CoreText
import CoreGraphics

// =============================================================================
// Tang Mu (影智 XBOT) — Keynote Native Card & Layout Library (v6.0)
// 100% Pure-Code CoreGraphics Vector Engine + Authentic Real XBOT Photography
// ZERO AI neon waves, ZERO soap bubbles, ZERO ctx.setShadow, 100% thread-safe!
//
// Grounded in ALL THREE official Tang Mu Keynote decks (185 slides):
//   1. 产品分享1201.key (86 slides)
//   2. 影智科技2026-12.key (63 slides)
//   3. 洛可可大会内容1207.key (36 slides)
//
// Includes 25 reusable Keynote Card Renderers (L06, L12, L15–L30):
//   - Unified canonical 1080x608 (16:9) coordinate system
//   - Mountable onto ANY canvas via `mountKeynoteCard(ctx, in: targetRect)`:
//     * Mode A · 9:16 Vertical Studio Mouth-Broadcast (1080x1920, melted onto #000000)
//     * Mode B · 16:9 Stage / Forum Middle-Window (1080x608 @ Y=650 in 1080x1920)
//
// Compile standalone typecheck: swiftc -parse-as-library -typecheck keynote_cards_v6_library.swift
// Compile with your renderer:   swiftc -O keynote_cards_v6_library.swift main_renderer.swift -o render_bin
// =============================================================================

public let KN_W: CGFloat = 1080.0
public let KN_H: CGFloat = 608.0
public let knCSRGB = CGColorSpaceCreateDeviceRGB()

public func knRGBA(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    CGColor(colorSpace: knCSRGB, components: [r/255.0, g/255.0, b/255.0, a])!
}

// MARK: - Unified v6.0 Keynote Design Tokens (5 Restraint Color Tracks)
public enum KNTheme {
    // Surfaces
    public static let black         = knRGBA(0, 0, 0)
    public static let obsidianCard  = knRGBA(12, 16, 23)        // 产品分享 Slide 63/65 ultra-dark node
    public static let charcoal      = knRGBA(21, 27, 38)        // 影智 Slide 52 matte charcoal
    public static let charcoal2     = knRGBA(15, 20, 30)
    public static let slateDeep     = knRGBA(26, 34, 48)
    public static let tealHeader    = knRGBA(15, 52, 54)        // 影智 Slide 51 dark teal table header
    public static let tealHighlight = knRGBA(14, 46, 48)        // 影智 Slide 51 ROI highlight row
    public static let lightTile     = knRGBA(244, 246, 250)     // Industrial Bento single accent tile ONLY
    public static let inkDark       = knRGBA(18, 22, 30)

    // Ink & Accents
    public static let white         = knRGBA(255, 255, 255)
    public static let silver        = knRGBA(204, 214, 228)
    public static let muted         = knRGBA(134, 148, 168)
    public static let dim           = knRGBA(88, 102, 122)

    public static let mint          = knRGBA(57, 255, 176)      // #39FFB0 Aurora Mint
    public static let cyan          = knRGBA(46, 222, 234)      // #2EDEEA Electric Cyan
    public static let cobalt        = knRGBA(17, 137, 230)      // #1189E6 Electric Cobalt
    public static let pillBlue      = knRGBA(10, 118, 198)      // 产品分享 Slide 21 pill blue
    public static let coral         = knRGBA(244, 62, 22)       // #F43E16 Vermilion / Coral
    public static let violet        = knRGBA(146, 52, 144)      // #923490 Keynote Violet
    public static let electricBlue  = knRGBA(22, 54, 248)       // #1636F8 Keynote Electric Blue
    public static let amber         = knRGBA(248, 178, 42)      // #F8B22A Amber
    public static let gold          = knRGBA(255, 214, 51)      // #FFD633 Climax Bar Gold (影智 Slide 53)
    public static let emerald       = knRGBA(42, 184, 106)      // #2AB86A Status Emerald
    public static let deepTeal      = knRGBA(22, 124, 118)      // Bar 1 muted teal

    // Core Flat Smooth Gradients (ZERO noisy AI waves!)
    public static let gradAurora = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(57, 255, 176), knRGBA(36, 229, 210), knRGBA(18, 146, 248)] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )!
    public static let gradFlame = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(244, 62, 22), knRGBA(146, 52, 144), knRGBA(22, 54, 248)] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )!
    public static let gradFlameSoft = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(240, 62, 26, 0.84), knRGBA(138, 52, 148, 0.84), knRGBA(24, 58, 242, 0.86)] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )!
    public static let gradFlameHoriz = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(244, 62, 22), knRGBA(154, 52, 144), knRGBA(22, 54, 248)] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!
    public static let gradCoolSlate = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(30, 38, 52), knRGBA(16, 21, 31)] as CFArray,
        locations: [0.0, 1.0]
    )!
    public static let gradEmeraldGlow = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(16, 56, 48, 0.92), knRGBA(11, 24, 26, 0.96), knRGBA(10, 15, 22, 0.98)] as CFArray,
        locations: [0.0, 0.50, 1.0]
    )!
    public static let gradBrainCard = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(14, 48, 42, 0.92), knRGBA(12, 24, 38, 0.95), knRGBA(14, 26, 52, 0.95)] as CFArray,
        locations: [0.0, 0.52, 1.0]
    )!
    public static let gradCrimsonPhoto = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(216, 38, 24, 0.90), knRGBA(162, 26, 28, 0.62), knRGBA(14, 16, 22, 0.18)] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!
    public static let gradRedArea = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(244, 72, 48, 0.44), knRGBA(244, 72, 48, 0.02)] as CFArray,
        locations: [0.0, 1.0]
    )!
    public static let gradMintArea = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(57, 255, 176, 0.42), knRGBA(18, 146, 248, 0.04)] as CFArray,
        locations: [0.0, 1.0]
    )!
    public static let gradPillBlue = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(14, 142, 212), knRGBA(12, 102, 192)] as CFArray,
        locations: [0.0, 1.0]
    )!
}

// MARK: - Math & Geometry Helpers (Local 1080x608 Top-Down Coordinates)
public func knClamp01(_ x: Double) -> Double { min(max(x, 0.0), 1.0) }
public func knClamp01(_ x: CGFloat) -> CGFloat { min(max(x, 0.0), 1.0) }
public func knEaseOut(_ x: Double) -> CGFloat { let t = knClamp01(x); return CGFloat(1.0 - pow(1.0 - t, 3.0)) }
public func knEaseStage(_ x: Double) -> CGFloat { let t = knClamp01(x); return CGFloat(1.0 - pow(1.0 - t, 4.0)) }
public func knEaseBackOut(_ x: Double) -> CGFloat {
    let t = knClamp01(x); let c1 = 1.70158; let c3 = c1 + 1.0
    return CGFloat(1.0 + c3 * pow(t - 1.0, 3.0) + c1 * pow(t - 1.0, 2.0))
}
/// Staggered component reveal progress [0...1] for local scene time `lt` (seconds)
public func knStagger(_ lt: Double, delay: Double, dur: Double = 0.34) -> CGFloat {
    knEaseStage((lt - delay) / max(0.05, dur))
}
/// Smooth breathing pulse [0...1] for anchor dots / active borders
public func knPulse(_ lt: Double, period: Double = 1.8) -> CGFloat {
    CGFloat(0.5 - 0.5 * cos(lt * 2.0 * .pi / max(0.2, period)))
}
/// Continuous subtle Ken Burns zoom (never frozen still photo!)
public func knKenBurns(_ lt: Double, dur: Double = 6.0, from: CGFloat = 1.02, to: CGFloat = 1.09) -> CGFloat {
    knLerp(from, to, CGFloat(knClamp01(lt / max(0.5, dur))))
}
public func knLerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }

public func knRect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
    CGRect(x: x, y: KN_H - y - h, width: w, height: h)
}
public func knY(_ y: CGFloat) -> CGFloat { KN_H - y }

public func knRoundedPath(_ rect: CGRect, radius: CGFloat) -> CGPath {
    let r = min(radius, min(rect.width, rect.height) * 0.5)
    return CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
}

/// Mounts ANY 1080x608 Keynote card seamlessly into ANY target CGRect on ANY canvas (16:9 or 9:16).
/// Example (Mode B · 16:9 Forum Middle-Window @ Y=650):
///   mountKeynoteCard(ctx, in: CGRect(x: 0, y: 1920 - 650 - 608, width: 1080, height: 608)) { c in ... }
/// Example (Mode A · 9:16 Studio Vertical Seamless Mount @ Y=490):
///   mountKeynoteCard(ctx, in: CGRect(x: 0, y: 1920 - 490 - 608, width: 1080, height: 608)) { c in ... }
public func mountKeynoteCard(_ ctx: CGContext, in targetRect: CGRect, clip: Bool = true, drawCard: (CGContext) -> Void) {
    ctx.saveGState()
    if clip { ctx.clip(to: targetRect) }
    ctx.translateBy(x: targetRect.minX, y: targetRect.minY)
    ctx.scaleBy(x: targetRect.width / KN_W, y: targetRect.height / KN_H)
    drawCard(ctx)
    ctx.restoreGState()
}

// MARK: - Thread-Safe Primitives (ZERO ctx.setShadow!)
public func knUnifiedAlpha(_ ctx: CGContext, alpha: CGFloat, _ body: () -> Void) {
    if alpha >= 0.999 { body() }
    else if alpha > 0.005 {
        ctx.saveGState()
        ctx.setAlpha(alpha)
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        body()
        ctx.endTransparencyLayer()
        ctx.restoreGState()
    }
}

public func knDrawCover(_ ctx: CGContext, _ img: CGImage, in rect: CGRect, zoom: CGFloat = 1.0,
                        focusX: CGFloat = 0.5, focusY: CGFloat = 0.5, radius: CGFloat = 0) {
    ctx.saveGState()
    if radius > 0 { ctx.addPath(knRoundedPath(rect, radius: radius)); ctx.clip() }
    else { ctx.clip(to: rect) }
    let iw = CGFloat(img.width), ih = CGFloat(img.height)
    let sc = max(rect.width / iw, rect.height / ih) * max(1.0, zoom)
    let dw = iw * sc, dh = ih * sc
    let dx = min(rect.minX, max(rect.maxX - dw, rect.midX - dw * focusX))
    let dy = min(rect.minY, max(rect.maxY - dh, rect.midY - dh * (1.0 - focusY)))
    ctx.interpolationQuality = .high
    ctx.draw(img, in: CGRect(x: dx, y: dy, width: dw, height: dh))
    ctx.restoreGState()
}

public func knFillGrad(_ ctx: CGContext, rect: CGRect, radius: CGFloat, grad: CGGradient, angle: CGFloat = 135) {
    ctx.saveGState()
    ctx.addPath(radius > 0 ? knRoundedPath(rect, radius: radius) : CGPath(rect: rect, transform: nil))
    ctx.clip()
    let s: CGPoint; let e: CGPoint
    if abs(angle - 135) < 1 {
        s = CGPoint(x: rect.minX, y: rect.maxY); e = CGPoint(x: rect.maxX, y: rect.minY)
    } else if abs(angle - 180) < 1 {
        s = CGPoint(x: rect.midX, y: rect.maxY); e = CGPoint(x: rect.midX, y: rect.minY)
    } else {
        s = CGPoint(x: rect.minX, y: rect.midY); e = CGPoint(x: rect.maxX, y: rect.midY)
    }
    ctx.drawLinearGradient(grad, start: s, end: e, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
}

public func knStrokeCard(_ ctx: CGContext, rect: CGRect, radius: CGFloat, color: CGColor = knRGBA(255,255,255,0.12), lw: CGFloat = 1.2) {
    let ir = rect.integral.insetBy(dx: lw * 0.5, dy: lw * 0.5)
    ctx.saveGState()
    ctx.addPath(knRoundedPath(ir, radius: max(0, radius - lw * 0.5)))
    ctx.setStrokeColor(color); ctx.setLineWidth(lw); ctx.strokePath()
    ctx.restoreGState()
}

public func knStrokeGradBorder(_ ctx: CGContext, rect: CGRect, radius: CGFloat, grad: CGGradient, lw: CGFloat = 1.6) {
    let ir = rect.integral.insetBy(dx: lw * 0.5, dy: lw * 0.5)
    let r = max(0, radius - lw * 0.5)
    ctx.saveGState()
    ctx.addPath(knRoundedPath(ir, radius: r))
    ctx.setLineWidth(lw)
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    ctx.drawLinearGradient(grad, start: CGPoint(x: ir.minX, y: ir.midY), end: CGPoint(x: ir.maxX, y: ir.midY),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
}

// MARK: - Typography Primitives
public struct KNSpan {
    public let text: String; public let font: String; public let size: CGFloat
    public let color: CGColor; public let track: CGFloat
    public init(_ text: String, font: String = "PingFangSC-Semibold", size: CGFloat = 32,
                color: CGColor = KNTheme.white, track: CGFloat = 0) {
        self.text = text; self.font = font; self.size = size; self.color = color; self.track = track
    }
}

public func knCTFont(_ name: String, _ size: CGFloat) -> CTFont {
    CTFontCreateWithName(name as CFString, size, nil)
}

public func knMakeAttr(_ spans: [KNSpan]) -> NSAttributedString {
    let m = NSMutableAttributedString()
    for s in spans {
        m.append(NSAttributedString(string: s.text, attributes: [
            .font: knCTFont(s.font, s.size),
            .foregroundColor: s.color,
            .kern: s.track
        ]))
    }
    return m
}

public func knMeasureSpans(_ spans: [KNSpan]) -> CGSize {
    let line = CTLineCreateWithAttributedString(knMakeAttr(spans))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &a, &d, &l))
    return CGSize(width: w, height: a + d)
}

public enum KNAlign { case left, center, right }

@discardableResult
public func knText(_ ctx: CGContext, _ spans: [KNSpan], x: CGFloat, y: CGFloat,
                   align: KNAlign = .left, shadow: Bool = false) -> CGSize {
    let line = CTLineCreateWithAttributedString(knMakeAttr(spans))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &a, &d, &l))
    let baseY = KN_H - y - a
    var dx = x
    if align == .center { dx = x - w * 0.5 } else if align == .right { dx = x - w }
    ctx.saveGState(); ctx.textMatrix = .identity
    if shadow {
        let dark = CTLineCreateWithAttributedString(knMakeAttr(spans.map {
            KNSpan($0.text, font: $0.font, size: $0.size, color: knRGBA(0,0,0,0.82), track: $0.track)
        }))
        for (ox, oy) in [(0.0,-2.0), (-1.2,-1.2), (1.2,-1.2)] {
            ctx.textPosition = CGPoint(x: dx + CGFloat(ox), y: baseY + CGFloat(oy))
            CTLineDraw(dark, ctx)
        }
    }
    ctx.textPosition = CGPoint(x: dx, y: baseY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return CGSize(width: w, height: a + d)
}

@discardableResult
public func knCenteredInBox(_ ctx: CGContext, _ spans: [KNSpan], box: CGRect, x: CGFloat, align: KNAlign = .center) -> CGFloat {
    let line = CTLineCreateWithAttributedString(knMakeAttr(spans))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &a, &d, &l))
    let imgB = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    let baseY = box.midY - imgB.midY
    var dx = x
    if align == .center { dx = x - w * 0.5 } else if align == .right { dx = x - w }
    ctx.saveGState(); ctx.textMatrix = .identity
    ctx.textPosition = CGPoint(x: dx, y: baseY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return w
}

@discardableResult
public func knAurora(_ ctx: CGContext, _ spans: [KNSpan], x: CGFloat, y: CGFloat, align: KNAlign = .left, reveal: CGFloat = 1.0) -> CGSize {
    let whiteLine = CTLineCreateWithAttributedString(knMakeAttr(spans.map {
        KNSpan($0.text, font: $0.font, size: $0.size, color: KNTheme.white, track: $0.track)
    }))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(whiteLine, &a, &d, &l))
    let h = a + d; let pad: CGFloat = 16
    let mw = max(Int(ceil(w + pad * 2)), 4), mh = max(Int(ceil(h + pad * 2)), 4)
    guard let mctx = CGContext(data: nil, width: mw, height: mh, bitsPerComponent: 8, bytesPerRow: mw * 4,
                               space: knCSRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return .zero }
    mctx.setAllowsAntialiasing(true); mctx.setShouldSmoothFonts(true)
    mctx.textMatrix = .identity; mctx.textPosition = CGPoint(x: pad, y: pad + d)
    CTLineDraw(whiteLine, mctx)
    guard let maskImg = mctx.makeImage() else { return .zero }
    var dx = x
    if align == .center { dx = x - w * 0.5 } else if align == .right { dx = x - w }
    let tr = CGRect(x: dx - pad, y: KN_H - y - h - pad, width: CGFloat(mw), height: CGFloat(mh))
    ctx.saveGState()
    if reveal < 0.999 {
        let clipW = tr.width * knClamp01(reveal)
        ctx.clip(to: CGRect(x: tr.minX, y: tr.minY, width: clipW, height: tr.height))
    }
    ctx.clip(to: tr, mask: maskImg)
    ctx.drawLinearGradient(KNTheme.gradAurora, start: CGPoint(x: dx, y: tr.midY), end: CGPoint(x: dx + w, y: tr.midY),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
    return CGSize(width: w, height: h)
}

// MARK: - Pure-Code Vector Icon System (15 Keynote Engineering Icons)
public enum KNIcon {
    case tag, cube, shield, chip, layers, target, chart, wrench, users, radio, axes, building, museum, compass, scale
}

public func drawKNIcon(_ ctx: CGContext, kind: KNIcon, cx: CGFloat, cyTop: CGFloat, size: CGFloat, color: CGColor, lw: CGFloat = 2.4) {
    let cy = knY(cyTop)
    let s = size * 0.5
    ctx.saveGState()
    ctx.setStrokeColor(color); ctx.setLineWidth(lw); ctx.setLineCap(.round); ctx.setLineJoin(.round)
    switch kind {
    case .tag:
        let p = CGMutablePath()
        p.move(to: CGPoint(x: cx - s, y: cy + s*0.1))
        p.addLine(to: CGPoint(x: cx - s*0.1, y: cy + s))
        p.addLine(to: CGPoint(x: cx + s, y: cy + s))
        p.addLine(to: CGPoint(x: cx + s, y: cy - s*0.1))
        p.addLine(to: CGPoint(x: cx + s*0.1, y: cy - s))
        p.closeSubpath()
        ctx.addPath(p); ctx.strokePath()
        ctx.strokeEllipse(in: CGRect(x: cx + s*0.32, y: cy + s*0.32, width: s*0.34, height: s*0.34))
    case .cube:
        let p = CGMutablePath()
        p.move(to: CGPoint(x: cx, y: cy + s))
        p.addLine(to: CGPoint(x: cx + s*0.86, y: cy + s*0.48))
        p.addLine(to: CGPoint(x: cx + s*0.86, y: cy - s*0.48))
        p.addLine(to: CGPoint(x: cx, y: cy - s))
        p.addLine(to: CGPoint(x: cx - s*0.86, y: cy - s*0.48))
        p.addLine(to: CGPoint(x: cx - s*0.86, y: cy + s*0.48))
        p.closeSubpath()
        p.move(to: CGPoint(x: cx - s*0.86, y: cy + s*0.48)); p.addLine(to: CGPoint(x: cx, y: cy))
        p.addLine(to: CGPoint(x: cx + s*0.86, y: cy + s*0.48))
        p.move(to: CGPoint(x: cx, y: cy)); p.addLine(to: CGPoint(x: cx, y: cy - s))
        ctx.addPath(p); ctx.strokePath()
    case .shield:
        let p = CGMutablePath()
        p.move(to: CGPoint(x: cx, y: cy + s))
        p.addLine(to: CGPoint(x: cx + s*0.80, y: cy + s*0.60))
        p.addLine(to: CGPoint(x: cx + s*0.70, y: cy - s*0.24))
        p.addQuadCurve(to: CGPoint(x: cx, y: cy - s), control: CGPoint(x: cx + s*0.48, y: cy - s*0.76))
        p.addQuadCurve(to: CGPoint(x: cx - s*0.70, y: cy - s*0.24), control: CGPoint(x: cx - s*0.48, y: cy - s*0.76))
        p.addLine(to: CGPoint(x: cx - s*0.80, y: cy + s*0.60))
        p.closeSubpath()
        ctx.addPath(p); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx - s*0.30, y: cy - s*0.02))
        ctx.addLine(to: CGPoint(x: cx - s*0.04, y: cy - s*0.28))
        ctx.addLine(to: CGPoint(x: cx + s*0.36, y: cy + s*0.24))
        ctx.strokePath()
    case .chip:
        let r = CGRect(x: cx - s*0.56, y: cy - s*0.56, width: s*1.12, height: s*1.12)
        ctx.addPath(knRoundedPath(r, radius: 4)); ctx.strokePath()
        ctx.stroke(CGRect(x: cx - s*0.22, y: cy - s*0.22, width: s*0.44, height: s*0.44))
        for off in [-0.28, 0.0, 0.28] as [CGFloat] {
            ctx.move(to: CGPoint(x: cx + s*off, y: r.maxY)); ctx.addLine(to: CGPoint(x: cx + s*off, y: r.maxY + s*0.32))
            ctx.move(to: CGPoint(x: cx + s*off, y: r.minY)); ctx.addLine(to: CGPoint(x: cx + s*off, y: r.minY - s*0.32))
            ctx.move(to: CGPoint(x: r.minX, y: cy + s*off)); ctx.addLine(to: CGPoint(x: r.minX - s*0.32, y: cy + s*off))
            ctx.move(to: CGPoint(x: r.maxX, y: cy + s*off)); ctx.addLine(to: CGPoint(x: r.maxX + s*0.32, y: cy + s*off))
        }
        ctx.strokePath()
    case .layers:
        for (i, dy) in [s*0.40, 0.0, -s*0.40].enumerated() {
            let p = CGMutablePath()
            if i == 0 {
                p.move(to: CGPoint(x: cx, y: cy + dy + s*0.40))
                p.addLine(to: CGPoint(x: cx + s*0.86, y: cy + dy))
                p.addLine(to: CGPoint(x: cx, y: cy + dy - s*0.40))
                p.addLine(to: CGPoint(x: cx - s*0.86, y: cy + dy))
                p.closeSubpath()
            } else {
                p.move(to: CGPoint(x: cx - s*0.86, y: cy + dy + s*0.10))
                p.addLine(to: CGPoint(x: cx, y: cy + dy - s*0.30))
                p.addLine(to: CGPoint(x: cx + s*0.86, y: cy + dy + s*0.10))
            }
            ctx.addPath(p); ctx.strokePath()
        }
    case .target:
        ctx.strokeEllipse(in: CGRect(x: cx - s*0.86, y: cy - s*0.86, width: s*1.72, height: s*1.72))
        ctx.strokeEllipse(in: CGRect(x: cx - s*0.44, y: cy - s*0.44, width: s*0.88, height: s*0.88))
        ctx.setFillColor(color)
        ctx.fillEllipse(in: CGRect(x: cx - 3.5, y: cy - 3.5, width: 7, height: 7))
    case .chart:
        ctx.move(to: CGPoint(x: cx - s*0.84, y: cy - s*0.64))
        ctx.addLine(to: CGPoint(x: cx - s*0.24, y: cy - s*0.14))
        ctx.addLine(to: CGPoint(x: cx + s*0.18, y: cy - s*0.34))
        ctx.addLine(to: CGPoint(x: cx + s*0.84, y: cy + s*0.64))
        ctx.strokePath()
        ctx.move(to: CGPoint(x: cx + s*0.42, y: cy + s*0.64))
        ctx.addLine(to: CGPoint(x: cx + s*0.84, y: cy + s*0.64))
        ctx.addLine(to: CGPoint(x: cx + s*0.84, y: cy + s*0.22))
        ctx.strokePath()
    case .wrench:
        ctx.move(to: CGPoint(x: cx - s*0.76, y: cy - s*0.76))
        ctx.addLine(to: CGPoint(x: cx + s*0.22, y: cy + s*0.22))
        ctx.strokePath()
        ctx.addArc(center: CGPoint(x: cx + s*0.44, y: cy + s*0.44), radius: s*0.44,
                   startAngle: 0.7, endAngle: 5.5, clockwise: false)
        ctx.strokePath()
    case .users:
        ctx.strokeEllipse(in: CGRect(x: cx - s*0.58, y: cy + s*0.14, width: s*0.64, height: s*0.64))
        ctx.addArc(center: CGPoint(x: cx - s*0.26, y: cy - s*0.84), radius: s*0.68,
                   startAngle: 0.45, endAngle: 2.68, clockwise: false)
        ctx.strokePath()
        ctx.strokeEllipse(in: CGRect(x: cx + s*0.22, y: cy + s*0.22, width: s*0.48, height: s*0.48))
        ctx.addArc(center: CGPoint(x: cx + s*0.46, y: cy - s*0.68), radius: s*0.48,
                   startAngle: 0.35, endAngle: 2.1, clockwise: false)
        ctx.strokePath()
    case .radio:
        ctx.setFillColor(color)
        ctx.fillEllipse(in: CGRect(x: cx - s*0.16, y: cy - s*0.16, width: s*0.32, height: s*0.32))
        for rMul in [0.46, 0.84] as [CGFloat] {
            ctx.addArc(center: CGPoint(x: cx, y: cy), radius: s*rMul, startAngle: -0.75, endAngle: 0.75, clockwise: false)
            ctx.strokePath()
            ctx.addArc(center: CGPoint(x: cx, y: cy), radius: s*rMul, startAngle: .pi - 0.75, endAngle: .pi + 0.75, clockwise: false)
            ctx.strokePath()
        }
    case .axes:
        ctx.move(to: CGPoint(x: cx - s*0.86, y: cy)); ctx.addLine(to: CGPoint(x: cx + s*0.86, y: cy))
        ctx.move(to: CGPoint(x: cx, y: cy - s*0.86)); ctx.addLine(to: CGPoint(x: cx, y: cy + s*0.86))
        let a = s * 0.24
        ctx.move(to: CGPoint(x: cx - a, y: cy + s*0.86 - a)); ctx.addLine(to: CGPoint(x: cx, y: cy + s*0.86)); ctx.addLine(to: CGPoint(x: cx + a, y: cy + s*0.86 - a))
        ctx.move(to: CGPoint(x: cx - a, y: cy - s*0.86 + a)); ctx.addLine(to: CGPoint(x: cx, y: cy - s*0.86)); ctx.addLine(to: CGPoint(x: cx + a, y: cy - s*0.86 + a))
        ctx.move(to: CGPoint(x: cx - s*0.86 + a, y: cy + a)); ctx.addLine(to: CGPoint(x: cx - s*0.86, y: cy)); ctx.addLine(to: CGPoint(x: cx - s*0.86 + a, y: cy - a))
        ctx.move(to: CGPoint(x: cx + s*0.86 - a, y: cy + a)); ctx.addLine(to: CGPoint(x: cx + s*0.86, y: cy)); ctx.addLine(to: CGPoint(x: cx + s*0.86 - a, y: cy - a))
        ctx.strokePath()
    case .building:
        let b1 = CGRect(x: cx - s*0.76, y: cy - s*0.80, width: s*0.92, height: s*1.60)
        ctx.addPath(knRoundedPath(b1, radius: 3)); ctx.strokePath()
        let b2 = CGRect(x: cx + s*0.16, y: cy - s*0.80, width: s*0.60, height: s*1.05)
        ctx.addPath(knRoundedPath(b2, radius: 2)); ctx.strokePath()
        for wy in [-0.30, 0.15, 0.55] as [CGFloat] {
            ctx.move(to: CGPoint(x: cx - s*0.48, y: cy + s*wy)); ctx.addLine(to: CGPoint(x: cx - s*0.14, y: cy + s*wy))
        }
        ctx.strokePath()
    case .museum:
        let roof = CGMutablePath()
        roof.move(to: CGPoint(x: cx - s*0.88, y: cy + s*0.36))
        roof.addLine(to: CGPoint(x: cx, y: cy + s*0.86))
        roof.addLine(to: CGPoint(x: cx + s*0.88, y: cy + s*0.36))
        roof.closeSubpath()
        ctx.addPath(roof); ctx.strokePath()
        for px in [-0.55, -0.18, 0.18, 0.55] as [CGFloat] {
            ctx.move(to: CGPoint(x: cx + s*px, y: cy + s*0.34)); ctx.addLine(to: CGPoint(x: cx + s*px, y: cy - s*0.60))
        }
        ctx.move(to: CGPoint(x: cx - s*0.88, y: cy - s*0.62)); ctx.addLine(to: CGPoint(x: cx + s*0.88, y: cy - s*0.62))
        ctx.strokePath()
    case .compass:
        ctx.strokeEllipse(in: CGRect(x: cx - s*0.86, y: cy - s*0.86, width: s*1.72, height: s*1.72))
        let dia = CGMutablePath()
        dia.move(to: CGPoint(x: cx + s*0.42, y: cy + s*0.42))
        dia.addLine(to: CGPoint(x: cx - s*0.16, y: cy + s*0.16))
        dia.addLine(to: CGPoint(x: cx - s*0.42, y: cy - s*0.42))
        dia.addLine(to: CGPoint(x: cx + s*0.16, y: cy - s*0.16))
        dia.closeSubpath()
        ctx.addPath(dia); ctx.strokePath()
    case .scale:
        ctx.move(to: CGPoint(x: cx, y: cy + s*0.78)); ctx.addLine(to: CGPoint(x: cx, y: cy - s*0.72))
        ctx.move(to: CGPoint(x: cx - s*0.42, y: cy - s*0.72)); ctx.addLine(to: CGPoint(x: cx + s*0.42, y: cy - s*0.72))
        ctx.move(to: CGPoint(x: cx - s*0.82, y: cy + s*0.42)); ctx.addLine(to: CGPoint(x: cx + s*0.82, y: cy + s*0.42))
        for side in [-1.0, 1.0] as [CGFloat] {
            let ax = cx + side * s * 0.72
            ctx.move(to: CGPoint(x: ax, y: cy + s*0.42)); ctx.addLine(to: CGPoint(x: ax - s*0.32, y: cy - s*0.26))
            ctx.move(to: CGPoint(x: ax, y: cy + s*0.42)); ctx.addLine(to: CGPoint(x: ax + s*0.32, y: cy - s*0.26))
            ctx.strokePath()
            let pan = CGMutablePath()
            pan.move(to: CGPoint(x: ax - s*0.36, y: cy - s*0.26))
            pan.addLine(to: CGPoint(x: ax + s*0.36, y: cy - s*0.26))
            pan.addQuadCurve(to: CGPoint(x: ax - s*0.36, y: cy - s*0.26), control: CGPoint(x: ax, y: cy - s*0.58))
            pan.closeSubpath()
            ctx.setFillColor(color); ctx.addPath(pan); ctx.fillPath()
        }
        ctx.strokePath()
    }
    ctx.restoreGState()
}

public func beginKNStage(_ ctx: CGContext, bgPhoto: CGImage? = nil, bgAlpha: CGFloat = 0.0, subtleGlow: Bool = true) {
    let stage = CGRect(x: 0, y: 0, width: KN_W, height: KN_H)
    ctx.setFillColor(KNTheme.black)
    ctx.fill(stage)
    if let img = bgPhoto, bgAlpha > 0.01 {
        ctx.saveGState(); ctx.setAlpha(bgAlpha)
        knDrawCover(ctx, img, in: stage, zoom: 1.04)
        ctx.restoreGState()
        let v = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.68), knRGBA(0,0,0,0.26), knRGBA(0,0,0,0.82)] as CFArray, locations: [0.0, 0.45, 1.0])!
        ctx.drawLinearGradient(v, start: CGPoint(x: KN_W*0.5, y: KN_H), end: CGPoint(x: KN_W*0.5, y: 0), options: [])
    } else if subtleGlow {
        let g = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(14, 34, 56, 0.16), knRGBA(0,0,0,0.0)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawRadialGradient(g, startCenter: CGPoint(x: KN_W*0.5, y: KN_H*0.5), startRadius: 0,
                               endCenter: CGPoint(x: KN_W*0.5, y: KN_H*0.5), endRadius: 560, options: [.drawsBeforeStartLocation])
    }
}

// =============================================================================
// 1. L06 / L11 · 超柔 4 段非线性渐隐演讲/实拍舞台幕 (luokeke_v5 Ref #1)
// =============================================================================
public func drawL06_SoftStageFeather(_ ctx: CGContext, stageImg: CGImage, eyebrow: String,
                                     line1: String, line2: String?, sub: String,
                                     zoom: CGFloat = 1.06, focusX: CGFloat = 0.56, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    let full = CGRect(x: 0, y: 0, width: KN_W, height: KN_H)
    knDrawCover(ctx, stageImg, in: full, zoom: zoom, focusX: focusX, focusY: 0.50)

    let fade = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(3,5,9,0.97), knRGBA(3,5,9,0.92), knRGBA(3,5,9,0.52), knRGBA(3,5,9,0.0)] as CFArray,
        locations: [0.0, 0.34, 0.54, 0.72]
    )!
    ctx.drawLinearGradient(fade, start: CGPoint(x: 0, y: KN_H * 0.5), end: CGPoint(x: KN_W, y: KN_H * 0.5), options: [.drawsAfterEndLocation])

    knUnifiedAlpha(ctx, alpha: p) {
        let dx = round(knLerp(-18, 0, p))
        knText(ctx, [KNSpan(eyebrow, font: "PingFangSC-Medium", size: 22, color: KNTheme.silver, track: 1.2)], x: 48 + dx, y: 122)
        if let l2 = line2 {
            knText(ctx, [KNSpan(line1, font: "PingFangSC-Semibold", size: 54, color: KNTheme.white, track: 1.0)], x: 48 + dx, y: 172, shadow: true)
            knAurora(ctx, [KNSpan(l2, font: "PingFangSC-Semibold", size: 58, track: 1.2)], x: 48 + dx, y: 244, align: .left)
            knFillGrad(ctx, rect: knRect(48 + dx, 336, 220 * p, 3.5), radius: 2, grad: KNTheme.gradAurora, angle: 0)
            knText(ctx, [KNSpan(sub, font: "PingFangSC-Regular", size: 24, color: KNTheme.silver, track: 0.6)], x: 48 + dx, y: 362)
        } else {
            knAurora(ctx, [KNSpan(line1, font: "PingFangSC-Semibold", size: 68, track: 2.0)], x: 48 + dx, y: 204, align: .left)
            knFillGrad(ctx, rect: knRect(48 + dx, 308, 220 * p, 3.5), radius: 2, grad: KNTheme.gradAurora, angle: 0)
            knText(ctx, [KNSpan(sub, font: "PingFangSC-Regular", size: 26, color: KNTheme.silver, track: 0.8)], x: 48 + dx, y: 336)
        }
    }
}

// =============================================================================
// 2. L12 · 几何上升五座山向量图 + GAP 山谷暗底胶囊 (洛可可 Slide 10)
// =============================================================================
public struct KNMountainPeak {
    public let code: String; public let title: String; public let sub: String
    public let gapCode: String?; public let gapLabel: String?
    public init(code: String, title: String, sub: String, gapCode: String? = nil, gapLabel: String? = nil) {
        self.code = code; self.title = title; self.sub = sub; self.gapCode = gapCode; self.gapLabel = gapLabel
    }
}
public func drawL12_FiveMountains(_ ctx: CGContext, title: String, sub: String,
                                  peaks: [KNMountainPeak], highlightCount: Int = 5, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Regular", size: 44, track: 2.0)], x: KN_W * 0.5, y: 24, align: .center)
    knText(ctx, [KNSpan(sub, font: "PingFangSC-Ultralight", size: 20, color: KNTheme.silver, track: 1.0)], x: KN_W * 0.5, y: 80, align: .center)

    let n = max(3, min(5, peaks.count))
    let paletteL: [CGColor] = [knRGBA(34,218,184), knRGBA(24,202,208), knRGBA(18,176,226), knRGBA(14,150,242), knRGBA(10,122,252)]
    let paletteR: [CGColor] = [knRGBA(14,104,92),  knRGBA(12,96,114),  knRGBA(12,86,132),  knRGBA(12,74,140),  knRGBA(10,60,136)]
    let paletteS: [CGColor] = [knRGBA(212,252,244),knRGBA(212,248,255),knRGBA(216,244,255),knRGBA(220,242,255),knRGBA(224,242,255)]

    let baseYMW: CGFloat = KN_H - 12
    let yBase = knY(baseYMW)
    let xStart: CGFloat = (n == 5) ? 132 : (n == 4 ? 174 : 220)
    let xEnd: CGFloat   = (n == 5) ? 942 : (n == 4 ? 906 : 860)
    let stepX = (xEnd - xStart) / CGFloat(n - 1)

    var apexXs: [CGFloat] = []
    var apexHeights: [CGFloat] = []

    for i in 0..<n {
        let pk = peaks[i]
        let frac = CGFloat(i) / CGFloat(n - 1)
        let ax = xStart + CGFloat(i) * stepX
        let h = knLerp(122, 332, frac) * p
        let hw = knLerp(102, 144, frac)
        apexXs.append(ax); apexHeights.append(h)

        let active = (i < highlightCount)
        let yApex = knY(baseYMW - h)
        let snowH = h * 0.24, snowW = hw * 0.24

        ctx.saveGState(); ctx.setAlpha(active ? 1.0 : 0.35)
        let pL = CGMutablePath()
        pL.move(to: CGPoint(x: ax - hw, y: yBase)); pL.addLine(to: CGPoint(x: ax, y: yApex)); pL.addLine(to: CGPoint(x: ax, y: yBase)); pL.closeSubpath()
        ctx.setFillColor(paletteL[i]); ctx.addPath(pL); ctx.fillPath()

        let pR = CGMutablePath()
        pR.move(to: CGPoint(x: ax, y: yBase)); pR.addLine(to: CGPoint(x: ax, y: yApex)); pR.addLine(to: CGPoint(x: ax + hw, y: yBase)); pR.closeSubpath()
        ctx.setFillColor(paletteR[i]); ctx.addPath(pR); ctx.fillPath()

        let pS = CGMutablePath()
        pS.move(to: CGPoint(x: ax, y: yApex))
        pS.addLine(to: CGPoint(x: ax - snowW, y: yApex - snowH))
        pS.addLine(to: CGPoint(x: ax - snowW*0.35, y: yApex - snowH*0.82))
        pS.addLine(to: CGPoint(x: ax, y: yApex - snowH*1.08))
        pS.addLine(to: CGPoint(x: ax + snowW*0.35, y: yApex - snowH*0.84))
        pS.addLine(to: CGPoint(x: ax + snowW, y: yApex - snowH))
        pS.closeSubpath()
        ctx.setFillColor(paletteS[i]); ctx.addPath(pS); ctx.fillPath()

        let labelBotYMW: CGFloat = 204
        let apexYMW = baseYMW - h
        if apexYMW - 16 > labelBotYMW {
            ctx.setStrokeColor(knRGBA(255,255,255,0.42)); ctx.setLineWidth(1.2)
            ctx.move(to: CGPoint(x: ax, y: knY(labelBotYMW))); ctx.addLine(to: CGPoint(x: ax, y: knY(apexYMW - 16)))
            ctx.strokePath()
        }
        ctx.setFillColor(paletteL[i])
        ctx.fillEllipse(in: CGRect(x: ax - 4.5, y: knY(apexYMW - 16) - 4.5, width: 9, height: 9))

        knText(ctx, [
            KNSpan(pk.code, font: "HelveticaNeue-UltraLightItalic", size: 36, color: paletteL[i]),
            KNSpan(" " + pk.title, font: "PingFangSC-Medium", size: 22, color: paletteL[i])
        ], x: ax, y: 132, align: .center)
        knText(ctx, [KNSpan(pk.sub, font: "PingFangSC-Regular", size: 17, color: KNTheme.silver)], x: ax, y: 174, align: .center)
        ctx.restoreGState()
    }

    // Valley-safe GAP dark pills
    for i in 0..<(n - 1) {
        if let gCode = peaks[i].gapCode, let gLbl = peaks[i].gapLabel {
            let gx = (apexXs[i] + apexXs[i + 1]) * 0.5
            let gy = baseYMW - (apexHeights[i] + apexHeights[i + 1]) * 0.5 - 24
            let pr = knRect(gx - 54, gy - 4, 108, 48).integral
            ctx.addPath(knRoundedPath(pr, radius: 8))
            ctx.setFillColor(knRGBA(4, 8, 14, 0.80)); ctx.fillPath()
            knText(ctx, [KNSpan(gCode, font: "HelveticaNeue-Bold", size: 15, color: KNTheme.mint, track: 1.0)], x: gx, y: gy, align: .center)
            knText(ctx, [KNSpan(gLbl, font: "PingFangSC-Medium", size: 17, color: KNTheme.white)], x: gx, y: gy + 20, align: .center)
        }
    }
}

// =============================================================================
// 3. L15 · 纯平高饱和竖柱反差卡 · 2列/3列 (洛可可 Slide 32「三个确定性交汇点」)
// =============================================================================
public struct KNPillarCol {
    public let topLbl: String; public let hero: String; public let b1: String; public let b2: String
    public let isFlame: Bool; public let active: Bool
    public init(topLbl: String, hero: String, b1: String, b2: String, isFlame: Bool, active: Bool = true) {
        self.topLbl = topLbl; self.hero = hero; self.b1 = b1; self.b2 = b2; self.isFlame = isFlame; self.active = active
    }
}
public func drawL15_ContrastPillars(_ ctx: CGContext, title: String, sub: String?,
                                    cols: [KNPillarCol], footer: String?, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 42, track: 1.5)], x: KN_W * 0.5, y: 28, align: .center)
    if let s = sub {
        knText(ctx, [KNSpan(s, font: "PingFangSC-Ultralight", size: 22, color: KNTheme.silver, track: 1.2)], x: KN_W * 0.5, y: 84, align: .center)
    }

    let n = cols.count
    let gap: CGFloat = (n == 2) ? 34 : 26
    let padX: CGFloat = (n == 2) ? 92 : 56
    let cardW = (KN_W - padX * 2 - gap * CGFloat(n - 1)) / CGFloat(n)
    let cardY: CGFloat = (sub != nil) ? 128 : 108
    let cardH: CGFloat = (footer != nil) ? 390 : 444

    for (i, col) in cols.enumerated() {
        let cx = padX + CGFloat(i) * (cardW + gap)
        let r = knRect(cx, cardY, cardW, cardH).integral
        knUnifiedAlpha(ctx, alpha: col.active ? p : (0.55 * p)) {
            if col.isFlame {
                knFillGrad(ctx, rect: r, radius: 22, grad: KNTheme.gradFlame, angle: 135)
            } else {
                knFillGrad(ctx, rect: r, radius: 22, grad: KNTheme.gradCoolSlate, angle: 180)
                knStrokeCard(ctx, rect: r, radius: 22, color: knRGBA(255,255,255,0.14), lw: 1.2)
            }
            let topColor = col.isFlame ? knRGBA(130, 218, 255, 0.92) : KNTheme.muted
            let heroColor = col.isFlame ? knRGBA(124, 224, 255, 0.96) : KNTheme.silver
            knText(ctx, [KNSpan(col.topLbl, font: "PingFangSC-Ultralight", size: 28, color: topColor, track: 1.2)], x: r.midX, y: cardY + 30, align: .center)
            let heroSz: CGFloat = (col.hero.count <= 2) ? 98 : 74
            knText(ctx, [KNSpan(col.hero, font: "PingFangSC-Ultralight", size: heroSz, color: heroColor, track: 3.0)], x: r.midX, y: cardY + 86, align: .center)
            knText(ctx, [KNSpan(col.b1, font: "PingFangSC-Semibold", size: 26, color: KNTheme.white)], x: r.midX, y: cardY + cardH - 134, align: .center)
            knText(ctx, [KNSpan("+", font: "HelveticaNeue-Bold", size: 24, color: knRGBA(255,255,255,0.75))], x: r.midX, y: cardY + cardH - 96, align: .center)
            knText(ctx, [KNSpan(col.b2, font: "PingFangSC-Semibold", size: 26, color: KNTheme.white)], x: r.midX, y: cardY + cardH - 64, align: .center)
        }
    }
    if let f = footer {
        knText(ctx, [KNSpan(f, font: "PingFangSC-Ultralight", size: 30, color: KNTheme.silver, track: 2.0)], x: KN_W * 0.5, y: 540, align: .center)
    }
}

// =============================================================================
// 4. L16 · 双屏融合：左箭头对照矩阵 + 右四层技术阶梯栈 (影智科技 Slide 12)
// =============================================================================
public struct KNStackTier {
    public let code: String; public let name: String; public let desc: String; public let isHero: Bool
    public init(code: String, name: String, desc: String, isHero: Bool) {
        self.code = code; self.name = name; self.desc = desc; self.isHero = isHero
    }
}
public func drawL16_MatrixAndStack(_ ctx: CGContext, titleL: String, titleR: String,
                                   leftColL: String, leftColR: String, rows: [(String, String)],
                                   stackTitle: String, tiers: [KNStackTier], p: CGFloat = 1.0) {
    beginKNStage(ctx)
    knAurora(ctx, [
        KNSpan(titleL, font: "PingFangSC-Semibold", size: 38, track: 1.0),
        KNSpan("  |  ", font: "PingFangSC-Ultralight", size: 34),
        KNSpan(titleR, font: "PingFangSC-Ultralight", size: 34, track: 1.2)
    ], x: 44, y: 24, align: .left)

    let lRect = knRect(44, 126, 444, 444).integral
    knUnifiedAlpha(ctx, alpha: p) {
        knText(ctx, [KNSpan("范式跃迁对照", font: "PingFangSC-Medium", size: 22, color: KNTheme.silver)], x: 46, y: 88)
        ctx.addPath(knRoundedPath(lRect, radius: 22))
        ctx.setFillColor(knRGBA(22, 30, 44, 0.94)); ctx.fillPath()
        knStrokeCard(ctx, rect: lRect, radius: 22, color: knRGBA(255,255,255,0.12))

        knText(ctx, [KNSpan(leftColL, font: "PingFangSC-Semibold", size: 24, color: KNTheme.white)], x: 74, y: 156)
        knText(ctx, [KNSpan(leftColR, font: "PingFangSC-Semibold", size: 24, color: KNTheme.cyan)], x: 458, y: 156, align: .right)
        ctx.setFillColor(knRGBA(255,255,255,0.20)); ctx.fill(knRect(70, 200, 392, 1.5))

        for (i, row) in rows.prefix(4).enumerated() {
            let ry: CGFloat = 232 + CGFloat(i) * 86
            knText(ctx, [KNSpan(row.0, font: "PingFangSC-Regular", size: 22, color: KNTheme.silver)], x: 74, y: ry)
            knText(ctx, [KNSpan("→", font: "HelveticaNeue-Bold", size: 26, color: KNTheme.amber)], x: 248, y: ry - 2, align: .center)
            knText(ctx, [KNSpan(row.1, font: "PingFangSC-Medium", size: 22, color: KNTheme.mint)], x: 458, y: ry, align: .right)
        }
    }

    knText(ctx, [KNSpan(stackTitle, font: "PingFangSC-Medium", size: 22, color: KNTheme.white)], x: 520, y: 88)
    let gap: CGFloat = 14
    let tierH: CGFloat = (444 - gap * CGFloat(max(1, tiers.count) - 1)) / CGFloat(max(1, tiers.count))
    for (i, tier) in tiers.enumerated() {
        let ty = 126 + CGFloat(i) * (tierH + gap)
        let r = knRect(518, ty, 518, tierH).integral
        let delayP = knEaseOut(Double(p) * 1.25 - Double(tiers.count - 1 - i) * 0.08)
        knUnifiedAlpha(ctx, alpha: max(0.01, delayP)) {
            if tier.isHero {
                knFillGrad(ctx, rect: r, radius: 18, grad: KNTheme.gradFlameHoriz, angle: 0)
            } else {
                ctx.addPath(knRoundedPath(r, radius: 18))
                ctx.setFillColor(knRGBA(22, 30, 44, 0.94)); ctx.fillPath()
                knStrokeCard(ctx, rect: r, radius: 18, color: knRGBA(255,255,255,0.10))
            }
            let titleCol = tier.isHero ? KNTheme.white : (i == 1 ? KNTheme.cyan : (i == 2 ? KNTheme.silver : KNTheme.muted))
            knCenteredInBox(ctx, [
                KNSpan(tier.code + " · ", font: "HelveticaNeue-Bold", size: 22, color: titleCol),
                KNSpan(tier.name, font: "PingFangSC-Semibold", size: 23, color: titleCol)
            ], box: r, x: 540, align: .left)
            knCenteredInBox(ctx, [
                KNSpan(tier.desc, font: "PingFangSC-Regular", size: 19, color: tier.isHero ? KNTheme.white : KNTheme.silver)
            ], box: r, x: 726, align: .left)
        }
    }
}

// =============================================================================
// 5. L17 · 高对比工业风非对称实拍 Bento (luokeke_v5 Ref #5 — 支持左右镜像翻转)
// =============================================================================
public func drawL17_IndustrialPhotoBento(_ ctx: CGContext, heroPhoto: CGImage, photoOnRight: Bool,
                                         focusX: CGFloat = 0.5, focusY: CGFloat = 0.45,
                                         pillLabel: String, card1Title: String, card1Sub: String,
                                         metricVal: String, metricLbl: String, isRisingCurve: Bool = true,
                                         accentImg: CGImage, accentTitle: String, accentSub: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    let pad: CGFloat = 24, gap: CGFloat = 14
    let colLeftW: CGFloat = 492
    let colRightW: CGFloat = KN_W - pad * 2 - gap - colLeftW
    let innerH: CGFloat = KN_H - pad * 2

    let photoX: CGFloat = photoOnRight ? (pad + colLeftW + gap) : pad
    let photoW: CGFloat = photoOnRight ? colRightW : colLeftW
    let stackX: CGFloat = photoOnRight ? pad : (pad + colLeftW + gap)
    let stackW: CGFloat = photoOnRight ? colLeftW : colRightW

    let photoR = knRect(photoX, pad, photoW, innerH).integral
    knUnifiedAlpha(ctx, alpha: p) {
        knDrawCover(ctx, heroPhoto, in: photoR, zoom: 1.03, focusX: focusX, focusY: focusY, radius: 22)
        knStrokeCard(ctx, rect: photoR, radius: 22, color: knRGBA(255,255,255,0.16), lw: 1.2)
        let tagR = knRect(photoX + 18, pad + 18, 224, 42).integral
        ctx.addPath(knRoundedPath(tagR, radius: 12))
        ctx.setFillColor(knRGBA(12, 16, 24, 0.78)); ctx.fillPath()
        ctx.setFillColor(KNTheme.coral); ctx.fillEllipse(in: CGRect(x: tagR.minX + 14, y: tagR.midY - 5, width: 10, height: 10))
        knText(ctx, [KNSpan(pillLabel, font: "PingFangSC-Semibold", size: 20, color: KNTheme.white)], x: photoX + 48, y: pad + 26)
    }

    let h1: CGFloat = 176, h2: CGFloat = 166, h3: CGFloat = innerH - h1 - h2 - gap * 2

    // Tile 1: Local High-Contrast Crisp Light Accent Card
    let r1 = knRect(stackX, pad, stackW, h1).integral
    knUnifiedAlpha(ctx, alpha: p) {
        ctx.addPath(knRoundedPath(r1, radius: 22))
        ctx.setFillColor(KNTheme.lightTile); ctx.fillPath()
        let chR = knRect(stackX + 22, pad + 20, 148, 34).integral
        ctx.addPath(knRoundedPath(chR, radius: 999))
        ctx.setFillColor(KNTheme.inkDark); ctx.fillPath()
        knText(ctx, [KNSpan("XBOT · REAL", font: "HelveticaNeue-Bold", size: 15, color: KNTheme.mint, track: 1.4)], x: stackX + 96, y: pad + 27, align: .center)
        knText(ctx, [KNSpan(card1Title, font: "PingFangSC-Semibold", size: 34, color: KNTheme.inkDark)], x: stackX + 22, y: pad + 68)
        knText(ctx, [KNSpan(card1Sub, font: "PingFangSC-Regular", size: 21, color: knRGBA(68, 78, 96))], x: stackX + 22, y: pad + 120)
    }

    // Tile 2: Dark Charcoal Telemetry Curve Card
    let y2 = pad + h1 + gap
    let r2 = knRect(stackX, y2, stackW, h2).integral
    knUnifiedAlpha(ctx, alpha: p) {
        ctx.addPath(knRoundedPath(r2, radius: 22))
        ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
        knStrokeCard(ctx, rect: r2, radius: 22, color: knRGBA(255,255,255,0.10), lw: 1.2)
        knText(ctx, [KNSpan(metricLbl, font: "PingFangSC-Medium", size: 21, color: KNTheme.silver)], x: stackX + 24, y: y2 + 20)
        knText(ctx, [KNSpan(metricVal, font: "DINCondensed-Bold", size: 54, color: KNTheme.mint)], x: stackX + stackW - 24, y: y2 + 14, align: .right)
        let curve = CGMutablePath()
        let x0 = stackX + 24, cw = stackW - 48, baseY = knY(y2 + h2 - 26)
        let pts: [(CGFloat, CGFloat)] = isRisingCurve
            ? [(0.0, 0.12), (0.22, 0.28), (0.45, 0.44), (0.70, 0.72), (1.0, 0.95)]
            : [(0.0, 0.25), (0.25, 0.80), (0.50, 0.35), (0.75, 0.78), (1.0, 0.55)]
        for (k, pt) in pts.enumerated() {
            let px = x0 + cw * pt.0 * p, py = baseY + 62 * pt.1
            if k == 0 { curve.move(to: CGPoint(x: px, y: py)) } else { curve.addLine(to: CGPoint(x: px, y: py)) }
        }
        ctx.saveGState()
        ctx.setStrokeColor(isRisingCurve ? KNTheme.mint : KNTheme.coral)
        ctx.setLineWidth(3.5); ctx.setLineCap(.round); ctx.setLineJoin(.round)
        ctx.addPath(curve); ctx.strokePath(); ctx.restoreGState()
    }

    // Tile 3: Crimson-Tinted Real-Photo Accent Card
    let y3 = y2 + h2 + gap
    let r3 = knRect(stackX, y3, stackW, h3).integral
    knUnifiedAlpha(ctx, alpha: p) {
        knDrawCover(ctx, accentImg, in: r3, zoom: 1.06, radius: 22)
        knFillGrad(ctx, rect: r3, radius: 22, grad: KNTheme.gradCrimsonPhoto, angle: 0)
        knStrokeCard(ctx, rect: r3, radius: 22, color: knRGBA(255,255,255,0.16), lw: 1.2)
        knText(ctx, [KNSpan(accentTitle, font: "PingFangSC-Semibold", size: 30, color: KNTheme.white)], x: stackX + 24, y: y3 + 42)
        knText(ctx, [KNSpan(accentSub, font: "PingFangSC-Regular", size: 21, color: knRGBA(255,255,255,0.90))], x: stackX + 24, y: y3 + 92)
    }
}

// =============================================================================
// 6. L18 · 哑光图标多栏 Bento + 单卡渐变高亮 · 3/4列 (影智 Slide 52 / Ref #3)
// =============================================================================
public struct KNIconCard {
    public let idx: String; public let title: String; public let l1: String; public let l2: String; public let foot: String
    public let icon: KNIcon; public let iconCol: CGColor; public let isHero: Bool; public let active: Bool
    public init(idx: String, title: String, l1: String, l2: String, foot: String,
                icon: KNIcon, iconCol: CGColor, isHero: Bool, active: Bool = true) {
        self.idx = idx; self.title = title; self.l1 = l1; self.l2 = l2; self.foot = foot
        self.icon = icon; self.iconCol = iconCol; self.isHero = isHero; self.active = active
    }
}
public func drawL18_IconBentoGrid(_ ctx: CGContext, headerTitle: String, headerSub: String?,
                                  cards: [KNIconCard], p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    knAurora(ctx, [KNSpan(headerTitle, font: "PingFangSC-Semibold", size: 38, track: 1.0)], x: 48, y: 34, align: .left)
    if let hs = headerSub {
        knText(ctx, [KNSpan(hs, font: "PingFangSC-Regular", size: 21, color: KNTheme.silver)], x: 48, y: 88)
    }

    let n = cards.count
    let gap: CGFloat = 18, padX: CGFloat = 48
    let cardW = (KN_W - padX * 2 - gap * CGFloat(n - 1)) / CGFloat(n)
    let cardY: CGFloat = (headerSub != nil) ? 136 : 112
    let cardH: CGFloat = 420

    for (i, c) in cards.enumerated() {
        let cx = padX + CGFloat(i) * (cardW + gap)
        let r = knRect(cx, cardY, cardW, cardH).integral
        knUnifiedAlpha(ctx, alpha: c.active ? p : (0.50 * p)) {
            if c.isHero {
                knFillGrad(ctx, rect: r, radius: 14, grad: KNTheme.gradFlame, angle: 135)
            } else {
                ctx.addPath(knRoundedPath(r, radius: 14))
                ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
                knStrokeCard(ctx, rect: r, radius: 14, color: knRGBA(255,255,255,0.08), lw: 1.0)
            }
            drawKNIcon(ctx, kind: c.icon, cx: cx + 40, cyTop: cardY + 52, size: 32, color: c.isHero ? KNTheme.white : c.iconCol)
            knText(ctx, [KNSpan(c.title, font: "PingFangSC-Semibold", size: n >= 4 ? 26 : 30, color: KNTheme.white)], x: cx + 68, y: cardY + 34)
            ctx.setFillColor(knRGBA(255,255,255, c.isHero ? 0.24 : 0.08))
            ctx.fill(knRect(cx + 24, cardY + 94, cardW - 48, 1.0))
            knText(ctx, [KNSpan(c.idx, font: "HelveticaNeue-Light", size: 46, color: c.isHero ? KNTheme.gold : c.iconCol)], x: cx + 24, y: cardY + 114)
            knText(ctx, [KNSpan(c.l1, font: "PingFangSC-Medium", size: n >= 4 ? 21 : 24, color: KNTheme.white)], x: cx + 24, y: cardY + 194)
            knText(ctx, [KNSpan(c.l2, font: "PingFangSC-Regular", size: n >= 4 ? 19 : 22, color: c.isHero ? knRGBA(255,255,255,0.88) : KNTheme.silver)], x: cx + 24, y: cardY + 234)
            knText(ctx, [KNSpan(c.foot, font: "PingFangSC-Regular", size: 17, color: c.isHero ? knRGBA(255,255,255,0.78) : KNTheme.muted)], x: cx + 24, y: cardY + cardH - 46)
        }
    }
}

// =============================================================================
// 7. L19 · 暗底实拍/巨幅水印 + 半透明磨砂渐变列卡 (洛可可 Slide 28「SKILL Pack」)
// =============================================================================
public struct KNSkillCol {
    public let title: String; public let titleCol: CGColor; public let rows: [String]
    public init(title: String, titleCol: CGColor, rows: [String]) {
        self.title = title; self.titleCol = titleCol; self.rows = rows
    }
}
public func drawL19_GhostGlassColumns(_ ctx: CGContext, bgPhoto: CGImage?, ghostWord: String?,
                                      titleL: String, titleR: String, cols: [KNSkillCol], p: CGFloat = 1.0) {
    beginKNStage(ctx, bgPhoto: bgPhoto, bgAlpha: bgPhoto != nil ? 0.36 : 0.0, subtleGlow: bgPhoto == nil)
    if let gw = ghostWord, !gw.isEmpty {
        knText(ctx, [KNSpan(gw, font: "HelveticaNeue-CondensedBlack", size: 280, color: knRGBA(255,255,255,0.14), track: 8.0)],
               x: KN_W * 0.5, y: 170, align: .center)
    }
    knAurora(ctx, [
        KNSpan(titleL, font: "PingFangSC-Semibold", size: 40, track: 1.0),
        KNSpan("  |  ", font: "PingFangSC-Ultralight", size: 36),
        KNSpan(titleR, font: "PingFangSC-Ultralight", size: 36, track: 1.4)
    ], x: 44, y: 26, align: .left)

    let n = cols.count
    let gap: CGFloat = 18, padX: CGFloat = 44
    let cw = (KN_W - padX * 2 - gap * CGFloat(n - 1)) / CGFloat(n)
    let cy: CGFloat = 118, ch: CGFloat = 446
    for (i, c) in cols.enumerated() {
        let x = padX + CGFloat(i) * (cw + gap)
        let r = knRect(x, cy, cw, ch).integral
        knUnifiedAlpha(ctx, alpha: p) {
            knFillGrad(ctx, rect: r, radius: 18, grad: KNTheme.gradFlameSoft, angle: 135)
            knStrokeCard(ctx, rect: r, radius: 18, color: knRGBA(255,255,255,0.20), lw: 1.0)
            knText(ctx, [KNSpan(c.title, font: "PingFangSC-Semibold", size: n >= 4 ? 28 : 32, color: c.titleCol)], x: x + 22, y: cy + 28)
            ctx.setFillColor(knRGBA(255,255,255,0.20)); ctx.fill(knRect(x + 22, cy + 78, cw - 44, 1.0))
            for (ri, line) in c.rows.enumerated() {
                knText(ctx, [KNSpan(line, font: "PingFangSC-Regular", size: n >= 4 ? 21 : 24, color: KNTheme.white, track: 0.4)],
                       x: x + 22, y: cy + 100 + CGFloat(ri) * 52)
            }
        }
    }
}

// =============================================================================
// 8. L20 · 五步微光边框连接管线 (产品分享1201 Slide 63)
// =============================================================================
public struct KNPipeStep {
    public let idx: String; public let verb: String; public let sub: String
    public let lines: [String]; public let highlighted: Bool
    public init(idx: String, verb: String, sub: String, lines: [String], highlighted: Bool) {
        self.idx = idx; self.verb = verb; self.sub = sub; self.lines = lines; self.highlighted = highlighted
    }
}
public func drawL20_GlowingPipeline(_ ctx: CGContext, title: String, subtitle: String,
                                    steps: [KNPipeStep], footer: String, p: CGFloat = 1.0,
                                    itemP: [CGFloat]? = nil, footerP: CGFloat? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.25))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 42, track: 1.0)], x: 44, y: 24, align: .left, reveal: hp)
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Ultralight", size: 21, color: KNTheme.silver)], x: 44, y: 80)
    }

    let n = steps.count
    let arrowW: CGFloat = 26
    let cw = (KN_W - 88 - arrowW * CGFloat(n - 1)) / CGFloat(n)
    let cy: CGFloat = 134, ch: CGFloat = 374
    for (i, st) in steps.enumerated() {
        let sp = itemP != nil && i < itemP!.count ? knEaseStage(Double(itemP![i])) : knEaseStage(knClamp01((Double(p) - Double(i) * 0.12) / 0.38))
        let a = max(0.32, Double(sp))
        let dy = (1.0 - sp) * 24.0 + (st.highlighted ? -4.0 : 0.0)
        let x = 44 + CGFloat(i) * (cw + arrowW)
        let r = knRect(x, cy + dy, cw, ch).integral
        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            if st.highlighted {
                knFillGrad(ctx, rect: r, radius: 14, grad: KNTheme.gradEmeraldGlow, angle: 135)
                knStrokeGradBorder(ctx, rect: r, radius: 14, grad: KNTheme.gradAurora, lw: 2.0)
            } else {
                ctx.addPath(knRoundedPath(r, radius: 14))
                ctx.setFillColor(KNTheme.obsidianCard); ctx.fillPath()
                knStrokeCard(ctx, rect: r, radius: 14, color: knRGBA(255,255,255,0.12))
            }
            knText(ctx, [KNSpan(st.idx, font: "HelveticaNeue-LightItalic", size: 20, color: st.highlighted ? KNTheme.mint : KNTheme.muted)], x: x + 18, y: cy + dy + 22)
            knText(ctx, [KNSpan(st.verb, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: x + 18, y: cy + dy + 54)
            knText(ctx, [KNSpan(st.sub, font: "PingFangSC-Medium", size: 17, color: st.highlighted ? KNTheme.mint : KNTheme.cyan)], x: x + 18, y: cy + dy + 94)
            ctx.setFillColor(st.highlighted ? knRGBA(57,255,176,0.35) : knRGBA(255,255,255,0.08))
            ctx.fill(knRect(x + 18, cy + dy + 132, cw - 36, 1.2))
            for (li, ln) in st.lines.prefix(4).enumerated() {
                knText(ctx, [KNSpan("· " + ln, font: "PingFangSC-Regular", size: 17, color: st.highlighted ? KNTheme.white : KNTheme.silver)],
                       x: x + 18, y: cy + dy + 154 + CGFloat(li) * 38)
            }
        }
        if i < n - 1 {
            let ap = itemP != nil && i + 1 < itemP!.count ? knEaseOut(Double(itemP![i + 1])) : knEaseOut(knClamp01((Double(p) - 0.14 - Double(i) * 0.12) / 0.25))
            knUnifiedAlpha(ctx, alpha: max(0.25, ap)) {
                knText(ctx, [KNSpan("→", font: "HelveticaNeue-Light", size: 22, color: st.highlighted ? KNTheme.mint : KNTheme.muted)],
                       x: x + cw + arrowW * 0.5, y: cy + ch * 0.5 - 14, align: .center)
            }
        }
    }
    let fp = footerP != nil ? knEaseOut(Double(footerP!)) : knEaseOut(knClamp01((Double(p) - 0.60) / 0.30))
    knUnifiedAlpha(ctx, alpha: max(0.25, fp)) {
        knText(ctx, [KNSpan(footer, font: "PingFangSC-Semibold", size: 20, color: KNTheme.white)], x: 44, y: 540 + (1.0 - fp) * 14)
    }
}

// =============================================================================
// 9. L21 · 一脑多形分层架构树 (产品分享1201 Slide 65)
// =============================================================================
public struct KNTreeNode {
    public let badge: String; public let badgeCol: CGColor; public let title: String; public let sub: String; public let desc: String
    public init(badge: String, badgeCol: CGColor, title: String, sub: String, desc: String) {
        self.badge = badge; self.badgeCol = badgeCol; self.title = title; self.sub = sub; self.desc = desc
    }
}
public func drawL21_BrainMultiBodyTree(_ ctx: CGContext, title: String, subtitle: String,
                                       brainTitle: String, brainSub: String, adapterText: String,
                                       nodes: [KNTreeNode], footer: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 40, track: 1.0)], x: 44, y: 20, align: .left)
    knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Ultralight", size: 20, color: KNTheme.silver)], x: 44, y: 74)

    knUnifiedAlpha(ctx, alpha: p) {
        let brainR = knRect(220, 118, 640, 102).integral
        knFillGrad(ctx, rect: brainR, radius: 14, grad: KNTheme.gradBrainCard, angle: 0)
        knStrokeGradBorder(ctx, rect: brainR, radius: 14, grad: KNTheme.gradAurora, lw: 1.6)
        knText(ctx, [KNSpan(brainTitle, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: KN_W * 0.5, y: 136, align: .center)
        knText(ctx, [KNSpan(brainSub, font: "PingFangSC-Regular", size: 17, color: KNTheme.silver)], x: KN_W * 0.5, y: 178, align: .center)

        ctx.setStrokeColor(KNTheme.cyan); ctx.setLineWidth(1.8)
        ctx.move(to: CGPoint(x: KN_W * 0.5, y: knY(220))); ctx.addLine(to: CGPoint(x: KN_W * 0.5, y: knY(246)))
        ctx.strokePath()

        let adaptR = knRect(116, 246, 848, 52).integral
        ctx.saveGState()
        ctx.addPath(knRoundedPath(adaptR, radius: 12))
        ctx.setFillColor(knRGBA(16, 20, 28, 0.92)); ctx.fillPath()
        ctx.addPath(knRoundedPath(adaptR.insetBy(dx: 0.75, dy: 0.75), radius: 11.25))
        ctx.setStrokeColor(knRGBA(255,255,255,0.34)); ctx.setLineWidth(1.2); ctx.setLineDash(phase: 0, lengths: [5, 4])
        ctx.strokePath(); ctx.restoreGState()
        knCenteredInBox(ctx, [KNSpan(adapterText, font: "PingFangSC-Medium", size: 19, color: KNTheme.silver)], box: adaptR, x: KN_W * 0.5, align: .center)

        let n = nodes.count
        let gap: CGFloat = 16, padX: CGFloat = 44
        let nw = (KN_W - padX * 2 - gap * CGFloat(n - 1)) / CGFloat(n)
        let ny: CGFloat = 338, nh: CGFloat = 176
        let railY = knY(318), firstCX = padX + nw * 0.5, lastCX = KN_W - padX - nw * 0.5

        ctx.saveGState()
        ctx.setStrokeColor(KNTheme.cyan); ctx.setLineWidth(1.6)
        ctx.move(to: CGPoint(x: KN_W * 0.5, y: knY(298))); ctx.addLine(to: CGPoint(x: KN_W * 0.5, y: railY))
        ctx.move(to: CGPoint(x: firstCX, y: railY)); ctx.addLine(to: CGPoint(x: lastCX, y: railY))
        for i in 0..<n {
            let cx = padX + CGFloat(i) * (nw + gap) + nw * 0.5
            ctx.move(to: CGPoint(x: cx, y: railY)); ctx.addLine(to: CGPoint(x: cx, y: knY(ny)))
        }
        ctx.strokePath(); ctx.restoreGState()

        for (i, nd) in nodes.enumerated() {
            let x = padX + CGFloat(i) * (nw + gap)
            let r = knRect(x, ny, nw, nh).integral
            ctx.addPath(knRoundedPath(r, radius: 14))
            ctx.setFillColor(KNTheme.obsidianCard); ctx.fillPath()
            knStrokeCard(ctx, rect: r, radius: 14, color: knRGBA(255,255,255,0.14))
            let bSpans = [KNSpan(nd.badge, font: "PingFangSC-Semibold", size: 13, color: nd.badgeCol)]
            let bw = ceil(knMeasureSpans(bSpans).width) + 22
            let br = knRect(x + 16, ny + 14, bw, 26).integral
            ctx.addPath(knRoundedPath(br, radius: 999))
            ctx.setFillColor(knRGBA(255,255,255,0.08)); ctx.fillPath()
            knCenteredInBox(ctx, bSpans, box: br, x: br.midX, align: .center)
            knText(ctx, [KNSpan(nd.title, font: "HelveticaNeue-Bold", size: 22, color: KNTheme.white)], x: x + 16, y: ny + 50)
            knText(ctx, [KNSpan(nd.sub, font: "PingFangSC-Medium", size: 16, color: KNTheme.silver)], x: x + 16, y: ny + 84)
            knText(ctx, [KNSpan(nd.desc, font: "PingFangSC-Regular", size: 15, color: KNTheme.muted)], x: x + 16, y: ny + 118)
        }
        knText(ctx, [KNSpan(footer, font: "PingFangSC-Semibold", size: 22, color: KNTheme.white)], x: KN_W * 0.5, y: 544, align: .center)
    }
}

// =============================================================================
// 10. L22 · RaaS 商业公式复合卡 (影智科技 Slide 52)
// =============================================================================
public struct KNRaaSModule {
    public let icon: KNIcon; public let iconCol: CGColor; public let title: String
    public let l1: String; public let l2: String; public let foot: String
    public let isRatioHero: Bool; public let bigRatio: String?
    public init(icon: KNIcon, iconCol: CGColor, title: String, l1: String, l2: String, foot: String,
                isRatioHero: Bool = false, bigRatio: String? = nil) {
        self.icon = icon; self.iconCol = iconCol; self.title = title; self.l1 = l1; self.l2 = l2; self.foot = foot
        self.isRatioHero = isRatioHero; self.bigRatio = bigRatio
    }
}
public func drawL22_RaaSFormulaBento(_ ctx: CGContext, titleL: String, titleR: String,
                                     topLeftTag: String, topLeftTitle: String, topLeftSub: String,
                                     topRightTag: String, topRightTitle: String, topRightSub: String,
                                     topRightCode: String, topRightCodeSub: String = "Monthly Recurring Revenue",
                                     midFormula: String, modules: [KNRaaSModule], p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    knAurora(ctx, [
        KNSpan(titleL, font: "PingFangSC-Semibold", size: 36, track: 0.8),
        KNSpan(titleR, font: "PingFangSC-Ultralight", size: 36, track: 0.8)
    ], x: 44, y: 22, align: .left)

    knUnifiedAlpha(ctx, alpha: p) {
        let rL = knRect(44, 88, 304, 158).integral
        knFillGrad(ctx, rect: rL, radius: 14, grad: KNTheme.gradFlameHoriz, angle: 0)
        knText(ctx, [KNSpan(topLeftTag, font: "PingFangSC-Medium", size: 16, color: knRGBA(255,255,255,0.86))], x: 64, y: 108)
        knText(ctx, [KNSpan(topLeftTitle, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: 64, y: 142)
        knText(ctx, [KNSpan(topLeftSub, font: "PingFangSC-Regular", size: 16, color: knRGBA(255,255,255,0.86))], x: 64, y: 194)

        knText(ctx, [KNSpan("+", font: "HelveticaNeue-Light", size: 36, color: KNTheme.white)], x: 372, y: 146, align: .center)

        let rR = knRect(396, 88, 640, 158).integral
        knFillGrad(ctx, rect: rR, radius: 14, grad: KNTheme.gradFlameHoriz, angle: 0)
        knText(ctx, [KNSpan(topRightTag, font: "PingFangSC-Medium", size: 16, color: knRGBA(255,255,255,0.86))], x: 418, y: 108)
        knText(ctx, [KNSpan(topRightTitle, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: 418, y: 142)
        knText(ctx, [KNSpan(topRightSub, font: "PingFangSC-Regular", size: 16, color: knRGBA(255,255,255,0.88))], x: 418, y: 194)
        knText(ctx, [KNSpan(topRightCode, font: "HelveticaNeue-Bold", size: 46, color: KNTheme.amber, track: 1.5)], x: 1012, y: 112, align: .right)
        knText(ctx, [KNSpan(topRightCodeSub, font: "HelveticaNeue-Light", size: 13, color: knRGBA(255,255,255,0.72))], x: 1012, y: 168, align: .right)

        knText(ctx, [KNSpan(midFormula, font: "PingFangSC-Medium", size: 21, color: KNTheme.white)], x: 44, y: 274)

        let n = modules.count
        let gap: CGFloat = 16
        let mw = (KN_W - 88 - gap * CGFloat(n - 1)) / CGFloat(n)
        let my: CGFloat = 318, mh: CGFloat = 252
        for (i, m) in modules.enumerated() {
            let x = 44 + CGFloat(i) * (mw + gap)
            let r = knRect(x, my, mw, mh).integral
            if m.isRatioHero {
                knFillGrad(ctx, rect: r, radius: 14, grad: KNTheme.gradFlame, angle: 135)
            } else {
                ctx.addPath(knRoundedPath(r, radius: 14))
                ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
                knStrokeCard(ctx, rect: r, radius: 14, color: knRGBA(255,255,255,0.08))
            }
            drawKNIcon(ctx, kind: m.icon, cx: x + 34, cyTop: my + 38, size: 28, color: m.isRatioHero ? KNTheme.white : m.iconCol, lw: 2.2)
            knText(ctx, [KNSpan(m.title, font: "PingFangSC-Semibold", size: 23, color: KNTheme.white)], x: x + 58, y: my + 24)
            if let ratio = m.bigRatio, m.isRatioHero {
                knText(ctx, [KNSpan(ratio, font: "HelveticaNeue-Bold", size: 46, color: KNTheme.white)], x: x + 20, y: my + 84)
                knText(ctx, [KNSpan(m.l1, font: "PingFangSC-Medium", size: 17, color: knRGBA(255,255,255,0.92))], x: x + 20, y: my + 148)
                knText(ctx, [KNSpan(m.l2, font: "PingFangSC-Regular", size: 16, color: knRGBA(255,255,255,0.82))], x: x + 20, y: my + 178)
            } else {
                knText(ctx, [KNSpan(m.l1, font: "PingFangSC-Medium", size: 18, color: KNTheme.white)], x: x + 20, y: my + 88)
                knText(ctx, [KNSpan(m.l2, font: "PingFangSC-Regular", size: 17, color: KNTheme.silver)], x: x + 20, y: my + 122)
            }
            knText(ctx, [KNSpan(m.foot, font: "PingFangSC-Regular", size: 15, color: m.isRatioHero ? knRGBA(255,255,255,0.82) : KNTheme.muted)],
                   x: x + 20, y: my + mh - 34)
        }
    }
}

// =============================================================================
// 11. L23 · 三列技术栈支柱 + 顶栏双巨数徽章 (影智科技 Slide 09)
// =============================================================================
public struct KNTechPillar {
    public let icon: KNIcon; public let title: String; public let sub: String; public let items: [(String, String)]
    public init(icon: KNIcon, title: String, sub: String, items: [(String, String)]) {
        self.icon = icon; self.title = title; self.sub = sub; self.items = items
    }
}
public func drawL23_TechStackPillars(_ ctx: CGContext, title: String, subFlow: String,
                                     stat1: (String, String), stat2: (String, String),
                                     pillars: [KNTechPillar], p: CGFloat = 1.0,
                                     statP: CGFloat? = nil, pillarP: [CGFloat]? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.28))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 38, track: 0.8)], x: 44, y: 22, align: .left, reveal: hp)
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(subFlow, font: "PingFangSC-Medium", size: 17, color: KNTheme.cyan)], x: 44, y: 74)
    }
    let stRaw = statP != nil ? Double(statP!) : knClamp01((Double(p) - 0.10) / 0.32)
    let stP = knEaseBackOut(stRaw)
    let stDy = (1.0 - knClamp01(Double(stP))) * 18.0
    knUnifiedAlpha(ctx, alpha: max(0.30, CGFloat(knClamp01(Double(stP))))) {
        knAurora(ctx, [KNSpan(stat1.0, font: "HelveticaNeue-Bold", size: 40)], x: 694, y: 18 + CGFloat(stDy), align: .left)
        knText(ctx, [KNSpan(stat1.1, font: "PingFangSC-Regular", size: 16, color: KNTheme.silver)], x: 694, y: 66 + CGFloat(stDy))
        knAurora(ctx, [KNSpan(stat2.0, font: "HelveticaNeue-Bold", size: 40)], x: 866, y: 18 + CGFloat(stDy), align: .left)
        knText(ctx, [KNSpan(stat2.1, font: "PingFangSC-Regular", size: 16, color: KNTheme.silver)], x: 866, y: 66 + CGFloat(stDy))
    }

    let n = pillars.count
    let gap: CGFloat = 24
    let pw = (KN_W - 88 - gap * CGFloat(n - 1)) / CGFloat(n)
    for (i, pil) in pillars.enumerated() {
        let sp = pillarP != nil && i < pillarP!.count ? knEaseStage(Double(pillarP![i])) : knEaseStage(knClamp01((Double(p) - 0.12 - Double(i) * 0.16) / 0.42))
        let a = max(0.32, Double(sp))
        let dy = (1.0 - sp) * 34.0
        let x = 44 + CGFloat(i) * (pw + gap)
        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            drawKNIcon(ctx, kind: pil.icon, cx: x + 22, cyTop: 138 + dy, size: 30, color: i == 0 ? KNTheme.mint : (i == 1 ? KNTheme.cyan : KNTheme.cobalt), lw: 2.3)
            knAurora(ctx, [KNSpan(pil.title, font: "PingFangSC-Semibold", size: 24)], x: x + 48, y: 122 + dy, align: .left)
            knText(ctx, [KNSpan(pil.sub, font: "PingFangSC-Regular", size: 16, color: KNTheme.muted)], x: x, y: 162 + dy)

            let pr = knRect(x, 198 + dy, pw, 374).integral
            knFillGrad(ctx, rect: pr, radius: 18, grad: KNTheme.gradFlame, angle: 135)
            for (k, item) in pil.items.prefix(3).enumerated() {
                let ip = pillarP != nil ? sp : knEaseOut(knClamp01((Double(p) - 0.24 - Double(i) * 0.14 - Double(k) * 0.08) / 0.30))
                let iy = 224 + dy + CGFloat(k) * 114 + (1.0 - ip) * 10.0
                knUnifiedAlpha(ctx, alpha: max(0.35, ip)) {
                    knText(ctx, [KNSpan(item.0, font: "PingFangSC-Semibold", size: 22, color: KNTheme.white)], x: x + 24, y: iy)
                    knText(ctx, [KNSpan(item.1, font: "PingFangSC-Regular", size: 17, color: knRGBA(255,255,255,0.86))], x: x + 24, y: iy + 36)
                    if k < pil.items.prefix(3).count - 1 {
                        ctx.setFillColor(knRGBA(255,255,255,0.16)); ctx.fill(knRect(x + 24, iy + 88, pw - 48, 1.0))
                    }
                }
            }
        }
    }
}

// =============================================================================
// 12–13. L24a · 无框 VS 双栏对照 & L24b · 3×2 极光胶囊机会矩阵 (产品分享 Slide 28 / 21)
// =============================================================================
public func drawL24_MinimalVS(_ ctx: CGContext, leftTitle: String, leftItems: [String],
                              rightEyebrow: String, rightMid: String, rightHero1: String, rightHero2: String,
                              p: CGFloat = 1.0, leftItemP: [CGFloat]? = nil, vsPExplicit: CGFloat? = nil, rightP: [CGFloat]? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let lp0 = knEaseOut(knClamp01(Double(p) / 0.22))
    knUnifiedAlpha(ctx, alpha: max(0.35, lp0)) {
        knText(ctx, [KNSpan(leftTitle, font: "PingFangSC-Ultralight", size: 36, color: KNTheme.silver, track: 1.5)], x: 76 - (1.0 - lp0) * 20, y: 108)
    }
    for (i, item) in leftItems.prefix(6).enumerated() {
        let sp = leftItemP != nil && i < leftItemP!.count ? knEaseStage(Double(leftItemP![i])) : knEaseStage(knClamp01((Double(p) - 0.05 - Double(i) * 0.07) / 0.28))
        let dx = (1.0 - sp) * -26.0
        knUnifiedAlpha(ctx, alpha: max(0.28, sp)) {
            knText(ctx, [KNSpan(item, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: 76 + dx, y: 188 + CGFloat(i) * 52)
        }
    }
    let vsP = vsPExplicit != nil ? knEaseBackOut(Double(vsPExplicit!)) : knEaseBackOut(knClamp01((Double(p) - 0.34) / 0.26))
    let vsA = max(0.28, knClamp01(Double(vsP)))
    let vsDy = (1.0 - knClamp01(Double(vsP))) * 18.0
    knUnifiedAlpha(ctx, alpha: CGFloat(vsA)) {
        knText(ctx, [KNSpan("VS", font: "HelveticaNeue-UltraLight", size: 112, color: KNTheme.cobalt, track: 4.0)], x: 526, y: 248 + CGFloat(vsDy), align: .center)
    }
    let r0 = rightP != nil && rightP!.count >= 1 ? knEaseOut(Double(rightP![0])) : knEaseOut(knClamp01((Double(p) - 0.44) / 0.26))
    let r1 = rightP != nil && rightP!.count >= 2 ? knEaseStage(Double(rightP![1])) : knEaseStage(knClamp01((Double(p) - 0.56) / 0.28))
    let r2 = rightP != nil && rightP!.count >= 3 ? knEaseStage(Double(rightP![2])) : knEaseStage(knClamp01((Double(p) - 0.68) / 0.28))
    knUnifiedAlpha(ctx, alpha: max(0.28, r0)) {
        knText(ctx, [KNSpan(rightEyebrow, font: "PingFangSC-Ultralight", size: 34, color: KNTheme.silver, track: 1.2)], x: 656 + (1.0 - r0) * 24, y: 112)
        knText(ctx, [KNSpan(rightMid, font: "PingFangSC-Ultralight", size: 68, color: KNTheme.white, track: 2.0)], x: 656 + (1.0 - r0) * 28, y: 174)
    }
    // NEVER clip half-characters! Show intact pre-lit skeleton at 0.26 alpha, illuminate smoothly to 1.0!
    knUnifiedAlpha(ctx, alpha: max(0.26, r1)) {
        knAurora(ctx, [KNSpan(rightHero1, font: "PingFangSC-Semibold", size: 66, track: 2.0)], x: 656, y: 282 + (1.0 - r1) * 16, align: .left, reveal: 1.0)
    }
    knUnifiedAlpha(ctx, alpha: max(0.24, r2)) {
        knAurora(ctx, [KNSpan(rightHero2, font: "PingFangSC-Semibold", size: 68, track: 2.0)], x: 656, y: 374 + (1.0 - r2) * 16, align: .left, reveal: 1.0)
    }
}

public func drawL24b_PillMatrix(_ ctx: CGContext, eyebrow: String, title: String,
                                pills: [String], highlightIndices: Set<Int> = [], p: CGFloat = 1.0,
                                pillP: [CGFloat]? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.24))
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(eyebrow, font: "PingFangSC-Ultralight", size: 24, color: KNTheme.cyan, track: 8.0)], x: KN_W * 0.5, y: 54, align: .center)
    }
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Ultralight", size: 68, track: 3.0)], x: KN_W * 0.5, y: 102, align: .center, reveal: hp)

    let cols = 3, gapX: CGFloat = 34, gapY: CGFloat = 34, padX: CGFloat = 68
    let pw = (KN_W - padX * 2 - gapX * 2) / 3.0, ph: CGFloat = 114, startY: CGFloat = 256
    for (i, label) in pills.prefix(6).enumerated() {
        let rawSp = pillP != nil && i < pillP!.count ? Double(pillP![i]) : knClamp01((Double(p) - 0.12 - Double(i) * 0.11) / 0.32)
        let sp = knEaseBackOut(rawSp)
        let cSp = CGFloat(knClamp01(Double(sp)))
        let rIdx = i / cols, cIdx = i % cols
        let x = padX + CGFloat(cIdx) * (pw + gapX)
        let y = startY + CGFloat(rIdx) * (ph + gapY) + (1.0 - cSp) * 26.0
        let sc = knLerp(0.92, 1.0, cSp)
        let w = pw * sc, h = ph * sc
        let rect = knRect(x + (pw - w) * 0.5, y + (ph - h) * 0.5, w, h).integral
        let isHi = highlightIndices.contains(i)
        // Auto-fit pill typography so 7-8 char labels NEVER overflow the capsule!
        var fs: CGFloat = 30
        var trk: CGFloat = 1.2
        let fontName = isHi ? "PingFangSC-Semibold" : "PingFangSC-Light"
        while fs > 20 && knMeasureSpans([KNSpan(label, font: fontName, size: fs, track: trk)]).width > (w - 32) {
            fs -= 1.5
            trk = max(0.3, trk - 0.2)
        }
        knUnifiedAlpha(ctx, alpha: max(0.30, cSp)) {
            knFillGrad(ctx, rect: rect, radius: h * 0.5, grad: isHi ? KNTheme.gradAurora : KNTheme.gradPillBlue, angle: 0)
            knCenteredInBox(ctx, [
                KNSpan(label, font: fontName, size: fs,
                       color: isHi ? KNTheme.inkDark : KNTheme.white, track: trk)
            ], box: rect, x: rect.midX, align: .center)
        }
    }
}

// =============================================================================
// 14–15. L25a · 斜杠 / 极细多栏层级 & L25b · 三列年代里程碑轴 (产品分享 Slide 14 / 07)
// =============================================================================
public struct KNSlashCol {
    public let title: String; public let en: String; public let lines: [String]
    public init(title: String, en: String, lines: [String]) { self.title = title; self.en = en; self.lines = lines }
}
public func drawL25_SlashHierarchy(_ ctx: CGContext, title: String, cols: [KNSlashCol], p: CGFloat = 1.0, colP: [CGFloat]? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.24))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Ultralight", size: 70, track: 4.0)], x: KN_W * 0.5, y: 54, align: .center, reveal: hp)

    let n = cols.count, gap: CGFloat = 28, padX: CGFloat = 56
    let cw = (KN_W - padX * 2 - gap * CGFloat(n - 1)) / CGFloat(n)
    for (i, col) in cols.enumerated() {
        let sp = colP != nil && i < colP!.count ? knEaseStage(Double(colP![i])) : knEaseStage(knClamp01((Double(p) - 0.14 - Double(i) * 0.18) / 0.40))
        let dy = (1.0 - sp) * 32.0
        let x = padX + CGFloat(i) * (cw + gap)
        knUnifiedAlpha(ctx, alpha: max(0.30, sp)) {
            knAurora(ctx, [KNSpan("/ " + col.title, font: "PingFangSC-Ultralight", size: 34, track: 1.0)], x: x, y: 204 + dy, align: .left)
            knText(ctx, [KNSpan(col.en, font: "HelveticaNeue-UltraLight", size: 22, color: knRGBA(96, 152, 198, 0.80))], x: x + 16, y: 264 + dy)
            ctx.setFillColor(knRGBA(57, 255, 176, 0.36)); ctx.fill(knRect(x + 16, 304 + dy, max(6, 52 * sp), 2.0))
            for (li, ln) in col.lines.prefix(4).enumerated() {
                let lp = colP != nil ? sp : knEaseOut(knClamp01((Double(p) - 0.24 - Double(i) * 0.16 - Double(li) * 0.06) / 0.26))
                knUnifiedAlpha(ctx, alpha: max(0.30, lp)) {
                    knText(ctx, [KNSpan(ln, font: "PingFangSC-Light", size: 21, color: KNTheme.silver)], x: x + 16, y: 326 + dy + CGFloat(li) * 40 + (1.0 - lp) * 10)
                }
            }
        }
    }
}

public struct KNEraCol {
    public let icon: KNIcon; public let years: String; public let role: String; public let tagline: String; public let bullets: [String]
    public init(icon: KNIcon, years: String, role: String, tagline: String, bullets: [String]) {
        self.icon = icon; self.years = years; self.role = role; self.tagline = tagline; self.bullets = bullets
    }
}
public func drawL25b_EraTimeline(_ ctx: CGContext, titleCN: String, titleEN: String, eras: [KNEraCol], p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    knUnifiedAlpha(ctx, alpha: p) {
        knAurora(ctx, [
            KNSpan(titleCN, font: "PingFangSC-Ultralight", size: 46, track: 2.0),
            KNSpan("  " + titleEN, font: "HelveticaNeue-LightItalic", size: 46, track: 1.5)
        ], x: KN_W * 0.5, y: 34, align: .center)
        let n = eras.count, gap: CGFloat = 38, padX: CGFloat = 68
        let cw = (KN_W - padX * 2 - gap * CGFloat(n - 1)) / CGFloat(n)
        for (i, era) in eras.enumerated() {
            let x = padX + CGFloat(i) * (cw + gap)
            drawKNIcon(ctx, kind: era.icon, cx: x + 20, cyTop: 152, size: 36, color: KNTheme.white, lw: 2.0)
            knAurora(ctx, [KNSpan(era.years, font: "HelveticaNeue-UltraLight", size: 46, track: 1.0)], x: x, y: 194, align: .left)
            knAurora(ctx, [KNSpan(era.role, font: "PingFangSC-Semibold", size: 28)], x: x, y: 254, align: .left)
            knText(ctx, [KNSpan(era.tagline, font: "PingFangSC-Ultralight", size: 23, color: knRGBA(116, 178, 224, 0.88))], x: x, y: 306)
            ctx.setFillColor(knRGBA(255,255,255,0.12)); ctx.fill(knRect(x, 356, cw - 20, 1.0))
            for (bi, b) in era.bullets.prefix(3).enumerated() {
                knText(ctx, [KNSpan("○  " + b, font: "PingFangSC-Light", size: 19, color: KNTheme.silver)], x: x, y: 378 + CGFloat(bi) * 44)
            }
        }
    }
}

// =============================================================================
// 16–17. L26a · 左巨标右 ▶ 跃迁 & L26b · 双层左粗标右空心圆点框架 (产品分享 Slide 72 / 74)
// =============================================================================
public func drawL26_HeroArrowShift(_ ctx: CGContext, leftLine1: String, leftLine2: String,
                                   rightEyebrow: String, colL: String, colR: String,
                                   rows: [(String, String)], footer: String, p: CGFloat = 1.0,
                                   rowP: [CGFloat]? = nil, footerP: CGFloat? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let lp = knEaseStage(knClamp01(Double(p) / 0.30))
    knUnifiedAlpha(ctx, alpha: max(0.35, lp)) {
        knAurora(ctx, [KNSpan(leftLine1, font: "PingFangSC-Semibold", size: 74, track: 1.8)], x: 60, y: 178 + (1.0 - lp) * 18, align: .left, reveal: 1.0)
        knAurora(ctx, [KNSpan(leftLine2, font: "PingFangSC-Semibold", size: 74, track: 1.8)], x: 60, y: 274 + (1.0 - lp) * 18, align: .left, reveal: 1.0)
    }
    let hp = knEaseOut(knClamp01((Double(p) - 0.14) / 0.26))
    knUnifiedAlpha(ctx, alpha: max(0.30, hp)) {
        knText(ctx, [KNSpan(rightEyebrow, font: "PingFangSC-Ultralight", size: 26, color: KNTheme.silver)], x: 438, y: 98)
        knText(ctx, [KNSpan(colL, font: "PingFangSC-Medium", size: 21, color: KNTheme.muted)], x: 438, y: 158)
        knText(ctx, [KNSpan(colR, font: "PingFangSC-Semibold", size: 21, color: KNTheme.mint)], x: 686, y: 158)
    }
    for (i, row) in rows.prefix(4).enumerated() {
        let sp = rowP != nil && i < rowP!.count ? knEaseStage(Double(rowP![i])) : knEaseStage(knClamp01((Double(p) - 0.22 - Double(i) * 0.13) / 0.32))
        let dx = (1.0 - sp) * -24.0
        let ry = 210 + CGFloat(i) * 58
        knUnifiedAlpha(ctx, alpha: max(0.28, sp)) {
            knText(ctx, [KNSpan(row.0, font: "PingFangSC-Regular", size: 21, color: KNTheme.silver)], x: 438 + dx, y: ry)
            knText(ctx, [KNSpan("▶", font: "PingFangSC-Semibold", size: 15, color: KNTheme.mint)], x: 646 + dx * 0.5, y: ry + 4, align: .center)
            knText(ctx, [KNSpan(row.1, font: "PingFangSC-Semibold", size: 21, color: KNTheme.white)], x: 686 - dx * 0.5, y: ry)
        }
    }
    let fp = footerP != nil ? knEaseOut(Double(footerP!)) : knEaseOut(knClamp01((Double(p) - 0.72) / 0.26))
    knUnifiedAlpha(ctx, alpha: max(0.25, fp)) {
        knText(ctx, [KNSpan(footer, font: "PingFangSC-Semibold", size: 21, color: KNTheme.white)], x: KN_W * 0.5, y: 492 + (1.0 - fp) * 14, align: .center)
    }
}

public struct KNRailSection {
    public let leftTitle1: String; public let leftTitle2: String?; public let items: [(String, String)]
    public init(leftTitle1: String, leftTitle2: String? = nil, items: [(String, String)]) {
        self.leftTitle1 = leftTitle1; self.leftTitle2 = leftTitle2; self.items = items
    }
}
public func drawL26b_TwoTierRailList(_ ctx: CGContext, title: String, sections: [KNRailSection], p: CGFloat = 1.0, itemP: [CGFloat]? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.24))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 54, track: 2.0)], x: KN_W * 0.5, y: 42, align: .center, reveal: hp)
    let secYs: [CGFloat] = [166, 378]
    var flatIdx = 0
    for (si, sec) in sections.prefix(2).enumerated() {
        let sy = secYs[si]
        let sp = itemP != nil && flatIdx < itemP!.count ? knEaseStage(Double(itemP![flatIdx])) : knEaseStage(knClamp01((Double(p) - 0.14 - Double(si) * 0.34) / 0.34))
        let dx = (1.0 - sp) * -26.0
        knUnifiedAlpha(ctx, alpha: max(0.32, sp)) {
            knText(ctx, [KNSpan(sec.leftTitle1, font: "PingFangSC-Semibold", size: 32, color: KNTheme.white)], x: 82 + dx, y: sy)
            if let t2 = sec.leftTitle2 {
                knText(ctx, [KNSpan(t2, font: "PingFangSC-Semibold", size: 32, color: KNTheme.white)], x: 82 + dx, y: sy + 44)
            }
        }
        for (ii, it) in sec.items.prefix(3).enumerated() {
            let bp = itemP != nil && flatIdx < itemP!.count ? knEaseStage(Double(itemP![flatIdx])) : knEaseStage(knClamp01((Double(p) - 0.20 - Double(si) * 0.34 - Double(ii) * 0.10) / 0.30))
            flatIdx += 1
            let iy = sy + CGFloat(ii) * 54 + (1.0 - bp) * 16.0
            knUnifiedAlpha(ctx, alpha: max(0.28, bp)) {
                knText(ctx, [
                    KNSpan("○  ", font: "PingFangSC-Medium", size: 21, color: KNTheme.mint),
                    KNSpan(it.0, font: "PingFangSC-Semibold", size: 22, color: KNTheme.white),
                    KNSpan(it.1.isEmpty ? "" : "：" + it.1, font: "PingFangSC-Light", size: 21, color: KNTheme.silver)
                ], x: 344, y: iy)
            }
        }
        if si == 0 {
            let lp = itemP != nil && itemP!.count >= 3 ? knEaseOut(Double(itemP![2])) : knEaseOut(knClamp01((Double(p) - 0.36) / 0.24))
            ctx.setFillColor(knRGBA(57, 255, 176, 0.24 * max(0.25, lp))); ctx.fill(knRect(82, 344, max(4, 916 * max(0.3, lp)), 1.5))
        }
    }
}

// =============================================================================
// 18–19. L27a · 非对称理念 + 天平/巨字图腾 & L27b · 大字拆解批注幕 (产品分享 Slide 51 / 46)
// =============================================================================
public func drawL27_PhilosophyScale(_ ctx: CGContext, theses: [(String, String)],
                                    topEmblemCN: String, topEmblemEN: String,
                                    leftPoleCN: String, leftPoleEN: String,
                                    rightPoleCN: String, rightPoleEN: String,
                                    bottomAcronym: String, bottomSub: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    knUnifiedAlpha(ctx, alpha: p) {
        for (i, th) in theses.prefix(3).enumerated() {
            let y: CGFloat = 124 + CGFloat(i) * 144
            knText(ctx, [KNSpan(th.0, font: "PingFangSC-Semibold", size: 34, color: KNTheme.white)], x: 64, y: y)
            knText(ctx, [KNSpan(th.1, font: "PingFangSC-Ultralight", size: 21, color: KNTheme.silver)], x: 64, y: y + 52)
        }
        let cx: CGFloat = 786, cy: CGFloat = 304, rad: CGFloat = 186
        ctx.saveGState()
        ctx.setStrokeColor(knRGBA(255,255,255,0.20)); ctx.setLineWidth(1.2)
        ctx.strokeEllipse(in: knRect(cx - rad, cy - rad, rad * 2, rad * 2))
        ctx.setFillColor(knRGBA(255,255,255,0.58))
        for (ax, ay) in [(cx, cy - rad), (cx, cy + rad), (cx - rad, cy), (cx + rad, cy)] {
            ctx.fillEllipse(in: knRect(ax - 3.5, ay - 3.5, 7, 7))
        }
        ctx.restoreGState()

        knText(ctx, [KNSpan(topEmblemCN, font: "PingFangSC-Semibold", size: 34, color: KNTheme.white)], x: cx, y: 60, align: .center)
        knText(ctx, [KNSpan(topEmblemEN, font: "DINCondensed-Bold", size: 22, color: KNTheme.silver, track: 1.5)], x: cx, y: 108, align: .center)
        drawKNIcon(ctx, kind: .scale, cx: cx, cyTop: 268, size: 122, color: KNTheme.white, lw: 3.0)
        knText(ctx, [KNSpan(leftPoleCN, font: "PingFangSC-Semibold", size: 30, color: KNTheme.white, track: 4.0)], x: cx - 182, y: 228, align: .center)
        knText(ctx, [KNSpan(leftPoleEN, font: "DINCondensed-Bold", size: 21, color: KNTheme.silver, track: 1.2)], x: cx - 182, y: 274, align: .center)
        knText(ctx, [KNSpan(rightPoleCN, font: "PingFangSC-Semibold", size: 30, color: KNTheme.white, track: 4.0)], x: cx + 182, y: 228, align: .center)
        knText(ctx, [KNSpan(rightPoleEN, font: "DINCondensed-Bold", size: 21, color: KNTheme.silver, track: 1.2)], x: cx + 182, y: 274, align: .center)
        knAurora(ctx, [KNSpan(bottomAcronym, font: "DINCondensed-Bold", size: 148, track: 5.0)], x: cx, y: 374, align: .center)
        knAurora(ctx, [KNSpan(bottomSub, font: "HelveticaNeue-Medium", size: 18, track: 2.2)], x: cx, y: 534, align: .center)
    }
}

public func drawL27b_KeywordAnatomy(_ ctx: CGContext, tagOverLeft: String, wordLeft: String, wordRight: String,
                                    leftPoints: [String], rightPoints: [String], p: CGFloat = 1.0,
                                    wordLP: CGFloat? = nil, wordRP: CGFloat? = nil, leftPtP: [CGFloat]? = nil, rightPtP: [CGFloat]? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let p0 = knEaseOut(knClamp01(Double(p) / 0.22))
    let pL = wordLP != nil ? knEaseStage(Double(wordLP!)) : knEaseStage(knClamp01((Double(p) - 0.08) / 0.30))
    let pR = wordRP != nil ? knEaseStage(Double(wordRP!)) : knEaseStage(knClamp01((Double(p) - 0.22) / 0.30))
    knUnifiedAlpha(ctx, alpha: max(0.32, p0)) {
        knText(ctx, [KNSpan("【\(tagOverLeft)】", font: "PingFangSC-Medium", size: 24, color: KNTheme.white)], x: 376, y: 74 + (1.0 - p0) * 14, align: .center)
        knText(ctx, [KNSpan("“", font: "Georgia-Bold", size: 96, color: knRGBA(255,255,255,0.22))], x: 156, y: 94)
        knText(ctx, [KNSpan("”", font: "Georgia-Bold", size: 96, color: knRGBA(255,255,255,0.22))], x: 874, y: 94)
    }
    knUnifiedAlpha(ctx, alpha: max(0.30, pL)) {
        knAurora(ctx, [KNSpan(wordLeft, font: "PingFangSC-Ultralight", size: 122, track: 10.0)], x: 368, y: 120 + (1.0 - pL) * 18, align: .center, reveal: 1.0)
    }
    knUnifiedAlpha(ctx, alpha: max(0.28, pR)) {
        knAurora(ctx, [KNSpan(wordRight, font: "PingFangSC-Ultralight", size: 122, track: 10.0)], x: 716, y: 120 + (1.0 - pR) * 18, align: .center, reveal: 1.0)
    }
    for (i, pt) in leftPoints.prefix(4).enumerated() {
        let bp = leftPtP != nil && i < leftPtP!.count ? knEaseStage(Double(leftPtP![i])) : knEaseStage(knClamp01((Double(p) - 0.34 - Double(i) * 0.11) / 0.28))
        knUnifiedAlpha(ctx, alpha: max(0.26, bp)) {
            knText(ctx, [KNSpan("○  " + pt, font: "PingFangSC-Light", size: 22, color: KNTheme.silver)], x: 160, y: 328 + CGFloat(i) * 52 + (1.0 - bp) * 16)
        }
    }
    for (i, pt) in rightPoints.prefix(4).enumerated() {
        let bp = rightPtP != nil && i < rightPtP!.count ? knEaseStage(Double(rightPtP![i])) : knEaseStage(knClamp01((Double(p) - 0.48 - Double(i) * 0.11) / 0.28))
        knUnifiedAlpha(ctx, alpha: max(0.24, bp)) {
            knText(ctx, [KNSpan("○  " + pt, font: "PingFangSC-Light", size: 22, color: KNTheme.silver)], x: 564, y: 328 + CGFloat(i) * 52 + (1.0 - bp) * 16)
        }
    }
}

// =============================================================================
// 20. L28 · 中心辐射生态图 (产品分享1201 Slide 09 / 影智 Slide 63)
// =============================================================================
public enum KNEcoLabelPos { case left, right, below }
public struct KNEcoNode {
    public let photo: CGImage; public let title: String; public let sub: String
    public let angleDeg: CGFloat; public let orbitR: CGFloat; public let labelPos: KNEcoLabelPos
    public init(photo: CGImage, title: String, sub: String, angleDeg: CGFloat, orbitR: CGFloat, labelPos: KNEcoLabelPos) {
        self.photo = photo; self.title = title; self.sub = sub; self.angleDeg = angleDeg; self.orbitR = orbitR; self.labelPos = labelPos
    }
}
public func drawL28_HubSpokeEcosystem(_ ctx: CGContext, centerBrand: String, centerSub1: String, centerSub2: String,
                                      nodes: [KNEcoNode], p: CGFloat = 1.0, dashPhase: CGFloat = 0.0, activeNodeIdx: Int = -1) {
    beginKNStage(ctx, subtleGlow: false)
    let cx: CGFloat = 540, cy: CGFloat = 304
    knUnifiedAlpha(ctx, alpha: p) {
        // 1. Concentric dashed orbits (continuously animated via dashPhase!) + radial spokes
        ctx.saveGState()
        ctx.setStrokeColor(knRGBA(255,255,255,0.24)); ctx.setLineWidth(1.2); ctx.setLineDash(phase: dashPhase, lengths: [3, 4])
        for r in [110.0, 224.0, 352.0] as [CGFloat] {
            ctx.strokeEllipse(in: knRect(cx - r, cy - r, r * 2, r * 2))
        }
        ctx.setStrokeColor(knRGBA(255,255,255,0.42)); ctx.setLineWidth(1.1); ctx.setLineDash(phase: -dashPhase * 0.5, lengths: [2, 3])
        for nd in nodes {
            let rad = nd.angleDeg * .pi / 180.0
            let nx = cx + cos(rad) * nd.orbitR
            let ny = cy - sin(rad) * (nd.orbitR * 0.62)
            ctx.move(to: CGPoint(x: cx, y: knY(cy))); ctx.addLine(to: CGPoint(x: nx, y: knY(ny)))
        }
        ctx.strokePath(); ctx.restoreGState()

        // 2. Center solid black hub (cleanly masks inner spoke ends BEFORE node labels draw!)
        let hubR: CGFloat = 110
        let hRect = knRect(cx - hubR, cy - hubR, hubR * 2, hubR * 2)
        ctx.setFillColor(KNTheme.black); ctx.fillEllipse(in: hRect)
        ctx.saveGState()
        ctx.setStrokeColor(knRGBA(255,255,255,0.52)); ctx.setLineWidth(1.4); ctx.setLineDash(phase: dashPhase, lengths: [3, 3])
        ctx.strokeEllipse(in: hRect); ctx.restoreGState()
        knText(ctx, [KNSpan(centerBrand, font: "HelveticaNeue-Bold", size: 50, color: KNTheme.coral, track: 1.5)], x: cx, y: cy - 56, align: .center)
        knAurora(ctx, [KNSpan(centerSub1, font: "PingFangSC-Semibold", size: 23)], x: cx, y: cy + 8, align: .center)
        knText(ctx, [KNSpan(centerSub2, font: "PingFangSC-Ultralight", size: 17, color: KNTheme.silver)], x: cx, y: cy + 42, align: .center)

        // 3. Outer circular photo nodes & labels on top (optional speech-synced activeNodeIdx glow!)
        for (idx, nd) in nodes.enumerated() {
            let isAct = (activeNodeIdx == idx)
            let rad = nd.angleDeg * .pi / 180.0
            let nx = cx + cos(rad) * nd.orbitR
            let ny = cy - sin(rad) * (nd.orbitR * 0.62)
            let nr: CGFloat = isAct ? 58 : 54
            let nRect = knRect(nx - nr, ny - nr, nr * 2, nr * 2).integral
            knDrawCover(ctx, nd.photo, in: nRect, zoom: isAct ? 1.14 : 1.08, radius: nr)
            ctx.saveGState()
            if isAct {
                ctx.setStrokeColor(KNTheme.mint); ctx.setLineWidth(2.6)
            } else {
                ctx.setStrokeColor(knRGBA(255,255,255,0.48)); ctx.setLineWidth(1.2); ctx.setLineDash(phase: 0, lengths: [3, 3])
            }
            ctx.strokeEllipse(in: nRect); ctx.restoreGState()

            switch nd.labelPos {
            case .right:
                knAurora(ctx, [KNSpan(nd.title, font: "HelveticaNeue-Bold", size: 21)], x: nx + nr + 12, y: ny - 22, align: .left)
                knText(ctx, [KNSpan(nd.sub, font: "PingFangSC-Light", size: 16, color: KNTheme.silver)], x: nx + nr + 12, y: ny + 6, align: .left)
            case .left:
                knAurora(ctx, [KNSpan(nd.title, font: "HelveticaNeue-Bold", size: 21)], x: nx - nr - 12, y: ny - 22, align: .right)
                knText(ctx, [KNSpan(nd.sub, font: "PingFangSC-Light", size: 16, color: KNTheme.silver)], x: nx - nr - 12, y: ny + 6, align: .right)
            case .below:
                knAurora(ctx, [KNSpan(nd.title, font: "HelveticaNeue-Bold", size: 21)], x: nx, y: ny + nr + 10, align: .center)
                knText(ctx, [KNSpan(nd.sub, font: "PingFangSC-Light", size: 16, color: KNTheme.silver)], x: nx, y: ny + nr + 36, align: .center)
            }
        }
    }
}

// =============================================================================
// 21–22. L29a · 双曲线趋势对比 & L29b · 阶梯增长柱状图 + 巨幅 Hero KPI (影智 Slide 53)
// =============================================================================
public func drawL29_DualCurves(_ ctx: CGContext, title: String, subtitle: String,
                               leftEyebrow: String, leftTitle: String, leftSub: String,
                               rightEyebrow: String, rightTitle: String, rightSub: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 40, track: 1.2)], x: 48, y: 30, align: .left)
    knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 21, color: KNTheme.silver)], x: 48, y: 82)

    let gap: CGFloat = 24, cw: CGFloat = (KN_W - 96 - gap) * 0.5, cy: CGFloat = 132, ch: CGFloat = 420
    let rL = knRect(48, cy, cw, ch).integral
    ctx.addPath(knRoundedPath(rL, radius: 20)); ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
    knStrokeCard(ctx, rect: rL, radius: 20, color: knRGBA(244, 72, 48, 0.35), lw: 1.4)
    knText(ctx, [KNSpan(leftEyebrow, font: "HelveticaNeue-Bold", size: 16, color: KNTheme.coral, track: 2.0)], x: 76, y: cy + 26)
    knText(ctx, [KNSpan(leftTitle, font: "PingFangSC-Semibold", size: 34, color: KNTheme.white)], x: 76, y: cy + 52)
    knText(ctx, [KNSpan(leftSub, font: "PingFangSC-Regular", size: 21, color: KNTheme.silver)], x: 76, y: cy + 98)

    let gx0: CGFloat = 80, gw: CGFloat = cw - 64, baseY = knY(cy + ch - 46), maxH: CGFloat = 195
    ctx.setStrokeColor(knRGBA(255,255,255,0.06)); ctx.setLineWidth(1.0)
    for k in 0...3 {
        let yy = baseY + maxH * CGFloat(k) / 3.0
        ctx.move(to: CGPoint(x: gx0, y: yy)); ctx.addLine(to: CGPoint(x: gx0 + gw, y: yy))
    }
    ctx.strokePath()

    let spikeLine = CGMutablePath(), spikeFill = CGMutablePath()
    let steps = 48, endS = max(2, Int(round(CGFloat(steps) * p)))
    for s in 0...endS {
        let u = CGFloat(s) / CGFloat(steps)
        let v = exp(-pow((u - 0.24) / 0.11, 2.0)) * 0.92 + 0.05
        let px = gx0 + gw * u, py = baseY + maxH * v
        if s == 0 { spikeLine.move(to: CGPoint(x: px, y: py)); spikeFill.move(to: CGPoint(x: px, y: baseY)); spikeFill.addLine(to: CGPoint(x: px, y: py)) }
        else { spikeLine.addLine(to: CGPoint(x: px, y: py)); spikeFill.addLine(to: CGPoint(x: px, y: py)) }
        if s == endS { spikeFill.addLine(to: CGPoint(x: px, y: baseY)); spikeFill.closeSubpath() }
    }
    ctx.saveGState(); ctx.addPath(spikeFill); ctx.clip()
    ctx.drawLinearGradient(KNTheme.gradRedArea, start: CGPoint(x: gx0, y: baseY + maxH), end: CGPoint(x: gx0, y: baseY), options: [])
    ctx.restoreGState()
    ctx.saveGState(); ctx.setStrokeColor(KNTheme.coral); ctx.setLineWidth(4.0); ctx.setLineCap(.round)
    ctx.addPath(spikeLine); ctx.strokePath(); ctx.restoreGState()

    let rx = 48 + cw + gap
    let rR = knRect(rx, cy, cw, ch).integral
    ctx.addPath(knRoundedPath(rR, radius: 20)); ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
    knStrokeCard(ctx, rect: rR, radius: 20, color: knRGBA(57, 255, 176, 0.45), lw: 1.6)
    knText(ctx, [KNSpan(rightEyebrow, font: "HelveticaNeue-Bold", size: 16, color: KNTheme.mint, track: 2.0)], x: rx + 28, y: cy + 26)
    knText(ctx, [KNSpan(rightTitle, font: "PingFangSC-Semibold", size: 34, color: KNTheme.white)], x: rx + 28, y: cy + 52)
    knText(ctx, [KNSpan(rightSub, font: "PingFangSC-Regular", size: 21, color: KNTheme.mint)], x: rx + 28, y: cy + 98)

    let rx0 = rx + 32
    ctx.setStrokeColor(knRGBA(255,255,255,0.06)); ctx.setLineWidth(1.0)
    for k in 0...3 {
        let yy = baseY + maxH * CGFloat(k) / 3.0
        ctx.move(to: CGPoint(x: rx0, y: yy)); ctx.addLine(to: CGPoint(x: rx0 + gw, y: yy))
    }
    ctx.strokePath()

    let growLine = CGMutablePath(), growFill = CGMutablePath()
    for s in 0...endS {
        let u = CGFloat(s) / CGFloat(steps)
        let v = 0.08 + 0.84 * pow(u, 1.35) + 0.03 * sin(u * 14.0)
        let px = rx0 + gw * u, py = baseY + maxH * v
        if s == 0 { growLine.move(to: CGPoint(x: px, y: py)); growFill.move(to: CGPoint(x: px, y: baseY)); growFill.addLine(to: CGPoint(x: px, y: py)) }
        else { growLine.addLine(to: CGPoint(x: px, y: py)); growFill.addLine(to: CGPoint(x: px, y: py)) }
        if s == endS { growFill.addLine(to: CGPoint(x: px, y: baseY)); growFill.closeSubpath() }
    }
    ctx.saveGState(); ctx.addPath(growFill); ctx.clip()
    ctx.drawLinearGradient(KNTheme.gradMintArea, start: CGPoint(x: rx0, y: baseY + maxH), end: CGPoint(x: rx0, y: baseY), options: [])
    ctx.restoreGState()
    ctx.saveGState(); ctx.setStrokeColor(KNTheme.mint); ctx.setLineWidth(4.0); ctx.setLineCap(.round)
    ctx.addPath(growLine); ctx.strokePath(); ctx.restoreGState()
}

public struct KNGrowthBar {
    public let year: String; public let valLabel: String; public let ratio: CGFloat; public let color: CGColor
    public init(year: String, valLabel: String, ratio: CGFloat, color: CGColor) {
        self.year = year; self.valLabel = valLabel; self.ratio = ratio; self.color = color
    }
}
public func drawL29b_GrowthBarsKPI(_ ctx: CGContext, titleL: String, titleR: String, chartLabel: String,
                                   bars: [KNGrowthBar], heroPre: String, heroVal: String, heroPost: String,
                                   footer: String, p: CGFloat = 1.0,
                                   barP: [CGFloat]? = nil, kpiP: CGFloat? = nil, footerP: CGFloat? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.22))
    knAurora(ctx, [
        KNSpan(titleL, font: "PingFangSC-Semibold", size: 38, track: 0.8),
        KNSpan("  |  ", font: "PingFangSC-Ultralight", size: 36),
        KNSpan(titleR, font: "PingFangSC-Ultralight", size: 36, track: 1.0)
    ], x: 48, y: 28, align: .left, reveal: hp)
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(chartLabel, font: "PingFangSC-Semibold", size: 22, color: KNTheme.white)], x: 48, y: 102)
    }

    let baseYMW: CGFloat = 456, maxBarH: CGFloat = 258
    let cnt = min(4, bars.count)
    let barW: CGFloat = cnt <= 2 ? 156 : (cnt == 3 ? 114 : 86)
    let gap: CGFloat  = cnt <= 2 ? 142 : (cnt == 3 ? 92 : 78)
    let totalW = CGFloat(cnt) * barW + CGFloat(max(0, cnt - 1)) * gap
    let startX: CGFloat = cnt <= 2 ? (48 + (600 - totalW) * 0.5) : 68
    ctx.setFillColor(knRGBA(255,255,255,0.28)); ctx.fill(knRect(48, baseYMW, max(10, 620 * hp), 1.5))

    for (i, b) in bars.prefix(4).enumerated() {
        let bp = barP != nil && i < barP!.count ? knEaseStage(Double(barP![i])) : knEaseStage(knClamp01((Double(p) - 0.10 - Double(i) * 0.14) / 0.36))
        let bx = startX + CGFloat(i) * (barW + gap)
        let bh = max(10, maxBarH * b.ratio * max(0.08, bp))
        knUnifiedAlpha(ctx, alpha: max(0.32, bp)) {
            let br = knRect(bx, baseYMW - bh, barW, bh).integral
            ctx.addPath(knRoundedPath(br, radius: cnt <= 2 ? 10 : 4))
            ctx.setFillColor(b.color); ctx.fillPath()
            knText(ctx, [KNSpan(b.valLabel, font: "PingFangSC-Semibold", size: cnt <= 2 ? 32 : 26, color: KNTheme.white)], x: bx + barW * 0.5, y: baseYMW - bh - (cnt <= 2 ? 48 : 42), align: .center)
            knText(ctx, [KNSpan(b.year, font: "PingFangSC-Medium", size: cnt <= 2 ? 22 : 20, color: KNTheme.silver)], x: bx + barW * 0.5, y: baseYMW + 16, align: .center)
        }
    }
    let kpRaw = kpiP != nil ? Double(kpiP!) : knClamp01((Double(p) - 0.62) / 0.32)
    let kp = knEaseBackOut(kpRaw)
    let cKp = CGFloat(knClamp01(Double(kp)))
    let kDy = (1.0 - cKp) * 24.0
    knUnifiedAlpha(ctx, alpha: max(0.25, cKp)) {
        knText(ctx, [KNSpan(heroPre, font: "PingFangSC-Medium", size: 22, color: KNTheme.silver)], x: 716, y: 226 + kDy)
        knAurora(ctx, [KNSpan(heroVal, font: "HelveticaNeue-Bold", size: 78, track: 1.0)], x: 712, y: 260 + kDy, align: .left)
        knText(ctx, [KNSpan(heroPost, font: "PingFangSC-Medium", size: 24, color: KNTheme.white)], x: 716, y: 360 + kDy)
    }
    let fp = footerP != nil ? knEaseOut(Double(footerP!)) : knEaseOut(knClamp01((Double(p) - 0.70) / 0.25))
    knUnifiedAlpha(ctx, alpha: max(0.28, fp)) {
        knText(ctx, [KNSpan(footer, font: "PingFangSC-Semibold", size: 22, color: KNTheme.white)], x: 48, y: 528 + (1.0 - fp) * 14)
    }
}

// =============================================================================
// 23–25. L30a · 深青 ROI 测算表 / L30b · 双维场景图标矩阵 / L30c · 城市大字实拍墙
// =============================================================================
public struct KNTableRow {
    public let metric: String; public let cols: [String]; public let isHighlight: Bool
    public init(metric: String, cols: [String], isHighlight: Bool = false) {
        self.metric = metric; self.cols = cols; self.isHighlight = isHighlight
    }
}
public func drawL30_UnitEconTable(_ ctx: CGContext, title: String, subtitle: String,
                                  photo: CGImage, modelName: String, modelSub: String,
                                  headers: [String], rows: [KNTableRow], formulaFoot: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Ultralight", size: 42, track: 1.5)], x: 44, y: 22, align: .left)
    knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 19, color: KNTheme.silver)], x: 44, y: 78)

    knUnifiedAlpha(ctx, alpha: p) {
        let cx: CGFloat = 196, cy: CGFloat = 304, cr: CGFloat = 138
        let pRect = knRect(cx - cr, cy - cr, cr * 2, cr * 2).integral
        knDrawCover(ctx, photo, in: pRect, zoom: 1.06, radius: cr)
        ctx.saveGState()
        ctx.setStrokeColor(knRGBA(255,255,255,0.48)); ctx.setLineWidth(1.4); ctx.setLineDash(phase: 0, lengths: [3, 3])
        ctx.strokeEllipse(in: pRect); ctx.restoreGState()
        knAurora(ctx, [KNSpan(modelName, font: "HelveticaNeue-Bold", size: 28)], x: cx, y: 462, align: .center)
        knText(ctx, [KNSpan(modelSub, font: "PingFangSC-Regular", size: 19, color: KNTheme.silver)], x: cx, y: 500, align: .center)

        let tx: CGFloat = 382, ty: CGFloat = 128, tw: CGFloat = 654
        let totalRows = 1 + rows.count
        let rowH: CGFloat = min(56, 396 / CGFloat(totalRows))
        let th = rowH * CGFloat(totalRows)
        let col0W: CGFloat = 216
        let colW: CGFloat = (tw - col0W) / CGFloat(max(1, headers.count - 1))

        let hRect = knRect(tx, ty, tw, rowH).integral
        ctx.setFillColor(KNTheme.tealHeader); ctx.fill(hRect)
        knCenteredInBox(ctx, [KNSpan(headers[0], font: "PingFangSC-Semibold", size: 18, color: KNTheme.mint)], box: hRect, x: tx + 16, align: .left)
        for ci in 1..<headers.count {
            let colCX = tx + col0W + colW * (CGFloat(ci - 1) + 0.5)
            knCenteredInBox(ctx, [KNSpan(headers[ci], font: "PingFangSC-Semibold", size: 18, color: KNTheme.mint)], box: hRect, x: colCX, align: .center)
        }
        for (ri, row) in rows.enumerated() {
            let ry = ty + rowH * CGFloat(ri + 1)
            let rr = knRect(tx, ry, tw, rowH).integral
            ctx.setFillColor(row.isHighlight ? KNTheme.tealHighlight : (ri % 2 == 0 ? knRGBA(8, 12, 18, 0.95) : knRGBA(14, 18, 26, 0.95)))
            ctx.fill(rr)
            let txtCol = row.isHighlight ? KNTheme.mint : KNTheme.white
            let fnt = row.isHighlight ? "PingFangSC-Semibold" : "PingFangSC-Regular"
            knCenteredInBox(ctx, [KNSpan(row.metric, font: fnt, size: 18, color: txtCol)], box: rr, x: tx + 16, align: .left)
            for (ci, val) in row.cols.enumerated() {
                let colCX = tx + col0W + colW * (CGFloat(ci) + 0.5)
                knCenteredInBox(ctx, [KNSpan(val, font: fnt, size: 18, color: txtCol)], box: rr, x: colCX, align: .center)
            }
            ctx.setFillColor(knRGBA(255,255,255,0.10)); ctx.fill(knRect(tx, ry, tw, 1.0))
        }
        knStrokeCard(ctx, rect: knRect(tx, ty, tw, th), radius: 0, color: knRGBA(255,255,255,0.16), lw: 1.0)
        for ci in 0..<max(1, headers.count - 1) {
            let vx = tx + col0W + colW * CGFloat(ci)
            ctx.setFillColor(knRGBA(255,255,255,0.10)); ctx.fill(knRect(vx, ty, 1.0, th))
        }
        knText(ctx, [KNSpan(formulaFoot, font: "PingFangSC-Regular", size: 18, color: KNTheme.silver)], x: tx, y: ty + th + 18)
    }
}

public struct KNScenarioSide {
    public let tag: String; public let headline: String; public let sub: String; public let themeCol: CGColor
    public let icons: [(KNIcon, String)]; public let specs: [(String, String)]
    public let mantra: String; public let priceNote: String
    public init(tag: String, headline: String, sub: String, themeCol: CGColor,
                icons: [(KNIcon, String)], specs: [(String, String)], mantra: String, priceNote: String) {
        self.tag = tag; self.headline = headline; self.sub = sub; self.themeCol = themeCol
        self.icons = icons; self.specs = specs; self.mantra = mantra; self.priceNote = priceNote
    }
}
public func drawL30b_DualScenarioMatrix(_ ctx: CGContext, title: String, left: KNScenarioSide, right: KNScenarioSide,
                                        footer: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 38, track: 1.0)], x: 48, y: 24, align: .left)
    ctx.saveGState()
    ctx.setStrokeColor(knRGBA(255,255,255,0.22)); ctx.setLineWidth(1.0); ctx.setLineDash(phase: 0, lengths: [2, 3])
    ctx.move(to: CGPoint(x: 48, y: knY(84))); ctx.addLine(to: CGPoint(x: KN_W - 48, y: knY(84)))
    ctx.strokePath(); ctx.restoreGState()

    knUnifiedAlpha(ctx, alpha: p) {
        let sides = [(48.0 as CGFloat, left), (564.0 as CGFloat, right)]
        for (sx, s) in sides {
            knText(ctx, [
                KNSpan(s.tag + "  ", font: "PingFangSC-Semibold", size: 28, color: s.themeCol),
                KNSpan(s.headline, font: "PingFangSC-Medium", size: 24, color: KNTheme.white)
            ], x: sx, y: 102)
            knText(ctx, [KNSpan(s.sub, font: "PingFangSC-Regular", size: 18, color: KNTheme.muted)], x: sx, y: 142)

            let icW: CGFloat = 468 / CGFloat(max(1, s.icons.count))
            for (k, ic) in s.icons.enumerated() {
                let icx = sx + icW * (CGFloat(k) + 0.5)
                drawKNIcon(ctx, kind: ic.0, cx: icx, cyTop: 204, size: 36, color: s.themeCol, lw: 2.2)
                knText(ctx, [KNSpan(ic.1, font: "PingFangSC-Medium", size: 18, color: KNTheme.silver)], x: icx, y: 234, align: .center)
            }
            for (ri, sp) in s.specs.prefix(3).enumerated() {
                let ry = 290 + CGFloat(ri) * 56
                knText(ctx, [KNSpan(sp.0, font: "PingFangSC-Semibold", size: 18, color: s.themeCol)], x: sx, y: ry)
                knText(ctx, [KNSpan(sp.1, font: "PingFangSC-Regular", size: 18, color: KNTheme.silver)], x: sx + 114, y: ry)
            }
            ctx.setFillColor(knRGBA(255,255,255,0.10)); ctx.fill(knRect(sx, 468, 464, 1.0))
            knText(ctx, [KNSpan(s.mantra, font: "PingFangSC-Semibold", size: 28, color: s.themeCol, track: 2.0)], x: sx, y: 486)
            knText(ctx, [KNSpan(s.priceNote, font: "PingFangSC-Regular", size: 18, color: KNTheme.silver)], x: sx + 188, y: 494)
        }
        knText(ctx, [KNSpan(footer, font: "PingFangSC-Semibold", size: 20, color: KNTheme.white)], x: 48, y: 554)
    }
}

public struct KNCityTile {
    public let photo: CGImage; public let enCity: String; public let cnCity: String; public let venue: String
    public init(photo: CGImage, enCity: String, cnCity: String, venue: String) {
        self.photo = photo; self.enCity = enCity; self.cnCity = cnCity; self.venue = venue
    }
}
public func drawL30c_CityPhotoWall(_ ctx: CGContext, line1Pre: String, stat1: String, line1Post: String,
                                   line2Pre: String, stat2: String, line2Post: String,
                                   tiles: [KNCityTile], p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: false)
    knText(ctx, [
        KNSpan(line1Pre, font: "PingFangSC-Ultralight", size: 42, color: KNTheme.white),
        KNSpan(stat1, font: "PingFangSC-Semibold", size: 46, color: KNTheme.mint),
        KNSpan(line1Post, font: "PingFangSC-Ultralight", size: 42, color: KNTheme.white)
    ], x: KN_W * 0.5, y: 20, align: .center)
    knText(ctx, [
        KNSpan(line2Pre, font: "PingFangSC-Ultralight", size: 38, color: KNTheme.white),
        KNSpan(stat2, font: "PingFangSC-Semibold", size: 42, color: KNTheme.cyan),
        KNSpan(line2Post, font: "PingFangSC-Ultralight", size: 38, color: KNTheme.white)
    ], x: KN_W * 0.5, y: 78, align: .center)

    let cols = 3, rows = 2, topY: CGFloat = 148, gap: CGFloat = 6
    let tw = (KN_W - gap * CGFloat(cols - 1)) / CGFloat(cols)
    let th = (KN_H - topY - gap * CGFloat(rows - 1)) / CGFloat(rows)

    knUnifiedAlpha(ctx, alpha: p) {
        for (i, tile) in tiles.prefix(6).enumerated() {
            let r = i / cols, c = i % cols
            let x = CGFloat(c) * (tw + gap), y = topY + CGFloat(r) * (th + gap)
            let rect = knRect(x, y, tw, th).integral
            knDrawCover(ctx, tile.photo, in: rect, zoom: 1.06)
            let sc = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.42), knRGBA(0,0,0,0.12), knRGBA(0,0,0,0.78)] as CFArray, locations: [0.0, 0.45, 1.0])!
            ctx.saveGState(); ctx.clip(to: rect)
            ctx.drawLinearGradient(sc, start: CGPoint(x: rect.midX, y: rect.maxY), end: CGPoint(x: rect.midX, y: rect.minY), options: [])
            ctx.restoreGState()

            knText(ctx, [KNSpan(tile.enCity, font: "DINCondensed-Bold", size: 54, color: knRGBA(255,255,255,0.94), track: 1.5)],
                   x: x + 14, y: y + 8, shadow: true)
            let pillR = knRect(x + 14, y + th - 72, 118, 34).integral
            knFillGrad(ctx, rect: pillR, radius: 17, grad: KNTheme.gradAurora, angle: 0)
            knCenteredInBox(ctx, [KNSpan(tile.cnCity, font: "PingFangSC-Semibold", size: 19, color: KNTheme.white)], box: pillR, x: pillR.midX, align: .center)
            knText(ctx, [KNSpan(tile.venue, font: "PingFangSC-Medium", size: 17, color: knRGBA(255,255,255,0.92))],
                   x: x + 16, y: y + th - 30, shadow: true)
        }
    }
}


// =============================================================================
// MODE A · 9:16 VERTICAL STUDIO ENGINE (1080x1920 Native + Enhanced Mounts)
// Turns ALL 30 Layouts (L01–L30) into rich, full-height 9:16 vertical screens!
// Eliminates "16:9 box floating in empty black void" via vertical bottom anchors
// (live photo strips, dual/triple thumbnail strips, KPI bars, flame quote strips).
// =============================================================================

public let KN_VW: CGFloat = 1080.0
public let KN_VH: CGFloat = 1920.0

public func knVRect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
    CGRect(x: x, y: KN_VH - y - h, width: w, height: h)
}
public func knVY(_ y: CGFloat) -> CGFloat { KN_VH - y }

@discardableResult
public func knVText(_ ctx: CGContext, _ spans: [KNSpan], x: CGFloat, yTop: CGFloat,
                    align: KNAlign = .left, shadow: Bool = false) -> CGSize {
    let line = CTLineCreateWithAttributedString(knMakeAttr(spans))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(line, &a, &d, &l))
    let baseY = KN_VH - yTop - a
    var dx = x
    if align == .center { dx = x - w * 0.5 } else if align == .right { dx = x - w }
    ctx.saveGState(); ctx.textMatrix = .identity
    if shadow {
        let dark = CTLineCreateWithAttributedString(knMakeAttr(spans.map {
            KNSpan($0.text, font: $0.font, size: $0.size, color: knRGBA(0,0,0,0.84), track: $0.track)
        }))
        for (ox, oy) in [(0.0,-2.5), (-1.5,-1.5), (1.5,-1.5), (0.0,1.5)] {
            ctx.textPosition = CGPoint(x: dx + CGFloat(ox), y: baseY + CGFloat(oy))
            CTLineDraw(dark, ctx)
        }
    }
    ctx.textPosition = CGPoint(x: dx, y: baseY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return CGSize(width: w, height: a + d)
}

public func knVAurora(_ ctx: CGContext, _ spans: [KNSpan], x: CGFloat, yTop: CGFloat, align: KNAlign = .left) {
    let whiteLine = CTLineCreateWithAttributedString(knMakeAttr(spans.map {
        KNSpan($0.text, font: $0.font, size: $0.size, color: KNTheme.white, track: $0.track)
    }))
    var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
    let w = CGFloat(CTLineGetTypographicBounds(whiteLine, &a, &d, &l))
    let h = a + d; let pad: CGFloat = 18
    let mw = max(Int(ceil(w + pad * 2)), 4), mh = max(Int(ceil(h + pad * 2)), 4)
    guard let mctx = CGContext(data: nil, width: mw, height: mh, bitsPerComponent: 8, bytesPerRow: mw * 4,
                               space: knCSRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
    mctx.setAllowsAntialiasing(true); mctx.setShouldSmoothFonts(true)
    mctx.textMatrix = .identity; mctx.textPosition = CGPoint(x: pad, y: pad + d)
    CTLineDraw(whiteLine, mctx)
    guard let maskImg = mctx.makeImage() else { return }
    var dx = x
    if align == .center { dx = x - w * 0.5 } else if align == .right { dx = x - w }
    let tr = CGRect(x: dx - pad, y: KN_VH - yTop - h - pad, width: CGFloat(mw), height: CGFloat(mh))
    ctx.saveGState(); ctx.clip(to: tr, mask: maskImg)
    ctx.drawLinearGradient(KNTheme.gradAurora, start: CGPoint(x: dx, y: tr.midY), end: CGPoint(x: dx + w, y: tr.midY),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
}

public func drawModeABackdrop(_ ctx: CGContext, bgTex: CGImage? = nil, bgAlpha: CGFloat = 0.0,
                              radialCenterGlow: Bool = false, verticalWatermark: String? = nil) {
    ctx.setFillColor(KNTheme.black)
    ctx.fill(CGRect(x: 0, y: 0, width: KN_VW, height: KN_VH))
    if let tex = bgTex, bgAlpha > 0.01 {
        let tr = knVRect(0, 0, KN_VW, 1180)
        ctx.saveGState(); ctx.setAlpha(bgAlpha)
        knDrawCover(ctx, tex, in: tr, zoom: 1.05)
        ctx.restoreGState()
        let fo = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.44), knRGBA(0,0,0,0.18), knRGBA(0,0,0,1.0)] as CFArray, locations: [0.0, 0.38, 1.0])!
        ctx.saveGState(); ctx.clip(to: tr)
        ctx.drawLinearGradient(fo, start: CGPoint(x: KN_VW*0.5, y: tr.maxY), end: CGPoint(x: KN_VW*0.5, y: tr.minY), options: [])
        ctx.restoreGState()
    }
    if radialCenterGlow {
        let g = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(18, 112, 104, 0.30), knRGBA(8, 34, 48, 0.14), knRGBA(0,0,0,0.0)] as CFArray, locations: [0.0, 0.44, 1.0])!
        ctx.drawRadialGradient(g, startCenter: CGPoint(x: KN_VW*0.5, y: knVY(880)), startRadius: 0,
                               endCenter: CGPoint(x: KN_VW*0.5, y: knVY(880)), endRadius: 720, options: [.drawsBeforeStartLocation])
    } else {
        let gTop = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(14, 58, 72, 0.22), knRGBA(0,0,0,0.0)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawRadialGradient(gTop, startCenter: CGPoint(x: 840, y: knVY(280)), startRadius: 0,
                               endCenter: CGPoint(x: 840, y: knVY(280)), endRadius: 640, options: [.drawsBeforeStartLocation])
        let gBot = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(12, 46, 40, 0.14), knRGBA(0,0,0,0.0)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawRadialGradient(gBot, startCenter: CGPoint(x: 200, y: knVY(1440)), startRadius: 0,
                               endCenter: CGPoint(x: 200, y: knVY(1440)), endRadius: 580, options: [.drawsBeforeStartLocation])
    }
    if let wm = verticalWatermark {
        var curY: CGFloat = 430
        for ch in Array(wm) {
            let attr = NSAttributedString(string: String(ch), attributes: [
                .font: knCTFont("PingFangSC-Semibold", 112),
                .strokeColor: knRGBA(255,255,255, radialCenterGlow ? 0.14 : 0.075),
                .strokeWidth: 1.5,
                .foregroundColor: knRGBA(0,0,0,0)
            ])
            let line = CTLineCreateWithAttributedString(attr)
            var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
            _ = CTLineGetTypographicBounds(line, &a, &d, &l)
            ctx.saveGState(); ctx.textMatrix = .identity
            ctx.textPosition = CGPoint(x: 18, y: KN_VH - curY - a)
            CTLineDraw(line, ctx); ctx.restoreGState()
            curY += 126
        }
    }
}

public func drawModeATopHeader(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String?, hostImg: CGImage?) {
    // v6.3 Option B Golden-Center Geometry (+135px shift, cleanly below Y=210 notch/platform tab bar!)
    knVText(ctx, [KNSpan(tag, font: "HelveticaNeue-Medium", size: 20, color: knRGBA(255,255,255,0.34), track: 3.4)], x: 48, yTop: 274)
    let lr = knVRect(48, 306, 340, 1.2)
    let lg = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(57,255,176,0.38), knRGBA(255,255,255,0.0)] as CFArray, locations: [0.0, 1.0])!
    ctx.saveGState(); ctx.clip(to: lr)
    ctx.drawLinearGradient(lg, start: CGPoint(x: lr.minX, y: lr.midY), end: CGPoint(x: lr.maxX, y: lr.midY), options: [])
    ctx.restoreGState()

    var pSpans = [KNSpan(pillPrimary, font: "PingFangSC-Semibold", size: 29, color: KNTheme.white, track: 0.6)]
    if let sec = pillSec, !sec.isEmpty {
        pSpans.append(KNSpan("  ·  ", font: "PingFangSC-Regular", size: 29, color: knRGBA(255,255,255,0.35)))
        pSpans.append(KNSpan(sec, font: "PingFangSC-Medium", size: 29, color: KNTheme.silver, track: 0.5))
    }
    let pw = min(730, ceil(knMeasureSpans(pSpans).width) + 92)
    let pr = knVRect(48, 338, pw, 62).integral
    ctx.addPath(knRoundedPath(pr, radius: 31)); ctx.setFillColor(knRGBA(16, 20, 28, 0.90)); ctx.fillPath()
    knStrokeCard(ctx, rect: pr, radius: 31, color: knRGBA(255,255,255,0.16), lw: 1.4)
    ctx.setFillColor(knRGBA(57,255,176,0.28)); ctx.fillEllipse(in: CGRect(x: pr.minX + 18, y: pr.midY - 12, width: 24, height: 24))
    ctx.setFillColor(KNTheme.mint); ctx.fillEllipse(in: CGRect(x: pr.minX + 24, y: pr.midY - 6, width: 12, height: 12))
    knCenteredInBox(ctx, pSpans, box: pr, x: pr.minX + 54, align: .left)

    if let host = hostImg {
        let outer = knVRect(846, 296, 186, 186).integral
        ctx.saveGState(); ctx.addEllipse(in: outer); ctx.clip()
        ctx.drawLinearGradient(KNTheme.gradAurora, start: CGPoint(x: outer.minX, y: outer.maxY), end: CGPoint(x: outer.maxX, y: outer.minY), options: [])
        ctx.restoreGState()
        knDrawCover(ctx, host, in: outer.insetBy(dx: 5, dy: 5), zoom: 1.36, focusX: 0.44, focusY: 0.39, radius: 88)
    }
}

public func drawModeASubtitle(_ ctx: CGContext, raw: String, yTop: CGFloat = 1488) {
    var spans: [KNSpan] = []
    var cur = ""; var inB = false
    for ch in raw {
        if ch == "[" {
            if !cur.isEmpty { spans.append(KNSpan(cur, size: 46, color: KNTheme.white, track: 1.0)); cur = "" }
            inB = true
        } else if ch == "]" {
            if !cur.isEmpty { spans.append(KNSpan(cur, size: 49, color: KNTheme.mint, track: 1.3)); cur = "" }
            inB = false
        } else { cur.append(ch) }
    }
    if !cur.isEmpty { spans.append(KNSpan(cur, size: inB ? 49 : 46, color: inB ? KNTheme.mint : KNTheme.white, track: 1.0)) }
    knVText(ctx, spans, x: KN_VW * 0.5, yTop: yTop, align: .center, shadow: true)
}

public func drawModeABottomIPDock(_ ctx: CGContext) {
    ctx.setFillColor(KNTheme.black)
    ctx.fill(knVRect(0, 1620, KN_VW, 300))
    let hairline = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(255,255,255,0.0), knRGBA(255,255,255,0.22), knRGBA(57,255,176,0.42), knRGBA(255,255,255,0.22), knRGBA(255,255,255,0.0)] as CFArray,
        locations: [0.0, 0.24, 0.50, 0.76, 1.0]
    )!
    let lr = knVRect(42, 1619, KN_VW - 84, 2.0)
    ctx.saveGState(); ctx.clip(to: lr)
    ctx.drawLinearGradient(hairline, start: CGPoint(x: lr.minX, y: lr.midY), end: CGPoint(x: lr.maxX, y: lr.midY), options: [])
    ctx.restoreGState()

    let spans = [
        KNSpan("唐沐", font: "PingFangSC-Semibold", size: 30, color: KNTheme.white, track: 1.0),
        KNSpan("  ｜  ", font: "PingFangSC-Ultralight", size: 28, color: knRGBA(255,255,255,0.32)),
        KNSpan("影智", font: "PingFangSC-Medium", size: 28, color: KNTheme.silver, track: 0.6),
        KNSpan("XBOT", font: "HelveticaNeue-Bold", size: 29, color: KNTheme.coral, track: 0.8),
        KNSpan("· 创始人&CEO", font: "PingFangSC-Regular", size: 27, color: KNTheme.muted, track: 0.4)
    ]
    let capW = ceil(knMeasureSpans(spans).width) + 72
    let capR = knVRect((KN_VW - capW) * 0.5, 1620 - 31, capW, 62).integral
    knFillGrad(ctx, rect: capR, radius: 31, grad: KNTheme.gradCoolSlate, angle: 180)
    knStrokeCard(ctx, rect: capR, radius: 31, color: knRGBA(255,255,255,0.17), lw: 1.4)
    knCenteredInBox(ctx, spans, box: capR, x: KN_VW * 0.5, align: .center)
}

public func drawModeAMediaCard(_ ctx: CGContext, img: CGImage, rect: CGRect, radius: CGFloat = 22,
                               zoom: CGFloat = 1.04, focusX: CGFloat = 0.5, focusY: CGFloat = 0.48,
                               bottomScrim: Bool = true, liveBadge: String? = nil, isRedDot: Bool = false) {
    let r = rect.integral
    knDrawCover(ctx, img, in: r, zoom: zoom, focusX: focusX, focusY: focusY, radius: radius)
    if bottomScrim {
        let sc = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.02), knRGBA(5,8,14,0.62), knRGBA(4,6,11,0.94)] as CFArray, locations: [0.10, 0.62, 1.0])!
        ctx.saveGState(); ctx.addPath(knRoundedPath(r, radius: radius)); ctx.clip()
        ctx.drawLinearGradient(sc, start: CGPoint(x: r.midX, y: r.maxY), end: CGPoint(x: r.midX, y: r.minY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        ctx.restoreGState()
    }
    knStrokeCard(ctx, rect: r, radius: radius, color: knRGBA(255,255,255,0.16), lw: 1.4)
    if let badge = liveBadge {
        let yTop = KN_VH - r.maxY
        let bs = [KNSpan(badge, font: "PingFangSC-Semibold", size: 20, color: KNTheme.white, track: 0.6)]
        let bw = ceil(knMeasureSpans(bs).width) + 52
        let br = knVRect(r.minX + 18, yTop + 18, bw, 38).integral
        ctx.addPath(knRoundedPath(br, radius: 19)); ctx.setFillColor(knRGBA(6, 10, 16, 0.80)); ctx.fillPath()
        knStrokeCard(ctx, rect: br, radius: 19, color: knRGBA(255,255,255,0.18), lw: 1.0)
        ctx.setFillColor(isRedDot ? KNTheme.coral : KNTheme.mint)
        ctx.fillEllipse(in: CGRect(x: br.minX + 14, y: br.midY - 5, width: 10, height: 10))
        knCenteredInBox(ctx, bs, box: br, x: br.minX + 34, align: .left)
    }
}

// MARK: - Mode A Vertical Bottom Anchors (Fill Y=1030..1365 purposefully on 9:16!)
public enum ModeABottomAnchor {
    case none
    case photoBanner(img: CGImage, badge: String, title: String, sub: String, focusY: CGFloat, isRed: Bool)
    case dualPhotos(imgL: CGImage, titleL: String, imgR: CGImage, titleR: String)
    case tripleStrip(items: [(CGImage, String, String)])
    case kpiRow(items: [(String, String, CGColor)])
    case flameQuote(eyebrow: String, quote: String)
    case auroraPipeline(steps: [String])
}

/// Mounts ANY 1080x608 Keynote card into Mode A 9:16 with v6.3 Option B Golden-Center vertical geometry (Y=274..1418)!
public func drawModeAKeynoteScene(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String?,
                                  hostImg: CGImage, subtitle: String,
                                  bottomAnchor: ModeABottomAnchor, verticalWatermark: String? = nil,
                                  cardDraw: (CGContext) -> Void) {
    drawModeABackdrop(ctx, verticalWatermark: verticalWatermark)
    drawModeATopHeader(ctx, tag: tag, pillPrimary: pillPrimary, pillSec: pillSec, hostImg: hostImg)

    let cardYTop: CGFloat
    switch bottomAnchor {
    case .none: cardYTop = 590
    case .flameQuote: cardYTop = 566
    case .auroraPipeline: cardYTop = 576
    case .kpiRow: cardYTop = 540
    case .photoBanner, .dualPhotos, .tripleStrip: cardYTop = 514
    }
    mountKeynoteCard(ctx, in: knVRect(0, cardYTop, 1080, 608), drawCard: cardDraw)

    switch bottomAnchor {
    case .none: break
    case .photoBanner(let img, let badge, let title, let sub, let focusY, let isRed):
        let r = knVRect(48, 1144, 984, 274).integral
        drawModeAMediaCard(ctx, img: img, rect: r, radius: 22, zoom: 1.04, focusY: focusY, bottomScrim: true, liveBadge: badge, isRedDot: isRed)
        knVText(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 31, color: KNTheme.white)], x: 78, yTop: 1314, shadow: true)
        knVText(ctx, [KNSpan(sub, font: "PingFangSC-Regular", size: 22, color: KNTheme.silver)], x: 78, yTop: 1360)
    case .dualPhotos(let imgL, let titleL, let imgR, let titleR):
        let rL = knVRect(48, 1144, 478, 274).integral
        let rR = knVRect(554, 1144, 478, 274).integral
        drawModeAMediaCard(ctx, img: imgL, rect: rL, radius: 20, focusY: 0.44)
        knFillGrad(ctx, rect: knVRect(48, 1144, 478, 5), radius: 2, grad: KNTheme.gradAurora, angle: 0)
        knVText(ctx, [KNSpan(titleL, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: 74, yTop: 1354, shadow: true)
        drawModeAMediaCard(ctx, img: imgR, rect: rR, radius: 20, focusY: 0.44)
        knFillGrad(ctx, rect: knVRect(554, 1144, 478, 5), radius: 2, grad: KNTheme.gradFlameHoriz, angle: 0)
        knVText(ctx, [KNSpan(titleR, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: 580, yTop: 1354, shadow: true)
    case .tripleStrip(let items):
        let n = min(3, items.count)
        let gap: CGFloat = 18
        let cw = (984 - gap * CGFloat(n - 1)) / CGFloat(n)
        for i in 0..<n {
            let x = 48 + CGFloat(i) * (cw + gap)
            let r = knVRect(x, 1144, cw, 274).integral
            drawModeAMediaCard(ctx, img: items[i].0, rect: r, radius: 18, focusY: 0.44)
            knVText(ctx, [KNSpan(items[i].1, font: "PingFangSC-Semibold", size: 24, color: KNTheme.mint)], x: x + 18, yTop: 1330, shadow: true)
            knVText(ctx, [KNSpan(items[i].2, font: "PingFangSC-Regular", size: 19, color: KNTheme.silver)], x: x + 18, yTop: 1368)
        }
    case .kpiRow(let items):
        let n = min(3, items.count)
        let gap: CGFloat = 20
        let cw = (984 - gap * CGFloat(n - 1)) / CGFloat(n)
        for i in 0..<n {
            let x = 48 + CGFloat(i) * (cw + gap)
            let r = knVRect(x, 1178, cw, 198).integral
            ctx.addPath(knRoundedPath(r, radius: 18)); ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
            knStrokeCard(ctx, rect: r, radius: 18, color: knRGBA(255,255,255,0.12))
            knFillGrad(ctx, rect: knVRect(x, 1178, cw, 4), radius: 2, grad: i == n - 1 ? KNTheme.gradFlameHoriz : KNTheme.gradAurora, angle: 0)
            knVText(ctx, [KNSpan(items[i].0, font: "DINCondensed-Bold", size: 64, color: items[i].2)], x: x + cw * 0.5, yTop: 1218, align: .center)
            knVText(ctx, [KNSpan(items[i].1, font: "PingFangSC-Medium", size: 22, color: KNTheme.silver)], x: x + cw * 0.5, yTop: 1310, align: .center)
        }
    case .flameQuote(let eyebrow, let quote):
        let r = knVRect(48, 1226, 984, 124).integral
        knFillGrad(ctx, rect: r, radius: 18, grad: KNTheme.gradFlameHoriz, angle: 0)
        knStrokeCard(ctx, rect: r, radius: 18, color: knRGBA(255,255,255,0.28), lw: 1.4)
        knVText(ctx, [KNSpan(eyebrow, font: "HelveticaNeue-Bold", size: 20, color: KNTheme.gold, track: 2.6)], x: KN_VW * 0.5, yTop: 1244, align: .center)
        knVText(ctx, [KNSpan(quote, font: "PingFangSC-Semibold", size: 33, color: KNTheme.white)], x: KN_VW * 0.5, yTop: 1282, align: .center)
    case .auroraPipeline(let steps):
        let r = knVRect(48, 1242, 984, 92).integral
        knFillGrad(ctx, rect: r, radius: 16, grad: KNTheme.gradFlameHoriz, angle: 0)
        knStrokeCard(ctx, rect: r, radius: 16, color: knRGBA(255,255,255,0.26), lw: 1.2)
        var spans: [KNSpan] = []
        for (idx, s) in steps.enumerated() {
            spans.append(KNSpan(s, font: "PingFangSC-Semibold", size: 27, color: idx == steps.count - 1 ? KNTheme.gold : KNTheme.white))
            if idx < steps.count - 1 {
                spans.append(KNSpan("   →   ", font: "HelveticaNeue-Bold", size: 26, color: knRGBA(255,255,255,0.68)))
            }
        }
        knCenteredInBox(ctx, spans, box: r, x: KN_VW * 0.5, align: .center)
    }

    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

// MARK: - Mode A Native Full-Vertical Scenes (L01–L09, L17 · v6.3 Option B Shifted Geometry)
public func drawModeA_L01_StudioHook(_ ctx: CGContext, hostImg: CGImage, thumb: CGImage,
                                     eyebrow: String, title: String, subtitle: String) {
    let stage = knVRect(0, 0, KN_VW, 1620)
    knDrawCover(ctx, hostImg, in: stage, zoom: 1.12, focusX: 0.45, focusY: 0.42)
    let fade = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.0), knRGBA(0,0,0,0.74)] as CFArray, locations: [0.0, 1.0])!
    ctx.saveGState(); ctx.clip(to: stage)
    ctx.drawLinearGradient(fade, start: CGPoint(x: 540, y: knVY(1060)), end: CGPoint(x: 540, y: knVY(1620)), options: [.drawsAfterEndLocation])
    ctx.restoreGState()

    let boxR = knVRect(96, 274, 888, 128).integral
    ctx.addPath(knRoundedPath(boxR, radius: 24)); ctx.setFillColor(knRGBA(12,16,24,0.92)); ctx.fillPath()
    knStrokeCard(ctx, rect: boxR, radius: 24, color: knRGBA(255,255,255,0.18), lw: 1.4)
    knDrawCover(ctx, thumb, in: knVRect(112, 290, 96, 96).integral, zoom: 1.08, radius: 16)
    knVText(ctx, [KNSpan(eyebrow, font: "HelveticaNeue-Bold", size: 22, color: KNTheme.mint, track: 3.0)], x: 232, yTop: 296)
    knVAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 44, track: 1.4)], x: 232, yTop: 328, align: .left)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1412)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L02_PIPAndCards(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String,
                                      hostImg: CGImage, mainImg: CGImage, mainBadge: String, mainCaption: String,
                                      subL: (CGImage, String, String), subR: (CGImage, String, String), subtitle: String) {
    drawModeABackdrop(ctx)
    drawModeATopHeader(ctx, tag: tag, pillPrimary: pillPrimary, pillSec: pillSec, hostImg: hostImg)
    drawModeAMediaCard(ctx, img: mainImg, rect: knVRect(48, 514, 984, 532), radius: 24, focusY: 0.44, liveBadge: mainBadge, isRedDot: true)
    knVText(ctx, [KNSpan(mainCaption, font: "PingFangSC-Semibold", size: 32, color: KNTheme.white)], x: 78, yTop: 976, shadow: true)
    let rL = knVRect(48, 1072, 478, 346)
    let rR = knVRect(554, 1072, 478, 346)
    drawModeAMediaCard(ctx, img: subL.0, rect: rL, radius: 20, focusY: 0.42)
    knVText(ctx, [KNSpan(subL.1, font: "PingFangSC-Semibold", size: 28, color: KNTheme.mint)], x: 74, yTop: 1320, shadow: true)
    knVText(ctx, [KNSpan(subL.2, font: "PingFangSC-Regular", size: 22, color: KNTheme.silver)], x: 74, yTop: 1362)
    drawModeAMediaCard(ctx, img: subR.0, rect: rR, radius: 20, focusY: 0.42)
    knVText(ctx, [KNSpan(subR.1, font: "PingFangSC-Semibold", size: 28, color: KNTheme.amber)], x: 580, yTop: 1320, shadow: true)
    knVText(ctx, [KNSpan(subR.2, font: "PingFangSC-Regular", size: 22, color: KNTheme.silver)], x: 580, yTop: 1362)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L03_HostOverlayCards(_ ctx: CGContext, hostImg: CGImage,
                                           leftCard: (CGImage, String, String, String),
                                           rightCard: (CGImage, String, String, String), subtitle: String) {
    let stage = knVRect(0, 0, KN_VW, 1620)
    knDrawCover(ctx, hostImg, in: stage, zoom: 1.14, focusX: 0.45, focusY: 0.40)
    let fade = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.0), knRGBA(0,0,0,0.88)] as CFArray, locations: [0.0, 1.0])!
    ctx.saveGState(); ctx.clip(to: stage)
    ctx.drawLinearGradient(fade, start: CGPoint(x: 540, y: knVY(940)), end: CGPoint(x: 540, y: knVY(1620)), options: [.drawsAfterEndLocation])
    ctx.restoreGState()

    let r1 = knVRect(48, 1024, 478, 362)
    drawModeAMediaCard(ctx, img: leftCard.0, rect: r1, radius: 18, focusY: 0.36)
    knFillGrad(ctx, rect: knVRect(48, 1024, 478, 6), radius: 3, grad: KNTheme.gradAurora, angle: 0)
    knVText(ctx, [KNSpan(leftCard.1, font: "HelveticaNeue-Bold", size: 21, color: KNTheme.mint, track: 2.4)], x: 74, yTop: 1230)
    knVText(ctx, [KNSpan(leftCard.2, font: "PingFangSC-Semibold", size: 38, color: KNTheme.white)], x: 74, yTop: 1264)
    knVText(ctx, [KNSpan(leftCard.3, font: "PingFangSC-Regular", size: 24, color: KNTheme.silver)], x: 74, yTop: 1322)

    let r2 = knVRect(554, 1024, 478, 362)
    drawModeAMediaCard(ctx, img: rightCard.0, rect: r2, radius: 18, focusY: 0.46)
    knFillGrad(ctx, rect: knVRect(554, 1024, 478, 6), radius: 3, grad: KNTheme.gradFlameHoriz, angle: 0)
    knVText(ctx, [KNSpan(rightCard.1, font: "HelveticaNeue-Bold", size: 21, color: KNTheme.coral, track: 2.4)], x: 580, yTop: 1230)
    knVText(ctx, [KNSpan(rightCard.2, font: "PingFangSC-Semibold", size: 38, color: KNTheme.white)], x: 580, yTop: 1264)
    knVText(ctx, [KNSpan(rightCard.3, font: "PingFangSC-Regular", size: 24, color: KNTheme.silver)], x: 580, yTop: 1322)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1456)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L04_ArchiveBento(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String,
                                       hostImg: CGImage, heroNum: String, heroTitle: String, heroSub: String,
                                       photos: [(CGImage, String, String)], sourceNote: String, subtitle: String) {
    drawModeABackdrop(ctx)
    drawModeATopHeader(ctx, tag: tag, pillPrimary: pillPrimary, pillSec: pillSec, hostImg: hostImg)
    let headR = knVRect(48, 514, 984, 320).integral
    knFillGrad(ctx, rect: headR, radius: 24, grad: KNTheme.gradCoolSlate, angle: 180)
    knStrokeCard(ctx, rect: headR, radius: 24, color: knRGBA(57,255,176,0.30), lw: 1.5)
    knVAurora(ctx, [KNSpan(heroNum, font: "DINCondensed-Bold", size: 132, track: 2.0)], x: 86, yTop: 556, align: .left)
    knVText(ctx, [KNSpan(heroTitle, font: "PingFangSC-Semibold", size: 41, color: KNTheme.white)], x: 86, yTop: 710)
    knVText(ctx, [KNSpan(heroSub, font: "PingFangSC-Regular", size: 24, color: KNTheme.silver)], x: 86, yTop: 770)

    let gap: CGFloat = 18, cw: CGFloat = (984 - gap * 2) / 3.0
    for (i, ph) in photos.prefix(3).enumerated() {
        let x = 48 + CGFloat(i) * (cw + gap)
        drawModeAMediaCard(ctx, img: ph.0, rect: knVRect(x, 858, cw, 514), radius: 20, focusY: 0.44)
        knVText(ctx, [KNSpan(ph.1, font: "PingFangSC-Semibold", size: 26, color: KNTheme.mint)], x: x + 18, yTop: 1278, shadow: true)
        knVText(ctx, [KNSpan(ph.2, font: "PingFangSC-Regular", size: 20, color: KNTheme.silver)], x: x + 18, yTop: 1318)
    }
    knVText(ctx, [KNSpan(sourceNote, font: "PingFangSC-Regular", size: 19, color: KNTheme.muted)], x: 48, yTop: 1392)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L05_DualSplitSafeBadge(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String,
                                             hostImg: CGImage, brollImg: CGImage, brollCaption: String,
                                             badgeEyebrow: String, badgeVal: String, badgeSub: String, subtitle: String) {
    drawModeABackdrop(ctx, verticalWatermark: "全域作业")
    drawModeATopHeader(ctx, tag: tag, pillPrimary: pillPrimary, pillSec: pillSec, hostImg: nil)
    // Host left split: scrim = false (100% bright unmasked face!)
    drawModeAMediaCard(ctx, img: hostImg, rect: knVRect(48, 514, 478, 866), radius: 24, zoom: 1.08, focusX: 0.43, focusY: 0.41, bottomScrim: false, liveBadge: "唐沐 · 现场拆解")
    // Right split with compact 204px badge cleanly docked in upper-right ceiling negative space
    drawModeAMediaCard(ctx, img: brollImg, rect: knVRect(554, 514, 478, 866), radius: 24, zoom: 1.05, focusX: 0.28, focusY: 0.48, bottomScrim: true, liveBadge: "实拍演示", isRedDot: true)
    knVText(ctx, [KNSpan(brollCaption, font: "PingFangSC-Semibold", size: 25, color: KNTheme.silver)], x: 580, yTop: 1316, shadow: true)

    let outer = knVRect(806, 552, 204, 204).integral
    ctx.saveGState(); ctx.addEllipse(in: outer); ctx.clip()
    ctx.drawLinearGradient(KNTheme.gradAurora, start: CGPoint(x: outer.minX, y: outer.maxY), end: CGPoint(x: outer.maxX, y: outer.minY), options: [])
    ctx.restoreGState()
    ctx.setFillColor(knRGBA(10, 20, 32, 0.96)); ctx.fillEllipse(in: outer.insetBy(dx: 5, dy: 5))
    knVText(ctx, [KNSpan(badgeEyebrow, font: "HelveticaNeue-Bold", size: 15, color: KNTheme.mint, track: 2.0)], x: 908, yTop: 588, align: .center)
    knVText(ctx, [KNSpan(badgeVal, font: "DINCondensed-Bold", size: 68, color: KNTheme.white)], x: 908, yTop: 612, align: .center)
    knVText(ctx, [KNSpan(badgeSub, font: "PingFangSC-Medium", size: 19, color: KNTheme.silver)], x: 908, yTop: 686, align: .center)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L06_FullBleedHero(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String,
                                        hostImg: CGImage, heroImg: CGImage, boldBrand: String, thinBrand: String,
                                        headline: String, specLine: String, subtitle: String) {
    ctx.setFillColor(KNTheme.black); ctx.fill(CGRect(x: 0, y: 0, width: KN_VW, height: KN_VH))
    let hr = knVRect(0, 220, KN_VW, 1120)
    knDrawCover(ctx, heroImg, in: hr, zoom: 1.05, focusY: 0.42)
    let gTop = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,1.0), knRGBA(0,0,0,0.0)] as CFArray, locations: [0.0, 1.0])!
    ctx.saveGState(); ctx.clip(to: hr)
    ctx.drawLinearGradient(gTop, start: CGPoint(x: 540, y: hr.maxY), end: CGPoint(x: 540, y: hr.maxY - 260), options: [])
    let gBot = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.0), knRGBA(0,0,0,0.88), knRGBA(0,0,0,1.0)] as CFArray, locations: [0.0, 0.55, 1.0])!
    ctx.drawLinearGradient(gBot, start: CGPoint(x: 540, y: hr.minY + 420), end: CGPoint(x: 540, y: hr.minY), options: [])
    ctx.restoreGState()
    drawModeATopHeader(ctx, tag: tag, pillPrimary: pillPrimary, pillSec: pillSec, hostImg: hostImg)
    knVAurora(ctx, [
        KNSpan(boldBrand, font: "HelveticaNeue-Bold", size: 84, track: 2.0),
        KNSpan(" " + thinBrand, font: "HelveticaNeue-UltraLight", size: 84, track: 3.0)
    ], x: 56, yTop: 1086, align: .left)
    knVText(ctx, [KNSpan(headline, font: "PingFangSC-Regular", size: 42, color: KNTheme.white)], x: 56, yTop: 1192, shadow: true)
    knFillGrad(ctx, rect: knVRect(56, 1264, 420, 3.0), radius: 2, grad: KNTheme.gradAurora, angle: 0)
    knVText(ctx, [KNSpan(specLine, font: "PingFangSC-Medium", size: 28, color: KNTheme.silver)], x: 56, yTop: 1288)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L07_DualHorizCards(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String,
                                         hostImg: CGImage, topCard: (CGImage, String, String, String, CGFloat),
                                         botCard: (CGImage, String, String, String, CGFloat),
                                         quoteEyebrow: String, quoteText: String, subtitle: String) {
    drawModeABackdrop(ctx)
    drawModeATopHeader(ctx, tag: tag, pillPrimary: pillPrimary, pillSec: pillSec, hostImg: hostImg)
    drawModeAMediaCard(ctx, img: topCard.0, rect: knVRect(48, 514, 984, 344), radius: 20, focusY: topCard.4, liveBadge: topCard.1, isRedDot: true)
    knVText(ctx, [KNSpan(topCard.2 + "  ", font: "HelveticaNeue-LightItalic", size: 35, color: KNTheme.mint), KNSpan(topCard.3, font: "PingFangSC-Semibold", size: 33, color: KNTheme.white)], x: 76, yTop: 790, shadow: true)

    drawModeAMediaCard(ctx, img: botCard.0, rect: knVRect(48, 882, 984, 352), radius: 20, focusY: botCard.4, liveBadge: botCard.1)
    knVText(ctx, [KNSpan(botCard.2 + "  ", font: "HelveticaNeue-LightItalic", size: 35, color: KNTheme.gold), KNSpan(botCard.3, font: "PingFangSC-Semibold", size: 33, color: KNTheme.white)], x: 76, yTop: 1166, shadow: true)

    let qr = knVRect(48, 1262, 984, 114).integral
    knFillGrad(ctx, rect: qr, radius: 18, grad: KNTheme.gradFlameHoriz, angle: 0)
    knStrokeCard(ctx, rect: qr, radius: 18, color: knRGBA(255,255,255,0.28), lw: 1.4)
    knCenteredInBox(ctx, [
        KNSpan(quoteEyebrow + "  ·  ", font: "HelveticaNeue-Bold", size: 24, color: KNTheme.gold, track: 2.0),
        KNSpan(quoteText, font: "PingFangSC-Semibold", size: 33, color: KNTheme.white)
    ], box: qr, x: KN_VW * 0.5, align: .center)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L08_AuroraReversal(_ ctx: CGContext, tag: String, eyebrow: String,
                                         heroLine1: String, heroLine2: String, subline: String,
                                         watermark: String, subtitle: String) {
    drawModeABackdrop(ctx, radialCenterGlow: true, verticalWatermark: watermark)
    knVText(ctx, [KNSpan(tag, font: "HelveticaNeue-Medium", size: 20, color: knRGBA(255,255,255,0.34), track: 3.4)], x: 48, yTop: 274)
    knVText(ctx, [KNSpan(eyebrow, font: "HelveticaNeue-Bold", size: 24, color: KNTheme.mint, track: 5.0)], x: KN_VW * 0.5, yTop: 706, align: .center)
    knVAurora(ctx, [KNSpan(heroLine1, font: "PingFangSC-Ultralight", size: 102, track: 4.0)], x: KN_VW * 0.5, yTop: 776, align: .center)
    knVAurora(ctx, [KNSpan(heroLine2, font: "PingFangSC-Semibold", size: 108, track: 3.0)], x: KN_VW * 0.5, yTop: 900, align: .center)
    knFillGrad(ctx, rect: knVRect(340, 1060, 400, 3.5), radius: 2, grad: KNTheme.gradAurora, angle: 0)
    knVText(ctx, [KNSpan(subline, font: "PingFangSC-Regular", size: 32, color: KNTheme.silver, track: 1.4)], x: KN_VW * 0.5, yTop: 1100, align: .center)
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L09_ThreeStepChecklist(_ ctx: CGContext, tag: String, pillPrimary: String, pillSec: String,
                                             hostImg: CGImage, items: [(CGImage, String, String, String)],
                                             activeIdx: Int, subtitle: String) {
    drawModeABackdrop(ctx)
    drawModeATopHeader(ctx, tag: tag, pillPrimary: pillPrimary, pillSec: pillSec, hostImg: hostImg)
    for (i, it) in items.prefix(3).enumerated() {
        let y: CGFloat = 524 + CGFloat(i) * 294
        let r = knVRect(48, y, 984, 266).integral
        let act = (i == activeIdx)
        if act {
            knFillGrad(ctx, rect: r, radius: 24, grad: KNTheme.gradEmeraldGlow, angle: 0)
            knStrokeCard(ctx, rect: r, radius: 24, color: KNTheme.mint, lw: 2.2)
        } else {
            ctx.addPath(knRoundedPath(r, radius: 24)); ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
            knStrokeCard(ctx, rect: r, radius: 24, color: knRGBA(255,255,255,0.12), lw: 1.2)
        }
        knDrawCover(ctx, it.0, in: knVRect(68, y + 20, 226, 226).integral, zoom: 1.06, radius: 18)
        knVText(ctx, [KNSpan(it.1, font: "HelveticaNeue-Bold", size: 22, color: act ? KNTheme.mint : KNTheme.muted, track: 2.4)], x: 326, yTop: y + 40)
        knVText(ctx, [KNSpan(it.2, font: "PingFangSC-Semibold", size: 40, color: KNTheme.white)], x: 326, yTop: y + 84)
        knVText(ctx, [KNSpan(it.3, font: "PingFangSC-Regular", size: 25, color: KNTheme.silver)], x: 326, yTop: y + 156)
        if act {
            let px: CGFloat = 954, py: CGFloat = knVY(y + 200)
            let cur = CGMutablePath()
            cur.move(to: CGPoint(x: px, y: py)); cur.addLine(to: CGPoint(x: px, y: py - 38))
            cur.addLine(to: CGPoint(x: px + 11, y: py - 27)); cur.addLine(to: CGPoint(x: px + 26, y: py - 30)); cur.closeSubpath()
            ctx.setFillColor(KNTheme.white); ctx.addPath(cur); ctx.fillPath()
            ctx.setStrokeColor(KNTheme.black); ctx.setLineWidth(1.5); ctx.addPath(cur); ctx.strokePath()
        }
    }
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}

public func drawModeA_L17_PinCallout(_ ctx: CGContext, tag: String, hostImg: CGImage,
                                     heroImg: CGImage, title: String, sub: String,
                                     pins: [(String, String, String, CGColor)], subtitle: String,
                                     anchorYTop: CGFloat = 860, lt: Double = 9.0) {
    ctx.setFillColor(KNTheme.black); ctx.fill(CGRect(x: 0, y: 0, width: KN_VW, height: KN_VH))
    let hr = knVRect(0, 420, KN_VW, 660)
    knDrawCover(ctx, heroImg, in: hr, zoom: knKenBurns(lt, dur: 6.5, from: 1.03, to: 1.10), focusY: 0.48)
    let gTop = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,1.0), knRGBA(0,0,0,0.0)] as CFArray, locations: [0.0, 1.0])!
    let gBot = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0.0), knRGBA(0,0,0,1.0)] as CFArray, locations: [0.0, 1.0])!
    ctx.saveGState(); ctx.clip(to: hr)
    ctx.drawLinearGradient(gTop, start: CGPoint(x: 540, y: hr.maxY), end: CGPoint(x: 540, y: hr.maxY - 220), options: [])
    ctx.drawLinearGradient(gBot, start: CGPoint(x: 540, y: hr.minY + 240), end: CGPoint(x: 540, y: hr.minY), options: [])
    ctx.restoreGState()

    drawModeATopHeader(ctx, tag: tag, pillPrimary: "硬件精解", pillSec: "引线标注", hostImg: hostImg)
    knVAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 56, track: 2.0)], x: 48, yTop: 422, align: .left)
    knVText(ctx, [KNSpan(sub, font: "PingFangSC-Regular", size: 25, color: KNTheme.silver)], x: 48, yTop: 496)

    let xs: [CGFloat] = [190, 540, 890]
    let pulse = knPulse(lt, period: 1.6)
    for (i, pin) in pins.prefix(3).enumerated() {
        let pp = knStagger(lt, delay: Double(i) * 0.35, dur: 0.42)
        if pp <= 0.01 { continue }
        let x = xs[i]
        let stemEndY = knLerp(anchorYTop, 1170, pp)
        knUnifiedAlpha(ctx, alpha: pp) {
            ctx.saveGState()
            ctx.setStrokeColor(knRGBA(255,255,255,0.46)); ctx.setLineWidth(1.6)
            ctx.move(to: CGPoint(x: x, y: knVY(anchorYTop))); ctx.addLine(to: CGPoint(x: x, y: knVY(stemEndY))); ctx.strokePath()
            let haloR = 14 + 6 * pulse
            ctx.setFillColor(knRGBA(57,255,176, 0.18 + 0.16 * pulse))
            ctx.fillEllipse(in: knVRect(x - haloR, anchorYTop - haloR, haloR * 2, haloR * 2))
            ctx.setFillColor(pin.3); ctx.fillEllipse(in: knVRect(x - 7, anchorYTop - 7, 14, 14))
            ctx.restoreGState()
            knVText(ctx, [KNSpan(pin.0, font: "HelveticaNeue-LightItalic", size: 54, color: pin.3)], x: x, yTop: 1184, align: .center)
            knVText(ctx, [KNSpan(pin.1, font: "PingFangSC-Semibold", size: 33, color: KNTheme.white)], x: x, yTop: 1258, align: .center)
            knVText(ctx, [KNSpan(pin.2, font: "PingFangSC-Regular", size: 24, color: KNTheme.silver)], x: x, yTop: 1308, align: .center)
        }
    }
    drawModeASubtitle(ctx, raw: subtitle, yTop: 1488)
    drawModeABottomIPDock(ctx)
}


// ============================================================================
// Tang Mu (影智 XBOT) Keynote Card Library — v7.0 Expansion (+12 New Layouts: L31–L42)
// Mined directly from Tang Mu's 3 official Keynote decks (185 slides total):
//   L31: ThreeColorOrbs          (洛可可 #20 — 具身机器人落地的三大场景：三色发光大圆球矩阵)
//   L32: ThreeRingDataFlywheel   (洛可可 #27 / 影智 #20 — 三环串联循环数据飞轮)
//   L33: ThreeYearScaleJump      (洛可可 #31 — 2024 / 2025 / 2026 三档巨字跃迁呼吸幕)
//   L34: FourGenCostLadder       (产品分享 #19 / 洛可可 #26 — 四代硬件迭代降本阶梯卡)
//   L35: HardwareFourQuadrant    (影智 #23 / #47 — 硬件四象限全包能力拆解)
//   L36: PhoneUIAndDualPanel     (产品分享 #10 / 洛可可 #12 — 手机/App样机 + 右双栏系统能力)
//   L37: BrainThreeOrbToForms    (洛可可 #14 / 影智 #56 — 三色大脑圆球 → 四形态分叉映射)
//   L38: PastVsNowCleanSplit     (洛可可 #21 — 过去 vs 现在极简光束无框对照)
//   L39: LeftPhotoRightFeatureList (影智 #15 / #21 — 左大图实证 + 右四条微光图标精讲)
//   L40: PartnerShowcaseRow      (影智 #38 / #44 / #51 — 多列带眉标基地/生态/合作品牌卡片墙)
//   L41: SixStepNumberedGrid     (影智 #05 / 产品分享 #16 — 6步编号递进工作流网格)
//   L42: MinimalEquationQuote    (产品分享 #48 / #50 / #53 — 认知不等式/对仗双行金句 + 逻辑要点)
// ============================================================================

// MARK: - L31: ThreeColorOrbs (洛可可 #20 — 三色发光大圆球矩阵)
public struct KNColorOrb {
    public let cn: String
    public let en: String
    public let colorTop: CGColor
    public let colorBot: CGColor
    public let desc: String
    public let pill: String
    public init(cn: String, en: String, colorTop: CGColor, colorBot: CGColor, desc: String, pill: String) {
        self.cn = cn; self.en = en; self.colorTop = colorTop; self.colorBot = colorBot; self.desc = desc; self.pill = pill
    }
}

public func drawL31_ThreeColorOrbs(_ ctx: CGContext, title: String, subtitle: String?,
                                   orbs: [KNColorOrb], p: CGFloat = 1.0,
                                   footerNote: String = "三大场景核心诉求截然不同：避开高门槛红海，精准锁定商业蓝海",
                                   orbP: [CGFloat]? = nil, pulsePhase: Double = 0.0) {
    beginKNStage(ctx, subtleGlow: true)
    let ep = knEaseOut(Double(p))
    knUnifiedAlpha(ctx, alpha: ep) {
        knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 40, color: KNTheme.white)],
                 x: KN_W * 0.5, y: 28, align: .center)
        if let sub = subtitle {
            knText(ctx, [KNSpan(sub, font: "PingFangSC-Regular", size: 18, color: KNTheme.muted)],
                   x: KN_W * 0.5, y: 80, align: .center)
        }
    }

    let n = min(3, orbs.count)
    let centersX: [CGFloat] = n == 3 ? [210, 540, 870] : [330, 750]
    let orbDia: CGFloat = 216
    let orbCyTop: CGFloat = 248

    for i in 0..<n {
        let o = orbs[i]
        let rawSp = orbP != nil && i < orbP!.count ? Double(orbP![i]) : knClamp01((Double(p) - Double(i) * 0.14) / 0.52)
        let sp = knEaseBackOut(rawSp)
        let a = max(0.30, knClamp01(Double(sp)))
        let cx = centersX[i]
        let breathe = 1.0 + 0.015 * sin(pulsePhase * 2.2 + Double(i) * 1.4)
        let sc = knLerp(0.86, 1.0, CGFloat(knClamp01(Double(sp)))) * CGFloat(breathe)
        let dia = orbDia * sc
        let r = CGRect(x: cx - dia * 0.5, y: knY(orbCyTop + dia * 0.5), width: dia, height: dia).integral

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            let haloGrad = CGGradient(colorsSpace: knCSRGB,
                                      colors: [o.colorTop.copy(alpha: 0.28)!, knRGBA(0,0,0,0)] as CFArray,
                                      locations: [0.0, 1.0])!
            ctx.drawRadialGradient(haloGrad,
                                   startCenter: CGPoint(x: cx, y: knY(orbCyTop)), startRadius: 0,
                                   endCenter: CGPoint(x: cx, y: knY(orbCyTop)), endRadius: dia * 0.80, options: [])

            ctx.saveGState()
            ctx.addEllipse(in: r); ctx.clip()
            let g = CGGradient(colorsSpace: knCSRGB, colors: [o.colorTop, o.colorBot] as CFArray, locations: [0.0, 1.0])!
            ctx.drawLinearGradient(g,
                                   start: CGPoint(x: r.minX, y: r.maxY),
                                   end: CGPoint(x: r.maxX, y: r.minY), options: [])
            let spec = CGGradient(colorsSpace: knCSRGB,
                                  colors: [knRGBA(255,255,255,0.22), knRGBA(255,255,255,0.0)] as CFArray,
                                  locations: [0.0, 1.0])!
            ctx.drawRadialGradient(spec,
                                   startCenter: CGPoint(x: cx - dia*0.18, y: knY(orbCyTop - dia*0.24)), startRadius: 0,
                                   endCenter: CGPoint(x: cx - dia*0.18, y: knY(orbCyTop - dia*0.24)), endRadius: dia*0.58, options: [])
            ctx.restoreGState()

            knText(ctx, [KNSpan(o.cn, font: "PingFangSC-Semibold", size: 46, color: KNTheme.white)],
                   x: cx, y: orbCyTop - 36, align: .center)
            knText(ctx, [KNSpan(o.en, font: "HelveticaNeue-Medium", size: 15, color: knRGBA(255,255,255,0.88), track: 2.2)],
                   x: cx, y: orbCyTop + 26, align: .center)

            knText(ctx, [KNSpan(o.desc, font: "PingFangSC-Medium", size: 18, color: KNTheme.silver)],
                   x: cx, y: 392, align: .center)

            let pr = knRect(cx - 122, 444, 244, 46).integral
            ctx.addPath(knRoundedPath(pr, radius: 23))
            ctx.setFillColor(knRGBA(18, 24, 34, 0.94)); ctx.fillPath()
            knStrokeCard(ctx, rect: pr, radius: 23, color: o.colorTop.copy(alpha: 0.55)!, lw: 1.4)
            knCenteredInBox(ctx, [KNSpan(o.pill, font: "PingFangSC-Semibold", size: 17, color: KNTheme.white)],
                            box: pr, x: cx, align: .center)
        }
    }

    ctx.setFillColor(knRGBA(255,255,255,0.08))
    ctx.fill(knRect(110, 536, KN_W - 220, 1.5))
    knText(ctx, [KNSpan(footerNote, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)],
           x: KN_W * 0.5, y: 552, align: .center)
}

// MARK: - L32: ThreeRingDataFlywheel (洛可可 #27 / 影智 #20 — 三环串联循环数据飞轮)
public struct KNFlywheelRing {
    public let stageTag: String
    public let stageTitle: String
    public let ringTitle: String
    public let ringSub: String
    public let metric: String
    public let metricLabel: String
    public let color: CGColor
    public init(stageTag: String, stageTitle: String, ringTitle: String, ringSub: String,
                metric: String, metricLabel: String, color: CGColor) {
        self.stageTag = stageTag; self.stageTitle = stageTitle; self.ringTitle = ringTitle; self.ringSub = ringSub
        self.metric = metric; self.metricLabel = metricLabel; self.color = color
    }
}

public func drawL32_ThreeRingDataFlywheel(_ ctx: CGContext, title: String, subtitle: String,
                                          rings: [KNFlywheelRing], footerQuote: String,
                                          p: CGFloat = 1.0, rotPhase: CGFloat = 0.0) {
    beginKNStage(ctx, subtleGlow: true)
    let ep = knEaseOut(Double(p))
    knUnifiedAlpha(ctx, alpha: ep) {
        knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 36, color: KNTheme.white)], x: 48, y: 26)
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 18, color: KNTheme.muted)], x: 48, y: 74)
    }

    let n = min(3, rings.count)
    let cxs: [CGFloat] = [205, 540, 875]
    let cyTop: CGFloat = 312
    let rad: CGFloat = 104

    // Connecting glowing curved arrows between rings (top forward + bottom return feedback)
    ctx.saveGState()
    for i in 0..<(n - 1) {
        let x1 = cxs[i] + rad - 6
        let x2 = cxs[i + 1] - rad + 6
        let midX = (x1 + x2) * 0.5
        let path = CGMutablePath()
        path.move(to: CGPoint(x: x1, y: knY(cyTop - 44)))
        path.addQuadCurve(to: CGPoint(x: x2, y: knY(cyTop - 44)),
                          control: CGPoint(x: midX, y: knY(cyTop - 82)))
        ctx.addPath(path)
        ctx.setStrokeColor(knRGBA(57, 255, 176, 0.58 * ep))
        ctx.setLineWidth(2.4); ctx.setLineCap(.round); ctx.strokePath()
        // Arrowhead
        let ap = CGMutablePath()
        ap.move(to: CGPoint(x: x2 - 9, y: knY(cyTop - 52)))
        ap.addLine(to: CGPoint(x: x2 + 2, y: knY(cyTop - 44)))
        ap.addLine(to: CGPoint(x: x2 - 8, y: knY(cyTop - 36)))
        ctx.addPath(ap); ctx.strokePath()
    }
    // Bottom return loop arrow (Ring 3 -> Ring 1)
    let retPath = CGMutablePath()
    retPath.move(to: CGPoint(x: cxs[n - 1] - 32, y: knY(cyTop + rad + 26)))
    retPath.addQuadCurve(to: CGPoint(x: cxs[0] + 32, y: knY(cyTop + rad + 26)),
                         control: CGPoint(x: KN_W * 0.5, y: knY(cyTop + rad + 84)))
    ctx.addPath(retPath)
    ctx.setStrokeColor(knRGBA(17, 137, 230, 0.42 * ep))
    ctx.setLineWidth(2.0); ctx.setLineDash(phase: rotPhase * 22, lengths: [7, 6]); ctx.strokePath()
    ctx.restoreGState()

    for i in 0..<n {
        let rg = rings[i]
        let sp = knEaseOut(knClamp01((Double(p) - Double(i) * 0.16) / 0.52))
        let a = max(0.32, Double(sp))
        let cx = cxs[i]

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            // Stage header above ring
            knText(ctx, [
                KNSpan(rg.stageTag + "  ", font: "HelveticaNeue-Bold", size: 15, color: rg.color, track: 1.5),
                KNSpan(rg.stageTitle, font: "PingFangSC-Semibold", size: 18, color: KNTheme.white)
            ], x: cx, y: 146, align: .center)

            // Outer soft ring glow
            let gGlow = CGGradient(colorsSpace: knCSRGB,
                                   colors: [rg.color.copy(alpha: 0.22)!, knRGBA(0,0,0,0)] as CFArray,
                                   locations: [0.0, 1.0])!
            ctx.drawRadialGradient(gGlow,
                                   startCenter: CGPoint(x: cx, y: knY(cyTop)), startRadius: 0,
                                   endCenter: CGPoint(x: cx, y: knY(cyTop)), endRadius: rad * 1.32, options: [])

            // Dark ring interior + crisp glowing stroke + animated orbit arc
            let rr = CGRect(x: cx - rad, y: knY(cyTop + rad), width: rad * 2, height: rad * 2).integral
            ctx.addEllipse(in: rr)
            ctx.setFillColor(knRGBA(10, 14, 22, 0.92)); ctx.fillPath()
            ctx.addEllipse(in: rr)
            ctx.setStrokeColor(rg.color.copy(alpha: 0.36)!); ctx.setLineWidth(2.2); ctx.strokePath()

            // Bright rotating highlight arc on ring
            ctx.saveGState()
            let startAng = CGFloat.pi * 0.5 - rotPhase * 2.0 * .pi + CGFloat(i) * 1.1
            ctx.addArc(center: CGPoint(x: cx, y: knY(cyTop)), radius: rad,
                       startAngle: startAng, endAngle: startAng + CGFloat.pi * 0.72, clockwise: false)
            ctx.setStrokeColor(rg.color); ctx.setLineWidth(4.5); ctx.setLineCap(.round); ctx.strokePath()
            ctx.restoreGState()

            // Ring center text
            knText(ctx, [KNSpan(rg.ringTitle, font: "PingFangSC-Semibold", size: 24, color: KNTheme.white)],
                   x: cx, y: cyTop - 32, align: .center)
            knText(ctx, [KNSpan(rg.ringSub, font: "PingFangSC-Regular", size: 16, color: KNTheme.silver)],
                   x: cx, y: cyTop + 4, align: .center)

            // Hero metric below ring
            knText(ctx, [KNSpan(rg.metric, font: "DINCondensed-Bold", size: 46, color: rg.color)],
                   x: cx, y: 454, align: .center)
            knText(ctx, [KNSpan(rg.metricLabel, font: "PingFangSC-Regular", size: 16, color: KNTheme.silver)],
                   x: cx, y: 504, align: .center)
        }
    }

    knText(ctx, [KNSpan(footerQuote, font: "PingFangSC-Semibold", size: 20, color: KNTheme.white)],
           x: 48, y: 554)
}

// MARK: - L33: ThreeYearScaleJump (洛可可 #31 — 三档年代巨字跃迁呼吸幕)
public struct KNYearJumpItem {
    public let year: String
    public let label: String
    public let scale: CGFloat     // e.g., 1.0, 0.62, 1.48
    public let isAuroraHero: Bool
    public init(year: String, label: String, scale: CGFloat, isAuroraHero: Bool = false) {
        self.year = year; self.label = label; self.scale = scale; self.isAuroraHero = isAuroraHero
    }
}

public func drawL33_ThreeYearScaleJump(_ ctx: CGContext, eyebrow: String,
                                       items: [KNYearJumpItem], bottomTakeaway: String?,
                                       p: CGFloat = 1.0, itemP: [CGFloat]? = nil, beamP: CGFloat? = nil, takeawayP: CGFloat? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let ep = knEaseOut(Double(p))
    let bp = beamP != nil ? knEaseStage(Double(beamP!)) : ep

    let gHero = CGGradient(colorsSpace: knCSRGB,
                           colors: [knRGBA(17, 137, 230, 0.18 * bp), knRGBA(57, 255, 176, 0.08 * bp), knRGBA(0,0,0,0)] as CFArray,
                           locations: [0.0, 0.45, 1.0])!
    ctx.drawRadialGradient(gHero, startCenter: CGPoint(x: 810, y: knY(290)), startRadius: 0,
                           endCenter: CGPoint(x: 810, y: knY(290)), endRadius: 340, options: [])

    knUnifiedAlpha(ctx, alpha: ep) {
        knText(ctx, [KNSpan(eyebrow, font: "PingFangSC-Ultralight", size: 26, color: KNTheme.silver, track: 3.0)],
               x: KN_W * 0.5, y: 68, align: .center)
    }

    let n = min(3, items.count)
    let xs: [CGFloat] = [218, 466, 804]
    let baseFontSize: CGFloat = 104

    for i in 0..<n {
        let it = items[i]
        let rawSp = itemP != nil && i < itemP!.count ? Double(itemP![i]) : knClamp01((Double(p) - Double(i) * 0.18) / 0.50)
        let sp = knEaseBackOut(rawSp)
        let cSp = CGFloat(knClamp01(Double(sp)))
        let a = max(0.28, Double(cSp))
        let fs = baseFontSize * it.scale * knLerp(0.92, 1.0, cSp)
        let cx = xs[i]
        let baselineYTop: CGFloat = 312
        let yTop = baselineYTop - fs * 0.72 + (1.0 - cSp) * 18

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            if it.isAuroraHero {
                knAurora(ctx, [KNSpan(it.year, font: "HelveticaNeue-Bold", size: fs, color: KNTheme.white, track: -2.0)],
                         x: cx, y: yTop, align: .center)
            } else {
                let col = it.scale < 0.8 ? KNTheme.muted : KNTheme.white
                knText(ctx, [KNSpan(it.year, font: "HelveticaNeue-Bold", size: fs, color: col, track: -1.5)],
                       x: cx, y: yTop, align: .center)
            }
            knText(ctx, [KNSpan(it.label, font: it.isAuroraHero ? "PingFangSC-Semibold" : "PingFangSC-Regular",
                                size: it.isAuroraHero ? 24 : 20,
                                color: it.isAuroraHero ? KNTheme.mint : KNTheme.silver)],
                   x: cx, y: 368, align: .center)
        }
    }

    let lineW = (KN_W - 180) * max(0.12, bp)
    knFillGrad(ctx, rect: knRect(90, 442, max(2, lineW), 2.5), radius: 1, grad: KNTheme.gradAurora, angle: 0)

    if let bt = bottomTakeaway {
        let tp = takeawayP != nil ? knEaseOut(Double(takeawayP!)) : knEaseOut(knClamp01((Double(p) - 0.35) / 0.45))
        knUnifiedAlpha(ctx, alpha: max(0.24, tp)) {
            knText(ctx, [KNSpan(bt, font: "PingFangSC-Ultralight", size: 30, color: KNTheme.white, track: 1.5)],
                   x: KN_W * 0.5, y: 486 + (1.0 - tp) * 12, align: .center)
        }
    }
}

// MARK: - L34: FourGenCostLadder (产品分享 #19 / 洛可可 #26 — 四代硬件迭代降本阶梯卡)
public struct KNGenCard {
    public let name: String
    public let priceTag: String
    public let subSpec: String
    public let img: CGImage?
    public let isHeroLatest: Bool
    public init(name: String, priceTag: String, subSpec: String, img: CGImage?, isHeroLatest: Bool = false) {
        self.name = name; self.priceTag = priceTag; self.subSpec = subSpec; self.img = img; self.isHeroLatest = isHeroLatest
    }
}

public func drawL34_FourGenCostLadder(_ ctx: CGContext, title: String, subtitle: String,
                                      gens: [KNGenCard], trendBadge: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    let ep = knEaseOut(Double(p))
    knUnifiedAlpha(ctx, alpha: ep) {
        knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 38, color: KNTheme.white)], x: 44, y: 24)
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 18, color: KNTheme.muted)], x: 44, y: 74)
    }

    let n = min(4, gens.count)
    let gap: CGFloat = 18
    let cw = (KN_W - 88 - gap * CGFloat(n - 1)) / CGFloat(n)
    let cardTop: CGFloat = 124
    let cardH: CGFloat = 358

    for i in 0..<n {
        let g = gens[i]
        let sp = knEaseOut(knClamp01((Double(p) - Double(i) * 0.12) / 0.48))
        let a = max(0.32, Double(sp))
        let x = 44 + CGFloat(i) * (cw + gap)
        let r = knRect(x, cardTop, cw, cardH).integral

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            // Card surface
            ctx.addPath(knRoundedPath(r, radius: 16))
            ctx.setFillColor(g.isHeroLatest ? knRGBA(14, 42, 42, 0.94) : KNTheme.obsidianCard); ctx.fillPath()
            if g.isHeroLatest {
                knStrokeGradBorder(ctx, rect: r, radius: 16, grad: KNTheme.gradAurora, lw: 1.8)
            } else {
                knStrokeCard(ctx, rect: r, radius: 16, color: knRGBA(255,255,255,0.12))
            }

            // Top model name + price drop tag
            knText(ctx, [KNSpan(g.name, font: "HelveticaNeue-LightItalic", size: 24, color: KNTheme.white)],
                   x: x + cw * 0.5, y: cardTop + 18, align: .center)
            knText(ctx, [KNSpan(g.priceTag, font: "PingFangSC-Semibold", size: 22,
                                color: g.isHeroLatest ? KNTheme.mint : KNTheme.amber)],
                   x: x + cw * 0.5, y: cardTop + 52, align: .center)

            // Product photo box
            let pr = knRect(x + 14, cardTop + 94, cw - 28, 206).integral
            if let im = g.img {
                ctx.saveGState()
                ctx.addPath(knRoundedPath(pr, radius: 12)); ctx.clip()
                knDrawCover(ctx, im, in: pr, zoom: 1.04)
                ctx.restoreGState()
                knStrokeCard(ctx, rect: pr, radius: 12, color: knRGBA(255,255,255,0.10))
            } else {
                ctx.addPath(knRoundedPath(pr, radius: 12))
                ctx.setFillColor(KNTheme.charcoal); ctx.fillPath()
            }

            // Spec line
            knText(ctx, [KNSpan(g.subSpec, font: "PingFangSC-Regular", size: 15,
                                color: g.isHeroLatest ? KNTheme.white : KNTheme.silver)],
                   x: x + cw * 0.5, y: cardTop + 314, align: .center)
        }
    }

    // Bottom cost-down + performance-up stepped bar strip
    let barY: CGFloat = 508
    let br = knRect(44, barY, KN_W - 88, 64).integral
    ctx.addPath(knRoundedPath(br, radius: 14))
    ctx.setFillColor(knRGBA(16, 22, 32, 0.92)); ctx.fillPath()
    knStrokeCard(ctx, rect: br, radius: 14, color: knRGBA(57, 255, 176, 0.28))

    // Animated descending cost dots confined cleanly to left half (x=82..540) so zero overlap with right badge
    let pts: [CGPoint] = (0..<n).map { i in
        let px = 88.0 + CGFloat(i) * (440.0 / CGFloat(max(1, n - 1)))
        let pyTop = barY + 18 + CGFloat(i) * 9.0
        return CGPoint(x: px, y: knY(pyTop))
    }
    if pts.count >= 2 {
        ctx.saveGState()
        let path = CGMutablePath()
        path.move(to: pts[0])
        for pt in pts.dropFirst() { path.addLine(to: pt) }
        ctx.addPath(path)
        ctx.setStrokeColor(KNTheme.mint); ctx.setLineWidth(2.6); ctx.strokePath()
        for pt in pts {
            ctx.setFillColor(KNTheme.mint)
            ctx.fillEllipse(in: CGRect(x: pt.x - 5, y: pt.y - 5, width: 10, height: 10))
        }
        ctx.restoreGState()
    }
    knText(ctx, [KNSpan(trendBadge, font: "PingFangSC-Semibold", size: 18, color: KNTheme.mint)],
           x: KN_W - 64, y: barY + 20, align: .right)
}

// MARK: - L35: HardwareFourQuadrant (影智 #23 / #47 — 硬件四象限全包能力拆解)
public struct KNHwSpecBlock {
    public let title: String
    public let accent: CGColor
    public let bullets: [String]
    public init(title: String, accent: CGColor, bullets: [String]) {
        self.title = title; self.accent = accent; self.bullets = bullets
    }
}

public func drawL35_HardwareFourQuadrant(_ ctx: CGContext, title: String, subtitle: String,
                                         blocks: [KNHwSpecBlock], heroImg: CGImage,
                                         deliveryStat: String, deliveryNote: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    let ep = knEaseOut(Double(p))

    knUnifiedAlpha(ctx, alpha: ep) {
        knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 36, color: KNTheme.white)], x: 44, y: 24)
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)], x: 44, y: 72)
    }

    // Left 2x2 spec quadrant grid (x=44..660, y=116..482)
    let gx: CGFloat = 44, gy: CGFloat = 116
    let gapX: CGFloat = 18, gapY: CGFloat = 16
    let bw: CGFloat = 300, bh: CGFloat = 176
    for i in 0..<min(4, blocks.count) {
        let b = blocks[i]
        let col = i % 2, row = i / 2
        let sp = knEaseOut(knClamp01((Double(p) - Double(i) * 0.11) / 0.45))
        let a = max(0.32, Double(sp))
        let x = gx + CGFloat(col) * (bw + gapX)
        let y = gy + CGFloat(row) * (bh + gapY)
        let r = knRect(x, y, bw, bh).integral

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            ctx.addPath(knRoundedPath(r, radius: 14))
            ctx.setFillColor(KNTheme.obsidianCard); ctx.fillPath()
            knStrokeCard(ctx, rect: r, radius: 14, color: knRGBA(255,255,255,0.10))
            // Top accent hairline
            ctx.setFillColor(b.accent)
            ctx.fill(knRect(x + 16, y + 14, 34, 3.5))
            knText(ctx, [KNSpan(b.title, font: "PingFangSC-Semibold", size: 21, color: KNTheme.white)], x: x + 16, y: y + 26)
            for (j, line) in b.bullets.prefix(3).enumerated() {
                knText(ctx, [
                    KNSpan("· ", font: "PingFangSC-Bold", size: 16, color: b.accent),
                    KNSpan(line, font: "PingFangSC-Regular", size: 16, color: KNTheme.silver)
                ], x: x + 16, y: y + 66 + CGFloat(j) * 30)
            }
        }
    }

    // Bottom left delivery highlight strip (y=498..574)
    let dr = knRect(44, 498, 618, 74).integral
    knUnifiedAlpha(ctx, alpha: ep) {
        ctx.addPath(knRoundedPath(dr, radius: 14))
        ctx.setFillColor(knRGBA(14, 38, 44, 0.90)); ctx.fillPath()
        knStrokeCard(ctx, rect: dr, radius: 14, color: knRGBA(57, 255, 176, 0.34))
        knAurora(ctx, [KNSpan(deliveryStat, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: 66, y: 516)
        knText(ctx, [KNSpan(deliveryNote, font: "PingFangSC-Regular", size: 17, color: KNTheme.silver)], x: 642, y: 523, align: .right)
    }

    // Right tall hardware portrait showcase (x=686..1036, y=104..574)
    let hr = knRect(686, 104, 350, 468).integral
    knUnifiedAlpha(ctx, alpha: ep) {
        ctx.saveGState()
        ctx.addPath(knRoundedPath(hr, radius: 20)); ctx.clip()
        knDrawCover(ctx, heroImg, in: hr, zoom: knLerp(1.02, 1.08, p), focusY: 0.34)
        // Subtle bottom vignette
        let vg = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0), knRGBA(0,0,0,0.72)] as CFArray, locations: [0.55, 1.0])!
        ctx.drawLinearGradient(vg, start: CGPoint(x: hr.midX, y: hr.maxY), end: CGPoint(x: hr.midX, y: hr.minY), options: [])
        ctx.restoreGState()
        knStrokeGradBorder(ctx, rect: hr, radius: 20, grad: KNTheme.gradAurora, lw: 1.4)
        knText(ctx, [KNSpan("ALL-IN-ONE HARDWARE", font: "HelveticaNeue-Bold", size: 13, color: KNTheme.mint, track: 2.0)],
               x: hr.midX, y: 536, align: .center)
    }
}

// MARK: - L36: PhoneUIAndDualPanel (产品分享 #10 / 洛可可 #12 — 手机/App 样机 + 右双栏系统能力)
public struct KNDualPanelCol {
    public let pillTitle: String
    public let isFlamePill: Bool
    public let items: [(String, String)]
    public init(pillTitle: String, isFlamePill: Bool, items: [(String, String)]) {
        self.pillTitle = pillTitle; self.isFlamePill = isFlamePill; self.items = items
    }
}

public func drawL36_PhoneUIAndDualPanel(_ ctx: CGContext, title: String, subtitle: String,
                                        screenImg: CGImage, phoneCaption: String,
                                        leftCol: KNDualPanelCol, rightCol: KNDualPanelCol,
                                        footerQuote: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    let ep = knEaseOut(Double(p))

    knUnifiedAlpha(ctx, alpha: ep) {
        knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 36, color: KNTheme.white)], x: 44, y: 22)
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)], x: 44, y: 70)
    }

    // Left sleek smartphone device frame (x=54..294, y=114..566)
    let pr = knRect(54, 114, 234, 452).integral
    knUnifiedAlpha(ctx, alpha: ep) {
        // Soft cobalt aura behind phone
        let pg = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(17, 137, 230, 0.24), knRGBA(0,0,0,0)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawRadialGradient(pg, startCenter: CGPoint(x: pr.midX, y: pr.midY), startRadius: 0,
                               endCenter: CGPoint(x: pr.midX, y: pr.midY), endRadius: 210, options: [])

        // Metallic bezel
        ctx.addPath(knRoundedPath(pr, radius: 34))
        ctx.setFillColor(knRGBA(22, 26, 36, 1.0)); ctx.fillPath()
        knStrokeCard(ctx, rect: pr, radius: 34, color: knRGBA(160, 185, 220, 0.42), lw: 2.0)

        // Inner screen
        let sr = knRect(64, 124, 214, 432).integral
        ctx.saveGState()
        ctx.addPath(knRoundedPath(sr, radius: 26)); ctx.clip()
        knDrawCover(ctx, screenImg, in: sr, zoom: 1.03, focusY: 0.45)
        // Subtle dark UI overlay header + status bar & bottom pill so any photo reads like an active Agent App
        let topGrad = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(6,10,16,0.88), knRGBA(6,10,16,0.0)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawLinearGradient(topGrad, start: CGPoint(x: sr.midX, y: sr.maxY), end: CGPoint(x: sr.midX, y: sr.maxY - 90), options: [])
        let botGrad = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(6,10,16,0.0), knRGBA(6,10,16,0.92)] as CFArray, locations: [0.0, 1.0])!
        ctx.drawLinearGradient(botGrad, start: CGPoint(x: sr.midX, y: sr.minY + 120), end: CGPoint(x: sr.midX, y: sr.minY), options: [])
        ctx.restoreGState()

        // Dynamic Island notch
        let notch = knRect(136, 134, 70, 16).integral
        ctx.addPath(knRoundedPath(notch, radius: 8)); ctx.setFillColor(KNTheme.black); ctx.fillPath()

        knText(ctx, [KNSpan(phoneCaption, font: "PingFangSC-Semibold", size: 16, color: KNTheme.mint)],
               x: pr.midX, y: 516, align: .center)
    }

    // Right dual capability panels (x=324..1036, y=116..498)
    let cols = [leftCol, rightCol]
    let colW: CGFloat = 344
    let colGap: CGFloat = 24
    for (ci, col) in cols.enumerated() {
        let sp = knEaseOut(knClamp01((Double(p) - Double(ci) * 0.16) / 0.50))
        let a = max(0.32, Double(sp))
        let cx = 324 + CGFloat(ci) * (colW + colGap)
        let box = knRect(cx, 116, colW, 382).integral

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            ctx.addPath(knRoundedPath(box, radius: 18))
            ctx.setFillColor(KNTheme.obsidianCard); ctx.fillPath()
            knStrokeCard(ctx, rect: box, radius: 18, color: knRGBA(255,255,255,0.11))

            // Top gradient header pill
            let hp = knRect(cx + 18, 134, colW - 36, 44).integral
            knFillGrad(ctx, rect: hp, radius: 22, grad: col.isFlamePill ? KNTheme.gradFlameHoriz : KNTheme.gradAurora, angle: 0)
            knCenteredInBox(ctx, [KNSpan(col.pillTitle, font: "PingFangSC-Semibold", size: 19, color: KNTheme.white)],
                            box: hp, x: hp.midX, align: .center)

            // 4 structured items
            for (ri, it) in col.items.prefix(4).enumerated() {
                let ry = 198 + CGFloat(ri) * 72
                if ri > 0 {
                    ctx.setFillColor(knRGBA(255,255,255,0.06))
                    ctx.fill(knRect(cx + 22, ry - 8, colW - 44, 1.0))
                }
                knText(ctx, [KNSpan(it.0, font: "PingFangSC-Semibold", size: 18, color: col.isFlamePill ? KNTheme.amber : KNTheme.mint)],
                       x: cx + 22, y: ry)
                knText(ctx, [KNSpan(it.1, font: "PingFangSC-Regular", size: 15, color: KNTheme.silver)],
                       x: cx + 22, y: ry + 26)
            }
        }
    }

    // Bottom takeaway line
    knUnifiedAlpha(ctx, alpha: ep) {
        knText(ctx, [KNSpan(footerQuote, font: "PingFangSC-Semibold", size: 20, color: KNTheme.white)],
               x: 324, y: 528)
    }
}

// MARK: - L37: BrainThreeOrbToForms (洛可可 #14 / 影智 #56 — 三色大脑圆球 → 四形态分叉映射)
public struct KNBrainOrb {
    public let title: String
    public let role: String
    public let sub: String
    public let colorTop: CGColor
    public let colorBot: CGColor
    public init(title: String, role: String, sub: String, colorTop: CGColor, colorBot: CGColor) {
        self.title = title; self.role = role; self.sub = sub; self.colorTop = colorTop; self.colorBot = colorBot
    }
}

public func drawL37_BrainThreeOrbToForms(_ ctx: CGContext, title: String, subtitle: String,
                                         orbs: [KNBrainOrb], targetForms: [(String, String)],
                                         footer: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    let ep = knEaseOut(Double(p))
    knUnifiedAlpha(ctx, alpha: ep) {
        knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 36, color: KNTheme.white)], x: 44, y: 24)
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)], x: 44, y: 72)
    }

    // Left 3 horizontal glowing orbs connected by arrows (x=130, 326, 522; cy=312)
    let cxs: [CGFloat] = [132, 326, 520]
    let cyTop: CGFloat = 312
    let dia: CGFloat = 148

    for i in 0..<min(3, orbs.count) {
        let o = orbs[i]
        let sp = knEaseBackOut(knClamp01((Double(p) - Double(i) * 0.14) / 0.48))
        let a = max(0.32, knClamp01(Double(sp)))
        let cx = cxs[i]
        let r = CGRect(x: cx - dia * 0.5, y: knY(cyTop + dia * 0.5), width: dia, height: dia).integral

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            let halo = CGGradient(colorsSpace: knCSRGB, colors: [o.colorTop.copy(alpha: 0.25)!, knRGBA(0,0,0,0)] as CFArray, locations: [0.0, 1.0])!
            ctx.drawRadialGradient(halo, startCenter: CGPoint(x: cx, y: knY(cyTop)), startRadius: 0,
                                   endCenter: CGPoint(x: cx, y: knY(cyTop)), endRadius: dia * 0.80, options: [])
            ctx.saveGState()
            ctx.addEllipse(in: r); ctx.clip()
            let g = CGGradient(colorsSpace: knCSRGB, colors: [o.colorTop, o.colorBot] as CFArray, locations: [0.0, 1.0])!
            ctx.drawLinearGradient(g, start: CGPoint(x: r.minX, y: r.maxY), end: CGPoint(x: r.maxX, y: r.minY), options: [])
            ctx.restoreGState()

            knText(ctx, [KNSpan(o.title, font: "PingFangSC-Semibold", size: 28, color: KNTheme.white)], x: cx, y: cyTop - 32, align: .center)
            knText(ctx, [KNSpan(o.role, font: "PingFangSC-Medium", size: 17, color: knRGBA(255,255,255,0.92))], x: cx, y: cyTop + 4, align: .center)
            knText(ctx, [KNSpan(o.sub, font: "PingFangSC-Regular", size: 15, color: KNTheme.silver)], x: cx, y: cyTop + 96, align: .center)
        }

        if i < 2 {
            let ax1 = cx + dia * 0.5 + 8
            let ax2 = cxs[i + 1] - dia * 0.5 - 8
            ctx.setStrokeColor(knRGBA(255,255,255,0.45 * ep)); ctx.setLineWidth(2.2)
            ctx.move(to: CGPoint(x: ax1, y: knY(cyTop))); ctx.addLine(to: CGPoint(x: ax2, y: knY(cyTop))); ctx.strokePath()
            ctx.move(to: CGPoint(x: ax2 - 7, y: knY(cyTop - 6))); ctx.addLine(to: CGPoint(x: ax2, y: knY(cyTop))); ctx.addLine(to: CGPoint(x: ax2 - 7, y: knY(cyTop + 6))); ctx.strokePath()
        }
    }

    // Fan-out smooth bezier branches from Orb 3 right edge (x=602) -> 4 target form cards (x=686..1036)
    let m = min(4, targetForms.count)
    let startY: CGFloat = 152, rowH: CGFloat = 78, rowGap: CGFloat = 16
    for j in 0..<m {
        let tf = targetForms[j]
        let ry = startY + CGFloat(j) * (rowH + rowGap)
        let midY = ry + rowH * 0.5
        let sp = knEaseOut(knClamp01((Double(p) - 0.30 - Double(j) * 0.08) / 0.42))
        let a = max(0.32, Double(sp))

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 604, y: knY(cyTop)))
            path.addCurve(to: CGPoint(x: 682, y: knY(midY)),
                          control1: CGPoint(x: 646, y: knY(cyTop)),
                          control2: CGPoint(x: 642, y: knY(midY)))
            ctx.addPath(path)
            ctx.setStrokeColor(knRGBA(57, 255, 176, 0.55)); ctx.setLineWidth(2.0); ctx.strokePath()

            let card = knRect(686, ry, 350, rowH).integral
            ctx.addPath(knRoundedPath(card, radius: 14))
            ctx.setFillColor(j == 2 ? knRGBA(14, 46, 44, 0.94) : KNTheme.obsidianCard); ctx.fillPath()
            knStrokeCard(ctx, rect: card, radius: 14, color: j == 2 ? KNTheme.mint : knRGBA(255,255,255,0.14), lw: j == 2 ? 1.6 : 1.1)
            ctx.setFillColor(j == 2 ? KNTheme.mint : KNTheme.cobalt)
            ctx.fill(knRect(686, ry + 16, 4, rowH - 32))
            knText(ctx, [KNSpan(tf.0, font: "PingFangSC-Semibold", size: 22, color: KNTheme.white)], x: 708, y: ry + 14)
            knText(ctx, [KNSpan(tf.1, font: "PingFangSC-Regular", size: 15, color: KNTheme.silver)], x: 708, y: ry + 46)
        }
    }

    knUnifiedAlpha(ctx, alpha: ep) {
        knText(ctx, [KNSpan(footer, font: "PingFangSC-Medium", size: 18, color: KNTheme.muted)], x: 44, y: 554)
    }
}

// MARK: - L38: PastVsNowCleanSplit (洛可可 #21 — 过去 vs 现在极简光束无框对照)
public func drawL38_PastVsNowCleanSplit(_ ctx: CGContext, title: String, subtitle: String,
                                        leftHeading: String, leftPoints: [String],
                                        rightHeading: String, rightPoints: [String],
                                        conclusion: String, p: CGFloat = 1.0,
                                        leftP: CGFloat? = nil, rightP: CGFloat? = nil, conclusionP: CGFloat? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.24))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 42, color: KNTheme.white)],
             x: KN_W * 0.5, y: 42, align: .center, reveal: hp)
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Ultralight", size: 28, color: KNTheme.silver, track: 2.0)],
               x: KN_W * 0.5, y: 102, align: .center)
    }

    let beamP = knEaseStage(knClamp01((Double(p) - 0.08) / 0.30))
    let lineW = (KN_W - 140) * beamP
    let lx = (KN_W - lineW) * 0.5
    knFillGrad(ctx, rect: knRect(lx, 166, max(2, lineW), 2.2), radius: 1, grad: KNTheme.gradAurora, angle: 0)
    ctx.setFillColor(knRGBA(255,255,255,0.14 * beamP)); ctx.fill(knRect(KN_W * 0.5, 204, 1.5, max(2, 246 * beamP)))

    let spL0 = leftP != nil ? knEaseStage(Double(leftP!)) : knEaseStage(knClamp01((Double(p) - 0.12) / 0.28))
    knUnifiedAlpha(ctx, alpha: max(0.32, spL0)) {
        knText(ctx, [KNSpan(leftHeading, font: "PingFangSC-Ultralight", size: 36, color: KNTheme.muted)], x: 112 - (1.0 - spL0) * 24, y: 204)
    }
    for (i, pt) in leftPoints.prefix(4).enumerated() {
        let lp = leftP != nil ? knEaseStage(knClamp01((Double(leftP!) - Double(i) * 0.14) / 0.45)) : knEaseStage(knClamp01((Double(p) - 0.16 - Double(i) * 0.08) / 0.26))
        knUnifiedAlpha(ctx, alpha: max(0.28, lp)) {
            knText(ctx, [
                KNSpan("—  ", font: "PingFangSC-Regular", size: 22, color: KNTheme.dim),
                KNSpan(pt, font: "PingFangSC-Regular", size: 23, color: KNTheme.silver)
            ], x: 112 - (1.0 - lp) * 24, y: 274 + CGFloat(i) * 48)
        }
    }

    let spR0 = rightP != nil ? knEaseStage(Double(rightP!)) : knEaseStage(knClamp01((Double(p) - 0.36) / 0.28))
    knUnifiedAlpha(ctx, alpha: max(0.28, spR0)) {
        knAurora(ctx, [KNSpan(rightHeading, font: "PingFangSC-Semibold", size: 36, color: KNTheme.white)], x: 594 + (1.0 - spR0) * 24, y: 204)
    }
    for (i, pt) in rightPoints.prefix(4).enumerated() {
        let rp = rightP != nil ? knEaseStage(knClamp01((Double(rightP!) - Double(i) * 0.14) / 0.45)) : knEaseStage(knClamp01((Double(p) - 0.42 - Double(i) * 0.08) / 0.26))
        knUnifiedAlpha(ctx, alpha: max(0.26, rp)) {
            knText(ctx, [
                KNSpan("▸  ", font: "PingFangSC-Semibold", size: 22, color: KNTheme.mint),
                KNSpan(pt, font: "PingFangSC-Medium", size: 23, color: KNTheme.white)
            ], x: 594 + (1.0 - rp) * 24, y: 274 + CGFloat(i) * 48)
        }
    }

    let rawB = conclusionP != nil ? Double(conclusionP!) : knClamp01((Double(p) - 0.68) / 0.28)
    let spB = knEaseBackOut(rawB)
    let cB = CGFloat(knClamp01(Double(spB)))
    knUnifiedAlpha(ctx, alpha: max(0.24, cB)) {
        let cr = knRect(120, 496 + (1.0 - cB) * 20, KN_W - 240, 56).integral
        ctx.addPath(knRoundedPath(cr, radius: 28))
        ctx.setFillColor(knRGBA(14, 34, 42, 0.88)); ctx.fillPath()
        knStrokeCard(ctx, rect: cr, radius: 28, color: knRGBA(57, 255, 176, 0.42), lw: 1.3)
        knCenteredInBox(ctx, [KNSpan(conclusion, font: "PingFangSC-Semibold", size: 20, color: KNTheme.white)],
                        box: cr, x: KN_W * 0.5, align: .center)
    }
}

// MARK: - L39: LeftPhotoRightFeatureList (影智 #15 / #21 — 左大图实证 + 右四条微光图标精讲)
public struct KNFeatureRow {
    public let icon: KNIcon
    public let title: String
    public let desc: String
    public let accent: CGColor
    public init(icon: KNIcon, title: String, desc: String, accent: CGColor) {
        self.icon = icon; self.title = title; self.desc = desc; self.accent = accent
    }
}

public func drawL39_LeftPhotoRightFeatureList(_ ctx: CGContext, title: String, subtitle: String,
                                              proofImg: CGImage, proofBadge: String,
                                              rows: [KNFeatureRow], activeIndex: Int = 0, p: CGFloat = 1.0,
                                              rowP: [CGFloat]? = nil, mediaZoom: CGFloat? = nil) {
    beginKNStage(ctx, subtleGlow: true)
    let hp = knEaseOut(knClamp01(Double(p) / 0.22))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 36, color: KNTheme.white)], x: 44, y: 22, align: .left, reveal: hp)
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)], x: 44, y: 70)
    }

    let pr = knRect(44, 114, 442, 454).integral
    knUnifiedAlpha(ctx, alpha: max(0.35, hp)) {
        ctx.saveGState()
        ctx.addPath(knRoundedPath(pr, radius: 20)); ctx.clip()
        knDrawCover(ctx, proofImg, in: pr, zoom: mediaZoom ?? knLerp(1.02, 1.11, p), focusY: 0.45)
        let vg = CGGradient(colorsSpace: knCSRGB, colors: [knRGBA(0,0,0,0), knRGBA(0,0,0,0.68)] as CFArray, locations: [0.62, 1.0])!
        ctx.drawLinearGradient(vg, start: CGPoint(x: pr.midX, y: pr.maxY), end: CGPoint(x: pr.midX, y: pr.minY), options: [])
        ctx.restoreGState()
        knStrokeCard(ctx, rect: pr, radius: 20, color: knRGBA(255,255,255,0.16), lw: 1.4)

        let bp = knRect(62, 132, 206, 36).integral
        ctx.addPath(knRoundedPath(bp, radius: 18))
        ctx.setFillColor(knRGBA(8, 12, 18, 0.84)); ctx.fillPath()
        knStrokeCard(ctx, rect: bp, radius: 18, color: knRGBA(57, 255, 176, 0.48), lw: 1.2)
        knCenteredInBox(ctx, [KNSpan("●  " + proofBadge, font: "PingFangSC-Semibold", size: 15, color: KNTheme.mint)],
                        box: bp, x: bp.midX, align: .center)
    }

    let n = min(4, rows.count)
    let gap: CGFloat = 14
    let rh = (454 - gap * CGFloat(n - 1)) / CGFloat(n)
    for i in 0..<n {
        let row = rows[i]
        let isAct = (i == activeIndex)
        let sp = rowP != nil && i < rowP!.count ? knEaseStage(Double(rowP![i])) : knEaseStage(knClamp01((Double(p) - 0.10 - Double(i) * 0.12) / 0.34))
        let dx = (1.0 - sp) * 34.0 + (isAct ? -6.0 : 0.0)
        let ry = 114 + CGFloat(i) * (rh + gap)
        let rr = knRect(514 + dx, ry, 522, rh).integral

        knUnifiedAlpha(ctx, alpha: max(0.32, sp)) {
            if isAct {
                knFillGrad(ctx, rect: rr, radius: 16, grad: KNTheme.gradEmeraldGlow, angle: 0)
                knStrokeGradBorder(ctx, rect: rr, radius: 16, grad: KNTheme.gradAurora, lw: 1.8)
            } else {
                ctx.addPath(knRoundedPath(rr, radius: 16))
                ctx.setFillColor(KNTheme.obsidianCard); ctx.fillPath()
                knStrokeCard(ctx, rect: rr, radius: 16, color: knRGBA(255,255,255,0.10))
            }
            let icr = knRect(534 + dx, ry + (rh - 52) * 0.5, 52, 52).integral
            ctx.addEllipse(in: icr)
            ctx.setFillColor(row.accent.copy(alpha: isAct ? 0.28 : 0.14)!); ctx.fillPath()
            drawKNIcon(ctx, kind: row.icon, cx: icr.midX, cyTop: ry + rh * 0.5, size: 26, color: row.accent, lw: 2.2)

            knText(ctx, [KNSpan(row.title, font: "PingFangSC-Semibold", size: 21, color: KNTheme.white)], x: 604 + dx, y: ry + 18)
            knText(ctx, [KNSpan(row.desc, font: "PingFangSC-Regular", size: 16, color: isAct ? KNTheme.white : KNTheme.silver)], x: 604 + dx, y: ry + 50)
        }
    }
}

// MARK: - L40: PartnerShowcaseRow (影智 #38 / #44 / #51 — 多列带眉标基地/生态/合作品牌卡片墙)
public struct KNPartnerCard {
    public let badge: String
    public let title: String
    public let stat: String
    public let img: CGImage
    public let isHighlight: Bool
    public init(badge: String, title: String, stat: String, img: CGImage, isHighlight: Bool = false) {
        self.badge = badge; self.title = title; self.stat = stat; self.img = img; self.isHighlight = isHighlight
    }
}

public func drawL40_PartnerShowcaseRow(_ ctx: CGContext, title: String, subtitle: String,
                                       cards: [KNPartnerCard], footerNote: String, p: CGFloat = 1.0,
                                       cardP: [CGFloat]? = nil, mediaZoom: CGFloat? = nil) {
    beginKNStage(ctx, subtleGlow: true)
    let hp = knEaseOut(knClamp01(Double(p) / 0.25))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 38, color: KNTheme.white)], x: 44, y: 22, align: .left, reveal: hp)
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)], x: 44, y: 72)
    }

    let n = min(4, cards.count)
    let gap: CGFloat = 18
    let cw = (KN_W - 88 - gap * CGFloat(n - 1)) / CGFloat(n)
    let cy: CGFloat = 118, ch: CGFloat = 412

    let darkHeaderGrad = CGGradient(
        colorsSpace: knCSRGB,
        colors: [knRGBA(24, 34, 52, 0.98), knRGBA(14, 20, 32, 0.98)] as CFArray,
        locations: [0.0, 1.0]
    )!

    for i in 0..<n {
        let c = cards[i]
        let sp = cardP != nil && i < cardP!.count ? knEaseStage(Double(cardP![i])) : knEaseStage(knClamp01((Double(p) - 0.10 - Double(i) * 0.18) / 0.42))
        let a = max(0.32, Double(sp))
        let dy = (1.0 - sp) * 32.0
        let x = 44 + CGFloat(i) * (cw + gap)
        let r = knRect(x, cy + dy, cw, ch).integral

        knUnifiedAlpha(ctx, alpha: CGFloat(a)) {
            ctx.addPath(knRoundedPath(r, radius: 16))
            ctx.setFillColor(c.isHighlight ? knRGBA(14, 24, 34, 0.98) : KNTheme.obsidianCard); ctx.fillPath()
            if c.isHighlight {
                knStrokeGradBorder(ctx, rect: r, radius: 16, grad: KNTheme.gradAurora, lw: 1.8)
            } else {
                knStrokeCard(ctx, rect: r, radius: 16, color: knRGBA(255,255,255,0.13), lw: 1.2)
            }

            let hr = knRect(x, cy + dy, cw, 54).integral
            ctx.saveGState()
            ctx.addPath(knRoundedPath(r, radius: 16)); ctx.clip()
            if c.isHighlight {
                knFillGrad(ctx, rect: hr, radius: 0, grad: KNTheme.gradAurora, angle: 0)
            } else {
                knFillGrad(ctx, rect: hr, radius: 0, grad: darkHeaderGrad, angle: 90)
                knFillGrad(ctx, rect: knRect(x, cy + dy, cw, 3.5), radius: 0, grad: KNTheme.gradAurora, angle: 0)
                ctx.setFillColor(knRGBA(255,255,255,0.08))
                ctx.fill(knRect(x, cy + dy + 53, cw, 1.0))
            }
            ctx.restoreGState()
            knCenteredInBox(ctx, [KNSpan(c.badge, font: "PingFangSC-Semibold", size: 18,
                                         color: c.isHighlight ? KNTheme.inkDark : KNTheme.cyan)],
                            box: hr, x: hr.midX, align: .center)

            let pr = knRect(x + 10, cy + dy + 64, cw - 20, 232).integral
            ctx.saveGState()
            ctx.addPath(knRoundedPath(pr, radius: 10)); ctx.clip()
            knDrawCover(ctx, c.img, in: pr, zoom: mediaZoom ?? knLerp(1.02, 1.10, p), focusY: 0.45)
            ctx.restoreGState()

            knText(ctx, [KNSpan(c.title, font: "PingFangSC-Semibold", size: 21, color: KNTheme.white)],
                   x: x + 16, y: cy + dy + 312)
            knText(ctx, [KNSpan(c.stat, font: "PingFangSC-Medium", size: 16, color: c.isHighlight ? KNTheme.mint : KNTheme.silver)],
                   x: x + 16, y: cy + dy + 350)
        }
    }

    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(footerNote, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)], x: 44, y: 554)
    }
}

// MARK: - L41: SixStepNumberedGrid (影智 #05 / 产品分享 #16 — 6 步编号递进工作流网格)
public struct KNSixStepItem {
    public let num: String
    public let title: String
    public let sub1: String
    public let sub2: String
    public init(num: String, title: String, sub1: String, sub2: String) {
        self.num = num; self.title = title; self.sub1 = sub1; self.sub2 = sub2
    }
}

public func drawL41_SixStepNumberedGrid(_ ctx: CGContext, title: String, subtitle: String,
                                        steps: [KNSixStepItem], highlightIndices: Set<Int> = [2, 5],
                                        footerRule: String, p: CGFloat = 1.0) {
    beginKNStage(ctx, subtleGlow: true)
    let hp = knEaseOut(knClamp01(Double(p) / 0.22))
    knAurora(ctx, [KNSpan(title, font: "PingFangSC-Semibold", size: 36, color: KNTheme.white)], x: 44, y: 22, align: .left, reveal: hp)
    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(subtitle, font: "PingFangSC-Regular", size: 17, color: KNTheme.muted)], x: 44, y: 70)
    }

    let cols = 3
    let gapX: CGFloat = 18, gapY: CGFloat = 18
    let cw = (KN_W - 88 - gapX * 2) / 3.0
    let ch: CGFloat = 192

    for i in 0..<min(6, steps.count) {
        let st = steps[i]
        let c = i % cols, rIdx = i / cols
        let isHi = highlightIndices.contains(i)
        let sp = knEaseStage(knClamp01((Double(p) - 0.08 - Double(i) * 0.10) / 0.32))
        let dy = (1.0 - sp) * 34.0 + (isHi ? -3.0 : 0.0)
        let x = 44 + CGFloat(c) * (cw + gapX)
        let y = 114 + CGFloat(rIdx) * (ch + gapY) + dy
        let r = knRect(x, y, cw, ch).integral

        knUnifiedAlpha(ctx, alpha: max(0.32, sp)) {
            if isHi {
                knFillGrad(ctx, rect: r, radius: 16, grad: KNTheme.gradEmeraldGlow, angle: 135)
                knStrokeGradBorder(ctx, rect: r, radius: 16, grad: KNTheme.gradAurora, lw: 1.8)
            } else {
                ctx.addPath(knRoundedPath(r, radius: 16))
                ctx.setFillColor(KNTheme.obsidianCard); ctx.fillPath()
                knStrokeCard(ctx, rect: r, radius: 16, color: knRGBA(255,255,255,0.11))
            }

            let nr = knRect(x + 18, y + 18, 44, 30).integral
            ctx.addPath(knRoundedPath(nr, radius: 8))
            ctx.setFillColor(isHi ? KNTheme.mint : knRGBA(17, 137, 230, 0.25)); ctx.fillPath()
            knCenteredInBox(ctx, [KNSpan(st.num, font: "HelveticaNeue-Bold", size: 16, color: isHi ? KNTheme.inkDark : KNTheme.cyan)],
                            box: nr, x: nr.midX, align: .center)
            knText(ctx, [KNSpan(st.title, font: "PingFangSC-Semibold", size: 24, color: KNTheme.white)], x: x + 74, y: y + 16)
            ctx.setFillColor(knRGBA(255,255,255,0.08)); ctx.fill(knRect(x + 18, y + 64, cw - 36, 1.0))
            knText(ctx, [KNSpan("· " + st.sub1, font: "PingFangSC-Medium", size: 17, color: isHi ? KNTheme.white : KNTheme.silver)], x: x + 18, y: y + 84)
            knText(ctx, [KNSpan("· " + st.sub2, font: "PingFangSC-Regular", size: 16, color: KNTheme.muted)], x: x + 18, y: y + 122)

            if c < 2 {
                knText(ctx, [KNSpan("→", font: "HelveticaNeue-Medium", size: 18, color: knRGBA(57, 255, 176, 0.55))],
                       x: x + cw + 9, y: y + ch * 0.5 - 12, align: .center)
            }
        }
    }

    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(footerRule, font: "PingFangSC-Semibold", size: 19, color: KNTheme.mint)],
               x: KN_W * 0.5, y: 544, align: .center)
    }
}

// MARK: - L42: MinimalEquationQuote (产品分享 #48 / #50 / #53 — 认知不等式/对仗双行金句 + 逻辑要点)
public func drawL42_MinimalEquationQuote(_ ctx: CGContext, eyebrow: String,
                                         leftTerm: String, operatorSym: String, rightTerm: String,
                                         subPunchline: String, bullets: [String], p: CGFloat = 1.0,
                                         eqLP: CGFloat? = nil, eqRP: CGFloat? = nil, subP: CGFloat? = nil, bulletP: [CGFloat]? = nil) {
    beginKNStage(ctx, subtleGlow: false)
    let hp = knEaseOut(knClamp01(Double(p) / 0.22))
    let g = CGGradient(colorsSpace: knCSRGB,
                       colors: [knRGBA(57, 255, 176, 0.14 * hp), knRGBA(17, 137, 230, 0.07 * hp), knRGBA(0,0,0,0)] as CFArray,
                       locations: [0.0, 0.5, 1.0])!
    ctx.drawRadialGradient(g, startCenter: CGPoint(x: KN_W * 0.5, y: knY(220)), startRadius: 0,
                           endCenter: CGPoint(x: KN_W * 0.5, y: knY(220)), endRadius: 420, options: [])

    knUnifiedAlpha(ctx, alpha: hp) {
        knText(ctx, [KNSpan(eyebrow, font: "PingFangSC-Ultralight", size: 24, color: KNTheme.muted, track: 2.5)],
               x: KN_W * 0.5, y: 66, align: .center)
    }

    let cL = CGFloat(knClamp01(Double(knEaseBackOut(eqLP != nil ? Double(eqLP!) : knClamp01((Double(p) - 0.08) / 0.34)))))
    let cR = CGFloat(knClamp01(Double(knEaseBackOut(eqRP != nil ? Double(eqRP!) : knClamp01((Double(p) - 0.20) / 0.34)))))
    let spL = [KNSpan(leftTerm, font: "PingFangSC-Ultralight", size: 68, color: KNTheme.silver)]
    let spO = [KNSpan("  " + operatorSym + "  ", font: "HelveticaNeue-Bold", size: 72, color: KNTheme.coral)]
    let spR = [KNSpan(rightTerm, font: "PingFangSC-Semibold", size: 68, color: KNTheme.white)]
    let wL = knMeasureSpans(spL).width, wO = knMeasureSpans(spO).width, wR = knMeasureSpans(spR).width
    let xStart = (KN_W - (wL + wO + wR)) * 0.5
    knUnifiedAlpha(ctx, alpha: max(0.32, cL)) {
        knText(ctx, spL, x: xStart, y: 146 + (1.0 - cL) * 22, align: .left)
    }
    knUnifiedAlpha(ctx, alpha: max(0.28, cR)) {
        knText(ctx, spO, x: xStart + wL, y: 144 + (1.0 - cR) * 18, align: .left)
        knText(ctx, spR, x: xStart + wL + wO, y: 146 + (1.0 - cR) * 22, align: .left)
    }

    let spSub = subP != nil ? knEaseStage(Double(subP!)) : knEaseStage(knClamp01((Double(p) - 0.26) / 0.28))
    knUnifiedAlpha(ctx, alpha: max(0.28, spSub)) {
        knAurora(ctx, [KNSpan(subPunchline, font: "PingFangSC-Semibold", size: 32, color: KNTheme.white, track: 1.5)],
                 x: KN_W * 0.5, y: 254 + (1.0 - spSub) * 14, align: .center, reveal: 1.0)
    }

    let lw = (KN_W - 220) * max(0.15, spSub)
    knFillGrad(ctx, rect: knRect((KN_W - lw) * 0.5, 326, max(2, lw), 2.0), radius: 1, grad: KNTheme.gradAurora, angle: 0)

    for (i, b) in bullets.prefix(3).enumerated() {
        let sp = bulletP != nil && i < bulletP!.count ? knEaseStage(Double(bulletP![i])) : knEaseStage(knClamp01((Double(p) - 0.42 - Double(i) * 0.14) / 0.30))
        knUnifiedAlpha(ctx, alpha: max(0.25, sp)) {
            knText(ctx, [
                KNSpan("0\(i + 1)  ", font: "HelveticaNeue-LightItalic", size: 22, color: KNTheme.mint),
                KNSpan(b, font: "PingFangSC-Regular", size: 22, color: KNTheme.silver)
            ], x: 146 - (1.0 - sp) * 20, y: 364 + CGFloat(i) * 58)
        }
    }
}
