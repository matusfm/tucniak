#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026-2027 Matúš Kačmár
"""Generuje predvolené pozadia farebných tém tucniaK.

Vlastné obrázky v duchu témy, žiadne cudzie assety. Každá téma má
motív: Tokyo Night mesto, Catppuccin pastelové škvrny, Gruvbox retro
slnko, Nord hory a polárna žiara, Everforest les, Rosé Pine borovice
za súmraku, Matte Black minimalizmus, Hackerman terminálová mriežka,
Flexoki Light papier a tuš. Téma tucniaK. má vlastnú Polárnu žiaru
z pôvodnej sady tapiet, negeneruje sa.
"""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter

W, H = 1920, 1080
OUT = os.path.join(os.path.dirname(__file__), "..", "iso", "config",
                   "includes.chroot_after_packages", "etc", "skel",
                   "Pictures", "wallpapers")


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(top, bottom):
    img = Image.new("RGB", (W, H))
    draw = ImageDraw.Draw(img)
    for y in range(H):
        draw.line([(0, y), (W, y)], fill=mix(top, bottom, y / H))
    return img


def glow(img, cx, cy, r, color, alpha=90):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(layer).ellipse(
        [cx - r, cy - r, cx + r, cy + r], fill=color + (alpha,))
    img.paste(Image.alpha_composite(img.convert("RGBA"),
                                    layer.filter(ImageFilter.GaussianBlur(r // 2))
                                    ).convert("RGB"), (0, 0))
    return img


def save(img, name):
    path = os.path.normpath(os.path.join(OUT, name))
    img.save(path, quality=88)
    print(path)


def tokyo_night():
    bg, surface, text, accent = rgb("1A1B26"), rgb("24283B"), rgb("C0CAF5"), rgb("7AA2F7")
    img = gradient(bg, rgb("16161E"))
    img = glow(img, 1520, 240, 260, accent, 70)
    d = ImageDraw.Draw(img)
    d.ellipse([1440, 160, 1600, 320], fill=text)
    random.seed(7)
    for _ in range(140):
        x, y = random.randrange(W), random.randrange(520)
        d.point((x, y), fill=text)
    x = 0
    while x < W:
        bw = random.randrange(90, 220)
        bh = random.randrange(260, 620)
        d.rectangle([x, H - bh, x + bw, H], fill=surface)
        for wy in range(H - bh + 24, H - 30, 42):
            for wx in range(x + 16, x + bw - 16, 34):
                if random.random() < 0.42:
                    d.rectangle([wx, wy, wx + 14, wy + 20],
                                fill=random.choice([accent, rgb("BB9AF7"),
                                                    rgb("E0AF68"), text]))
        x += bw + random.randrange(6, 30)
    save(img, "theme-tokyo-night.jpg")


def catppuccin():
    bg = rgb("1E1E2E")
    img = gradient(bg, rgb("181825"))
    colors = [rgb(c) for c in ("89B4FA", "F5C2E7", "A6E3A1", "F9E2AF",
                               "CBA6F7", "94E2D5")]
    random.seed(11)
    for i in range(26):
        img = glow(img, random.randrange(W), random.randrange(H),
                   random.randrange(140, 420), colors[i % len(colors)], 52)
    d = ImageDraw.Draw(img)
    for i in range(40):
        x, y, r = random.randrange(W), random.randrange(H), random.randrange(3, 9)
        d.ellipse([x - r, y - r, x + r, y + r], fill=colors[i % len(colors)])
    save(img, "theme-catppuccin.jpg")


def gruvbox():
    bg, text, accent = rgb("282828"), rgb("EBDBB2"), rgb("8EC07C")
    img = gradient(rgb("3C3836"), bg)
    d = ImageDraw.Draw(img)
    cx, cy, r = W // 2, 640, 380
    bands = [mix(rgb(c), bg, 0.38) for c in ("FB4934", "FE8019", "FABD2F",
                              "B8BB26", "8EC07C", "83A598")]
    for i, color in enumerate(bands):
        rr = r - i * 52
        d.pieslice([cx - rr, cy - rr, cx + rr, cy + rr], 180, 360, fill=color)
    d.rectangle([0, cy, W, H], fill=bg)
    for i in range(7):
        y = cy + 40 + i * 56
        d.line([(0, y), (W, y)], fill=mix(bg, text, 0.25), width=3)
    save(img, "theme-gruvbox.jpg")


def nord():
    bg, text, accent = rgb("2E3440"), rgb("ECEFF4"), rgb("88C0D0")
    img = gradient(rgb("242933"), bg)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for band in range(3):
        pts = [(x, 170 + band * 70 + 90 * math.sin(x / 420 + band))
               for x in range(0, W + 40, 40)]
        d.line(pts, fill=accent + (120 - band * 30,), width=64)
    img.paste(Image.alpha_composite(
        img.convert("RGBA"), layer.filter(ImageFilter.GaussianBlur(38))
    ).convert("RGB"), (0, 0))
    d = ImageDraw.Draw(img)
    random.seed(3)
    for _ in range(160):
        d.point((random.randrange(W), random.randrange(560)), fill=text)
    for depth, color in enumerate([rgb("434C5E"), rgb("3B4252"), rgb("2E3440")]):
        base = 700 + depth * 130
        pts = [(0, H)]
        x = 0
        while x < W:
            peak = base - random.randrange(120, 320)
            pts += [(x + 160, peak), (x + 320, base)]
            x += 320
        pts.append((W, H))
        d.polygon(pts, fill=color)
    save(img, "theme-nord.jpg")


def everforest():
    bg, accent = rgb("2D353B"), rgb("A7C080")
    img = gradient(rgb("232A2E"), bg)
    img = glow(img, 420, 250, 300, rgb("DBBC7F"), 64)
    d = ImageDraw.Draw(img)
    d.ellipse([350, 180, 490, 320], fill=rgb("EAD9A8"))
    random.seed(5)
    for depth, color in enumerate([rgb("3A464D"), rgb("343F44"), rgb("272E33")]):
        base = 640 + depth * 150
        d.rectangle([0, base, W, H], fill=color)
        for x in range(-40, W, 90):
            h = random.randrange(180, 340) - depth * 30
            cx = x + random.randrange(-18, 18)
            for tier in range(3):
                tw = 120 - tier * 30
                ty = base - h + tier * h // 3
                d.polygon([(cx - tw // 2, ty + h // 3), (cx + tw // 2, ty + h // 3),
                           (cx, ty)], fill=color)
            d.rectangle([cx - 6, base - 24, cx + 6, base], fill=color)
    save(img, "theme-everforest.jpg")


def rose_pine():
    bg, text = rgb("191724"), rgb("E0DEF4")
    img = gradient(rgb("26233A"), bg)
    img = glow(img, 960, 620, 420, rgb("EB6F92"), 58)
    d = ImageDraw.Draw(img)
    d.ellipse([800, 460, 1120, 780], fill=rgb("F6C177"))
    random.seed(9)
    for _ in range(120):
        d.point((random.randrange(W), random.randrange(480)), fill=text)
    d.rectangle([0, 800, W, H], fill=bg)
    for x in range(60, W, 210):
        h = random.randrange(300, 460)
        d.line([(x, 830), (x, 830 - h)], fill=bg, width=14)
        for tier in range(4):
            tw = 190 - tier * 38
            ty = 830 - h + tier * 70
            d.polygon([(x - tw // 2, ty + 120), (x + tw // 2, ty + 120),
                       (x, ty)], fill=bg)
    save(img, "theme-rose-pine.jpg")


def matte_black():
    bg, accent, text = rgb("121212"), rgb("E68E0D"), rgb("EDEDED")
    img = gradient(rgb("1A1A1A"), bg)
    img = glow(img, 1380, 430, 340, accent, 46)
    d = ImageDraw.Draw(img)
    d.ellipse([1150, 200, 1610, 660], outline=accent, width=10)
    d.ellipse([1352, 402, 1408, 458], fill=accent)
    d.line([(240, 820), (1080, 820)], fill=mix(bg, text, 0.4), width=4)
    d.line([(240, 860), (760, 860)], fill=accent, width=4)
    save(img, "theme-matte-black.jpg")


def hackerman():
    bg, accent, text = rgb("0A0F0A"), rgb("00FF41"), rgb("B6FFB6")
    img = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(img)
    for x in range(0, W, 64):
        d.line([(x, 0), (x, H)], fill=rgb("122112"), width=1)
    for y in range(0, H, 64):
        d.line([(0, y), (W, y)], fill=rgb("122112"), width=1)
    random.seed(13)
    chars = "01<>/\\|{}[]#$%&*+=;:!?abcdef"
    try:
        from PIL import ImageFont
        font = ImageFont.truetype(
            "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", 30)
    except Exception:
        font = None
    for col in range(48):
        x = col * 40 + 8
        length = random.randrange(4, 22)
        start = random.randrange(0, 12)
        for row in range(length):
            y = (start + row) * 40
            if y > H:
                break
            shade = mix(bg, accent, 0.25 + 0.75 * row / max(length - 1, 1))
            d.text((x, y), random.choice(chars), fill=shade, font=font)
    img = glow(img, 960, 540, 520, accent, 26)
    save(img, "theme-hackerman.jpg")


def flexoki_light():
    bg, text, accent = rgb("FFFCF0"), rgb("100F0F"), rgb("205EA6")
    img = gradient(bg, rgb("F2F0E5"))
    d = ImageDraw.Draw(img)
    colors = [accent, rgb("24837B"), rgb("AD8301"), rgb("AF3029"),
              rgb("5E409D")]
    for i, color in enumerate(colors):
        r = 620 - i * 105
        d.arc([W - r, -r // 2, W + r, r + r // 2], 90, 270,
              fill=color, width=26)
    for i in range(5):
        y = 760 + i * 52
        d.line([(180, y), (180 + 640 - i * 90, y)],
               fill=mix(bg, text, 0.55), width=5)
    d.ellipse([300, 300, 430, 430], fill=rgb("D0A215"))
    save(img, "theme-flexoki-light.jpg")


if __name__ == "__main__":
    tokyo_night()
    catppuccin()
    gruvbox()
    nord()
    everforest()
    rose_pine()
    matte_black()
    hackerman()
    flexoki_light()
