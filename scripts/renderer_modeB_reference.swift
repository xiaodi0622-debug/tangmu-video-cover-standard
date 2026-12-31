import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

// ============================================================================
// Tang Mu (影智 XBOT) — Mode B (16:9 Speech / Forum Window) v9.0 Golden Host Template
// ============================================================================
// Compile together with the official 42-layout Keynote engine (NEVER rewrite cards in PIL!):
//   swiftc -O keynote_cards_v6_library.swift renderer_modeB_reference.swift -o render_modeB
//
// Design Rules Enforced by This Host:
//   1. Middle 16:9 Window (Y=650..1258, 1080x608) mounts REAL `keynote_cards_v6_library.swift`
//      layouts (L01-L42) with ZERO gray 1px border and high-weight Keynote typography!
//   2. Top & Bottom Stage Chrome (`drawEventStageChrome`) is PLUGGABLE per event's live KV
//      (e.g. Luokeke Blue Tech KV vs. Abaojie "重新上场" Coral/Violet KV), while locking:
//        - High-weight bold headline typography (NO ultra-thin skinny headlines!)
//        - Clean full-width Chinese punctuation (`？` not `?`)
//        - Balanced bottom IP capsule: `唐沐｜影智XBOT·创始人&CEO`
//   3. TRUE 0.22s Overlapping Cross-Dissolve (`renderWithDissolve`) with solid opaque obsidian
//      backdrop per Keynote scene so big text NEVER collides/smears across cuts or flashes black!
//   4. 1.6x-1.7x Crisp Speaker Closeup (`drawStageCloseup`) on 1080p source frames so Tang Mu
//      fills the frame clearly without audience heads or redundant background PPT clutter.
//   5. Full-Bleed Aspect-Fill Dual-Video Split (`drawDualVideoSplit`) with ZERO gray pillarboxes!
//   6. Exact SRT Keyword Sync (`beat(t, at:)`) driving per-item progress arrays (`itemP/barP/rowP`).
// ============================================================================

struct ModeBSubCue {
    let start: Double
    let end: Double
    let text: String
    let highlights: [String]
}

struct EventKVTheme {
    let eyebrow: String            // e.g. "重新上场 · 阿宝姐年度演讲" or "GEIA China 2026"
    let titleLine1: String         // High-weight bold line 1, e.g. "情绪价值"
    let titleLine2: String         // High-weight bold line 2 (full-width `？`!), e.g. "产品如何撑起来？"
    let accentGlowColor: CGColor   // Event KV glow color (e.g. KNTheme.coral or KNTheme.mint)
    let accentGrad: CGGradient     // Event KV accent gradient (e.g. KNTheme.gradFlame or KNTheme.gradAurora)
    let customOverlayPath: String? // Optional pre-rendered transparent 1080x1920 event KV PNG (Y=0..649 & Y=1259..1920)
}

func mbLoadImg(_ path: String) -> CGImage {
    let url = URL(fileURLWithPath: path)
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        fatalError("Cannot load image: \(path)")
    }
    return img
}

class MBFrameSeq {
    let dir: String
    let files: [String]
    init(_ dir: String) {
        self.dir = dir
        let fm = FileManager.default
        self.files = ((try? fm.contentsOfDirectory(atPath: dir)) ?? []).filter { $0.hasSuffix(".jpg") || $0.hasSuffix(".png") }.sorted()
        if self.files.isEmpty { fatalError("Empty frame sequence: \(dir)") }
    }
    func frame(at lt: Double) -> CGImage {
        let idx = max(0, min(files.count - 1, Int(round(lt * 30.0))))
        return mbLoadImg("\(dir)/\(files[idx])")
    }
}

func mbSaveJPG(_ img: CGImage, to path: String, quality: CGFloat = 0.98) {
    let url = URL(fileURLWithPath: path)
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil) else {
        fatalError("Cannot create dest: \(path)")
    }
    CGImageDestinationAddImage(dest, img, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
    CGImageDestinationFinalize(dest)
}

func mbParseSRTTime(_ s: String) -> Double {
    let parts = s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".").split(separator: ":")
    guard parts.count == 3, let h = Double(parts[0]), let m = Double(parts[1]), let sec = Double(parts[2]) else { return 0 }
    return h * 3600 + m * 60 + sec
}

func mbLoadSRT(_ path: String, keywordList: [String]) -> [ModeBSubCue] {
    guard let raw = try? String(contentsOfFile: path, encoding: .utf8) else { fatalError("Missing SRT: \(path)") }
    let blocks = raw.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n\n")
    var out: [ModeBSubCue] = []
    for b in blocks {
        let lines = b.split(separator: "\n").map { String($0).trimmingCharacters(in: .whitespaces) }
        guard lines.count >= 3 else { continue }
        let times = lines[1].components(separatedBy: "-->")
        guard times.count == 2 else { continue }
        let st = mbParseSRTTime(times[0])
        let en = mbParseSRTTime(times[1])
        let txt = lines[2...].joined(separator: " ")
        let matched = keywordList.filter { txt.contains($0) }
        out.append(ModeBSubCue(start: st, end: en, text: txt, highlights: matched))
    }
    return out
}

/// Bind every list item / bar / column / callout directly to its exact SRT timestamp (seconds).
func mbBeat(_ t: Double, at: Double, dur: Double = 0.42) -> CGFloat {
    CGFloat(knClamp01((t - at) / max(0.05, dur)))
}

/// Mount a 16:9 Keynote card inside Y=650..1258 with solid obsidian backing (prevents cross-cut text smearing & removes 1px gray box!)
func mbMountMW(_ ctx: CGContext, alpha: CGFloat = 1.0, solidBackdrop: Bool = true, _ draw16x9: (CGContext) -> Void) {
    mountKeynoteCard(ctx, in: knVRect(0, 650, 1080, 608), clip: true) { c in
        if alpha < 0.999 {
            knUnifiedAlpha(c, alpha: alpha) {
                if solidBackdrop {
                    c.setFillColor(KNTheme.black)
                    c.fill(knRect(0, 0, KN_W, KN_H))
                }
                draw16x9(c)
            }
        } else {
            if solidBackdrop {
                c.setFillColor(KNTheme.black)
                c.fill(knRect(0, 0, KN_W, KN_H))
            }
            draw16x9(c)
        }
    }
}

/// TRUE 0.22s overlapping cross-dissolve (outgoing stays 100% opaque while incoming dissolves on top with solid backdrop -> ZERO flash & ZERO text collision!)
func mbRenderWithDissolve(_ ctx: CGContext, t: Double, starts: [Double], dissolveDur: Double = 0.22,
                          drawScene: (CGContext, Int, CGFloat) -> Void) {
    var cur = 0
    for i in 0..<starts.count {
        if t >= starts[i] { cur = i }
    }
    if cur > 0 {
        let dt = t - starts[cur]
        if dt < dissolveDur {
            let u = knEaseOut(dt / dissolveDur)
            drawScene(ctx, cur - 1, 1.0)
            drawScene(ctx, cur, u)
            return
        }
    }
    drawScene(ctx, cur, 1.0)
}

/// Wide establishing shot (use briefly 1.5-2.5s for opening / applause atmosphere only!)
func mbDrawStageWide(_ ctx: CGContext, img: CGImage, zoom: CGFloat = 1.02, alpha: CGFloat = 1.0) {
    mbMountMW(ctx, alpha: alpha) { c in
        knDrawCover(c, img, in: knRect(0, 0, KN_W, KN_H), zoom: zoom, focusX: 0.50, focusY: 0.50)
    }
}

/// Mandatory Mode B 1.6x-1.7x Speaker Closeup (crops out audience heads & redundant background PPT; focuses on Tang Mu's expression!)
func mbDrawStageCloseup(_ ctx: CGContext, img: CGImage, zoom: CGFloat = 1.68, focusX: CGFloat = 0.22, focusY: CGFloat = 0.58,
                        calloutEyebrow: String? = nil, calloutTitle: String? = nil, calloutSub: String? = nil,
                        calloutP: CGFloat = 0.0, alpha: CGFloat = 1.0) {
    mbMountMW(ctx, alpha: alpha) { c in
        knDrawCover(c, img, in: knRect(0, 0, KN_W, KN_H), zoom: zoom, focusX: focusX, focusY: focusY)
        let vig = CGGradient(colorsSpace: knCSRGB,
                             colors: [knRGBA(0,0,0,0.46), knRGBA(0,0,0,0.0)] as CFArray,
                             locations: [0.0, 1.0])!
        c.drawLinearGradient(vig, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 560, y: 260), options: [])

        if let title = calloutTitle, calloutP > 0.01 {
            let ep = knEaseStage(Double(calloutP))
            let dx = (1.0 - ep) * -28.0
            knUnifiedAlpha(c, alpha: ep) {
                let hasSub = (calloutSub != nil && !calloutSub!.isEmpty)
                let boxH: CGFloat = hasSub ? 132 : 102
                let boxW: CGFloat = 530
                let bx: CGFloat = 34 + dx
                let by: CGFloat = KN_H - boxH - 28
                let br = knRect(bx, by, boxW, boxH).integral
                c.addPath(knRoundedPath(br, radius: 16))
                c.setFillColor(knRGBA(8, 13, 20, 0.88)); c.fillPath()
                knStrokeGradBorder(c, rect: br, radius: 16, grad: KNTheme.gradAurora, lw: 1.5)
                knFillGrad(c, rect: knRect(bx + 14, by + 18, 4.5, boxH - 36), radius: 2, grad: KNTheme.gradAurora, angle: 180)
                if let eb = calloutEyebrow {
                    knText(c, [KNSpan(eb, font: "HelveticaNeue-Bold", size: 14, color: KNTheme.cyan, track: 1.8)], x: bx + 32, y: by + 16)
                }
                knAurora(c, [KNSpan(title, font: "PingFangSC-Semibold", size: 34, track: 1.0)], x: bx + 32, y: by + 40, align: .left)
                if let sub = calloutSub, !sub.isEmpty {
                    knText(c, [KNSpan(sub, font: "PingFangSC-Regular", size: 18, color: KNTheme.silver)], x: bx + 32, y: by + 90)
                }
            }
        }
    }
}

/// Full-bleed aspect-fill real video B-roll inside the 16:9 middle window (ZERO gray sidebars!)
func mbDrawLiveBroll(_ ctx: CGContext, frame: CGImage, badge: String, headline: String, sub: String? = nil,
                     zoom: CGFloat = 1.03, focusX: CGFloat = 0.5, focusY: CGFloat = 0.5,
                     p: CGFloat = 1.0, alpha: CGFloat = 1.0) {
    mbMountMW(ctx, alpha: alpha) { c in
        knDrawCover(c, frame, in: knRect(0, 0, KN_W, KN_H), zoom: zoom, focusX: focusX, focusY: focusY)
        let bot = CGGradient(colorsSpace: knCSRGB,
                             colors: [knRGBA(0,0,0,0.0), knRGBA(0,0,0,0.44), knRGBA(0,0,0,0.88)] as CFArray,
                             locations: [0.46, 0.72, 1.0])!
        c.drawLinearGradient(bot, start: CGPoint(x: KN_W * 0.5, y: KN_H), end: CGPoint(x: KN_W * 0.5, y: 0), options: [])

        let ep = knEaseStage(Double(p))
        let dy = (1.0 - ep) * 18.0
        knUnifiedAlpha(c, alpha: ep) {
            let bSpans = [KNSpan("●  " + badge, font: "PingFangSC-Semibold", size: 16, color: KNTheme.mint, track: 0.8)]
            let bw = ceil(knMeasureSpans(bSpans).width) + 34
            let bRect = knRect(34, 24, bw, 38).integral
            c.addPath(knRoundedPath(bRect, radius: 19))
            c.setFillColor(knRGBA(8, 12, 18, 0.84)); c.fillPath()
            knStrokeCard(c, rect: bRect, radius: 19, color: knRGBA(57, 255, 176, 0.52), lw: 1.2)
            knCenteredInBox(c, bSpans, box: bRect, x: bRect.midX, align: .center)

            let hy: CGFloat = sub != nil ? (KN_H - 96 + dy) : (KN_H - 68 + dy)
            knFillGrad(c, rect: knRect(34, hy + 4, 5, sub != nil ? 68 : 40), radius: 2, grad: KNTheme.gradAurora, angle: 180)
            knText(c, [KNSpan(headline, font: "PingFangSC-Semibold", size: 32, color: KNTheme.white, track: 1.0)], x: 52, y: hy, shadow: true)
            if let s = sub {
                knText(c, [KNSpan(s, font: "PingFangSC-Regular", size: 19, color: KNTheme.silver)], x: 52, y: hy + 44, shadow: true)
            }
        }
    }
}

/// Full-bleed aspect-fill Dual-Video Split Screen (538x608 + 538x608) — ZERO pillarboxes!
func mbDrawDualVideoSplit(_ ctx: CGContext, leftFrame: CGImage, rightFrame: CGImage,
                          leftTag: String, rightTag: String, headline: String, sub: String,
                          p: CGFloat = 1.0, alpha: CGFloat = 1.0) {
    mbMountMW(ctx, alpha: alpha) { c in
        knDrawCover(c, leftFrame,  in: knRect(0,   0, 538, KN_H), zoom: 1.03, focusX: 0.5, focusY: 0.5)
        knDrawCover(c, rightFrame, in: knRect(542, 0, 538, KN_H), zoom: 1.03, focusX: 0.5, focusY: 0.5)
        c.setFillColor(KNTheme.black); c.fill(knRect(538, 0, 4, KN_H))
        knFillGrad(c, rect: knRect(539.2, 0, 1.6, KN_H), radius: 0, grad: KNTheme.gradAurora, angle: 180)

        let bot = CGGradient(colorsSpace: knCSRGB,
                             colors: [knRGBA(0,0,0,0.0), knRGBA(0,0,0,0.48), knRGBA(0,0,0,0.90)] as CFArray,
                             locations: [0.45, 0.72, 1.0])!
        c.drawLinearGradient(bot, start: CGPoint(x: KN_W * 0.5, y: KN_H), end: CGPoint(x: KN_W * 0.5, y: 0), options: [])

        let ep = knEaseStage(Double(p))
        let dy = (1.0 - ep) * 16.0
        knUnifiedAlpha(c, alpha: ep) {
            for (bx, txt) in [(24.0 as CGFloat, "●  " + leftTag), (566.0 as CGFloat, "●  " + rightTag)] {
                let sp = [KNSpan(txt, font: "PingFangSC-Semibold", size: 15, color: KNTheme.white, track: 0.6)]
                let bw = ceil(knMeasureSpans(sp).width) + 28
                let br = knRect(bx, 22, bw, 34).integral
                c.addPath(knRoundedPath(br, radius: 17))
                c.setFillColor(knRGBA(8, 12, 18, 0.82)); c.fillPath()
                knStrokeCard(c, rect: br, radius: 17, color: knRGBA(255, 255, 255, 0.24), lw: 1.0)
                knCenteredInBox(c, sp, box: br, x: br.midX, align: .center)
            }
            let hy: CGFloat = KN_H - 96 + dy
            knFillGrad(c, rect: knRect(34, hy + 4, 5, 68), radius: 2, grad: KNTheme.gradAurora, angle: 180)
            knText(c, [KNSpan(headline, font: "PingFangSC-Semibold", size: 32, color: KNTheme.white, track: 1.0)], x: 52, y: hy, shadow: true)
            knText(c, [KNSpan(sub, font: "PingFangSC-Regular", size: 19, color: KNTheme.silver)], x: 52, y: hy + 44, shadow: true)
        }
    }
}

/// Pluggable Event-KV Top & Bottom Stage Chrome:
/// Customizes colors/motifs to match the live venue KV (e.g. Coral/Violet for "重新上场" or Cobalt/Aurora for Forum),
/// while ALWAYS preserving bold Keynote typography, clean spacing, and the standard centered IP capsule!
func mbDrawEventStageChrome(_ ctx: CGContext, theme: EventKVTheme, customOverlay: CGImage? = nil) {
    if let ov = customOverlay {
        ctx.draw(ov, in: CGRect(x: 0, y: 0, width: 1080, height: 1920))
        return
    }
    // 1. Subtle event-KV top ambient glow (above Y=640) & bottom stage reflection (below Y=1580)
    let topGlow = CGGradient(colorsSpace: knCSRGB,
                             colors: [theme.accentGlowColor.copy(alpha: 0.24)!, knRGBA(0,0,0,0.0)] as CFArray,
                             locations: [0.0, 1.0])!
    ctx.drawRadialGradient(topGlow, startCenter: CGPoint(x: 540, y: 1920 - 220), startRadius: 10,
                           endCenter: CGPoint(x: 540, y: 1920 - 260), endRadius: 520, options: [])

    // 2. High-weight centered top header (NEVER ultra-thin fonts!)
    let ebSpans = [KNSpan(theme.eyebrow, font: "PingFangSC-Semibold", size: 26, color: KNTheme.silver, track: 2.2)]
    knVText(ctx, ebSpans, x: 540, yTop: 264, align: .center, shadow: true)

    let l1Spans = [KNSpan(theme.titleLine1, font: "PingFangSC-Semibold", size: 78, color: KNTheme.white, track: 3.0)]
    knVText(ctx, l1Spans, x: 540, yTop: 326, align: .center, shadow: true)

    let l2Spans = [KNSpan(theme.titleLine2, font: "PingFangSC-Semibold", size: 68, color: KNTheme.mint, track: 2.0)]
    knVText(ctx, l2Spans, x: 540, yTop: 432, align: .center, shadow: true)

    // 3. Standard centered bottom IP capsule (Y=1506..1582) with event-KV accent stroke
    let capRect = knVRect(180, 1508, 720, 74).integral
    ctx.addPath(knRoundedPath(capRect, radius: 37))
    ctx.setFillColor(knRGBA(10, 14, 22, 0.92)); ctx.fillPath()
    knStrokeGradBorder(ctx, rect: capRect, radius: 37, grad: theme.accentGrad, lw: 2.0)
    let ipSpans = [
        KNSpan("唐沐｜", font: "PingFangSC-Semibold", size: 30, color: KNTheme.white, track: 1.0),
        KNSpan("影智XBOT", font: "PingFangSC-Semibold", size: 30, color: KNTheme.mint, track: 1.0),
        KNSpan("·创始人&CEO", font: "PingFangSC-Medium", size: 28, color: KNTheme.silver, track: 0.8),
    ]
    knCenteredInBox(ctx, ipSpans, box: capRect, x: capRect.midX, align: .center)
}

func mbDrawSubtitle(_ ctx: CGContext, cue: ModeBSubCue, t: Double) {
    let age = t - cue.start
    let fadeIn = knClamp01(age / 0.11)
    let fadeOut = knClamp01((cue.end - t) / 0.08)
    let alpha = CGFloat(min(fadeIn, fadeOut))
    if alpha <= 0.01 { return }
    let dy = CGFloat(1.0 - knEaseOut(fadeIn)) * 8.0

    let baseSize: CGFloat = cue.text.count >= 14 ? 38 : (cue.text.count >= 12 ? 40 : 42)
    let hiSize: CGFloat = baseSize + 2
    var spans: [KNSpan] = []
    let txt = cue.text
    if cue.highlights.isEmpty {
        spans = [KNSpan(txt, font: "PingFangSC-Semibold", size: baseSize, color: KNTheme.white, track: 0.7)]
    } else {
        var ranges: [(Range<String.Index>, Bool)] = []
        var idx = txt.startIndex
        while idx < txt.endIndex {
            var found: Range<String.Index>? = nil
            for kw in cue.highlights.sorted(by: { $0.count > $1.count }) {
                if txt[idx...].hasPrefix(kw) {
                    found = idx..<txt.index(idx, offsetBy: kw.count)
                    break
                }
            }
            if let f = found {
                ranges.append((f, true))
                idx = f.upperBound
            } else {
                let nxt = txt.index(after: idx)
                if let last = ranges.last, !last.1 {
                    ranges[ranges.count - 1] = (last.0.lowerBound..<nxt, false)
                } else {
                    ranges.append((idx..<nxt, false))
                }
                idx = nxt
            }
        }
        for (r, hi) in ranges {
            spans.append(KNSpan(String(txt[r]), font: "PingFangSC-Semibold",
                                size: hi ? hiSize : baseSize, color: hi ? KNTheme.mint : KNTheme.white, track: hi ? 0.9 : 0.7))
        }
    }
    knUnifiedAlpha(ctx, alpha: alpha) {
        knVText(ctx, spans, x: 540, yTop: 1322 + dy, align: .center, shadow: true)
    }
}

// Usage pattern inside your episode's main.swift:
//   1. Define `let sceneStarts: [Double] = [...]` aligned to SRT.
//   2. Inside `mbRenderWithDissolve(ctx, t: t, starts: sceneStarts)` call REAL `keynote_cards_v6_library.swift`
//      functions (drawL24_VSContrast, drawL31_ThreeColorSpheres, drawL39_VideoSplitList, drawL20_GlowingPipeline, etc.)
//      inside `mbMountMW(ctx, alpha: alpha) { g in ... }`, passing `mbBeat(t, at: exactSRTSeconds)` arrays!
//   3. Call `mbDrawEventStageChrome(ctx, theme: eventTheme, customOverlay: optionalEventKVOverlay)`
//   4. Call `mbDrawSubtitle(ctx, cue: cue, t: t)`
//   5. FIRST export a static contact sheet of ALL scenes (1 frame per scene at full-lit beat) for visual QA
//      against `references/golden_modeB_benchmark.jpg` & `references/anti_pattern_redlines.jpg` BEFORE 30fps full render!
