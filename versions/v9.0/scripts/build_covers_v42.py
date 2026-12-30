#!/usr/bin/env python3
"""
Tang Mu (影智 XBOT) — Cover System v4.2 Pixel-Faithful Studio Cover Compositor
==============================================================================
Core Principles (v4.2):
  1. ZERO AI face drift: directly composite Apple-Vision matted real studio portraits
     (from Desktop library `12.唐沐人物照、唐沐人脸参照/唐沐人像/`, e.g. `唐总人像 (2).jpg` / `(5).jpg`).
  2. ZERO AI product deformation: directly composite official transparent product PNGs
     (e.g. `C3-红色-朝左侧-深色背景.png`) or lossless black-bg Keynote cutouts (e.g. Coffee Lineup).
  3. ZERO repetitive concentric circles / ZERO cheap floating bubbles:
     pure-code Keynote obsidian dark architectural glass planes + razor-sharp Keynote diagonal
     light ribbons (Aurora `#39FFB0 -> #1189E6` & Flame `#F43E16 -> #923490 -> #1636F8`).
  4. Pixel-identical dual-ratio export: 9:16 (1080x1920) & 3:4 (1080x1440, strict Y=240..1680 crop)
     with AlimamaShuHeiTi-Bold 2-line optical-centered extra-bold titles (ZERO small text).
"""
import os, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops, ImageEnhance

FONT_PATH = "/Users/a1/Library/Fonts/AlimamaShuHeiTi-Bold.otf"
W, H = 1080, 1920
SAFE_Y0, SAFE_Y1 = 240, 1680


def smoothstep(e0, e1, x):
    if e1 == e0:
        return 0.0
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3.0 - 2.0 * t)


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


def draw_glow_beam(canvas, p1, p2, color_rgb, width=4, glow_r=26, glow_alpha=110, core_alpha=235):
    """Draw a razor-sharp Keynote diagonal light ribbon with soft atmospheric bloom."""
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.line([p1, p2], fill=(color_rgb[0], color_rgb[1], color_rgb[2], glow_alpha), width=width * 4)
    glow = glow.filter(ImageFilter.GaussianBlur(radius=glow_r))
    canvas = Image.alpha_composite(canvas, glow)

    core = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd = ImageDraw.Draw(core)
    cd.line([p1, p2], fill=(min(255, color_rgb[0] + 55), min(255, color_rgb[1] + 55), min(255, color_rgb[2] + 55), core_alpha), width=width)
    core = core.filter(ImageFilter.GaussianBlur(radius=0.8))
    return Image.alpha_composite(canvas, core)


def build_keynote_bg(palette="aurora_cobalt"):
    """
    Pure-code Keynote obsidian architectural stage (ZERO concentric circles, ZERO bubbles!).
    palette:
      - "aurora_cobalt": Cobalt + Aurora Mint (#39FFB0 -> #1189E6) + subtle Coral bounce
      - "flame_prism":   Keynote Flame (#F43E16 -> #923490 -> #1636F8) + Aurora Mint accent
    """
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 255))

    # 1. Soft Keynote atmospheric color wash in middle-lower stage
    wash = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    wd = ImageDraw.Draw(wash)
    if palette == "aurora_cobalt":
        wd.ellipse((-120, 760, 760, 1540), fill=(17, 118, 220, 42))
        wd.ellipse((340, 820, 1180, 1620), fill=(244, 62, 22, 34))
        wd.ellipse((200, 680, 960, 1280), fill=(57, 255, 176, 18))
    else:
        wd.ellipse((-140, 820, 680, 1620), fill=(244, 62, 22, 46))
        wd.ellipse((140, 720, 920, 1480), fill=(146, 52, 144, 38))
        wd.ellipse((380, 740, 1220, 1560), fill=(22, 84, 248, 44))
        wd.ellipse((240, 620, 960, 1180), fill=(57, 255, 176, 20))
    wash = wash.filter(ImageFilter.GaussianBlur(radius=125))
    canvas = Image.alpha_composite(canvas, wash)

    # 2. Frosted-obsidian diagonal architectural glass monolith planes
    planes = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    pd = ImageDraw.Draw(planes)
    if palette == "aurora_cobalt":
        pd.polygon([(0, 1180), (1080, 640), (1080, 980), (0, 1520)], fill=(18, 26, 40, 115))
        pd.polygon([(260, 1680), (1080, 1080), (1080, 1680)], fill=(12, 18, 28, 130))
        pd.polygon([(0, 940), (540, 660), (620, 710), (0, 1030)], fill=(22, 34, 52, 70))
    else:
        pd.polygon([(0, 760), (1080, 1320), (1080, 1620), (0, 1060)], fill=(20, 18, 34, 115))
        pd.polygon([(0, 1240), (1080, 680), (1080, 980), (0, 1540)], fill=(14, 22, 38, 95))
    canvas = Image.alpha_composite(canvas, planes)

    # 3. Razor-sharp Keynote diagonal light ribbons
    if palette == "aurora_cobalt":
        canvas = draw_glow_beam(canvas, (0, 1180), (1080, 640), (57, 255, 176), width=3, glow_r=22, glow_alpha=95)
        canvas = draw_glow_beam(canvas, (180, 1380), (1080, 930), (17, 137, 230), width=3, glow_r=26, glow_alpha=110)
        canvas = draw_glow_beam(canvas, (520, 1460), (1080, 1180), (244, 62, 22), width=2, glow_r=20, glow_alpha=90)
    else:
        canvas = draw_glow_beam(canvas, (0, 820), (1080, 1360), (244, 62, 22), width=3, glow_r=26, glow_alpha=105)
        canvas = draw_glow_beam(canvas, (0, 1300), (1080, 720), (57, 255, 176), width=3, glow_r=22, glow_alpha=95)
        canvas = draw_glow_beam(canvas, (220, 1420), (1080, 960), (146, 52, 144), width=3, glow_r=28, glow_alpha=115)
        canvas = draw_glow_beam(canvas, (440, 1500), (1080, 1140), (22, 116, 248), width=3, glow_r=24, glow_alpha=110)

    # 4. Dark reflective architectural floor plane (Y=1430..1760)
    floor = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(floor)
    for y in range(1430, 1760):
        u = (y - 1430) / 330.0
        a = int(34 * math.sin(u * math.pi))
        fd.line([(0, y), (W, y)], fill=(30, 48, 72, a))
    vp = (W // 2, 1280)
    for x_bot in range(-360, W + 420, 140):
        fd.line([vp, (x_bot, 1780)], fill=(90, 165, 225, 18), width=1)
    for y_h in [1460, 1510, 1575, 1655]:
        fd.line([(0, y_h), (W, y_h)], fill=(90, 165, 225, 16), width=1)
    fmask = Image.new("L", (W, H), 0)
    fmd = ImageDraw.Draw(fmask)
    for y in range(1430, 1760):
        a = int(255 * smoothstep(1430.0, 1485.0, float(y)) * (1.0 - smoothstep(1620.0, 1760.0, float(y))))
        fmd.line([(0, y), (W, y)], fill=a)
    floor.putalpha(ImageChops.multiply(floor.getchannel("A"), fmask))
    return Image.alpha_composite(canvas, floor)


def prepare_person(png_path, target_h, x_center, y_top):
    """Load Apple-Vision matted studio Tang Mu portrait, choke 1px fringe, grade naturally, melt bottom into obsidian."""
    im = Image.open(png_path).convert("RGBA")
    a_bin = im.getchannel("A").point(lambda v: 255 if v > 12 else 0)
    bb = a_bin.getbbox()
    if bb:
        im = im.crop(bb)

    a = im.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(radius=1.1))
    im.putalpha(a)

    sc = target_h / im.height
    nw, nh = int(round(im.width * sc)), int(round(target_h))
    im = im.resize((nw, nh), Image.LANCZOS)

    rgb = im.convert("RGB")
    rgb = ImageEnhance.Contrast(rgb).enhance(1.07)
    rgb = ImageEnhance.Color(rgb).enhance(1.03)
    rgb = rgb.filter(ImageFilter.UnsharpMask(radius=1.0, percent=45, threshold=2))
    im = rgb.convert("RGBA")
    im.putalpha(a.resize((nw, nh), Image.LANCZOS))

    am = im.getchannel("A")
    fade = Image.new("L", (nw, nh), 255)
    fd = ImageDraw.Draw(fade)
    y0_fade = int(nh * 0.74)
    for y in range(y0_fade, nh):
        v = int(255 * (1.0 - smoothstep(float(y0_fade), float(nh - 2), float(y))))
        fd.line([(0, y), (nw, y)], fill=v)
    im.putalpha(ImageChops.multiply(am, fade))

    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = int(round(x_center - nw / 2.0))
    layer.paste(im, (px, int(y_top)), im)
    return layer


def extract_black_bg_element(img_rgb, bbox, soft_thr_low=12, soft_thr_high=34):
    """Lift a real photo/product element cleanly off pure #000000 black background with ZERO deformation."""
    crop = img_rgb.crop(bbox).convert("RGBA")
    cw, ch = crop.size
    px = crop.load()
    for y in range(ch):
        for x in range(cw):
            r, g, b, _ = px[x, y]
            mx = max(r, g, b)
            if mx <= soft_thr_low:
                px[x, y] = (0, 0, 0, 0)
            elif mx < soft_thr_high:
                a = int(255 * (mx - soft_thr_low) / (soft_thr_high - soft_thr_low))
                px[x, y] = (r, g, b, a)
            else:
                px[x, y] = (r, g, b, 255)
    return crop


def extract_round_cup(img_rgb, bbox):
    """Extract top-down round latte/printed cup cleanly using circular feather mask."""
    crop = img_rgb.crop(bbox).convert("RGBA")
    cw, ch = crop.size
    mask = Image.new("L", (cw, ch), 0)
    md = ImageDraw.Draw(mask)
    md.ellipse((3, 3, cw - 4, ch - 4), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(radius=2.0))
    crop.putalpha(mask)
    return crop


def paste_product_with_reflection(canvas, png_path, target_h, x_left, y_top, glow_rgb=(244, 52, 24), accent_rgb=(57, 255, 176)):
    """Composite official transparent product PNG with ground shadow, dark mirror reflection, and subtle rim aura."""
    raw = Image.open(png_path).convert("RGBA")
    prod = raw.crop(raw.getbbox())
    pw = int(round(prod.width * (target_h / prod.height)))
    prod = prod.resize((pw, int(target_h)), Image.LANCZOS)
    prod = ImageEnhance.Sharpness(prod).enhance(1.12)

    sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    sd.ellipse((x_left + 20, y_top + target_h - 32, x_left + pw - 10, y_top + target_h + 44), fill=(0, 0, 0, 215))
    sh = sh.filter(ImageFilter.GaussianBlur(radius=24))
    canvas = Image.alpha_composite(canvas, sh)

    refl = prod.transpose(Image.FLIP_TOP_BOTTOM).crop((0, 0, pw, 190))
    rm = Image.new("L", (pw, 190), 0)
    rmd = ImageDraw.Draw(rm)
    for y in range(190):
        rmd.line([(0, y), (pw, y)], fill=int(78 * (1.0 - y / 190.0) ** 1.6))
    refl.putalpha(ImageChops.multiply(refl.getchannel("A"), rm))
    refl = refl.filter(ImageFilter.GaussianBlur(radius=2.5))
    canvas.paste(refl, (x_left, y_top + target_h - 14), refl)

    aura = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ad = ImageDraw.Draw(aura)
    ad.ellipse((x_left - 40, y_top + 40, x_left + pw + 50, y_top + target_h + 10), fill=(glow_rgb[0], glow_rgb[1], glow_rgb[2], 52))
    ad.ellipse((x_left - 60, y_top - 20, x_left + 220, y_top + 420), fill=(accent_rgb[0], accent_rgb[1], accent_rgb[2], 34))
    aura = aura.filter(ImageFilter.GaussianBlur(radius=75))
    canvas = Image.alpha_composite(canvas, aura)

    canvas.paste(prod, (x_left, y_top), prod)
    return canvas


def add_top_bottom_black_and_titles(canvas, line1, line2, l1_size=142, l2_size=96, l1_track=6, l2_track=1):
    """Apply top/bottom obsidian fade + subtle tech dot matrix + optical-centered 2-line AlimamaShuHeiTi-Bold titles."""
    fade = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fade)
    for y in range(0, 645):
        a = int(255 * (1.0 - smoothstep(455.0, 645.0, float(y))))
        fd.line([(0, y), (W, y)], fill=(0, 0, 0, a))
    for y in range(1585, H):
        a = int(255 * smoothstep(1585.0, 1790.0, float(y)))
        fd.line([(0, y), (W, y)], fill=(0, 0, 0, a))
    canvas = Image.alpha_composite(canvas, fade)

    dots = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dots)
    step = 28
    for y in range(14, H, step):
        if y < 630:
            f = max(0.0, 1.0 - abs(y - 340) / 340.0)
            a = int(22 * f)
        elif y > 1620:
            f = min(1.0, (y - 1620) / 220.0)
            a = int(20 * f)
        else:
            a = 0
        if a > 2:
            for x in range(14, W, step):
                edge = 1.0 - abs(x - W / 2) / (W * 0.58)
                dd.ellipse((x - 1, y - 1, x + 1, y + 1), fill=(95, 195, 255, int(a * max(0.15, edge))))
    canvas = Image.alpha_composite(canvas, dots)

    def draw_tracked_text_mask(text, font, cx, y_top, tracking=0, stroke_w=1):
        tmp = Image.new("L", (W + 240, H), 0)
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
        mask = Image.new("L", (W, H), 0)
        if not raw_bb:
            return mask, (0, 0, 0, 0)
        ink_w = raw_bb[2] - raw_bb[0]
        paste_x = int(round(cx - ink_w / 2.0))
        mask.paste(tmp.crop((raw_bb[0], 0, raw_bb[2], H)), (paste_x, 0))
        return mask, mask.getbbox()

    f_l1 = ImageFont.truetype(FONT_PATH, l1_size)
    f_l2 = ImageFont.truetype(FONT_PATH, l2_size)

    m1, b1 = draw_tracked_text_mask(line1, f_l1, W / 2, 304, tracking=l1_track, stroke_w=1)
    sh1 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sh1.paste((0, 0, 0, 235), (0, 10), m1)
    sh1 = sh1.filter(ImageFilter.GaussianBlur(radius=14))
    canvas = Image.alpha_composite(canvas, sh1)
    g1 = make_vertical_gradient((W, max(1, b1[3] - b1[1] + 20)), (255, 255, 255), (222, 236, 250))
    l1_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    l1_layer.paste(g1, (0, max(0, b1[1] - 10)))
    l1_layer.putalpha(m1)
    canvas = Image.alpha_composite(canvas, l1_layer)

    m2, b2 = draw_tracked_text_mask(line2, f_l2, W / 2, 480, tracking=l2_track, stroke_w=1)
    glow2 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    glow2.paste((57, 255, 176, 82), (0, 0), m2)
    glow2 = glow2.filter(ImageFilter.GaussianBlur(radius=22))
    canvas = Image.alpha_composite(canvas, glow2)
    sh2 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sh2.paste((0, 0, 0, 245), (0, 10), m2)
    sh2 = sh2.filter(ImageFilter.GaussianBlur(radius=14))
    canvas = Image.alpha_composite(canvas, sh2)

    tw = max(1, b2[2] - b2[0] + 20)
    th = max(1, b2[3] - b2[1] + 20)
    g2 = make_horizontal_gradient((tw, th), [(0.00, (57, 255, 176)), (0.48, (36, 229, 196)), (1.00, (17, 155, 245))])
    l2_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    l2_layer.paste(g2, (max(0, b2[0] - 10), max(0, b2[1] - 10)))
    l2_layer.putalpha(m2)
    canvas = Image.alpha_composite(canvas, l2_layer)

    c916 = canvas.convert("RGB")
    c34 = c916.crop((0, SAFE_Y0, W, SAFE_Y1))
    assert ImageChops.difference(c916.crop((0, SAFE_Y0, W, SAFE_Y1)), c34).getbbox() is None
    return c916, c34, b1, b2


def compose_studio_product_cover(person_png, product_png, line1, line2, out_916, out_34,
                                 palette="aurora_cobalt", person_side="left"):
    """One-call helper for standard Tang Mu + Official Transparent Product PNG cover."""
    canvas = build_keynote_bg(palette)
    if person_side == "left":
        prod_raw = Image.open(product_png).convert("RGBA")
        prod_bb = prod_raw.crop(prod_raw.getbbox())
        prod_w = int(round(prod_bb.width * (650 / prod_bb.height)))
        canvas = paste_product_with_reflection(canvas, product_png, target_h=650, x_left=1068 - prod_w, y_top=820)
        person = prepare_person(person_png, target_h=905, x_center=220, y_top=735)
    else:
        canvas = paste_product_with_reflection(canvas, product_png, target_h=650, x_left=16, y_top=820)
        person = prepare_person(person_png, target_h=945, x_center=820, y_top=710)
    canvas = Image.alpha_composite(canvas, person)
    c916, c34, b1, b2 = add_top_bottom_black_and_titles(canvas, line1, line2)
    c916.save(out_916, optimize=True)
    c34.save(out_34, optimize=True)
    print(f"[OK] Saved pixel-faithful v4.2 covers: {out_916} & {out_34} | L1={b1}, L2={b2}")
