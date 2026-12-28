"""Landmarks that close the outdoor places. Front toward +Z, metres.

Run: python tools/blender/buildings.py [name...]
"""
import math
import random
import sys

import numpy as np

from shapes import Matrix, Model, Vector, at, box

Model.detail = 0.65


def pointed(w, h, n=7):
    """Gothic arch outline (x, y) from the sill, width w, height h."""
    rise = min(w * 0.95, h * 0.6)
    y0 = h - rise
    r = (rise * rise + w * w / 4) / w
    out = [(-w / 2, 0.0), (w / 2, 0.0)]
    end = math.asin(min(1.0, rise / r))
    right = [(w / 2 - r + r * math.cos(a), y0 + r * math.sin(a)) for a in np.linspace(0, end, n)]
    return out + right + [(-x, y) for x, y in reversed(right[:-1])]


def panel(m, material, outline, z0, z1, t, **more):
    """Outline in the (x, y) plane, extruded along Z."""
    n = len(outline)
    verts = [(x, y, z0) for x, y in outline] + [(x, y, z1) for x, y in outline]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)]
    m.add(material, verts, faces, t, **more)


def lancet(m, t, w, h, light="pane", stone="ashlar", lights=2):
    """Window: glowing panes behind stone tracery, deep moulded frame, sill."""
    panel(m, light, pointed(w, h), 0.02, 0.05, t)
    path = [(x, y, 0.10) for x, y in pointed(w + 0.10, h + 0.06)[1:]] + [(-w / 2 - 0.05, 0.0, 0.10)]
    m.tube(stone, path, 0.13 * min(1.4, w ** 0.5), sides=8, steps=1, m=t, smooth=40)
    outer = [(x, y, 0.17) for x, y in pointed(w + 0.52, h + 0.34)[1:]] + [(-w / 2 - 0.26, 0.0, 0.17)]
    m.tube(stone, outer, 0.085, sides=6, steps=1, m=t, smooth=40)
    m.box(stone, (0, -0.10, 0.16), (w + 0.7, 0.20, 0.46), t, bevel=0.03)
    for k in range(1, lights):
        x = -w / 2 + w * k / lights
        m.box(stone, (x, h * 0.36, 0.09), (0.075, h * 0.72, 0.10), t, bevel=0)
    for k in range(lights):
        x = -w / 2 + w * (k + 0.5) / lights
        step = w / lights
        arch = [(x + px, h * 0.58 + py, 0.09) for px, py in pointed(step, step * 1.0, 4)[1:]] + [(x - step / 2, h * 0.58, 0.09)]
        m.tube(stone, arch, 0.040, sides=6, steps=1, m=t)
    m.tube(stone, [(math.cos(a) * w * 0.17, h * 0.80 + math.sin(a) * w * 0.17, 0.09) for a in np.linspace(0, math.tau, 13)], 0.036, sides=6, steps=1, m=t)
    for k in range(1, int(h / 0.7)):
        m.box("iron", (0, k * 0.7, 0.062), (w, 0.025, 0.02), t, bevel=0)


def pinnacle(m, t, w, h, stone="ashlar"):
    m.box(stone, (0, h * 0.20, 0), (w, h * 0.40, w), t, bevel=0.03)
    m.box(stone, (0, h * 0.41, 0), (w * 1.28, h * 0.05, w * 1.28), t, bevel=0.03)
    m.lathe(stone, [(w * 0.62, h * 0.43), (w * 0.10, h * 0.93), (0.0, h * 0.95)], t @ at(ry=45), 4, smooth=20)
    m.lathe(stone, [(0, h * 0.92), (w * 0.24, h * 0.95), (w * 0.10, h * 0.985), (0, h * 1.0)], t, 8)
    for k in range(4):
        for i in range(3):
            y = h * (0.50 + i * 0.13)
            r = w * 0.62 * (0.95 - (y / h - 0.43) / 0.5) * 0.98
            a = k * math.pi / 2 + math.pi / 4
            m.lathe(stone, [(0, -0.07), (0.075, -0.02), (0.05, 0.06), (0, 0.07)], t @ at(math.sin(a) * r, y, math.cos(a) * r), 6)


def buttress(m, x, z, h, stone="stone", deep=1.1):
    for k, (y, d) in enumerate(((0.0, deep), (h * 0.38, deep * 0.74), (h * 0.70, deep * 0.48))):
        top = (h * 0.38, h * 0.70, h)[k]
        m.box(stone, (x, (y + top) / 2, z + d / 2), (0.95 - k * 0.1, top - y, d), bevel=0.03)
        if k < 2:
            m.loft("ashlar", [[(x - 0.55, top, z), (x + 0.55, top, z), (x + 0.55, top, z + d + 0.06), (x - 0.55, top, z + d + 0.06)], [(x - 0.55, top + 0.5, z), (x + 0.55, top + 0.5, z), (x + 0.55, top + 0.06, z + d + 0.06), (x - 0.55, top + 0.06, z + d + 0.06)]], smooth=20)


def spire(m, x, y, z, r, h, sides=8, material="slate"):
    m.lathe(material, [(r * 1.08, 0.0), (r * 0.98, h * 0.02), (r * 0.66, h * 0.30), (r * 0.36, h * 0.62), (0.05, h), (0, h)], at(x, y, z, ry=180 / sides), sides, smooth=20)
    for k in range(sides):
        a = math.tau * (k + 0.5) / sides
        m.tube("ashlar", [(x + math.sin(a) * r * q, y + h * t, z + math.cos(a) * r * q) for q, t in ((0.99, 0.02), (0.67, 0.30), (0.37, 0.62), (0.04, 1.0))], 0.07, sides=5, steps=1)
    m.rod("iron", (x, y + h, z), (x, y + h + 1.5, z), 0.045, sides=6)
    m.rod("iron", (x - 0.38, y + h + 1.0, z), (x + 0.38, y + h + 1.0, z), 0.04, sides=6)
    m.lathe("brass", [(0, -0.12), (0.14, 0), (0, 0.12)], at(x, y + h + 0.2, z), 10, smooth=80)


def gallery(m, x0, x1, y, z, n):
    """Blind arcade under a balustrade."""
    step = (x1 - x0) / n
    for k in range(n):
        x = x0 + (k + 0.5) * step
        m.tube("ashlar", [(x + px, y + py, z) for px, py in pointed(step * 0.92, 1.5, 4)[1:]] + [(x - step * 0.46, y, z)], 0.055, sides=6, steps=1)
    m.box("ashlar", ((x0 + x1) / 2, y + 1.72, z - 0.05), (x1 - x0 + 0.3, 0.20, 0.40), bevel=0.04)
    m.box("ashlar", ((x0 + x1) / 2, y - 0.08, z - 0.05), (x1 - x0 + 0.2, 0.16, 0.34), bevel=0.04)


def cathedral():
    m = Model("cathedral")
    m.box("stone", (0, 9.0, -9.2), (13.0, 18.0, 6.0), bevel=0.05)
    # West front between the towers.
    for y in (6.6, 15.0):
        gallery(m, -4.7, 4.7, y, -6.10, 11)
    gable = [(-5.0, 17.4), (5.0, 17.4), (0.0, 23.4)]
    panel(m, "stone", gable, -7.4, -6.3, Matrix.Identity(4))
    for s in (-1, 1):
        m.tube("ashlar", [(s * 5.1, 17.4, -6.3), (0, 23.6, -6.3)], 0.20, sides=6, steps=1)
        for k in range(6):
            m.lathe("ashlar", [(0, -0.12), (0.15, 0), (0.05, 0.16), (0, 0.18)], at(s * (4.5 - k * 0.78), 18.35 + k * 0.94, -6.3), 6)
    lancet(m, at(0, 18.0, -6.3), 1.3, 2.9)
    m.tube("ashlar", [(math.cos(a) * 2.75, 11.0 + math.sin(a) * 2.75, -6.05) for a in np.linspace(0, math.tau, 41)], 0.20, sides=8, steps=1)
    m.tube("ashlar", [(math.cos(a) * 3.05, 11.0 + math.sin(a) * 3.05, -6.12) for a in np.linspace(0, math.tau, 41)], 0.12, sides=6, steps=1)
    # Deep portal with orders, a tympanum and doors.
    for k in range(5):
        w, h = 3.4 + k * 0.52, 5.0 + k * 0.32
        m.tube("ashlar", [(x, y, -6.0 + k * 0.17) for x, y in pointed(w, h, 9)[1:]] + [(-w / 2, 0, -6.0 + k * 0.17)], 0.13, sides=8, steps=1)
    panel(m, "ashlar", pointed(3.3, 4.9), -6.25, -6.10, Matrix.Identity(4))
    for s in (-1, 1):
        m.box("timber", (s * 0.78, 1.55, -6.05), (1.45, 3.1, 0.12), bevel=0.02)
        for y in (0.6, 1.6, 2.6):
            m.tube("iron", [(s * 1.45, y, -5.98), (s * 0.7, y, -5.96), (s * 0.35, y + 0.22, -5.96), (s * 0.25, y + 0.05, -5.96)], 0.030, sides=6, steps=4)
    m.loft("slate", [[(-6.7, 18.0, z), (6.7, 18.0, z), (0, 23.0, z)] for z in (-7.3, -30.0)], smooth=20)
    for s in (-1, 1):
        x = s * 6.8
        m.box("stone", (x, 13.0, -8.6), (3.7, 26.0, 4.3), bevel=0.05)
        for e in (-1.70, 1.70):
            buttress(m, x + e, -6.45, 21.0)
        for y in (6.5, 13.8, 20.4, 25.8):
            m.box("ashlar", (x, y, -8.6), (4.15, 0.30, 4.75), bevel=0.07)
        lancet(m, at(x, 2.0, -6.45), 1.15, 3.6)
        lancet(m, at(x, 8.0, -6.45), 1.25, 4.8)
        lancet(m, at(x, 15.0, -6.45), 1.25, 4.6)
        # Belfry with louvres.
        for e in (-0.72, 0.72):
            panel(m, "iron", pointed(0.95, 4.2), 0.02, 0.05, at(x + e, 21.0, -6.45))
            for k in range(9):
                m.box("timber", (0, 0, 0), (0.95, 0.03, 0.26), at(x + e, 21.25 + k * 0.38, -6.34, rx=38), bevel=0)
            m.tube("ashlar", [(px, py, 0.10) for px, py in pointed(1.1, 4.3)[1:]] + [(-0.55, 0, 0.10)], 0.11, sides=6, steps=1, m=at(x + e, 21.0, -6.45))
        for ex in (-1.75, 1.75):
            for ez in (-6.75, -10.4):
                pinnacle(m, at(x + ex, 25.9, ez), 0.55, 4.2)
        for k in range(7):
            m.box("ashlar", (x - 1.35 + k * 0.45, 26.5, -6.50), (0.12, 0.9, 0.12), bevel=0)
        m.box("ashlar", (x, 27.0, -6.50), (3.4, 0.16, 0.24), bevel=0.02)
        spire(m, x, 25.9, -8.6, 1.75, 11.5)
        # Gargoyles leaning out.
        for e in (-1.9, 1.9):
            m.tube("stone", [(x + e, 20.5, -6.4), (x + e * 1.02, 20.65, -5.7), (x + e * 1.04, 20.85, -5.1), (x + e * 1.05, 20.65, -4.7)], [0.26, 0.20, 0.17, 0.07], sides=8, steps=4)
            for w in (-1, 1):
                m.loft("stone", [[(x + e, 20.7, -5.9), (x + e, 20.75, -5.3), (x + e + w * 0.55, 21.45, -5.75)], [(x + e, 20.62, -5.9), (x + e, 20.67, -5.3), (x + e + w * 0.55, 21.40, -5.75)]], smooth=20)
    m.save(1.6)


def clocktower():
    m = Model("clocktower")
    c = -10.5
    m.box("stone", (0, 10.7, c), (5.0, 21.4, 5.0), bevel=0.05)
    m.box("ashlar", (0, 0.5, c), (5.9, 1.0, 5.9), bevel=0.08)
    m.box("ashlar", (0, 1.1, c), (5.5, 0.3, 5.5), bevel=0.06)
    for sx in (-1, 1):
        for sz in (-1, 1):
            # Clasping corner piers in alternating blocks.
            for k in range(24):
                w = 1.02 if k % 2 else 0.84
                m.box("ashlar", (sx * 2.45, 1.7 + k * 0.80, c + sz * 2.45), (w, 0.74, w), bevel=0.05)
            pinnacle(m, at(sx * 2.45, 21.3, c + sz * 2.45), 0.72, 5.2)
    for y in (7.4, 13.9, 20.6):
        m.box("ashlar", (0, y, c), (5.9, 0.26, 5.9), bevel=0.07)
        m.box("ashlar", (0, y + 0.24, c), (5.6, 0.20, 5.6), bevel=0.05)
    for turn in (0, 90, -90):
        t = at(0, 0, c) @ at(ry=turn) @ at(0, 0, 2.5)
        for x in (-1.0, 1.0):
            lancet(m, t @ at(x, 8.4, 0), 0.95, 4.3)
        lancet(m, t @ at(0, 2.6, 0), 1.3, 3.8)
        # Dial: rings, twelve strokes, a carved square around it.
        for r, w in ((2.12, 0.15), (1.52, 0.055)):
            m.tube("ashlar" if r > 2 else "iron", [(math.cos(a) * r, 17.0 + math.sin(a) * r, 0.30) for a in np.linspace(0, math.tau, 45)], w, sides=8, steps=1, m=t)
        for k in range(12):
            a = math.tau * k / 12
            m.box("iron", (0, 1.78, 0), (0.16 if k % 3 == 0 else 0.08, 0.36, 0.05), t @ at(0, 17.0, 0.36, rz=-math.degrees(a)), bevel=0)
        for sx in (-1, 1):
            for sy in (-1, 1):
                m.lathe("ashlar", [(0.30, 0), (0.24, 0.10), (0.10, 0.08), (0, 0.16)], t @ at(sx * 1.85, 17.0 + sy * 1.85, 0.0, rx=90), 12)
        for k in range(9):
            m.box("ashlar", (-2.2 + k * 0.55, 21.5, 0.20), (0.32, 0.75, 0.28), t, bevel=0.03)
        for k in range(9):
            m.box("ashlar", (-2.2 + k * 0.55, 20.25, 0.20), (0.24, 0.40, 0.42), t, bevel=0.05)
    # Lantern storey and spire.
    m.box("ashlar", (0, 21.2, c), (5.2, 0.4, 5.2), bevel=0.05)
    for k in range(8):
        a = math.tau * (k + 0.5) / 8
        m.box("ashlar", (0, 23.2, 1.65), (0.42, 3.8, 0.42), at(0, 0, c, ry=math.degrees(a)), bevel=0.04)
        m.tube("ashlar", [(x, 21.6 + y, 1.55) for x, y in pointed(1.0, 3.4, 5)[1:]], 0.08, sides=6, steps=1, m=at(0, 0, c, ry=math.degrees(a) + 22.5))
    m.lathe("brass", [(0.75, 0.0), (0.70, 0.12), (0.52, 0.45), (0.42, 0.95), (0.20, 1.20), (0, 1.25)], at(0, 22.4, c), 20, smooth=60)
    m.lathe("ashlar", [(1.95, 25.0), (2.10, 25.15), (2.10, 25.40), (1.9, 25.5)], at(0, 0, c), 8, smooth=20)
    spire(m, 0, 25.4, c, 1.95, 9.5)
    m.save(1.4)


def manor():
    m = Model("manor")
    z0 = -10.8
    rnd = random.Random(3)

    def sash(x, y, w, h, lit, z=z0):
        t = at(x, y, z)
        m.box("pane" if lit else "glass", (0, h / 2, 0.03), (w, h, 0.03), t, bevel=0)
        for s in (-1, 1):
            m.box("ashlar", (s * (w / 2 + 0.11), h / 2, 0.10), (0.22, h + 0.1, 0.26), t, bevel=0.03)
        m.box("ashlar", (0, h + 0.16, 0.13), (w + 0.62, 0.32, 0.34), t, bevel=0.05)
        m.box("ashlar", (0, h + 0.38, 0.17), (w + 0.76, 0.10, 0.44), t, bevel=0.03)
        m.box("ashlar", (0, -0.09, 0.18), (w + 0.6, 0.16, 0.44), t, bevel=0.03)
        m.box("timber", (0, h / 2, 0.06), (0.065, h, 0.05), t, bevel=0)
        for q in (0.25, 0.5, 0.75):
            m.box("timber", (0, h * q, 0.06), (w, 0.045 if q != 0.5 else 0.08, 0.05), t, bevel=0)

    m.box("stone", (0, 5.5, z0 - 4.0), (19.0, 11.0, 8.0), bevel=0.05)
    m.box("ashlar", (0, 0.45, z0 - 3.9), (19.5, 0.9, 8.3), bevel=0.08)
    for y, h, d in ((4.2, 0.24, 0.30), (7.9, 0.24, 0.30), (10.9, 0.34, 0.60), (11.2, 0.20, 0.90)):
        m.box("ashlar", (0, y, z0 - 4.0), (19.0 + d, h, 8.0 + d), bevel=0.05)
    for k in range(38):
        m.box("ashlar", (-9.25 + k * 0.5, 10.62, z0 + 0.14), (0.20, 0.28, 0.30), bevel=0.03)
    # Mansard roof with dormers, chimneys, iron cresting.
    m.loft("slate", [[(sx * w, y, z0 - 4.0 + sz * d) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, d, y in ((9.6, 4.15, 11.3), (8.9, 3.4, 13.2), (8.3, 2.8, 15.1), (8.4, 2.9, 15.25), (7.6, 1.2, 16.2))], smooth=20)
    for k in range(34):
        x = -8.2 + k * 0.5
        m.rod("iron", (x, 15.2, z0 - 1.15), (x, 15.85, z0 - 1.15), 0.025, sides=5)
        m.lathe("iron", [(0, 0), (0.06, 0.08), (0, 0.22)], at(x, 15.82, z0 - 1.15), 5)
    m.box("iron", (0, 15.5, z0 - 1.15), (16.6, 0.05, 0.05), bevel=0)
    for x in (-6.4, -3.3, 3.3, 6.4):
        m.box("ashlar", (x, 12.7, z0 - 0.55), (1.6, 2.3, 1.4), bevel=0.04)
        panel(m, "ashlar", [(-1.0, 0), (1.0, 0), (0, 0.85)], -1.2, 0.36, at(x, 13.85, z0 - 0.05), bevel=0.04)
        sash(x, 11.95, 0.85, 1.45, rnd.random() < 0.6, z0 + 0.15)
    for x in (-7.9, 7.6, 1.9):
        m.box("brick", (x, 16.8, z0 - 4.4), (1.5, 4.6, 0.95), bevel=0.03)
        m.box("ashlar", (x, 19.1, z0 - 4.4), (1.8, 0.28, 1.25), bevel=0.05)
        for e in (-0.48, 0, 0.48):
            m.lathe("rust", [(0.15, 0), (0.18, 0.08), (0.13, 0.14), (0.12, 0.66), (0.16, 0.74), (0.11, 0.74)], at(x + e, 19.2, z0 - 4.4), 10)
    for level, (y, h) in enumerate(((1.35, 2.1), (4.95, 2.2), (8.55, 1.65))):
        for x in (-8.0, -5.9, -3.8, 3.8, 5.9, 8.0):
            sash(x, y, 1.05, h, rnd.random() < 0.5)
    # Projecting centre with a pediment, porch on columns, steps.
    m.box("stone", (0, 5.7, z0 + 0.25), (5.4, 11.4, 0.9), bevel=0.05)
    for s in (-1, 1):
        for k in range(18):
            m.box("ashlar", (s * 2.6, 0.95 + k * 0.58, z0 + 0.62), (0.60 if k % 2 else 0.42, 0.52, 0.22), bevel=0.04)
    panel(m, "ashlar", [(-3.1, 0), (3.1, 0), (0, 1.75)], -0.6, 0.30, at(0, 11.45, z0 + 0.7), bevel=0.05)
    m.tube("sculpture", [(math.cos(a) * 0.42, 12.05 + math.sin(a) * 0.42, z0 + 1.02) for a in np.linspace(0, math.tau, 21)], 0.10, sides=7, steps=1)
    for x in (-1.35, 0, 1.35):
        sash(x, 5.1, 0.95, 2.3, True, z0 + 0.70)
        sash(x, 8.6, 0.95, 1.6, rnd.random() < 0.6, z0 + 0.70)
    for k in range(4):
        m.box("ashlar", (0, 0.10 + k * 0.19, z0 + 3.4 - k * 0.34), (5.2 - k * 0.3, 0.19, 2.6), bevel=0.025)
    for x in (-2.0, -0.95, 0.95, 2.0):
        m.lathe("ashlar", [(0.27, 0.75), (0.27, 0.88), (0.21, 0.96), (0.19, 1.2), (0.165, 3.6), (0.20, 3.66), (0.25, 3.82), (0.25, 3.95)], at(x, 0, z0 + 2.55), 18, smooth=30)
    m.box("ashlar", (0, 4.12, z0 + 1.75), (4.9, 0.36, 2.3), bevel=0.05)
    for k in range(13):
        m.lathe("ashlar", [(0.09, 0), (0.05, 0.08), (0.10, 0.24), (0.05, 0.44), (0.08, 0.55)], at(-2.2 + k * 0.367, 4.3, z0 + 2.75), 8, smooth=60)
    m.box("ashlar", (0, 4.92, z0 + 2.75), (4.8, 0.14, 0.26), bevel=0.03)
    for s in (-1, 1):
        m.box("timber", (s * 0.56, 1.95, z0 + 0.74), (1.06, 2.35, 0.08), bevel=0.02)
        for y in (1.35, 2.45):
            m.box("timber", (s * 0.56, y, z0 + 0.79), (0.74, 0.80, 0.05), bevel=0.025)
    m.box("pane", (0, 3.45, z0 + 0.73), (2.1, 0.55, 0.05), bevel=0)
    # Round corner towers with conical roofs.
    for s in (-1, 1):
        x, z = s * 11.4, z0 - 1.6
        m.lathe("stone", [(2.75, 0.0), (2.75, 0.8), (2.55, 1.0), (2.50, 14.0)], at(x, 0, z), 28, smooth=30)
        for y in (4.2, 7.9, 11.0):
            m.lathe("ashlar", [(2.50, -0.12), (2.72, -0.08), (2.72, 0.12), (2.50, 0.16)], at(x, y, z), 28, smooth=30)
        m.lathe("ashlar", [(2.50, 13.4), (2.95, 14.0), (2.95, 14.35), (2.6, 14.4)], at(x, 0, z), 28, smooth=30)
        for k in range(20):
            a = math.tau * k / 20
            m.box("ashlar", (0, 13.55, 2.72), (0.24, 0.62, 0.46), at(x, 0, z, ry=math.degrees(a)), bevel=0.04)
        m.lathe("slate", [(3.25, 14.25), (2.95, 14.7), (1.75, 17.6), (0.75, 20.6), (0.06, 23.2), (0, 23.2)], at(x, 0, z), 28, smooth=30)
        m.rod("iron", (x, 23.1, z), (x, 25.0, z), 0.05, sides=6)
        m.lathe("brass", [(0, -0.16), (0.17, 0), (0, 0.16)], at(x, 23.6, z), 10, smooth=80)
        m.box("iron", (x + 0.35, 24.6, z), (0.9, 0.30, 0.03), bevel=0)
        for turn in (-42, 0, 42):
            for y, h in ((1.8, 1.7), (5.2, 2.0), (8.8, 1.6)):
                a = math.radians(turn)
                t = at(x, 0, z, ry=turn)
                m.box("pane" if rnd.random() < 0.45 else "glass", (0, y + h / 2, 2.515), (0.72, h, 0.05), t, bevel=0)
                for e in (-1, 1):
                    m.box("ashlar", (e * 0.45, y + h / 2, 2.56), (0.18, h + 0.1, 0.22), t, bevel=0.03)
                m.box("ashlar", (0, y + h + 0.13, 2.58), (1.15, 0.26, 0.30), t, bevel=0.04)
                m.box("ashlar", (0, y - 0.08, 2.60), (1.15, 0.15, 0.34), t, bevel=0.03)
                m.box("timber", (0, y + h / 2, 2.55), (0.05, h, 0.04), t, bevel=0)
    m.save(1.2)


def skyline():
    """Ruined blocks for the horizon, 8 x 20 x 8, scaled by the set."""
    for name, seed in (("block_a", 4), ("block_b", 9), ("block_c", 15)):
        m = Model(name)
        rnd = random.Random(seed)
        levels, columns = 6, 5
        gone = {(rnd.randrange(columns), levels - 1 - rnd.randrange(2)) for _ in range(seed % 4 + 2)}
        m.box("ashlar", (0, 9.0, -0.3), (7.2, 18.0, 7.0), bevel=0)
        for level in range(levels + 1):
            y = 0.4 + level * 3.1
            m.box("ashlar", (0, y, 0), (8.05, 0.30, 8.05), bevel=0.04)
        for turn in range(4):
            t = at(ry=turn * 90)
            for c in range(columns + 1):
                x = -3.85 + c * 7.7 / columns
                top = 18.9 if (min(c, columns - 1), levels - 1) not in gone or turn else 16.2 + rnd.random() * 1.5
                m.box("stone", (x, top / 2, 3.85), (0.42, top, 0.34), t, bevel=0.03)
            for level in range(levels):
                for c in range(columns):
                    x = -3.85 + (c + 0.5) * 7.7 / columns
                    y = 0.55 + level * 3.1
                    if (c, level) in gone and turn == 0:
                        m.box("iron", (x, y + 1.4, 3.30), (1.1, 2.6, 0.05), t, bevel=0)
                        for _ in range(2):
                            m.tube("rust", [(x + rnd.uniform(-0.5, 0.5), y + 2.9, 3.7), (x + rnd.uniform(-0.5, 0.5), y + 2.2, 4.1), (x + rnd.uniform(-0.6, 0.6), y + 1.3, 4.0)], 0.035, sides=5, steps=3, m=t)
                        continue
                    m.box("stone", (x, y + 0.42, 3.72), (1.15, 0.85, 0.20), t, bevel=0)
                    m.box("pane" if rnd.random() < 0.18 else "iron" if rnd.random() < 0.3 else "glass", (x, y + 1.75, 3.62), (1.12, 1.85, 0.04), t, bevel=0)
                    m.box("iron", (x, y + 1.75, 3.66), (0.06, 1.85, 0.06), t, bevel=0)
                    if rnd.random() < 0.10:
                        m.box("flaked", (x + 0.2, y + 0.95, 3.98), (0.70, 0.45, 0.42), t, bevel=0.03)
        m.box("ashlar", (0, 19.3, 0), (8.3, 0.7, 8.3), bevel=0.05)
        # Roof: stair head, water tank on legs, aerials, vents.
        m.box("stone", (-2.0, 20.6, -1.0), (2.4, 2.3, 2.8), bevel=0.04)
        x = 1.7
        for sx in (-0.8, 0.8):
            for sz in (-0.8, 0.8):
                m.rod("iron", (x + sx, 19.6, sz), (x + sx * 0.9, 21.7, sz * 0.9), 0.07, sides=6)
        m.lathe("wood", [(0.0, 21.7), (1.15, 21.7), (1.12, 23.7), (1.25, 23.7), (0.0, 24.6)], at(x, 0, 0), 14, smooth=30)
        for y in (21.95, 22.7, 23.4):
            m.lathe("iron", [(1.15, y - 0.04), (1.18, y), (1.15, y + 0.04)], at(x, 0, 0), 14)
        for k in range(3):
            q = (rnd.uniform(-3, 3), rnd.uniform(1.4, 3))
            m.rod("iron", (q[0], 19.6, q[1]), (q[0], 22 + rnd.random() * 2.5, q[1]), 0.035, sides=5)
            m.box("iron", (q[0], 21.8, q[1]), (0.9, 0.03, 0.03), bevel=0)
        m.save(1.2)


def headquarters():
    """Glass tower: curtain wall between stone fins, two setbacks, a lit crown."""
    m = Model("headquarters")
    rnd = random.Random(12)
    z = -24.0
    for w, d, y0, y1 in ((16.0, 12.0, 0.0, 30.0), (12.6, 9.6, 30.0, 42.0), (8.6, 6.8, 42.0, 49.0)):
        m.box("glass", (0, (y0 + y1) / 2, z), (w - 0.5, y1 - y0, d - 0.5), bevel=0)
        m.box("ashlar", (0, y1 + 0.25, z), (w + 0.5, 0.7, d + 0.5), bevel=0.08)
        for turn, wide, out in ((0, w, d / 2), (90, d, w / 2), (-90, d, w / 2)):
            t = at(0, 0, z, ry=turn)
            n = round(wide / 1.6)
            for k in range(n + 1):
                x = -wide / 2 + wide * k / n
                heavy = k % 3 == 0 or k == n
                m.box("ashlar" if heavy else "steel", (x, (y0 + y1) / 2, out), (0.42 if heavy else 0.11, y1 - y0, 0.55 if heavy else 0.22), t, bevel=0.05 if heavy else 0)
            for level in range(int((y1 - y0) / 3.0)):
                y = y0 + level * 3.0
                m.box("steel", (0, y + 0.25, out - 0.06), (wide, 0.55, 0.16), t, bevel=0)
                m.box("steel", (0, y + 1.55, out - 0.10), (wide, 0.07, 0.12), t, bevel=0)
                lit = rnd.random() * 0.55
                for k in range(n):
                    if rnd.random() < lit:
                        m.box("pane" if rnd.random() < 0.6 else "coldpane", (-wide / 2 + wide * (k + 0.5) / n, y + 1.75, out - 0.20), (wide / n - 0.12, 2.35, 0.04), t, bevel=0)
    # Entrance: canopy on struts, revolving doors, lit hall.
    m.box("pane", (0, 2.3, z + 6.02), (7.0, 4.4, 0.05), bevel=0)
    for k in range(8):
        m.box("steel", (-3.5 + k, 2.3, z + 6.12), (0.09, 4.5, 0.16), bevel=0)
    m.box("steel", (0, 4.75, z + 7.4), (8.6, 0.26, 3.4), bevel=0.05)
    for x in (-3.9, 3.9):
        m.rod("steel", (x, 4.8, z + 8.9), (x, 7.6, z + 6.1), 0.06, sides=8)
        m.rod("steel", (x, 0, z + 8.8), (x, 4.7, z + 8.8), 0.13, sides=14)
    # Crown and mast.
    for k in range(9):
        m.box("steel", (-4.0 + k, 50.6, z + 3.4), (0.10, 2.6, 0.10), bevel=0)
    m.box("pane", (0, 50.4, z + 3.2), (8.0, 1.7, 0.06), bevel=0)
    m.box("steel", (2.0, 50.6, z - 1.0), (3.0, 2.4, 2.6), bevel=0.06)
    for k in range(6):
        y0, r0, r1 = 49.0 + k * 2.0, 0.75 - k * 0.11, 0.75 - (k + 1) * 0.11
        for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            m.rod("iron", (sx * r0, y0, z + sz * r0), (sx * r1, y0 + 2.0, z + sz * r1), 0.05, sides=5)
            m.rod("iron", (sx * r0, y0, z + sz * r0), (-sz * r1, y0 + 2.0, z + sx * r1), 0.03, sides=5)
    m.rod("iron", (0, 60.0, z), (0, 64.0, z), 0.06, sides=6)
    m.save(1.4)


ALL = {"headquarters": headquarters, "cathedral": cathedral, "clocktower": clocktower, "manor": manor, "skyline": skyline}

if __name__ == "__main__":
    for name in sys.argv[1:] or ALL:
        ALL[name]()
