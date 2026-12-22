"""Packs downloaded CC0 textures into the game's atlases. Editor-time only, never shipped.
usage: python -I bake_textures.py <download dir> <visuals/textures dir> [stage...]
Outputs: terrain_albedo.png / terrain_normal.png (vertical 8-layer strips), foliage.png
(leaf clusters; the last quarter is left for impostors, see bake_nature.gd), bark and prop maps."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image

DL, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)

# layer: source, target mean colour (linear-ish sRGB 0..1), how far to pull saturation in
TERRAIN = [
    ("forrest_ground_01", (0.27, 0.31, 0.15), 0.75),  # 0 lush grass floor
    ("grass_ground", (0.42, 0.38, 0.22), 0.8),  # 1 dry grass
    ("leaves_forest_ground", (0.225, 0.19, 0.13), 0.9),  # 2 forest litter
    ("forest_ground_04", (0.32, 0.27, 0.20), 0.55),  # 3 dirt
    ("rock_face", (0.41, 0.39, 0.34), 0.05),  # 4 mountain rock
    ("aerial_grass_rock", (0.36, 0.35, 0.27), 0.45),  # 5 gravel / stony ground
    ("brown_mud_03", (0.22, 0.17, 0.12), 1.0),  # 6 mud
    ("coast_sand_01", (0.56, 0.49, 0.36), 0.9),  # 7 sand
]


def load(path, size=None, mode="RGB"):
    im = Image.open(path).convert(mode)
    return im.resize((size, size), Image.LANCZOS) if size and im.size != (size, size) else im


def grade(im, mean, sat):
    a = np.asarray(im).astype(np.float32) / 255
    g = a.mean(axis=2, keepdims=True)
    a = g + (a - g) * sat
    # Remove low-frequency lighting so tiling does not show as blotches.
    low = np.asarray(im.convert("RGB").resize((8, 8), Image.BOX).resize(im.size, Image.BICUBIC)).astype(np.float32) / 255
    low = low.mean(axis=2, keepdims=True)
    a = a * (0.35 + 0.65 * low.mean() / np.maximum(low, 0.05))
    m = np.array(mean, np.float32)
    lum = a.mean(axis=2, keepdims=True) / max(a.mean(), 1e-3)
    tinted = lum * m
    own = a * (m.mean() / a.mean())
    return np.clip(tinted * 0.6 + own * 0.4, 0, 1)


def terrain(size=1024):
    alb, nor = [], []
    for name, mean, sat in TERRAIN:
        d = f"{DL}/{name}"
        rgb = grade(load(f"{d}/diff.jpg", size), mean, sat)
        h = np.asarray(load(f"{d}/disp.jpg", size, "L")).astype(np.float32) / 255
        h = np.clip((h - h.mean()) / max(h.std() * 5, 0.02) + 0.5, 0, 1)[..., None]
        n = np.asarray(load(f"{d}/nor.jpg", size)).astype(np.float32) / 255
        arm = np.asarray(load(f"{d}/arm.jpg", size)).astype(np.float32) / 255
        alb.append(np.concatenate([rgb, h], 2))
        nor.append(np.concatenate([n[..., :2], arm[..., 1:2], arm[..., 0:1]], 2))
    for a, n in ((alb, "terrain_albedo"), (nor, "terrain_normal")):
        Image.fromarray((np.concatenate(a, 0) * 255).astype(np.uint8), "RGBA").save(f"{OUT}/{n}.png")


def sprites(diff, alpha, boxes, cell):
    """Cut boxes given in contact-sheet units (cell px wide) out of a texture."""
    c = load(diff).convert("RGBA")
    c.putalpha(load(alpha, c.size[0], "L"))
    k = c.size[0] / cell
    out = []
    for x0, y0, x1, y1 in boxes:
        s = c.crop((int(x0 * k), int(y0 * k), int(x1 * k), int(y1 * k)))
        bb = s.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox()
        out.append(s.crop(bb))
    return out


def tint(im, rgb, mix, gain):
    a = np.asarray(im).astype(np.float32)
    lum = a[..., :3].mean(2, keepdims=True)
    ref = max(lum[a[..., 3] > 128].mean(), 1)
    t = lum / ref * np.array(rgb, np.float32) * 255
    a[..., :3] = np.clip((a[..., :3] * (1 - mix) + t * mix) * gain, 0, 255)
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def stamp(canvas, sp, x, y, ang, length, shade):
    """Paste a sprite whose stem is at its bottom centre: base at x,y, pointing along ang."""
    k = length / sp.size[1]
    w, h = max(2, int(sp.size[0] * k)), max(2, int(length))
    s = sp.resize((w, h), Image.LANCZOS)
    pad = Image.new("RGBA", (2 * h + 2, 2 * h + 2))
    pad.paste(s, (h + 1 - w // 2, 1))
    pad = pad.rotate(math.degrees(ang) - 90, Image.BICUBIC)
    a = np.asarray(pad).astype(np.float32)
    a[..., :3] *= shade
    canvas.alpha_composite(Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA"),
                           (int(x) - h - 1, int(y) - h - 1)) if 0 <= int(x) - h - 1 and 0 <= int(y) - h - 1 else None


def line(canvas, p, q, w, col):
    from PIL import ImageDraw
    ImageDraw.Draw(canvas).line([p, q], fill=col, width=int(max(1, w)))


def branchlet(leaves, rng, n_side, leaf_len, spread, bark, reach=0.86, S=1024):
    """One branch card: stem at the bottom centre, side shoots, leaves layered dark to light."""
    P = 400
    c = Image.new("RGBA", (S + 2 * P, S + 2 * P))
    pts = []
    x, y, a = P + S / 2, P + S - 6, math.pi / 2
    bend = rng.uniform(-0.05, 0.05)
    for i in range(n_side):
        t = (i + 1) / n_side
        nx, ny = x + math.cos(a) * S * reach / n_side, y - math.sin(a) * S * reach / n_side
        line(c, (x, y), (nx, ny), 13 * (1 - t) + 4, bark)
        x, y = nx, ny
        a += bend + rng.uniform(-0.06, 0.06)
        side = 1 if i % 2 else -1
        L = S * spread * math.sin(math.pi * min(1, 0.22 + 0.8 * t)) * rng.uniform(0.8, 1.1)
        sa = a + side * rng.uniform(0.7, 1.0)
        sx, sy, steps = x, y, max(2, int(L / (leaf_len * 0.42)))
        for k in range(steps):
            ex, ey = sx + math.cos(sa) * L / steps, sy - math.sin(sa) * L / steps
            line(c, (sx, sy), (ex, ey), 5, bark)
            sx, sy = ex, ey
            sa += rng.uniform(-0.12, 0.12) - side * 0.04
            for s2 in (-1, 1):
                pts.append((sx, sy, sa + s2 * rng.uniform(0.5, 1.2)))
        pts.append((sx, sy, sa))
    pts.append((x, y, a))
    rng.shuffle(pts)
    n = len(pts)
    for i, (px, py, pa) in enumerate(pts):
        stamp(c, rng.choice(leaves), px, py, pa, leaf_len * rng.uniform(0.75, 1.15), 0.6 + 0.45 * i / n)
    return c.crop((P, P, P + S, P + S))


def bleed(im):
    """Fill transparent texels with nearby leaf colour so mip levels do not darken edges."""
    a = np.asarray(im).astype(np.float32)
    rgb = a[..., :3] * (a[..., 3:] / 255)
    acc, w = rgb.copy(), a[..., 3:] / 255
    out, filled = a[..., :3].copy(), a[..., 3] > 100
    size = im.size
    soft = lambda ch, r: np.asarray(Image.fromarray(ch).resize((size[0] // r, size[1] // r), Image.BOX).resize(size, Image.BILINEAR))
    for r in (4, 16, 64):
        b = np.stack([soft(acc[..., k], r) for k in range(3)], 2)
        ww = soft(w[..., 0], r)[..., None]
        ok = (~filled) & (ww[..., 0] > 0.004)
        out[ok] = (b / np.maximum(ww, 1e-4))[ok]
        filled |= ok
    out[~filled] = (acc.sum((0, 1)) / max(w.sum(), 1))
    return Image.fromarray(np.concatenate([out, a[..., 3:]], 2).clip(0, 255).astype(np.uint8), "RGBA")


def foliage():
    rng = random.Random(11)
    pt = lambda n: f"{DL}/{n}/textures/{n}"
    heart = sprites(pt("shrub_03") + "_diff_1k.jpg", pt("shrub_03") + "_Alpha.png",
                    [(120, 45, 193, 145), (12, 118, 120, 250), (174, 145, 226, 226), (182, 228, 288, 360)], 380)
    heart = [tint(s, (0.27, 0.36, 0.13), 0.55, 0.85) for s in heart]
    oval = sprites(pt("island_tree_01") + "_leaves_diff_1k.jpg", pt("island_tree_01") + "_leaves_alpha.png",
                   [(6, 18, 58, 158), (62, 18, 130, 150), (138, 22, 184, 140), (82, 222, 134, 378)], 380)
    oval = [tint(s, (0.21, 0.33, 0.12), 0.6, 0.9) for s in oval]
    fir = sprites(pt("fir_tree_01") + "_twig_diff_2k.jpg", pt("fir_tree_01") + "_twig_alpha.png",
                  [(74, 14, 160, 117), (247, 14, 358, 139), (117, 152, 244, 295), (241, 172, 364, 315)], 380)
    fir = [tint(s, (0.17, 0.25, 0.13), 0.45, 1.15) for s in fir]
    atlas = Image.new("RGBA", (2048, 2048))
    bark = (74, 60, 44, 255)
    for i in range(4):
        for row, img in enumerate((
            branchlet(heart, rng, 11, 112, 0.42, bark, 0.88),
            branchlet(oval, rng, 11, 130, 0.42, bark, 0.88),
            branchlet(fir, rng, 9, 165, 0.42, (62, 48, 34, 255), 0.82),
        )):
            atlas.paste(bleed(img.resize((512, 512), Image.LANCZOS)), (i * 512, row * 512))
    atlas.save(f"{OUT}/foliage.png")


def with_alpha(src, alpha, out, size):
    im = load(src, size).convert("RGBA")
    im.putalpha(load(alpha, size, "L"))
    bleed(im).save(f"{OUT}/{out}")


def jpg(src, out, size, fn=None):
    im = load(src, size)
    (fn(im) if fn else im).save(f"{OUT}/{out}", quality=92)


def natural():
    pt = lambda n: f"{DL}/{n}/textures/{n}"
    for k, o in (("diff", "albedo"), ("nor_gl", "normal")):
        jpg(f"{pt('fir_tree_01')}_bark_{k}_2k.jpg", f"bark_fir_{o}.jpg", 1024)
        jpg(f"{pt('jacaranda_tree')}_trunk_{k}_1k.jpg", f"bark_leafy_{o}.jpg", 1024)
        jpg(f"{pt('dead_tree_trunk_02')}_{k}_1k.jpg", f"log_{o}.jpg", 1024)
        jpg(f"{pt('tree_stump_01')}_{k}_1k.jpg", f"stump_{o}.jpg", 1024)
        for s in ("01", "02"):
            jpg(f"{pt('rock_moss_set_' + s)}_{k}_2k.jpg", f"rock_{s}_{o}.jpg", 2048)
        for s in ("07", "09"):
            jpg(f"{pt('rock_' + s)}_{k}_1k.jpg", f"stone_{s}_{o}.jpg", 512)
    with_alpha(pt("shrub_02") + "_diff_2k.jpg", pt("shrub_02") + "_Alpha.png", "shrub.png", 1024)
    with_alpha(pt("fern_02") + "_diff_1k.jpg", pt("fern_02") + "_Alpha.png", "fern.png", 1024)
    with_alpha(pt("periwinkle_plant") + "_diff_1k.jpg", pt("periwinkle_plant") + "_opacity.png", "flower.png", 1024)


def machines(size=1024):
    """Albedo / normal / ORM sets for the machine, tool and clothing materials."""
    sets = {  # name: (source, mean colour, saturation, metalness kept from source)
        "timber": ("rough_wood", (0.36, 0.25, 0.16), 1.0),
        "handle": ("rough_wood", (0.45, 0.30, 0.17), 0.8),
        "iron": ("rust_coarse_01", (0.17, 0.155, 0.145), 0.55),
        "steel": ("concrete_floor_worn_001", (0.56, 0.55, 0.53), 0.6),
        "paint": ("green_metal_rust", None, 1.0),
        "stone": ("rock_face", (0.42, 0.40, 0.36), 0.8),
        "leather": ("brown_leather", (0.34, 0.22, 0.13), 0.9),
        "cloth": ("rough_linen", (0.23, 0.25, 0.24), 0.3),
    }
    for name, (src, mean, sat) in sets.items():
        a = load(f"{DL}/{src}/diff.jpg", size)
        if mean:
            a = Image.fromarray((grade(a, mean, sat) * 255).astype(np.uint8))
        n, o = load(f"{DL}/{src}/nor.jpg", size), load(f"{DL}/{src}/arm.jpg", size)
        if name == "timber":  # grain along the length of the beams (texture U)
            a, o = a.transpose(Image.ROTATE_90), o.transpose(Image.ROTATE_90)
            r, g, b = n.transpose(Image.ROTATE_90).split()
            n = Image.merge("RGB", (Image.eval(g, lambda v: 255 - v), r, b))
        a.save(f"{OUT}/m_{name}_albedo.jpg", quality=92)
        n.save(f"{OUT}/m_{name}_normal.jpg", quality=92)
        o.save(f"{OUT}/m_{name}_orm.jpg", quality=92)


def gloves(size=1024):
    """Leather for the CC0 glove model: its own seams and creases over a photo leather grain."""
    leather = np.asarray(load(f"{OUT}/m_leather_albedo.jpg", size // 3)).astype(np.float32) / 255
    leather = np.tile(leather, (4, 4, 1))[:size, :size]
    grain = np.asarray(load(f"{DL}/brown_leather/nor.jpg", size // 3)).astype(np.float32) / 127.5 - 1
    grain = np.tile(grain, (4, 4, 1))[:size, :size]
    own = np.asarray(load(f"{DL}/hands/glove_normal.png", size)).astype(np.float32) / 127.5 - 1
    ao = np.asarray(load(f"{DL}/hands/glove_occlusionRoughnessMetallic.png", size)).astype(np.float32)[..., :1] / 255
    crease = np.clip(1 - np.linalg.norm(own[..., :2], axis=2, keepdims=True) * 0.55, 0.45, 1)
    alb = leather * (0.35 + 0.65 * ao) * crease
    n = own.copy()
    n[..., :2] += grain[..., :2] * 0.6
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    Image.fromarray((np.clip(alb, 0, 1) * 255).astype(np.uint8)).save(f"{OUT}/glove_albedo.jpg", quality=93)
    Image.fromarray(((n + 1) * 127.5).astype(np.uint8)).save(f"{OUT}/glove_normal.jpg", quality=93)


if __name__ == "__main__":
    for stage in sys.argv[3:] or ("terrain", "foliage", "natural"):
        globals()[stage]()
