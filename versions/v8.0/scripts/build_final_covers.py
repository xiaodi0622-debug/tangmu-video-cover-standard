#!/usr/bin/env python3
"""
Tang Mu (影智 XBOT) X1 New Upgrade — Cover Builder v4 (Keynote Tech HUD Backdrop + Crewneck Arms-Folded + Real X1)
- Left: Locked Real Upgraded XBOT X1 (frame-extracted + AI relit, 360° waist orbit & brake-joint rings)
- Backdrop: Keynote-palette concentric telemetry HUD, 3D wireframe & aurora-mint/cobalt/coral neural waves
- Right: Founder Tang Mu in matte black crewneck sweater with relaxed arms-folded pose, canonical face, unified warm studio skin tone
- Top: Exact Style B 2-line AlimamaShuHeiTi-Bold giant title (ZERO small text!)
- Output: 100% pixel-identical 9:16 (1080x1920) & 3:4 (1080x1440, Y=240..1680)
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops

PROJ = "/Users/a1/.gemini/antigravity/scratch/tangmu_x1_upgrade"
SRC_ART = "/Users/a1/.gemini/antigravity/brain/941142ac-bb01-4c0a-a9fa-18cde27e1dc6/tangmu_x1_cover_v4_keynote_final_1797515636291.jpg"
MATTE = f"{PROJ}/build/cover_v4_matte.png"
RETOUCHED_ART = f"{PROJ}/build/cover_v4_retouched.jpg"
OUT_DIR = f"{PROJ}/output"
os.makedirs(OUT_DIR, exist_ok=True)

FONT_PATH = "/Users/a1/Library/Fonts/AlimamaShuHeiTi-Bold.otf"
W, H = 1080, 1920
SAFE_Y0, SAFE_Y1 = 240, 1680


def clamp(v):
    return 0 if v < 0 else (255 if v > 255 else int(round(v)))


def smoothstep(edge0, edge1, x):
    if edge1 == edge0:
        return 0.0
    t = max(0.0, min(1.0, (x - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)


def skin_weight(r, g, b):
    if r < 38 or b > r:
        return 0.0
    cb = 128.0 - 0.168736 * r - 0.331264 * g + 0.5 * b
    cr = 128.0 + 0.5 * r - 0.418688 * g - 0.081312 * b
    w_cr = smoothstep(130.0, 137.0, cr) * (1.0 - smoothstep(178.0, 188.0, cr))
    w_cb = smoothstep(70.0, 80.0, cb) * (1.0 - smoothstep(126.0, 134.0, cb))
    w_lum = smoothstep(38.0, 68.0, r)
    w_rg = smoothstep(4.0, 14.0, r - g)
    return w_cr * w_cb * w_lum * w_rg


def unify_skin_tones(im_rgb, person_matte_l):
    """Gentle surgical unification of Tang Mu's neck & folded forearms/hands (x > 0.46*W) to match face RGB."""
    w, h = im_rgb.size
    out = im_rgb.copy()
    src_px = im_rgb.load()
    dst_px = out.load()
    pm_px = person_matte_l.load()

    for y in range(int(0.55 * h), int(0.84 * h)):
        for x in range(int(0.46 * w), int(0.84 * w)):
            pm = pm_px[x, y] / 255.0
            if pm < 0.05:
                continue
            r, g, b = src_px[x, y]
            sw = skin_weight(r, g, b) * pm
            if sw < 0.01:
                continue

            fx, fy = x / float(w), y / float(h)

            # 1. Neck shadow under chin
            w_neck = (
                (1.0 - smoothstep(0.05, 0.08, abs(fx - 0.675)))
                * smoothstep(0.575, 0.588, fy)
                * (1.0 - smoothstep(0.618, 0.635, fy))
            )

            # 2. Folded forearms & hands (fx ~ 0.49..0.78, fy ~ 0.67..0.80): gentle hue alignment to match face
            w_arms = (
                smoothstep(0.48, 0.50, fx)
                * (1.0 - smoothstep(0.77, 0.80, fx))
                * smoothstep(0.665, 0.682, fy)
                * (1.0 - smoothstep(0.790, 0.812, fy))
            )

            nr, ng, nb = float(r), float(g), float(b)

            if w_neck > 0.01:
                a = sw * w_neck * 0.65
                tr = min(228.0, r * 1.14 + 8.0)
                tg = min(198.0, g * 1.20 + 8.0)
                tb = min(176.0, b * 1.24 + 8.0)
                nr = nr * (1.0 - a) + tr * a
                ng = ng * (1.0 - a) + tg * a
                nb = nb * (1.0 - a) + tb * a

            if w_arms > 0.01:
                a = sw * w_arms * 0.72
                tr = min(232.0, 255.0 * ((r / 255.0) ** 0.96) * 1.00 + 2.0)
                tg = min(208.0, 255.0 * ((g / 255.0) ** 0.88) * 1.02 + 4.0)
                tb = min(190.0, 255.0 * ((b / 255.0) ** 0.83) * 1.03 + 5.0)
                nr = nr * (1.0 - a) + tr * a
                ng = ng * (1.0 - a) + tg * a
                nb = nb * (1.0 - a) + tb * a

            dst_px[x, y] = (clamp(nr), clamp(ng), clamp(nb))
    return out


def make_horizontal_gradient(size, stops):
    w, h = size
    grad = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = grad.load()
    for x in range(w):
        t = x / max(1, w - 1)
        for i in range(len(stops) - 1):
            t0, c0 = stops[i]
            t1, c1 = stops[i + 1]
            if t0 <= t <= t1:
                u = (t - t0) / max(1e-6, t1 - t0)
                r = int(c0[0] + (c1[0] - c0[0]) * u)
                g = int(c0[1] + (c1[1] - c0[1]) * u)
                b = int(c0[2] + (c1[2] - c0[2]) * u)
                for y in range(h):
                    px[x, y] = (r, g, b, 255)
                break
    return grad


def make_vertical_gradient(size, c_top, c_bot):
    w, h = size
    grad = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(grad)
    for y in range(h):
        u = y / max(1, h - 1)
        r = int(c_top[0] + (c_bot[0] - c_top[0]) * u)
        g = int(c_top[1] + (c_bot[1] - c_top[1]) * u)
        b = int(c_top[2] + (c_bot[2] - c_top[2]) * u)
        draw.line([(0, y), (w, y)], fill=(r, g, b, 255))
    return grad


def draw_tracked_text_mask(size, text, font, cx, y_top, tracking=0, stroke_w=1):
    tmp = Image.new("L", (size[0] + 240, size[1]), 0)
    draw = ImageDraw.Draw(tmp)
    x = 120.0
    for ch in text:
        adv = font.getlength(ch)
        if ch in ("？", "！"):
            x -= font.size * 0.08
            adv = adv * 0.86
        draw.text((x, y_top), ch, font=font, fill=255, stroke_width=stroke_w, stroke_fill=255)
        x += adv + tracking
    raw_bb = tmp.getbbox()
    mask = Image.new("L", size, 0)
    if not raw_bb:
        return mask, (0, 0, 0, 0)
    ink_w = raw_bb[2] - raw_bb[0]
    paste_x = int(round(cx - ink_w / 2.0))
    crop = tmp.crop((raw_bb[0], 0, raw_bb[2], size[1]))
    mask.paste(crop, (paste_x, 0))
    return mask, mask.getbbox()


def compose_covers(base_img, y_shift=-34):
    scaled = base_img.convert("RGBA").resize((W, H), Image.LANCZOS)
    scaled = scaled.filter(ImageFilter.UnsharpMask(radius=1.0, percent=52, threshold=2))

    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    canvas.paste(scaled, (0, y_shift))

    # Gentle top-zone obsidian scrim so faint upper HUD lines softly recede behind giant headlines
    top_bot_fade = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(top_bot_fade)
    for y in range(0, 650):
        # Pure black above 440, softly revealing HUD arcs from 440..650
        a = int(215 * (1.0 - smoothstep(420.0, 650.0, float(y))))
        fd.line([(0, y), (W, y)], fill=(0, 0, 0, a))
    for y in range(1580, H):
        a = int(255 * smoothstep(1580.0, 1790.0, float(y)))
        fd.line([(0, y), (W, y)], fill=(0, 0, 0, a))
    canvas = Image.alpha_composite(canvas, top_bot_fade)

    # Subtle obsidian tech dot-matrix in top & bottom negative space
    dots = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dots)
    step = 28
    for y in range(14, H, step):
        if y < 680:
            fade = max(0.0, 1.0 - abs(y - 340) / 380.0)
            a = int(26 * fade)
        elif y > 1600:
            fade = min(1.0, (y - 1600) / 240.0)
            a = int(24 * fade)
        else:
            a = 0
        if a > 2:
            for x in range(14, W, step):
                edge = 1.0 - abs(x - W / 2) / (W * 0.58)
                ea = int(a * max(0.15, edge))
                dd.ellipse((x - 1, y - 1, x + 1, y + 1), fill=(95, 195, 255, ea))
    canvas = Image.alpha_composite(canvas, dots)

    # Subtle top radial aurora/cobalt atmosphere behind title
    aura = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ad = ImageDraw.Draw(aura)
    ad.ellipse((140, 260, 940, 690), fill=(17, 137, 230, 32))
    ad.ellipse((240, 380, 840, 650), fill=(57, 255, 176, 16))
    aura = aura.filter(ImageFilter.GaussianBlur(radius=95))
    canvas = Image.alpha_composite(canvas, aura)

    # Giant 2-Line Extra-Bold Headlines STRICTLY inside 3:4 Safe Zone (Y=240..1680), ZERO small text!
    f_l1 = ImageFont.truetype(FONT_PATH, 152)
    f_l2 = ImageFont.truetype(FONT_PATH, 104)

    m1, b1 = draw_tracked_text_mask((W, H), "X1硬核升级", f_l1, W / 2, 306, tracking=8, stroke_w=1)
    sh1 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sh1.paste((0, 0, 0, 235), (0, 10), m1)
    sh1 = sh1.filter(ImageFilter.GaussianBlur(radius=14))
    canvas = Image.alpha_composite(canvas, sh1)
    g1 = make_vertical_gradient((W, max(1, b1[3] - b1[1] + 20)), (255, 255, 255), (222, 236, 250))
    l1_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    l1_layer.paste(g1, (0, max(0, b1[1] - 10)))
    l1_layer.putalpha(m1)
    canvas = Image.alpha_composite(canvas, l1_layer)

    m2, b2 = draw_tracked_text_mask((W, H), "人带一遍就能学会？", f_l2, W / 2, 484, tracking=2, stroke_w=1)
    glow2 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow2.paste((57, 255, 176, 85), (0, 0), m2)
    glow2 = glow2.filter(ImageFilter.GaussianBlur(radius=22))
    canvas = Image.alpha_composite(canvas, glow2)
    sh2 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sh2.paste((0, 0, 0, 245), (0, 10), m2)
    sh2 = sh2.filter(ImageFilter.GaussianBlur(radius=14))
    canvas = Image.alpha_composite(canvas, sh2)

    tw = max(1, b2[2] - b2[0] + 20)
    th = max(1, b2[3] - b2[1] + 20)
    g2 = make_horizontal_gradient(
        (tw, th),
        [
            (0.00, (57, 255, 176)),
            (0.48, (36, 229, 196)),
            (1.00, (17, 155, 245)),
        ],
    )
    l2_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    l2_layer.paste(g2, (max(0, b2[0] - 10), max(0, b2[1] - 10)))
    l2_layer.putalpha(m2)
    canvas = Image.alpha_composite(canvas, l2_layer)

    cover_9x16 = canvas.convert("RGB")
    cover_3x4 = cover_9x16.crop((0, SAFE_Y0, W, SAFE_Y1))
    return cover_9x16, cover_3x4, b1, b2


if __name__ == "__main__":
    orig = Image.open(SRC_ART).convert("RGB")
    pm = Image.open(MATTE).convert("L")
    retouched = unify_skin_tones(orig, pm)
    retouched.save(RETOUCHED_ART, quality=96)

    w0, h0 = retouched.size
    def avg(im, x0, y0, x1, y1):
        px = list(im.crop((int(x0*w0), int(y0*h0), int(x1*w0), int(y1*h0))).getdata())
        r = sum(p[0] for p in px)/len(px)
        g = sum(p[1] for p in px)/len(px)
        b = sum(p[2] for p in px)/len(px)
        return (round(r,1), round(g,1), round(b,1)), f"1.00:{g/max(1,r):.2f}:{b/max(1,r):.2f}"

    print("AFTER Retouch Skin RGB Verification:")
    print("  Face Forehead:", avg(retouched, 0.64, 0.49, 0.70, 0.51))
    print("  Face Cheek   :", avg(retouched, 0.62, 0.53, 0.67, 0.55))
    print("  Folded Arm   :", avg(retouched, 0.60, 0.72, 0.70, 0.745))
    print("  Hand Fingers :", avg(retouched, 0.52, 0.69, 0.56, 0.71))

    c916, c34, b1, b2 = compose_covers(retouched, y_shift=-34)
    print(f"Title Optical Centering: L1={b1} (L={b1[0]}, R={W-b1[2]}), L2={b2} (L={b2[0]}, R={W-b2[2]})")

    p916 = os.path.join(OUT_DIR, "唐总-X1新升级_封面_9x16_视频首帧.png")
    p34  = os.path.join(OUT_DIR, "唐总-X1新升级_封面_3x4_平台上传.png")
    c916.save(p916, optimize=True)
    c34.save(p34, optimize=True)

    diff = ImageChops.difference(c916.crop((0, SAFE_Y0, W, SAFE_Y1)), c34)
    assert diff.getbbox() is None, "ERROR: 3:4 crop differs from 9:16 center safe zone!"
    print("VERIFIED 100% pixel-identical 3:4 safe zone inside 9:16!")
