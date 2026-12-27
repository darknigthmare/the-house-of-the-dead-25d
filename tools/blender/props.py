"""Furniture, vehicles, plants and stonework of the sets. Front toward +Z.

Run: python tools/blender/props.py [name...]
"""
import math
import random
import sys

import numpy as np

from shapes import Matrix, Model, Vector, at, blend, box, curve, d_capsule, d_ellipsoid, d_path, noise, oval, rod, slab
from weapons import rounded


Model.detail = 0.6


# --- Stone -------------------------------------------------------------------

def feather(m, material, root, tip, bow, wide, thick=0.02):
    """Long feather with a raised shaft, bent along the way."""
    root, tip, bow = Vector(root), Vector(tip), Vector(bow)
    rings = []
    along = (tip - root).normalized()
    side = along.cross(bow).normalized()
    for i in range(9):
        t = i / 8
        c = root.lerp(tip, t) + bow * math.sin(t * math.pi * 0.8)
        w = wide * (math.sin(min(1.0, t * 1.5 + 0.22) * math.pi * 0.5) if t < 0.62 else math.sqrt(max(0.0, 1 - ((t - 0.62) / 0.385) ** 2)))
        n = bow.normalized()
        rings.append([c - side * w, c - side * w * 0.5 + n * thick * 0.55, c + n * thick, c + side * w * 0.5 + n * thick * 0.55, c + side * w, c - n * thick * 0.5])
    m.loft(material, rings, smooth=50)


def angel():
    m = Model("angel")
    # Plinth with mouldings.
    for y, h, w in ((0.06, 0.12, 1.36), (0.17, 0.10, 1.24), (0.60, 0.76, 0.98), (1.03, 0.10, 1.16), (1.11, 0.08, 1.06)):
        m.box("ashlar", (0, y, 0), (w, h, w), bevel=0.022, segments=3)
    m.box("ashlar", (0, 0.60, 0.485), (0.66, 0.46, 0.03), bevel=0.012)
    base = 1.15

    def body(X, Y, Z):
        y = Y - base
        a = np.arctan2(X, Z)
        # Robe: falls from the hips, deep folds that gather at the belt.
        r = np.interp(y, [0.0, 0.10, 0.45, 0.80, 0.98, 1.10, 1.32, 1.45, 1.55], [0.43, 0.40, 0.315, 0.245, 0.185, 0.190, 0.225, 0.20, 0.09])
        fold = np.sin(a * 9 + np.sin(y * 3.1) * 1.3 + noise(X, Y, Z, 2.6, 2) * 1.6)
        deep = np.interp(y, [0.0, 0.5, 0.95, 1.05, 1.4], [0.044, 0.034, 0.010, 0.012, 0.006])
        flat = 1.0 - 0.22 * np.interp(y, [0.8, 1.3], [0.0, 1.0]) * np.abs(np.cos(a))
        d = np.maximum(np.sqrt(X * X + Z * Z) - r * flat - fold * deep, np.maximum(-y, y - 1.52)) * 0.75
        # Belt, shoulders, neck, head bowed under a veil.
        d = blend(d, np.sqrt((np.sqrt(X * X + Z * Z) - 0.178) ** 2 + (y - 0.985) ** 2) - 0.020, 0.012)
        d = blend(d, d_capsule(X, y, Z, (-0.20, 1.40, -0.01), (0.20, 1.40, -0.01), 0.078), 0.06)
        d = blend(d, d_capsule(X, y, Z, (0, 1.45, 0.0), (0, 1.62, 0.045), 0.058), 0.03)
        head = d_ellipsoid(X, y, Z, (0, 1.725, 0.085), (0.092, 0.122, 0.108))
        head = blend(head, d_ellipsoid(X, y, Z, (0, 1.655, 0.125), (0.052, 0.058, 0.060)), 0.030)
        head = blend(head, d_capsule(X, y, Z, (0, 1.745, 0.185), (0, 1.700, 0.212), 0.013, 0.017), 0.012)
        for s in (-1, 1):
            head = np.maximum(head, -(d_ellipsoid(X, y, Z, (s * 0.036, 1.738, 0.196), (0.026, 0.018, 0.022))))
            head = blend(head, d_ellipsoid(X, y, Z, (s * 0.036, 1.734, 0.172), (0.020, 0.013, 0.018)), 0.004)
        head = blend(head, d_capsule(X, y, Z, (-0.020, 1.662, 0.184), (0.020, 1.662, 0.184), 0.009), 0.008)
        d = blend(d, head, 0.018)
        hair = d_ellipsoid(X, y, Z, (0, 1.765, 0.045), (0.118, 0.128, 0.122))
        veil = d_capsule(X, y, Z, (0, 1.74, -0.005), (0, 1.30, -0.115), 0.118, 0.175)
        veil = blend(hair, veil, 0.05) + np.sin(a * 13 + y * 2.0) * 0.007
        open_face = d_ellipsoid(X, y, Z, (0, 1.70, 0.19), (0.088, 0.135, 0.125))
        d = blend(d, np.maximum(veil, -open_face), 0.012)
        # Sleeves that hang wide, hands joined in prayer.
        for s in (-1, 1):
            arm = d_path(X, y, Z, [(s * 0.225, 1.395, 0.0), (s * 0.275, 1.13, 0.07), (s * 0.13, 1.20, 0.235), (s * 0.030, 1.305, 0.275)], [0.078, 0.082, 0.062, 0.036], 5)
            drape = d_path(X, y, Z, [(s * 0.26, 1.12, 0.07), (s * 0.20, 0.93, 0.165), (s * 0.13, 1.12, 0.235)], [0.050, 0.030, 0.045], 4)
            arm = blend(arm, drape, 0.05) + np.sin(y * 62 + X * 30) * 0.0035
            d = blend(d, arm, 0.022)
            palm = d_path(X, y, Z, [(s * 0.018, 1.30, 0.282), (s * 0.014, 1.385, 0.296), (s * 0.010, 1.47, 0.292)], [0.026, 0.021, 0.010], 4)
            d = blend(d, palm, 0.006)
        return d + noise(X, Y, Z, 34, 9) * 0.0012

    m.field("sculpture", body, (-0.52, base - 0.02, -0.5), (0.52, base + 1.95, 0.5), 0.0115, triangles=15000)
    # Feet of the robe spread on the plinth.
    for s in (-1, 1):
        shoulder = Vector((s * 0.11, base + 1.36, -0.15))
        wrist = Vector((s * 0.50, base + 1.86, -0.34))
        hand = Vector((s * 0.66, base + 1.62, -0.36))
        m.tube("sculpture", [shoulder, shoulder.lerp(wrist, 0.55) + Vector((0, 0.10, -0.05)), wrist, hand], [0.075, 0.062, 0.052, 0.028], sides=14, steps=7)
        path, _ = curve([shoulder, shoulder.lerp(wrist, 0.55) + Vector((0, 0.10, -0.05)), wrist, hand], 0.01, 7)
        for row, (count, long, wide, back) in enumerate(((13, 1.22, 0.062, 0.0), (12, 0.72, 0.055, 0.030), (11, 0.38, 0.046, 0.055))):
            for i in range(count):
                t = i / (count - 1)
                p = path[min(len(path) - 1, int((0.10 + 0.90 * t) * (len(path) - 1)))]
                fan = -0.10 + 0.62 * t
                size = long * (0.62 + 0.46 * t - 0.25 * max(0, t - 0.8))
                tip = p + Vector((s * math.sin(fan) * size * 0.55, -math.cos(fan) * size, -0.03))
                for z in (1, -1):
                    if z < 0 and row == 2:
                        continue
                    feather(m, "sculpture", p + Vector((0, 0.02, z * (0.012 + back))), tip + Vector((0, 0, z * (0.010 + back * 0.6))), (0, 0.0, z * 0.045), wide, 0.014)
    m.save(0.30)


def headstones():
    def eroded(k, amount):
        def move(co, n):
            f = noise(np.array([co.x]), np.array([co.y]), np.array([co.z]), 7.0, k)[0] + 0.5 * noise(np.array([co.x]), np.array([co.y]), np.array([co.z]), 21.0, k + 1)[0]
            return n * f * amount
        return move
    m = Model("grave_round")
    top = [(-0.36, 0.0), (0.36, 0.0), (0.36, 0.86)] + [(0.27 + 0.09 * math.cos(a), 0.86 + 0.05 * math.sin(a)) for a in np.linspace(0, math.pi / 2, 4)[1:]] + [(0.27 * math.cos(a), 0.91 + 0.24 * math.sin(a)) for a in np.linspace(0, math.pi, 17)] + [(-0.36, 0.86)]
    m.slab("stone", top, -0.075, 0.075, at(0, 0.10, 0, ry=90, rx=0), bevel=0.014, segments=3, displace=eroded(3, 0.004))
    inner = [(x * 0.80, 0.16 + y * 0.80) for x, y in top]
    m.slab("stone", inner, 0.070, 0.086, at(0, 0.10, 0, ry=-90), bevel=0.006)
    m.box("ashlar", (0, 0.05, 0), (0.98, 0.16, 0.42), bevel=0.02, segments=3)
    # Winged skull and the lines of an epitaph.
    m.field("stone", lambda X, Y, Z: blend(np.maximum(d_ellipsoid(X, Y, Z, (0, 1.0, 0.085), (0.075, 0.085, 0.045)), -np.minimum(np.minimum(d_ellipsoid(X, Y, Z, (0.028, 1.0, 0.125), (0.020, 0.022, 0.03)), d_ellipsoid(X, Y, Z, (-0.028, 1.0, 0.125), (0.020, 0.022, 0.03))), d_ellipsoid(X, Y, Z, (0, 0.968, 0.128), (0.009, 0.014, 0.02)))), d_capsule(X, Y, Z, (0, 0.925, 0.092), (0, 0.945, 0.092), 0.034), 0.012), (-0.1, 0.85, 0.02), (0.1, 1.12, 0.15), 0.006, triangles=1500)
    for s in (-1, 1):
        for i in range(5):
            m.tube("stone", [(s * 0.06, 0.985 - i * 0.014, 0.088), (s * (0.20 - i * 0.012), 1.03 - i * 0.028, 0.092), (s * (0.25 - i * 0.022), 0.99 - i * 0.030, 0.088)], [0.016, 0.014, 0.006], sides=6, steps=4)
    rnd = random.Random(2)
    for i in range(5):
        w = rnd.uniform(0.24, 0.44)
        m.box("stone", (0, 0.78 - i * 0.085, 0.086), (w, 0.022, 0.012), bevel=0.004)
    m.save(0.2)

    m = Model("grave_cross")
    for y, w in ((0.09, 0.92), (0.26, 0.72), (0.41, 0.54)):
        m.box("ashlar", (0, y, 0), (w, 0.18 if y < 0.1 else 0.16, w * 0.62), bevel=0.02, segments=3)
    arm = [(-0.09, 0.48), (0.09, 0.48), (0.068, 1.36), (0.40, 1.33), (0.40, 1.57), (0.068, 1.54), (0.088, 1.88), (-0.088, 1.88), (-0.068, 1.54), (-0.40, 1.57), (-0.40, 1.33), (-0.068, 1.36)]
    m.slab("ashlar", arm, -0.065, 0.065, at(ry=90), bevel=0.018, segments=3, displace=eroded(8, 0.004))
    m.tube("ashlar", [(math.cos(a) * 0.245, 1.45 + math.sin(a) * 0.245, 0) for a in np.linspace(0, math.tau, 33)], 0.036, sides=10, steps=1)
    for a in range(0, 360, 90):
        m.tube("ashlar", [(math.cos(math.radians(a + d)) * r, 1.45 + math.sin(math.radians(a + d)) * r, 0.062) for d, r in ((-14, 0.10), (0, 0.19), (14, 0.10))], 0.012, sides=6, steps=4)
    m.lathe("ashlar", [(0.0, 0.085), (0.032, 0.078), (0.055, 0.06), (0.06, 0.0)], at(0, 1.45, 0, rx=90), 20)
    for i in range(6):
        m.tube("ashlar", [(-0.05, 0.60 + i * 0.12, 0.064), (0, 0.66 + i * 0.12, 0.074), (0.05, 0.60 + i * 0.12, 0.064)], 0.011, sides=6, steps=3)
    m.save(0.25)

    m = Model("grave_tomb")
    m.box("ashlar", (0, 0.07, -0.6), (1.36, 0.14, 2.36), bevel=0.02, segments=3)
    m.box("stone", (0, 0.40, -0.6), (1.02, 0.56, 2.02), bevel=0.016, segments=3)
    for z in np.linspace(-1.38, 0.18, 5):
        for s in (-1, 1):
            m.lathe("ashlar", [(0.05, 0.14), (0.05, 0.19), (0.034, 0.22), (0.030, 0.58), (0.05, 0.62), (0.05, 0.68)], at(s * 0.53, 0, z), 14)
    for x in (-0.34, 0.34):
        m.lathe("ashlar", [(0.05, 0.14), (0.05, 0.19), (0.034, 0.22), (0.030, 0.58), (0.05, 0.62), (0.05, 0.68)], at(x, 0, 0.42), 14)
    # The slab has been pushed aside.
    m.box("ashlar", (0, 0, 0), (1.22, 0.10, 2.24), at(0.07, 0.745, -0.62, ry=6), bevel=0.024, segments=3)
    m.box("ashlar", (0, 0, 0), (0.98, 0.05, 1.96), at(0.07, 0.815, -0.62, ry=6), bevel=0.018, segments=3)
    m.slab("ashlar", rounded([(-0.62, -0.035), (0.62, -0.035), (0.62, 0.035), (-0.62, 0.035)], 0.02), -0.02, 0.02, at(0.07, 0.855, -0.62, ry=6, rz=90), bevel=0.008)
    m.slab("ashlar", rounded([(-0.26, -0.035), (0.26, -0.035), (0.26, 0.035), (-0.26, 0.035)], 0.02), -0.02, 0.02, at(0.10, 0.855, -0.30, ry=96, rz=90), bevel=0.008)
    m.save(0.3)

    m = Model("grave_obelisk")
    for y, h, w in ((0.09, 0.18, 1.0), (0.24, 0.13, 0.84), (0.56, 0.52, 0.62), (0.86, 0.09, 0.76)):
        m.box("ashlar", (0, y, 0), (w, h, w), bevel=0.02, segments=3)
    m.loft("stone", [[(sx * w, y, sz * w) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, y in ((0.245, 0.90), (0.165, 2.40), (0.0, 2.66))], bevel=0.012, smooth=30, displace=eroded(5, 0.005))
    m.box("ashlar", (0, 0.56, 0.315), (0.40, 0.30, 0.02), bevel=0.008)
    m.tube("stone", [(math.cos(a) * 0.12, 1.45 + math.sin(a) * 0.15, 0.225 + 0.012 * math.sin(a * 9)) for a in np.linspace(0, math.tau, 40)], 0.022, sides=7, steps=1, wobble=0.5)
    m.save(0.25)


def rocks():
    for name, seed, stretch in (("rock_a", 1, (0.5, 0.42, 0.46)), ("rock_b", 7, (0.5, 0.36, 0.5)), ("rock_c", 13, (0.44, 0.5, 0.5))):
        m = Model(name)
        rnd = random.Random(seed)
        planes = []
        for _ in range(16):
            n = Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, 1))).normalized()
            planes.append((n, rnd.uniform(0.74, 0.98)))

        def body(X, Y, Z):
            x, y, z = X / stretch[0], Y / stretch[1], Z / stretch[2]
            d = np.sqrt(x * x + y * y + z * z) - 1.0
            for n, o in planes:
                cut = x * n.x + y * n.y + z * n.z - o
                k = 0.05
                h = np.clip(0.5 - 0.5 * (cut - d) / k, 0, 1)
                d = cut * (1 - h) + d * h + k * h * (1 - h)
            crack = np.abs(noise(X, Y, Z, 3.1, seed + 4))
            return (d + noise(X, Y, Z, 5.5, seed) * 0.075 + noise(X, Y, Z, 15, seed + 1) * 0.028 + noise(X, Y, Z, 38, seed + 2) * 0.012 + 0.05 * np.clip(1 - crack * 14, 0, 1)) * 0.42
        m.field("rock", body, (-0.56, -0.56, -0.56), (0.56, 0.56, 0.56), 0.022, triangles=2600, smooth=50)
        m.save(0.22, False)


def column():
    m = Model("column_base")
    m.box("ashlar", (0, 0.07, 0), (1.16, 0.14, 1.16), bevel=0.018, segments=3)
    m.lathe("ashlar", [(0.56, 0.14), (0.565, 0.16), (0.575, 0.20), (0.555, 0.25), (0.50, 0.265), (0.475, 0.30), (0.485, 0.335), (0.50, 0.35), (0.49, 0.385), (0.44, 0.40), (0.40, 0.44), (0.385, 0.50)], sides=40)
    m.save(0.3)
    m = Model("column_shaft")
    flutes = 20
    rings = []
    for y in np.linspace(0, 1, 9):
        ring = []
        for k in range(flutes * 6):
            a = math.tau * k / (flutes * 6)
            u = (k % 6) / 6
            r = 0.36 * (1.0 - 0.10 * y ** 1.6) * (1.0 - 0.055 * math.sin(u * math.pi) ** 0.8)
            ring.append((r * math.sin(a), y, r * math.cos(a)))
        rings.append(ring)
    m.loft("ashlar", rings, smooth=26, caps=False)
    m.save(0.15, False)
    m = Model("column_head")
    m.lathe("ashlar", [(0.33, -0.72), (0.36, -0.70), (0.365, -0.67), (0.335, -0.65), (0.335, -0.60), (0.36, -0.40), (0.46, -0.20), (0.53, -0.13)], sides=40)
    for ring, (count, high, out) in enumerate(((10, 0.26, 0.10), (10, 0.42, 0.14))):
        for i in range(count):
            a = math.tau * (i + ring * 0.5) / count
            way = Vector((math.sin(a), 0, math.cos(a)))
            base = way * 0.335 + Vector((0, -0.63, 0))
            pts = [base, base + way * 0.03 + Vector((0, high * 0.6, 0)), base + way * (out * 0.75) + Vector((0, high, 0)), base + way * (out * 1.25) + Vector((0, high * 0.93, 0)), base + way * (out * 1.2) + Vector((0, high * 0.80, 0))]
            m.tube("ashlar", pts, [0.050, 0.058, 0.046, 0.030, 0.012], sides=8, steps=4)
    for i in range(4):
        a = math.pi / 4 + i * math.pi / 2
        way = Vector((math.sin(a), 0, math.cos(a)))
        side = Vector((math.cos(a), 0, -math.sin(a)))
        spiral = [way * (0.55 + math.cos(t) * (0.10 - t * 0.010)) + Vector((0, -0.20 + math.sin(t) * (0.10 - t * 0.010), 0)) for t in np.linspace(0.5, 7.5, 26)]
        for o in (-0.04, 0.04):
            m.tube("ashlar", [p + side * o for p in spiral], [0.030 - i2 * 0.0006 for i2 in range(26)], sides=7, steps=1)
    m.box("ashlar", (0, -0.055, 0), (1.12, 0.11, 1.12), bevel=0.02, segments=3)
    m.save(0.25, False)


# --- Wood ----------------------------------------------------------------------

def plank_displace(seed, amount):
    def move(co, n):
        return n * float(noise(np.array([co.x]), np.array([co.y]), np.array([co.z]), 6.0, seed)[0]) * amount
    return move


def barrel():
    for name, metal in (("barrel", False), ("drum", True)):
        m = Model(name)
        if not metal:
            staves = 18
            for k in range(staves):
                a0, a1 = math.tau * (k + 0.03) / staves, math.tau * (k + 0.97) / staves
                rings = []
                lift = 0.004 * math.sin(k * 5.1)
                for y in np.linspace(0.0, 1.0, 9):
                    r = 0.292 + 0.066 * math.sin(math.pi * (0.06 + 0.88 * y)) + lift
                    rings.append([(math.sin(a) * q, y * 0.98, math.cos(a) * q) for q, a in ((r, a0), (r * 1.004, (a0 + a1) / 2), (r, a1), (r - 0.026, a1), (r - 0.026, a0))])
                m.loft("wood", rings, smooth=30, bevel=0.004)
            for y in (0.045, 0.935):
                m.rod("wood", (0, y - 0.012, 0), (0, y + 0.012, 0), 0.285, sides=36)
            for i in range(5):
                m.box("wood", (-0.21 + i * 0.105, 0.951, 0), (0.098, 0.014, 2 * math.sqrt(max(0.01, 0.272 ** 2 - (-0.21 + i * 0.105) ** 2)) - 0.03), bevel=0.004)
            for y in (0.07, 0.27, 0.71, 0.91):
                r = 0.292 + 0.066 * math.sin(math.pi * (0.06 + 0.88 * y / 0.98)) + 0.008
                m.lathe("iron", [(r - 0.012, y - 0.026), (r, y - 0.026), (r, y + 0.026), (r - 0.012, y + 0.026)], sides=54, smooth=28)
                m.rod("iron", (0, y, r - 0.004), (0, y, r + 0.008), 0.010, sides=10, bevel=0.003)
            m.rod("timber", (0, 0.49, 0.345), (0, 0.49, 0.378), 0.028, 0.024, sides=16, bevel=0.004)
        else:
            profile = [(0.0, 0.016), (0.262, 0.016), (0.268, 0.0), (0.290, 0.0), (0.293, 0.02), (0.284, 0.035)]
            for y in [0.05, 0.28, 0.305, 0.32, 0.335, 0.36, 0.40, 0.46, 0.53, 0.58, 0.605, 0.62, 0.635, 0.66, 0.72, 0.78, 0.90]:
                r = 0.284 + 0.012 * math.exp(-((y - 0.32) / 0.014) ** 2) + 0.012 * math.exp(-((y - 0.62) / 0.014) ** 2)
                profile.append((r, y))
            profile += [(0.284, 0.905), (0.293, 0.92), (0.290, 0.94), (0.268, 0.94), (0.262, 0.922), (0.0, 0.922)]

            def dent(a, y):
                return 1.0 - 0.055 * math.exp(-(((a - 1.0) / 0.42) ** 2 + ((y - 0.44) / 0.12) ** 2)) - 0.035 * math.exp(-(((a - 4.4) / 0.35) ** 2 + ((y - 0.75) / 0.10) ** 2))
            m.lathe("flaked", profile, sides=56, wobble=dent, smooth=42)
            m.rod("iron", (0.15, 0.918, 0.05), (0.15, 0.944, 0.05), 0.030, sides=8, bevel=0.004)
            m.rod("iron", (-0.16, 0.918, -0.05), (-0.16, 0.936, -0.05), 0.018, sides=8, bevel=0.003)
        m.save(0.25)


def crate():
    m = Model("crate")
    rnd = random.Random(3)
    s = 0.5
    m.box("timber", (0, 0.5, 0), (0.88, 0.88, 0.88), bevel=0.002)
    for face in range(6):
        turn = (at(ry=face * 90) if face < 4 else at(rx=90 if face == 4 else -90))
        base = Matrix.Translation((0, 0.5, 0)) @ turn
        for i in range(5):
            w = 0.172
            y = -0.37 + i * 0.185
            m.box("wood", (0, 0, 0), (0.94 + rnd.uniform(-0.01, 0.004), w, 0.026), base @ at(rnd.uniform(-0.003, 0.003), y, s - 0.052 + rnd.uniform(-0.004, 0.004), rz=rnd.uniform(-0.5, 0.5)), bevel=0.005, segments=2)
        for x in (-0.43, 0.43):
            m.box("wood", (x, 0, s - 0.022), (0.115, 0.998, 0.036), base, bevel=0.006)
        for y in (-0.43, 0.43):
            m.box("wood", (0, y, s - 0.020), (0.74, 0.115, 0.034), base, bevel=0.006)
        if face < 4:
            m.box("wood", (0, 0, 0), (1.02, 0.105, 0.026), base @ at(0, 0, s - 0.022, rz=45), bevel=0.005)
        for x in (-0.43, 0.43):
            for y in (-0.43, -0.40, 0.40, 0.43):
                m.rod("iron", (x + (0.02 if abs(y) > 0.41 else -0.02), y, s - 0.006), (x + (0.02 if abs(y) > 0.41 else -0.02), y, s - 0.001), 0.0085, sides=8, m=base)
    m.save(0.2)


def carton():
    m = Model("carton")
    rnd = random.Random(5)

    def crush(co, n):
        e = (abs(co.x) / 0.35) ** 6 * (abs(co.z) / 0.30) ** 6
        f = noise(np.array([co.x]), np.array([co.y]), np.array([co.z]), 4.0, 6)[0]
        return n * float(f * 0.012) + Vector((0, -0.05 * e * (co.y > 0.4), 0))
    verts, faces = box((0, 0.29, 0), (0.70, 0.58, 0.60))
    m.add("cardboard", verts, faces, bevel=0.010, segments=2, subsurf=0, displace=None)
    grid = []
    for side in range(4):
        rows = []
        for i in range(9):
            for j in range(7):
                u, v = i / 8 - 0.5, j / 6
                rows.append(Vector((u * (0.69 if side % 2 == 0 else 0.59), 0.01 + v * 0.565, (0.302 if side % 2 == 0 else 0.352) + 0.014 * math.sin(math.pi * v) * math.cos(math.pi * u) * rnd.uniform(0.4, 1.4))))
        f = [(i * 7 + j, (i + 1) * 7 + j, (i + 1) * 7 + j + 1, i * 7 + j + 1) for i in range(8) for j in range(6)]
        m.add("cardboard", rows, f, at(ry=side * 90), smooth=60)
    # Flaps that no longer close, tape, a label.
    for s in (-1, 1):
        m.box("cardboard", (0, 0, s * 0.145), (0.695, 0.007, 0.29), at(0, 0.588, 0, rx=s * -3.5), bevel=0.002)
    m.box("rope", (0, 0.5945, 0), (0.70, 0.002, 0.062), bevel=0)
    m.box("rope", (0.3535, 0.53, 0), (0.002, 0.13, 0.062), bevel=0)
    m.box("paint_white", (-0.12, 0.33, 0.319), (0.24, 0.15, 0.003), at(rz=2), bevel=0)
    m.save(0.2)


def turned(m, material, base, height, r, sides=20):
    """Turned wooden leg."""
    x, _, z = base
    profile = [(0.7, 0), (1.0, 0.015), (1.0, 0.05), (0.62, 0.075), (0.55, 0.12), (0.78, 0.30), (0.95, 0.50), (0.74, 0.62), (0.55, 0.66), (0.98, 0.69), (0.98, 0.72), (0.62, 0.745)]
    m.lathe(material, [(p * r, h * height) for p, h in profile], at(x, 0, z), sides)
    m.box(material, (x, height * 0.87, z), (r * 1.9, height * 0.26, r * 1.9), bevel=0.004)


def chair():
    m = Model("chair")
    for x in (-0.20, 0.20):
        turned(m, "wood", (x, 0, 0.19), 0.45, 0.026)
        m.tube("wood", [(x, 0, -0.235), (x * 0.98, 0.24, -0.205), (x * 0.97, 0.46, -0.20), (x * 0.98, 0.76, -0.235), (x * 1.02, 1.04, -0.300)], [0.019, 0.022, 0.024, 0.020, 0.016], sides=12, steps=6)
        m.lathe("wood", [(0.0, 0.05), (0.014, 0.044), (0.021, 0.026), (0.014, 0.008), (0.011, 0)], at(x * 1.02, 1.035, -0.300), 16)
        m.rod("wood", (x, 0.17, -0.21), (x, 0.17, 0.19), 0.011, sides=10)
    m.rod("wood", (-0.2, 0.21, 0.0), (0.2, 0.21, 0.0), 0.011, sides=10)
    m.rod("wood", (-0.2, 0.13, 0.19), (0.2, 0.13, 0.19), 0.012, sides=10)
    seat = [(-0.235, 0.215), (0.235, 0.215), (0.205, -0.215), (-0.205, -0.215)]
    m.loft("wood", [[(x * k, y, z * k) for x, z in rounded(seat, 0.05, 6)] for y, k in ((0.435, 0.96), (0.445, 1.0), (0.468, 1.0), (0.478, 0.975))], smooth=35)
    m.loft("leather", [[(x * k, y, z * k) for x, z in rounded(seat, 0.05, 6)] for y, k in ((0.476, 0.90), (0.492, 0.905), (0.508, 0.84), (0.516, 0.66), (0.519, 0.36), (0.520, 0.05))], smooth=60)
    # Crest rail, shaped slats.
    for y, h, z in ((0.985, 0.095, -0.287), (0.66, 0.042, -0.219)):
        rings = []
        for i in range(15):
            u = i / 14 * 2 - 1
            rise = 0.030 * math.cos(u * math.pi / 2) if y > 0.9 else 0
            rings.append([(u * 0.200, y + dy * h * 0.5 + (rise if dy > 0 else 0), z - 0.024 * (1 - u * u) + dz) for dy, dz in ((-1, -0.009), (1, -0.009), (1, 0.009), (-1, 0.009))])
        m.loft("wood", rings, smooth=30, bevel=0.003)
    for i in range(5):
        x = (i - 2) * 0.066
        m.tube("wood", [(x, 0.675, -0.236), (x, 0.80, -0.268), (x, 0.965, -0.306)], [0.010, 0.013, 0.009], sides=10, steps=5)
    m.save(0.2)


def tables():
    m = Model("table_round")
    m.lathe("wood", [(0.02, 0.10), (0.050, 0.11), (0.062, 0.16), (0.092, 0.22), (0.104, 0.28), (0.080, 0.35), (0.048, 0.39), (0.044, 0.44), (0.068, 0.47), (0.068, 0.49), (0.046, 0.52), (0.050, 0.62), (0.11, 0.69), (0.13, 0.715)], sides=28)
    for i in range(4):
        a = math.tau * i / 4 + 0.4
        way = Vector((math.sin(a), 0, math.cos(a)))
        m.tube("wood", [way * 0.05 + Vector((0, 0.24, 0)), way * 0.18 + Vector((0, 0.21, 0)), way * 0.31 + Vector((0, 0.07, 0)), way * 0.42 + Vector((0, 0.035, 0)), way * 0.45 + Vector((0, 0.055, 0))], [0.040, 0.036, 0.027, 0.030, 0.018], sides=12, steps=5)
    m.lathe("wood", [(0.0, 0.715), (0.74, 0.715), (0.775, 0.722), (0.79, 0.735), (0.785, 0.752), (0.768, 0.760), (0.0, 0.760)], sides=56, smooth=28)
    m.save(0.35)
    # Cloth: hangs in folds, one corner dragged down.
    m = Model("table_cloth")
    n = 78
    rings = []
    for t, y in ((0.0, 0.774), (0.45, 0.774), (0.80, 0.773), (0.95, 0.770), (1.0, 0.758)):
        rings.append([(math.sin(math.tau * k / n) * 0.79 * t if t else 0.0, y, math.cos(math.tau * k / n) * 0.79 * t if t else 0.0) for k in range(n)])
    for i in range(1, 7):
        t = i / 6
        ring = []
        for k in range(n):
            a = math.tau * k / n
            drop = 0.30 + 0.10 * abs(math.sin(a * 2)) + 0.12 * math.exp(-((a - 1.2) / 0.5) ** 2)
            fold = math.sin(a * 13 + 0.7 * math.sin(a * 3)) * 0.034 * t ** 0.8 + math.sin(a * 5) * 0.012 * t
            r = 0.795 + 0.035 * t + fold
            ring.append((math.sin(a) * r, 0.758 - drop * t, math.cos(a) * r))
        rings.append(ring)
    m.loft("cloth", rings, caps=False, smooth=70)
    m.save(0.2, False)
    m = Model("table_long")
    m.box("wood", (0, 0.755, 0), (2.0, 0.045, 1.0), bevel=0.012, segments=3)
    m.box("wood", (0, 0.68, 0.42), (1.74, 0.10, 0.03), bevel=0.004)
    m.box("wood", (0, 0.68, -0.42), (1.74, 0.10, 0.03), bevel=0.004)
    for s in (-1, 1):
        m.box("wood", (s * 0.90, 0.68, 0), (0.03, 0.10, 0.82), bevel=0.004)
        for z in (-0.41, 0.41):
            turned(m, "wood", (s * 0.89, 0, z), 0.73, 0.048, 24)
    for x in (-0.45, 0.45):
        m.box("wood", (x, 0.68, 0.437), (0.46, 0.078, 0.014), bevel=0.004)
        m.lathe("brass", [(0.006, 0), (0.006, 0.010), (0.015, 0.018), (0.013, 0.028), (0, 0.032)], at(x, 0.68, 0.443, rx=90), 14)
    m.save(0.3)


def bench():
    m = Model("bench")
    for i in range(4):
        m.box("wood", (0, 0, 0), (2.0, 0.028, 0.095), at(0, 0.455 + (0.008 if i in (0, 3) else 0), 0.20 - i * 0.112), bevel=0.007)
    for i in range(3):
        m.box("wood", (0, 0, 0), (2.0, 0.095, 0.026), at(0, 0.60 + i * 0.125, -0.225 - i * 0.030, rx=-13), bevel=0.007)
    for x in (-0.84, 0.84):
        # Cast iron ends with scrolls.
        m.tube("iron", [(x, 0.0, 0.27), (x, 0.10, 0.225), (x, 0.28, 0.235), (x, 0.43, 0.215), (x, 0.435, -0.03), (x, 0.43, -0.17), (x, 0.60, -0.245), (x, 0.90, -0.315)], [0.026, 0.018, 0.019, 0.022, 0.018, 0.020, 0.018, 0.013], sides=10, steps=6, flat=1.3)
        m.tube("iron", [(x, 0.43, -0.12), (x, 0.24, -0.15), (x, 0.09, -0.24), (x, 0.0, -0.31)], [0.020, 0.017, 0.018, 0.026], sides=10, steps=6, flat=1.3)
        m.tube("iron", [(x, 0.44, 0.21), (x, 0.62, 0.225), (x, 0.665, 0.12), (x, 0.655, -0.08), (x, 0.63, -0.25)], [0.015, 0.014, 0.018, 0.016, 0.012], sides=10, steps=6, flat=1.7)
        m.tube("iron", [(x, 0.22 + math.sin(t) * (0.085 - t * 0.009), 0.04 + math.cos(t) * (0.085 - t * 0.009)) for t in np.linspace(0, 8, 30)], 0.009, sides=7, steps=1)
        for z in (0.27, -0.31):
            m.rod("iron", (x, 0, z), (x, 0.018, z), 0.038, sides=16, bevel=0.005)
        for i in range(4):
            m.lathe("iron", [(0.013, 0), (0.010, 0.006), (0, 0.008)], at(x, 0.469, 0.20 - i * 0.112), 10)
    m.save(0.25)


def pew():
    m = Model("pew")
    for i in range(2):
        x = i * 0.9 - 0.7
        end = rounded([(-0.02, 0.0), (0.62, 0.0), (0.60, 0.10), (0.52, 0.42), (0.40, 0.56), (0.18, 0.60), (0.10, 0.92), (0.07, 1.12), (-0.02, 1.14)], 0.06, 6)
        for z in (-1.10, 1.10):
            m.slab("panel", [(q, y) for q, y in end], z - 0.032, z + 0.032, Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(math.radians(90), 4, "Y"), bevel=0.010, segments=3)
            m.lathe("panel", [(0.0, 0.13), (0.022, 0.12), (0.040, 0.085), (0.024, 0.045), (0.030, 0.02), (0.034, 0)], at(x + 0.025, 1.12, z), 16)
        m.box("panel", (0, 0, 0), (0.035, 0.62, 2.14), at(x + 0.045, 0.80, 0, rz=7), bevel=0.005)
        for k in range(5):
            m.box("panel", (0, 0, 0), (0.014, 0.44, 0.34), at(x + 0.070, 0.79, -0.84 + k * 0.42, rz=7), bevel=0.012, segments=3)
        m.box("panel", (x + 0.02, 1.115, 0), (0.075, 0.045, 2.16), bevel=0.014, segments=3)
        m.box("panel", (x + 0.29, 0.455, 0), (0.42, 0.042, 2.14), bevel=0.012, segments=3)
        m.box("panel", (x + 0.27, 0.22, 0), (0.030, 0.42, 2.10), bevel=0.004)
        m.box("panel", (x - 0.09, 0.86, 0), (0.15, 0.022, 2.10), bevel=0.005)
        m.box("leather", (x + 0.30, 0.49, 0.2), (0.34, 0.035, 1.30), bevel=0.016, segments=3)
    m.save(0.3)


def coffin():
    m = Model("coffin")
    plan = [(-1.08, 0.24), (-0.56, 0.385), (1.08, 0.215), (1.08, -0.215), (-0.56, -0.385), (-1.08, -0.24)]

    def ring(k, y):
        return [(x * (1 + (k - 1) * 0.4), y, z * k) for x, z in plan]
    m.loft("ashlar", [ring(1.30, 0.0), ring(1.30, 0.13)], bevel=0.014, segments=3, smooth=30)
    m.loft("panel", [ring(0.90, 0.14), ring(0.95, 0.42), ring(1.0, 0.70), ring(0.90, 0.70), ring(0.82, 0.24)], bevel=0.006, smooth=30)
    m.loft("cloth", [[(p[0] * (0.99 + 0.012 * math.sin(i * 2.1)), y, p[2]) for i, p in enumerate(ring(k, y))] for k, y in ((0.93, 0.715), (0.88, 0.725), (0.80, 0.52))], smooth=60)
    for y, k in ((0.20, 0.925), (0.66, 1.01)):
        m.tube("panel", [Vector(p) for p in ring(k, y)] + [Vector(ring(k, y)[0])], 0.016, sides=8, steps=1, smooth=40)
    lid = at(0.13, 0.735, 0.20, ry=9, rx=9)
    m.loft("panel", [ring(1.04, 0.0), ring(1.05, 0.035), ring(0.90, 0.075), ring(0.55, 0.105)], lid, bevel=0.007, segments=3, smooth=28)
    m.slab("brass", rounded([(-0.50, -0.022), (0.40, -0.022), (0.40, 0.022), (-0.50, 0.022)], 0.02), -0.008, 0.008, lid @ at(-0.1, 0.112, 0, ry=90, rz=90), bevel=0.004)
    m.slab("brass", rounded([(-0.17, -0.022), (0.17, -0.022), (0.17, 0.022), (-0.17, 0.022)], 0.02), -0.008, 0.008, lid @ at(-0.30, 0.112, 0, rz=90), bevel=0.004)
    for x in (-0.62, 0.0, 0.62):
        z = 0.385 - (x + 0.56) * 0.104 if x > -0.56 else 0.37
        m.tube("brass", [(x - 0.10, 0.47, z - 0.02), (x - 0.10, 0.42, z + 0.040), (x, 0.405, z + 0.050), (x + 0.10, 0.42, z + 0.040), (x + 0.10, 0.47, z - 0.02)], 0.011, sides=9, steps=5)
        for s in (-0.10, 0.10):
            m.lathe("brass", [(0.028, 0), (0.024, 0.010), (0.010, 0.016), (0, 0.018)], at(x + s, 0.47, z - 0.025 - s * 0.1, rx=90), 14)
    m.save(0.3)


def boards():
    m = Model("barricade")
    rnd = random.Random(9)
    for i in range(5):
        y = 0.30 + i * 0.36
        lean = rnd.uniform(-9, 9)
        n = 15
        rings = []
        long = rnd.uniform(2.5, 2.95)
        for k in range(n):
            u = k / (n - 1)
            x = (u - 0.5) * long
            j0, j1 = (rnd.uniform(-0.05, 0.05), rnd.uniform(-0.05, 0.05)) if k in (0, n - 1) else (rnd.uniform(-0.004, 0.004), rnd.uniform(-0.004, 0.004))
            bow = 0.02 * math.sin(u * math.pi) * rnd.uniform(0.8, 1.2)
            rings.append([(x + j0, -0.125 + j0 * 0.1, bow - 0.014), (x + j0 * 0.3, 0.0, bow - 0.016), (x + j1, 0.125 + j1 * 0.1, bow - 0.014), (x + j1, 0.125, bow + 0.014), (x + j0 * 0.3, 0.0, bow + 0.016), (x + j0, -0.125, bow + 0.014)])
        m.loft("wood", rings, at(rnd.uniform(-0.1, 0.1), y, 0.12 + (i % 2) * 0.034, rz=lean), smooth=35, bevel=0.003)
        for x in (-1.0, 0.92):
            for dy in (-0.05, 0.05):
                m.rod("iron", (0, 0, 0.0), (0, 0, 0.012), 0.012, sides=8, m=at(x, y + dy + math.tan(math.radians(lean)) * x, 0.135 + (i % 2) * 0.034))
    for x, lean in ((-1.0, 3), (0.92, -4)):
        m.box("timber", (0, 0.97, 0), (0.15, 1.94, 0.13), at(x, 0, 0.03, rz=lean), bevel=0.012)
        m.box("timber", (0, 0, 0), (0.11, 1.35, 0.11), at(x, 0.52, -0.42, rx=42), bevel=0.012)
        m.box("timber", (0, 0.05, -0.45), (0.14, 0.10, 1.10), at(x), bevel=0.012)
    # Barbed wire looped along the top.
    wire = [(-1.30 + t * 0.0125, 1.98 + math.sin(t * 0.42) * 0.15, 0.02 + math.cos(t * 0.42) * 0.15) for t in range(208)]
    m.tube("iron", wire, 0.0052, sides=5, steps=1)
    for t in range(4, 204, 7):
        p = Vector(wire[t])
        a = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))).normalized() * 0.036
        m.rod("iron", p - a, p + a, 0.0028, sides=4)
    m.save(0.25)


def hay():
    m = Model("hay")
    rnd = random.Random(4)

    def body(X, Y, Z):
        q = np.maximum(np.maximum(np.abs(X) / 0.60, np.abs(Y - 0.37) / 0.355), np.abs(Z) / 0.385)
        d = (q - 1.0) * 0.36
        pinch = 0.024 * (np.exp(-((np.abs(X) - 0.26) / 0.05) ** 2))
        return d + pinch + noise(X, Y, Z, 9, 1) * 0.026 + noise(X, Y, Z, 26, 2) * 0.014
    m.field("straw", body, (-0.7, -0.02, -0.5), (0.7, 0.8, 0.5), 0.024, triangles=5000)
    for x in (-0.26, 0.26):
        m.tube("timber", [(x, 0.37 + 0.349 * s1, 0.379 * s2) for s1, s2 in ((1, 0), (1, 0.92), (0.92, 1), (-0.92, 1), (-1, 0.92), (-1, -0.92), (-0.92, -1), (0.92, -1), (1, -0.92), (1, 0))], 0.0075, sides=6, steps=2)
    for _ in range(260):
        f = rnd.randrange(5)
        u, v = rnd.uniform(-0.58, 0.58), rnd.uniform(0.03, 0.70)
        z = rnd.uniform(-0.36, 0.36)
        p, n = [((u, v, 0.375), (0, 0, 1)), ((u, v, -0.375), (0, 0, -1)), ((0.585, v, z), (1, 0, 0)), ((-0.585, v, z), (-1, 0, 0)), ((u, 0.72, z), (0, 1, 0))][f]
        way = (Vector(n) * rnd.uniform(0.2, 0.9) + Vector((rnd.uniform(-1, 1), rnd.uniform(-0.8, 0.5), rnd.uniform(-1, 1)))).normalized() * rnd.uniform(0.05, 0.13)
        m.rod("straw", p, Vector(p) + way, 0.0032, 0.0014, sides=3)
    m.save(0.2)


# --- Cloth, sacks, flesh -----------------------------------------------------------

def sandbag():
    for name, seed in (("sandbag", 2), ("trashbag", 8)):
        m = Model(name)
        plastic = name == "trashbag"

        def body(X, Y, Z):
            if plastic:
                r = np.interp(Y, [0.0, 0.05, 0.22, 0.40, 0.50, 0.545, 0.58, 0.66], [0.22, 0.29, 0.315, 0.20, 0.070, 0.036, 0.055, 0.095])
                a = np.arctan2(X, Z)
                pleat = np.sin(a * 11 + noise(X, Y, Z, 5, 3) * 2.5) * np.interp(Y, [0.0, 0.25, 0.5, 0.6], [0.004, 0.012, 0.014, 0.022])
                crease = (1 - np.abs(noise(X, Y, Z, 8.5, seed)) * 3).clip(0, 1) * 0.016 + (1 - np.abs(noise(X, Y, Z, 15, seed + 1)) * 3).clip(0, 1) * 0.009
                return np.maximum(np.sqrt(X * X + Z * Z) - r - pleat - crease, np.maximum(-Y, Y - 0.64)) * 0.75
            x, z = np.abs(X) / 0.335, np.abs(Z) / 0.215
            q = (x ** 3.4 + z ** 3.0) ** (1 / 3.2)
            puff = 0.095 * np.clip(1 - q ** 2.6, 0, 1) ** 0.42
            sag = 0.020 * noise(X, Y * 0, Z, 5, seed)
            seam = np.where(np.abs(X) > 0.27, 0.010 * np.sin(Z * 85), 0)
            return np.maximum(np.abs(Y - 0.10 - sag * 0.5) - puff - 0.006 - seam * 0.6, (q - 1.0) * 0.2) * 0.62 + noise(X, Y, Z, 17, seed) * 0.0035
        if plastic:
            m.field("oilskin", body, (-0.4, 0.0, -0.4), (0.4, 0.66, 0.4), 0.0135, triangles=3600)
            m.tube("rope", [(math.cos(a) * 0.045, 0.545, math.sin(a) * 0.045) for a in np.linspace(0, math.tau, 13)], 0.009, sides=6, steps=1)
        else:
            m.field("cloth", body, (-0.36, 0.0, -0.24), (0.36, 0.21, 0.24), 0.0115, triangles=1500)
            for s in (-1, 1):
                m.tube("rope", [(s * 0.292 + 0.006 * (i % 2), 0.108 + 0.018 * (i % 2), -0.17 + i * 0.0243) for i in range(15)], 0.0042, sides=5, steps=1)
        m.save(0.15)


def carcass():
    m = Model("carcass")

    def body(X, Y, Z):
        # Hung by the hind leg; ribs open toward +Z.
        d = d_path(X, Y, Z, [(0, 1.92, -0.05), (0.02, 1.66, -0.02), (0.0, 1.38, 0.0), (0.0, 0.95, -0.02), (0.0, 0.55, 0.0), (0.0, 0.32, 0.05)], [0.052, 0.115, 0.215, 0.235, 0.215, 0.11], 6)
        d = blend(d, d_path(X, Y, Z, [(0.05, 1.52, 0.02), (0.22, 1.63, 0.08), (0.30, 1.86, 0.08)], [0.13, 0.085, 0.040], 4), 0.07)
        for s in (-1, 1):
            d = blend(d, d_path(X, Y, Z, [(s * 0.17, 0.55, 0.05), (s * 0.24, 0.32, 0.13), (s * 0.21, 0.08, 0.17)], [0.095, 0.060, 0.030], 4), 0.05)
        d = blend(d, d_path(X, Y, Z, [(0, 0.36, 0.05), (0.0, 0.16, 0.10), (0.01, 0.06, 0.12)], [0.095, 0.075, 0.062], 3), 0.05)
        hollow = d_ellipsoid(X, Y, Z, (0.0, 0.92, 0.17), (0.125, 0.42, 0.205))
        d = np.maximum(d, -hollow)
        ribs = np.sin(Y * 74) * 0.010 * np.interp(Y, [0.5, 0.62, 1.15, 1.3], [0, 1, 1, 0]) * (Z > -0.12)
        strand = np.sin(X * 55 + noise(X, Y, Z, 6, 4) * 4) * 0.004
        return (d - ribs + strand + noise(X, Y, Z, 11, 1) * 0.014) * 0.8
    m.field("meat", body, (-0.36, 0.0, -0.32), (0.40, 1.98, 0.34), 0.0165, triangles=11000)
    for i in range(8):
        y = 0.60 + i * 0.085
        for s in (-1, 1):
            m.tube("bone", [(s * 0.02, y + 0.02, -0.11), (s * 0.125, y, -0.03), (s * 0.150, y - 0.03, 0.11), (s * 0.125, y - 0.05, 0.195)], [0.013, 0.014, 0.013, 0.009], sides=8, steps=4)
    m.tube("bone", [(0, 0.50 + i * 0.07, -0.105 + 0.008 * (i % 2)) for i in range(12)], [0.020, 0.030] * 6, sides=9, steps=2)
    m.tube("iron", [(0.0, 2.30, -0.02), (0.0, 2.05, -0.02), (0.055, 1.90, -0.03), (0.0, 1.80, -0.05), (-0.055, 1.87, -0.06)], [0.012, 0.012, 0.012, 0.011, 0.004], sides=9, steps=7)
    m.save(0.3, False)


def egg():
    m = Model("egg")

    def body(X, Y, Z):
        a = np.arctan2(X, Z)
        r = np.interp(Y, [0.0, 0.06, 0.25, 0.55, 0.80, 0.93, 1.0], [0.40, 0.37, 0.345, 0.32, 0.215, 0.125, 0.10])
        vein = (1 - np.abs(np.sin(a * 5 + noise(X, Y, Z, 3.2, 3) * 3.0 + Y * 2)) * 4.5).clip(0, 1) * 0.020
        lip = 0.030 * np.cos(a * 4) * np.interp(Y, [0.75, 1.0], [0, 1])
        shell = np.maximum(np.sqrt(X * X + Z * Z) - r - vein, np.maximum(-Y, Y - 0.97 - lip)) * 0.8
        shell = np.maximum(shell, -(np.sqrt(X * X + Z * Z) - np.interp(Y, [0.7, 0.8, 1.0], [0.0, 0.05, 0.085])) * 0.9)
        for i in range(7):
            t = i * 0.9
            shell = blend(shell, d_path(X, Y, Z, [(math.sin(t) * 0.30, 0.16, math.cos(t) * 0.30), (math.sin(t + 0.15) * 0.44, 0.03, math.cos(t + 0.15) * 0.44), (math.sin(t + 0.3) * 0.60, -0.02, math.cos(t + 0.3) * 0.60)], [0.045, 0.036, 0.012], 4), 0.05)
        return shell + noise(X, Y, Z, 13, 5) * 0.008
    m.field("flesh", body, (-0.66, 0.0, -0.66), (0.66, 1.04, 0.66), 0.021, triangles=7000)
    m.save(0.25)


# --- Plants ------------------------------------------------------------------------

def tree():
    for name, seed in (("tree_a", 5), ("tree_b", 21)):
        m = Model(name)
        rnd = random.Random(seed)

        def grow(p, way, r, long, depth):
            pts, radii = [p], [r]
            n = 4 if depth < 3 else 3
            for i in range(n):
                bend = Vector((rnd.uniform(-1, 1), rnd.uniform(-0.45, 0.75), rnd.uniform(-1, 1))) * (0.20 + 0.11 * depth)
                way = (way + bend).normalized()
                p = p + way * long / n
                pts.append(p)
                radii.append(r * (1 - 0.40 * (i + 1) / n) if depth < 4 else r * (1 - 0.8 * (i + 1) / n))
            sides = (18, 11, 7, 5, 4)[depth]
            m.tube("bark", pts, radii, sides=sides, steps=(8, 5, 3, 1, 1)[depth], wobble=(0.16, 0.14, 0.10, 0, 0)[depth], seed=rnd.random())
            if depth < 4:
                for k in range((4, 3, 3, 2)[depth]):
                    t = 1.0 if k == 0 else rnd.uniform(0.45, 0.95)
                    i = min(n - 1, int(t * n))
                    q = pts[i].lerp(pts[i + 1], t * n - i) if t < 1 else pts[-1]
                    side = Vector((rnd.uniform(-1, 1), rnd.uniform(-0.05, 0.7), rnd.uniform(-1, 1))).normalized()
                    grow(q, (way * (0.75 if k == 0 else 0.35) + side * (0.45 if k == 0 else 0.9)).normalized(), radii[min(n, i + 1)] * (0.92 if k == 0 else 0.62), long * rnd.uniform(0.60, 0.80), depth + 1)
        # Unit height; the set scales it.
        grow(Vector((0, -0.01, 0)), Vector((rnd.uniform(-0.1, 0.1), 1, 0)), 0.042, 0.36, 0)
        for i in range(7):
            a = math.tau * i / 7 + rnd.uniform(-0.3, 0.3)
            w = Vector((math.sin(a), 0, math.cos(a)))
            m.tube("bark", [Vector((0, 0.085, 0)) + w * 0.018, w * 0.055 + Vector((0, 0.026, 0)), w * 0.105 + Vector((0, 0.006, 0)), w * rnd.uniform(0.15, 0.21) + Vector((0, -0.01, 0))], [0.026, 0.021, 0.013, 0.004], sides=8, steps=4, wobble=0.15)
        m.save(0.05)


def leaf_blade(m, material, points, wide, m2=None, cup=0.25, wave=0.0, lobes=0):
    """Leaf along a curve: V section, pointed, both faces."""
    path, _ = curve(points, 0.01, 5)
    rings = []
    n = len(path)
    for i, p in enumerate(path):
        t = i / (n - 1)
        along = (path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized()
        side = along.cross(Vector((0, 1, 0)))
        side = side.normalized() if side.length > 0.05 else Vector((1, 0, 0))
        up = side.cross(along)
        w = wide * math.sin(math.pi * min(1.0, 0.10 + t * 0.90)) ** 0.75 * (1 + (0.30 * math.sin(t * lobes * math.tau) if lobes else 0))
        k = math.sin(t * 17) * wave
        rings.append([p - side * w + up * (w * cup + k), p - side * w * 0.5 + up * w * cup * 0.38, p - up * 0.004, p + side * w * 0.5 + up * w * cup * 0.38, p + side * w + up * (w * cup - k), p + side * w * 0.5 + up * (w * cup * 0.38 - 0.009), p - up * 0.018, p - side * w * 0.5 + up * (w * cup * 0.38 - 0.009)])
    m.loft(material, rings, m2, smooth=60)


def plants():
    m = Model("bloom")
    rnd = random.Random(6)
    for i in range(11):
        a = i * 2.4 + rnd.uniform(-0.2, 0.2)
        w = Vector((math.sin(a), 0, math.cos(a)))
        h, out = rnd.uniform(0.95, 1.65), rnd.uniform(0.85, 1.30)
        leaf_blade(m, "leaf", [w * 0.05, w * 0.22 + Vector((0, h * 0.62, 0)), w * out * 0.62 + Vector((0, h, 0)), w * out + Vector((0, h * 0.62, 0)), w * out * 1.14 + Vector((0, h * 0.25, 0))], rnd.uniform(0.10, 0.155), cup=0.35, wave=0.012)
    m.tube("weed", [(0, 0, 0), (0.10, 0.7, 0.03), (0.14, 1.5, 0.06), (0.03, 2.25, 0.12), (0, 2.62, 0.20)], [0.080, 0.062, 0.050, 0.046, 0.075], sides=12, steps=8, wobble=0.08)
    for i in range(16):
        t = 0.12 + i * 0.05
        p = Vector((0.12 * math.sin(t * 3.1), t * 2.55, 0.10 * t))
        a = i * 2.4
        m.rod("weed", p, p + Vector((math.sin(a) * 0.115, 0.045, math.cos(a) * 0.115)), 0.014, 0.001, sides=5)
    face = at(0, 2.72, 0.28, rx=-12)
    # Three whorls of fleshy petals around a toothed throat.
    for row, (count, long, wide, lift) in enumerate(((6, 0.60, 0.165, 0.10), (6, 0.46, 0.140, 0.24), (5, 0.30, 0.105, 0.33))):
        for i in range(count):
            a = math.tau * (i + row * 0.5) / count + rnd.uniform(-0.08, 0.08)
            w = Vector((math.sin(a), math.cos(a), 0))
            tip = long * rnd.uniform(0.9, 1.08)
            pts = [w * 0.05, w * tip * 0.45 + Vector((0, 0, lift * 0.75)), w * tip * 0.86 + Vector((0, 0, lift)), w * tip * 1.02 + Vector((0, 0, lift * 0.55))]
            path, _ = curve(pts, 0.01, 5)
            rings = []
            side = Vector((math.cos(a), -math.sin(a), 0))
            for j, p in enumerate(path):
                t = j / (len(path) - 1)
                q = wide * (math.sin(math.pi * min(1, 0.14 + t * 0.86)) ** 0.6)
                ruffle = 0.018 * math.sin(t * 21 + i) * t
                f = Vector((0, 0, 1))
                rings.append([p - side * q + f * (q * 0.30 + ruffle), p - side * q * 0.5 + f * q * 0.06, p + f * -0.012, p + side * q * 0.5 + f * q * 0.06, p + side * q + f * (q * 0.30 - ruffle), p + side * q * 0.5 - f * 0.018, p - f * 0.036, p - side * q * 0.5 - f * 0.018])
            m.loft("petal", rings, face, smooth=60)
    m.lathe("meat", [(0.03, -0.10), (0.12, -0.06), (0.155, 0.05), (0.165, 0.14), (0.145, 0.19), (0.110, 0.17), (0.085, 0.06), (0.0, 0.02)], face @ at(rx=90), 26, smooth=80, wobble=lambda a, y: 1 + 0.05 * math.sin(a * 9))
    for row in range(2):
        for i in range(13):
            a = math.tau * (i + row * 0.5) / 13
            r = 0.142 - row * 0.030
            z = 0.185 - row * 0.05
            m.rod("bone", (math.sin(a) * r, math.cos(a) * r, z), (math.sin(a) * (r - 0.065), math.cos(a) * (r - 0.065), z + 0.035), 0.0115, 0.0008, sides=6, m=face)
    m.tube("petal", [(0, 0, 0.04), (0.01, -0.03, 0.20), (-0.02, -0.12, 0.36), (0.03, -0.24, 0.40), (0.02, -0.31, 0.34)], [0.032, 0.030, 0.026, 0.020, 0.007], sides=9, steps=6, m=face)
    m.save(0.35)

    m = Model("roots")
    rnd = random.Random(12)
    for i in range(7):
        x = -1.9 + i * 0.62 + rnd.uniform(-0.15, 0.15)
        pts = [Vector((x + rnd.uniform(-0.2, 0.2), 5.0, -0.65))]
        for y in (3.9, 2.8, 1.8, 0.9, 0.25):
            pts.append(Vector((x + rnd.uniform(-0.42, 0.42), y, rnd.uniform(-0.40, 0.28))))
        pts.append(Vector((x + rnd.uniform(-0.6, 0.6), -0.05, rnd.uniform(0.4, 0.9))))
        r = rnd.uniform(0.10, 0.19)
        m.tube("bark", pts, [r, r * 0.95, r * 0.9, r * 0.85, r * 0.9, r * 0.7, r * 0.25], sides=12, steps=6, wobble=0.22, seed=i)
        for f in range(5):
            k = rnd.randrange(1, 5)
            q = pts[k].lerp(pts[k + 1], rnd.random())
            s = Vector((rnd.uniform(-1, 1), -0.75, rnd.uniform(-0.1, 0.7)))
            m.tube("bark", [q, q + s * 0.38 + Vector((0, 0.12, 0)), q + s * 0.85, q + s * rnd.uniform(1.0, 1.7) + Vector((rnd.uniform(-0.3, 0.3), 0, 0))], [r * 0.46, r * 0.36, r * 0.22, 0.007], sides=7, steps=5, wobble=0.2, seed=f + i * 9)
        for h in range(3):
            q = pts[rnd.randrange(2, 5)]
            m.tube("weed", [q, q + Vector((0.05, -0.25, 0.10)), q + Vector((rnd.uniform(-0.15, 0.15), -rnd.uniform(0.5, 1.0), 0.10))], [0.012, 0.009, 0.003], sides=4, steps=3)
    m.save(0.35)


# --- Metal ---------------------------------------------------------------------------

def knight():
    m = Model("knight")
    for y, h, w in ((0.05, 0.10, 0.98), (0.17, 0.14, 0.88), (0.265, 0.05, 0.94)):
        m.box("panel", (0, y, 0), (w, h, w * 0.9), bevel=0.014, segments=3)
    b = 0.29
    for s in (-1, 1):
        x = s * 0.135
        # Pointed shoe in lames, greave, winged knee, thigh plate.
        for i in range(6):
            z = 0.00 + i * 0.048
            w = 0.058 - 0.0072 * i
            h = 0.088 - 0.012 * i
            m.loft("steel", [[(x + s * 0.02 + math.cos(a) * w * q, b + max(0.0, math.sin(a)) * h * q + 0.002, z + dz) for a in np.linspace(-0.15, math.pi + 0.15, 15)] for q, dz in ((1.06, 0.0), (0.97, 0.062))], closed=False, caps=False, solid=0.005, smooth=50)
        m.lathe("steel", [(0.058, 0.02), (0.050, 0.10), (0.062, 0.24), (0.074, 0.36), (0.066, 0.44), (0.070, 0.455)], at(x, b, -0.01), 26, smooth=60, wobble=lambda a, y: 1 + 0.06 * math.exp(-(min(a, math.tau - a) / 0.22) ** 2))
        m.field("steel", lambda X, Y, Z: blend(d_ellipsoid(X, Y, Z, (x, b + 0.495, 0.018), (0.082, 0.075, 0.090)), d_ellipsoid(X, Y, Z, (x + s * 0.085, b + 0.495, -0.005), (0.018, 0.062, 0.055)), 0.03), (x - 0.13, b + 0.40, -0.1), (x + 0.13, b + 0.60, 0.13), 0.009, triangles=1600)
        for o in (0.445, 0.555):
            m.lathe("steel", [(0.074, 0), (0.079, 0.008), (0.079, 0.018), (0.074, 0.026)], at(x, b + o - 0.013, 0.004), 26)
        m.lathe("steel", [(0.073, 0.55), (0.080, 0.62), (0.095, 0.76), (0.103, 0.88), (0.098, 0.91)], at(x, b, 0), 28, smooth=60, wobble=lambda a, y: 1 + 0.05 * math.exp(-(min(a, math.tau - a) / 0.2) ** 2))
        # Tasset hanging from the skirt.
        m.loft("steel", [[(x * 1.05 + (u - 0.5) * w, b + y, 0.135 + 0.030 * math.cos((u - 0.5) * math.pi) + (0.94 - y) * 0.10) for u in np.linspace(0, 1, 9)] for y, w in ((0.98, 0.17), (0.88, 0.175), (0.80, 0.13), (0.755, 0.05))], closed=False, caps=False, solid=0.006, smooth=50)
        # Pauldron in lames, arm, elbow, gauntlet.
        shoulder = Vector((s * 0.265, b + 1.36, 0.0))
        for i in range(4):
            m.lathe("steel", [(0.0, 0.090), (0.060, 0.083), (0.100, 0.055), (0.122, 0.010), (0.126, 0.0)], at(s * (0.262 + i * 0.012), b + 1.385 - i * 0.040, 0, rz=-s * (10 + i * 5), s=(1.0 - i * 0.075, 1.0, 1.05 - i * 0.07)), 28, smooth=50)
        elbow = Vector((s * 0.355, b + 1.075, 0.02))
        wrist = Vector((s * (0.275 if s < 0 else 0.335), b + 0.90, 0.215 if s > 0 else 0.20))
        m.tube("steel", [shoulder - Vector((0, 0.06, 0)), shoulder.lerp(elbow, 0.5) + Vector((s * 0.012, 0, 0)), elbow], [0.066, 0.068, 0.056], sides=20, steps=5)
        m.field("steel", lambda X, Y, Z: blend(d_ellipsoid(X, Y, Z, elbow, (0.068, 0.066, 0.068)), d_ellipsoid(X, Y, Z, elbow + Vector((s * 0.062, 0, 0)), (0.014, 0.064, 0.056)), 0.02), tuple(elbow - Vector((0.13, 0.1, 0.1))), tuple(elbow + Vector((0.13, 0.1, 0.1))), 0.009, triangles=1300)
        m.tube("steel", [elbow, elbow.lerp(wrist, 0.45), wrist], [0.052, 0.061, 0.047], sides=20, steps=5)
        way = (wrist - elbow).normalized()
        m.tube("steel", [wrist - way * 0.045, wrist, wrist + way * 0.030], [0.074, 0.055, 0.046], sides=20, steps=3, smooth=40)
        for f in range(4):
            q = wrist + way * 0.055 + Vector((s * 0.030 - s * 0.002, 0.036 - f * 0.024, 0.0))
            m.tube("steel", [wrist + way * 0.025 + Vector((0, 0.030 - f * 0.020, 0)), q + Vector((s * 0.012, 0, 0.012)), q + Vector((-s * 0.012, 0, 0.044)), q + Vector((-s * 0.046, 0, 0.030))], [0.015, 0.0145, 0.013, 0.010], sides=8, steps=4)
        m.lathe("brass", [(0.013, 0), (0.010, 0.006), (0, 0.008)], at(s * 0.13, b + 1.33, 0.150, rx=80), 12)
    # Breastplate with its keel, faulds, gorget.
    m.lathe("steel", [(0.150, 0.98), (0.146, 1.03), (0.165, 1.10), (0.198, 1.24), (0.200, 1.33), (0.160, 1.42), (0.090, 1.455)], at(0, b, 0, s=(1.12, 1, 0.86)), 44, smooth=60, wobble=lambda a, y: 1 + 0.10 * math.exp(-(min(a, math.tau - a) / 0.16) ** 2) * max(0.0, 1 - abs(y - 1.2) * 3))
    for i in range(4):
        m.lathe("steel", [(0.150 + i * 0.011, 0.0), (0.158 + i * 0.011, -0.042), (0.152 + i * 0.011, -0.043)], at(0, b + 1.00 - i * 0.034, 0, s=(1.14, 1, 0.95)), 40)
    m.lathe("brass", [(0.154, 0.0), (0.160, 0.008), (0.154, 0.018)], at(0, b + 0.995, 0, s=(1.13, 1, 0.92)), 40)
    m.lathe("steel", [(0.125, 1.425), (0.105, 1.45), (0.082, 1.49), (0.084, 1.53)], at(0, b, 0.0), 30, smooth=50)
    # Sallet with a slit visor and pierced breaths.
    cuts = [box((s * 0.050, 1.652, 0.14), (0.070, 0.0125, 0.16)) for s in (-1, 1)]
    cuts += [rod((s * (0.030 + 0.020 * (k % 3)), 1.595 - 0.022 * (k // 3), 0.02), (s * (0.036 + 0.026 * (k % 3)), 1.590 - 0.022 * (k // 3), 0.25), 0.0052, sides=8) for k in range(6) for s in (-1, 1)]
    helm = [(0.075, 1.50), (0.098, 1.53), (0.112, 1.60), (0.115, 1.68), (0.103, 1.75), (0.070, 1.80), (0.030, 1.822), (0.0, 1.826)]
    m.lathe("steel", helm, at(0, b, 0.01, s=(0.94, 1, 1.12)), 44, smooth=55, cuts=cuts, wobble=lambda a, y: 1 + 0.20 * math.exp(-(min(a, math.tau - a) / 0.30) ** 2) * math.exp(-((y - 1.60) / 0.085) ** 2) + 0.03 * math.exp(-(min(a, math.tau - a) / 0.07) ** 2))
    m.lathe("iron", [(0.0, 1.55), (0.080, 1.55), (0.088, 1.66), (0.060, 1.74), (0, 1.76)], at(0, b, 0.0), 20)
    m.tube("steel", [(0, b + 1.70, 0.135), (0, b + 1.80, 0.085), (0, b + 1.842, 0.01), (0, b + 1.80, -0.075), (0, b + 1.68, -0.120)], [0.005, 0.011, 0.014, 0.011, 0.006], sides=8, steps=6)
    for s in (-1, 1):
        m.lathe("brass", [(0.020, 0), (0.017, 0.008), (0, 0.012)], at(s * 0.107, b + 1.67, 0.02, rz=-s * 90), 14)
    # Plume, and a halberd in the right hand.
    for i in range(16):
        a = (i - 7.5) * 0.030
        m.tube("carpet", [(a * 0.15, b + 1.80, -0.09), (a * 0.5, b + 2.00, -0.15), (a * 1.0, b + 1.96, -0.30 - 0.01 * (i % 3)), (a * 1.5, b + 1.68 - 0.02 * (i % 4), -0.36)], [0.010, 0.020, 0.018, 0.003], sides=5, steps=6)
    px, pz = 0.385, 0.27
    m.rod("wood", (px, 0.29, pz), (px, 2.42, pz), 0.0165, sides=14)
    m.slab("steel", rounded([(0.012, 2.10), (0.10, 2.06), (0.215, 1.99), (0.235, 2.17), (0.215, 2.35), (0.10, 2.27), (0.012, 2.25)], 0.012), -0.007, 0.007, Matrix.Translation((px, 0, pz)) @ Matrix.Rotation(math.radians(50), 4, "Y"), bevel=0.0055)
    m.slab("steel", rounded([(-0.012, 2.12), (-0.15, 2.13), (-0.012, 2.23)], 0.006), -0.007, 0.007, Matrix.Translation((px, 0, pz)) @ Matrix.Rotation(math.radians(50), 4, "Y"), bevel=0.004)
    m.loft("steel", [[(px + math.cos(a) * r, y, pz + math.sin(a) * r * 0.5) for a in np.linspace(0, math.tau, 9)[:-1]] for r, y in ((0.021, 2.30), (0.021, 2.42), (0.030, 2.48), (0.0005, 2.80))], smooth=25)
    for i in range(12):
        a = math.tau * i / 12
        m.tube("carpet", [(px + math.cos(a) * 0.015, 2.05, pz + math.sin(a) * 0.015), (px + math.cos(a) * 0.036, 1.98, pz + math.sin(a) * 0.036), (px + math.cos(a) * 0.030, 1.88, pz + math.sin(a) * 0.030)], [0.008, 0.008, 0.003], sides=5, steps=3)
    m.save(0.22)


def drum_lamp():
    m = Model("street_lamp")
    m.box("ashlar", (0, 0.05, 0), (0.62, 0.10, 0.62), bevel=0.02, segments=3)
    octo = [(0.205, 0.10), (0.205, 0.17), (0.165, 0.21), (0.150, 0.56), (0.175, 0.60), (0.175, 0.64), (0.115, 0.70)]
    m.lathe("iron", octo, sides=8, smooth=25, bevel=0.008)
    prof = [(0.105, 0.70), (0.120, 0.74), (0.105, 0.78), (0.070, 0.84), (0.062, 1.05), (0.078, 1.08), (0.078, 1.12), (0.058, 1.15), (0.044, 3.20), (0.062, 3.23), (0.066, 3.28), (0.050, 3.32), (0.040, 3.40)]

    def flute(a, y):
        return 1.0 - (0.10 * abs(math.sin(a * 6)) if 1.16 < y < 3.19 or 0.85 < y < 1.04 else 0)
    m.lathe("iron", prof, sides=48, wobble=flute, smooth=32)
    for s in (-1, 1):
        m.tube("iron", [(0, 3.05, 0), (s * 0.16, 3.02, 0), (s * 0.30, 3.05, 0), (s * 0.36, 3.05, 0)], [0.018, 0.015, 0.013, 0.013], sides=8, steps=5)
        m.lathe("iron", [(0.0, -0.028), (0.022, -0.016), (0.026, 0), (0.018, 0.018), (0, 0.026)], at(s * 0.375, 3.05, 0), 12)
    m.lathe("iron", [(0.040, 3.40), (0.10, 3.44), (0.135, 3.47), (0.135, 3.50), (0.02, 3.50)], sides=6, smooth=20, bevel=0.005)
    # Six-sided lantern: cage, panes, vented roof and finial.
    for k in range(6):
        a, b = math.tau * k / 6, math.tau * (k + 1) / 6
        m.rod("iron", (math.sin(a) * 0.130, 3.49, math.cos(a) * 0.130), (math.sin(a) * 0.205, 3.99, math.cos(a) * 0.205), 0.0115, sides=6)
        m.rod("iron", (math.sin(a) * 0.205, 3.99, math.cos(a) * 0.205), (math.sin(b) * 0.205, 3.99, math.cos(b) * 0.205), 0.0135, sides=6)
        m.rod("iron", (math.sin(a) * 0.168, 3.74, math.cos(a) * 0.168), (math.sin(b) * 0.168, 3.74, math.cos(b) * 0.168), 0.007, sides=5)
        c = (math.sin(a) * 0.250, 3.985, math.cos(a) * 0.250)
        m.tube("iron", [c, (c[0] * 1.12, 4.03, c[2] * 1.12), (c[0] * 1.06, 4.07, c[2] * 1.06)], [0.010, 0.009, 0.003], sides=6, steps=3)
    m.lathe("iron", [(0.262, 3.985), (0.262, 4.00), (0.200, 4.07), (0.130, 4.16), (0.100, 4.185), (0.100, 4.225), (0.125, 4.235), (0.070, 4.30), (0.024, 4.325), (0.020, 4.36), (0.034, 4.385), (0.022, 4.41), (0.006, 4.50), (0, 4.505)], sides=6, smooth=22, bevel=0.004)
    m.lathe("lampglass", [(0.118, 3.505), (0.190, 3.975)], sides=6, smooth=20)
    m.save(0.25)


def fence_items():
    m = Model("firebarrel")
    outer = [(0.318, 0.0), (0.322, 0.03)] + [(0.312 + 0.012 * math.exp(-((y - 0.33) / 0.016) ** 2) + 0.012 * math.exp(-((y - 0.64) / 0.016) ** 2), y) for y in [0.05, 0.29, 0.315, 0.33, 0.345, 0.37, 0.43, 0.50, 0.57, 0.60, 0.625, 0.64, 0.655, 0.68, 0.92]] + [(0.324, 0.94), (0.322, 0.965), (0.300, 0.965), (0.296, 0.94), (0.292, 0.60), (0.0, 0.58)]
    m.lathe("rust", [(0.0, 0.02)] + outer, sides=48, smooth=42, wobble=lambda a, y: 1 - 0.06 * math.exp(-(((a - 0.7) / 0.35) ** 2 + ((y - 0.5) / 0.14) ** 2)))
    for k in range(10):
        a = math.tau * k / 10
        y = 0.20 + 0.26 * (k % 2)
        m.rod("light:#ff7a24:3.2", (math.sin(a) * 0.300, y, math.cos(a) * 0.300), (math.sin(a) * 0.3165, y, math.cos(a) * 0.3165), 0.026, sides=9)
    rnd = random.Random(1)
    for i in range(8):
        a = i * 2.4
        q = Vector((math.sin(a) * 0.17, 0.62, math.cos(a) * 0.17))
        m.tube("timber", [q, q * 1.0 + Vector((math.sin(a) * 0.06, 0.30 + rnd.random() * 0.2, math.cos(a) * 0.06))], [0.034, 0.024], sides=6, steps=3, wobble=0.35, seed=i)
    m.rod("light:#ff5a14:2.4", (0, 0.60, 0), (0, 0.68, 0), 0.26, 0.20, sides=18)
    m.save(0.3)


def seat():
    m = Model("seat")
    # Moulded theatre and waiting-room seat; the shell takes the colour of the place.
    prof = [(0.27, 0.44), (0.20, 0.465), (0.05, 0.445), (-0.12, 0.455), (-0.205, 0.52), (-0.235, 0.66), (-0.262, 0.88), (-0.290, 1.06), (-0.300, 1.10)]
    pts, _ = curve([(0, y, z) for z, y in prof], 0.01, 4)
    rings = []
    for i, p in enumerate(pts):
        t = i / (len(pts) - 1)
        w = 0.255 * min(1.0, 0.86 + 1.6 * min(t, 1 - t))
        rings.append([Vector((u * w, p.y + (0.030 * u * u if t < 0.45 else 0), p.z + (0.050 * u * u if t > 0.35 else 0))) for u in np.linspace(-1, 1, 13)])
    m.loft("shellseat", rings, closed=False, caps=False, solid=0.022, smooth=60, bevel=0.006)
    m.tube("chrome", [(-0.22, 0.02, 0.20), (-0.215, 0.36, 0.14), (0, 0.39, 0.12), (0.215, 0.36, 0.14), (0.22, 0.02, 0.20)], 0.015, sides=10, steps=6)
    m.tube("chrome", [(-0.23, 0.02, -0.28), (-0.215, 0.36, -0.12), (0, 0.39, -0.10), (0.215, 0.36, -0.12), (0.23, 0.02, -0.28)], 0.015, sides=10, steps=6)
    for x, z in ((-0.22, 0.20), (0.22, 0.20), (-0.23, -0.28), (0.23, -0.28)):
        m.rod("rubber", (x, 0, z), (x, 0.03, z), 0.022, sides=12, bevel=0.003)
    m.save(0.2)


# --- Vehicles ---------------------------------------------------------------------------

def car():
    """Saloon of the seventies: pressed flanks, deep glass, chrome, spoked rims."""
    m = Model("car")
    xs = np.array([-2.24, -2.18, -2.05, -1.70, -1.05, -0.60, 0.50, 0.95, 1.40, 1.85, 2.10, 2.20, 2.26])
    top = np.array([0.74, 0.86, 0.915, 0.935, 0.945, 0.945, 0.945, 0.940, 0.905, 0.860, 0.815, 0.76, 0.66])
    low = np.array([0.46, 0.36, 0.30, 0.24, 0.20, 0.19, 0.19, 0.19, 0.20, 0.24, 0.30, 0.36, 0.46])
    half = np.array([0.72, 0.79, 0.835, 0.865, 0.880, 0.885, 0.885, 0.880, 0.868, 0.840, 0.805, 0.76, 0.69])
    rings = []
    for x in np.linspace(-2.24, 2.26, 64):
        t, l, h = (float(np.interp(x, xs, v)) for v in (top, low, half))
        ring = []
        side = [(0.55, 0.0), (0.88, 0.02), (0.975, 0.10), (1.0, 0.24), (1.0, 0.44), (0.992, 0.56), (1.006, 0.60), (0.998, 0.64), (0.985, 0.80), (0.950, 0.91), (0.86, 0.965), (0.60, 0.992), (0.30, 1.002), (0.0, 1.006)]
        for q, v in side:
            ring.append((x, l + (t - l) * v, h * q))
        for q, v in reversed(side[:-1]):
            ring.append((x, l + (t - l) * v, -h * q))
        rings.append(ring)
    arches = [rod((x, 0.335, -1.2), (x, 0.335, 1.2), 0.415, sides=36) for x in (-1.32, 1.36)]
    lines = []
    for s in (-1, 1):
        for x in (-0.66, 0.42, 1.02):
            lines.append(box((x, 0.61, s * 0.90), (0.011, 0.62, 0.09)))
        lines.append(box((0.20, 0.285, s * 0.90), (1.70, 0.010, 0.07)))
    lines += [box((1.06, 0.99, 0), (0.012, 0.16, 1.50)), box((-1.12, 0.99, 0), (0.012, 0.16, 1.44))]
    lines += [box((1.62, 0.99, s * 0.70), (1.12, 0.16, 0.010)) for s in (-1, 1)] + [box((-1.62, 0.99, s * 0.69), (0.98, 0.16, 0.010)) for s in (-1, 1)]
    m.loft("lacquer", rings, smooth=26, cuts=arches + lines)
    m.box("iron", (0, 0.42, 0), (4.0, 0.44, 1.30), bevel=0)
    # Greenhouse: a painted cage over a glass block.
    def house(grow, y0, y1):
        a = [(-1.27 - grow, 0.80 + grow), (0.98 + grow, 0.80 + grow), (0.98 + grow, -0.80 - grow), (-1.27 - grow, -0.80 - grow)]
        c = [(-0.80 - grow, 0.62 + grow), (0.24 + grow, 0.62 + grow), (0.24 + grow, -0.62 - grow), (-0.80 - grow, -0.62 - grow)]
        out = []
        for t in np.linspace(0, 1, 7):
            k = t ** 0.92
            out.append([(x * (1 - k) + u * k, y0 + (y1 - y0) * t, z * (1 - k) + w * k) for (x, z), (u, w) in zip(rounded(a, 0.16, 6), rounded(c, 0.16, 6))])
        crown = [(x, z) for x, _, z in out[-1]]
        cx = sum(p[0] for p in crown) / len(crown)
        for k, lift in ((0.93, 0.022), (0.72, 0.040), (0.35, 0.050)):
            out.append([(cx + (x - cx) * k, y1 + lift, z * k) for x, z in crown])
        return out
    m.loft("glass", house(-0.020, 0.90, 1.385), smooth=45)
    openings = [
        slab(rounded([(0.955, 0.965), (0.335, 1.358), (0.9, 1.358), (1.4, 0.965)], 0.03), -0.555, 0.555),
        slab(rounded([(-1.225, 0.965), (-0.885, 1.358), (-1.4, 1.358), (-1.7, 0.965)], 0.03), -0.545, 0.545)]
    # slab() extrudes along X with outlines in (z, y): turn it to cut across the car.
    def across(verts_faces):
        verts, faces = verts_faces
        return [(z, y, x) for x, y, z in verts], faces
    openings = [across(o) for o in openings]
    for x0, x1, u0, u1 in ((-0.62, 0.735, -0.50, 0.175), (-1.10, -0.70, -0.745, -0.575)):
        outline = rounded([(x0, 0.975), (x1, 0.975), (u1, 1.350), (u0, 1.350)], 0.045, 5)
        for z0, z1 in ((0.45, 1.1), (-1.1, -0.45)):
            n = len(outline)
            openings.append(([(x, y, z0) for x, y in outline] + [(x, y, z1) for x, y in outline], slab(outline, 0, 1)[1]))
    m.loft("lacquer", house(0.0, 0.90, 1.40), smooth=28, cuts=openings)
    m.box("lacquer", (0.055, 1.165, 0), (0.05, 0.42, 1.36), bevel=0)
    # Seats and wheel seen through the glass are lost in the dark; mirrors and trim are not.
    for s in (-1, 1):
        m.box("chrome", (0.0, 0.952, s * 0.835), (2.05, 0.016, 0.014), bevel=0.004)
        m.box("chrome", (-0.02, 0.575, s * 0.892), (2.30, 0.026, 0.014), bevel=0.005)
        m.box("rubber", (0.02, 0.215, s * 0.86), (2.20, 0.07, 0.05), bevel=0.012)
        for x in (-0.52, 0.55):
            m.tube("chrome", [(x - 0.085, 0.79, s * 0.880), (x - 0.06, 0.79, s * 0.915), (x + 0.06, 0.79, s * 0.915), (x + 0.085, 0.79, s * 0.880)], 0.011, sides=8, steps=3)
            m.rod("chrome", (x + 0.13, 0.79, s * 0.875), (x + 0.13, 0.79, s * 0.892), 0.014, sides=12, bevel=0.002)
        m.tube("chrome", [(0.80, 0.955, s * 0.80), (0.83, 1.00, s * 0.90)], 0.010, sides=7, steps=2)
        m.field("chrome", lambda X, Y, Z: d_ellipsoid(X, Y, Z, (0.85, 1.045, s * 0.955), (0.050, 0.058, 0.085)), (0.78, 0.96, s * 0.955 - 0.11), (0.92, 1.12, s * 0.955 + 0.11), 0.011, triangles=500)
        m.rod("glass", (0.800, 1.045, s * 0.955), (0.797, 1.045, s * 0.955), 0.046, sides=20)
        # Lamps in chromed wells.
        for z in (0.50, 0.70):
            m.lathe("chrome", [(0.098, 0.0), (0.104, 0.03), (0.092, 0.045), (0.082, 0.02)], at(2.165, 0.655, s * z, rz=-90), 26, smooth=40)
            m.lathe("headlight", [(0.084, 0.0), (0.070, 0.016), (0.036, 0.026), (0.0, 0.029)], at(2.182, 0.655, s * z, rz=-90), 24, smooth=70)
        m.box("shell", (2.225, 0.525, s * 0.60), (0.03, 0.05, 0.22), bevel=0.008)
        m.box("chrome", (-2.215, 0.70, s * 0.60), (0.05, 0.17, 0.36), bevel=0.014)
        m.box("taillight", (-2.238, 0.70, s * 0.60), (0.03, 0.135, 0.32), bevel=0.012)
        for i in range(3):
            m.box("chrome", (-2.254, 0.70, s * (0.52 + i * 0.08)), (0.006, 0.135, 0.008), bevel=0)
        # Wheels: tyre with grooves, dished rim with slots, hub.
        for x in (-1.32, 1.36):
            w = at(x, 0.325, s * 0.735, rx=90 * s, ry=0)
            tread = [(0.205, -0.085), (0.270, -0.100), (0.312, -0.088), (0.325, -0.066)]
            for g in (-0.036, 0.0, 0.036):
                tread += [(0.326, g - 0.010), (0.314, g - 0.006), (0.314, g + 0.006), (0.326, g + 0.010)]
            tread += [(0.325, 0.066), (0.312, 0.088), (0.270, 0.100), (0.215, 0.092), (0.205, 0.075)]
            m.lathe("rubber", tread, w, 48, smooth=30)
            slots = [rod((math.sin(a) * 0.140, -0.1, math.cos(a) * 0.140), (math.sin(a) * 0.140, 0.2, math.cos(a) * 0.140), 0.024, sides=12) for a in np.linspace(0, math.tau, 11)[:-1]]
            m.lathe("chrome", [(0.0, 0.030), (0.085, 0.034), (0.110, 0.048), (0.165, 0.040), (0.185, 0.030), (0.198, 0.080), (0.212, 0.092), (0.212, 0.060), (0.190, -0.02), (0.0, -0.02)], w, 40, smooth=35, cuts=slots)
            m.lathe("chrome", [(0.070, 0.030), (0.066, 0.060), (0.040, 0.078), (0.0, 0.082)], w, 26, smooth=60)
            m.rod("iron", (x, 0.325, s * 0.62), (x, 0.325, s * 0.74), 0.165, sides=24)
    # Bumpers, grille, plates, wipers, exhaust.
    for x, k in ((2.29, 1), (-2.29, -1)):
        path = [(x - k * 0.34, 0.455, -0.885), (x - k * 0.10, 0.455, -0.860), (x, 0.455, -0.66), (x + k * 0.03, 0.455, 0), (x, 0.455, 0.66), (x - k * 0.10, 0.455, 0.860), (x - k * 0.34, 0.455, 0.885)]
        pts, _ = curve(path, 0.01, 5)
        rings = []
        for i, p in enumerate(pts):
            along = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            out = along.cross(Vector((0, 1, 0))) * (1 if k > 0 else -1)
            out = out if out.x * k > 0 or abs(out.x) < 0.2 else -out
            rings.append([p + out * o + Vector((0, y, 0)) for o, y in ((-0.02, -0.07), (0.018, -0.062), (0.034, -0.030), (0.030, 0.0), (0.034, 0.030), (0.018, 0.062), (-0.02, 0.07), (-0.03, 0.0))])
        m.loft("chrome", rings, smooth=50)
        for z in (-0.40, 0.40):
            m.box("chrome", (x + k * 0.05, 0.455, z), (0.05, 0.21, 0.06), bevel=0.018, segments=3)
            m.box("rubber", (x + k * 0.078, 0.455, z), (0.014, 0.16, 0.030), bevel=0.005)
        m.box("paint_white", (x + k * 0.050, 0.350 if k > 0 else 0.560, 0), (0.010, 0.095, 0.44), bevel=0.003)
    m.box("iron", (2.205, 0.655, 0), (0.05, 0.19, 0.78), bevel=0.006)
    for i in range(8):
        m.box("chrome", (2.236, 0.575 + i * 0.0230, 0), (0.020, 0.0085, 0.76), bevel=0.002)
    m.box("chrome", (2.24, 0.655, 0), (0.026, 0.17, 0.022), bevel=0.004)
    for z in (-0.30, 0.22):
        m.tube("iron", [(1.00, 0.955, z), (0.86, 1.045, z + 0.12), (0.62, 1.195, z + 0.34)], [0.009, 0.007, 0.005], sides=6, steps=3)
    for i in range(7):
        m.box("iron", (1.10 + i * 0.022, 0.936 - i * 0.0014, 0), (0.010, 0.012, 0.62), bevel=0)
    m.tube("rust", [(-1.6, 0.21, 0.42), (-2.1, 0.225, 0.44), (-2.36, 0.225, 0.44)], 0.026, sides=12, steps=3)
    m.tube("chrome", [(0.62, 0.94, 0.77), (0.60, 1.55, 0.80)], [0.005, 0.002], sides=5, steps=2)
    m.save(0.40)


# --- Machines -----------------------------------------------------------------------------

def bolts(m, points, normal=(0, 0, 1), r=0.016, material="iron"):
    n = Vector(normal)
    for p in points:
        m.rod(material, Vector(p), Vector(p) + n * r * 0.75, r, sides=6, bevel=r * 0.12)


def machines():
    m = Model("machine")
    m.box("iron", (0, 0.06, 0), (3.0, 0.12, 1.26), bevel=0.02)
    m.box("plate", (0, 0.98, 0), (2.72, 1.70, 1.06), bevel=0.05, segments=4)
    # Panels bolted on, with seams.
    for x, w, y, h in ((-0.93, 0.78, 0.66, 0.92), (0.0, 0.92, 0.66, 0.92), (0.93, 0.78, 0.66, 0.92), (0.0, 2.56, 1.45, 0.52)):
        m.box("plate", (x, y, 0.535), (w, h, 0.035), bevel=0.012, segments=3)
        bolts(m, [(x + sx * (w / 2 - 0.05), y + sy * (h / 2 - 0.05), 0.552) for sx in (-1, 0, 1) for sy in (-1, 1)])
    for i in range(9):
        m.box("iron", (0, 0, 0), (0.70, 0.012, 0.055), at(0.0, 0.32 + i * 0.062, 0.565, rx=38), bevel=0.003)
    for i in range(3):
        x = -0.98 + i * 0.42
        m.lathe("brass", [(0.150, 0.0), (0.155, 0.035), (0.138, 0.052), (0.130, 0.040)], at(x, 1.46, 0.55, rx=90), 32)
        m.rod("light:#ffe9bd:0.85", (x, 1.46, 0.565), (x, 1.46, 0.580), 0.130, sides=30)
        for k in range(9):
            a = math.radians(-130 + k * 32)
            m.box("iron", (0, 0.112, 0), (0.007, 0.022, 0.004), at(x, 1.46, 0.582, rz=-math.degrees(a)), bevel=0)
        m.box("shell", (0, 0.045, 0), (0.011, 0.110, 0.005), at(x, 1.46, 0.586, rz=70 - i * 48), bevel=0)
        m.rod("iron", (x, 1.46, 0.580), (x, 1.46, 0.592), 0.013, sides=12)
    # Furnace door, glowing through its slots.
    m.box("rust", (0.93, 0.66, 0.575), (0.66, 0.62, 0.05), bevel=0.02, segments=3)
    m.box("light:#ff6a2a:2.6", (0.93, 0.66, 0.590), (0.50, 0.46, 0.03), bevel=0)
    for i in range(6):
        m.box("rust", (0.70 + i * 0.092, 0.66, 0.612), (0.052, 0.50, 0.030), bevel=0.008)
    for y in (0.46, 0.86):
        m.rod("iron", (1.27, y - 0.06, 0.61), (1.27, y + 0.06, 0.61), 0.026, sides=12, bevel=0.004)
    m.tube("iron", [(0.60, 0.72, 0.62), (0.57, 0.72, 0.68), (0.57, 0.58, 0.69)], 0.014, sides=8, steps=4)
    # Pipes with flanges and a valve wheel on top.
    for path, r in (([(1.0, 1.80, 0.0), (1.0, 2.45, 0.0), (1.0, 2.90, -0.05), (1.0, 3.0, -0.40), (1.0, 3.0, -0.8)], 0.125), ([(-1.05, 1.80, 0.2), (-1.05, 2.15, 0.2), (-0.90, 2.32, 0.2), (-0.2, 2.34, 0.2), (0.25, 2.34, 0.1), (0.45, 2.20, 0.05), (0.46, 1.80, 0.05)], 0.062)):
        m.tube("rust", path, r, sides=20, steps=8)
        for q in (path[0], path[1], path[-1]):
            up = q in (path[0], path[1])
            a = Vector(q)
            d = Vector((0, 0.022, 0)) if up else (Vector((0, 0, 0.022)) if r > 0.1 else Vector((0, 0.022, 0)))
            m.rod("iron", a - d, a + d, r * 1.45, sides=24, bevel=0.005)
    m.tube("iron", [(-0.5 + math.cos(a) * 0.15, 2.52, 0.2 + math.sin(a) * 0.15) for a in np.linspace(0, math.tau, 29)], 0.014, sides=8, steps=1)
    for a in (0, 60, 120):
        m.rod("iron", (-0.5 - math.cos(math.radians(a)) * 0.15, 2.52, 0.2 - math.sin(math.radians(a)) * 0.15), (-0.5 + math.cos(math.radians(a)) * 0.15, 2.52, 0.2 + math.sin(math.radians(a)) * 0.15), 0.009, sides=7)
    m.rod("brass", (-0.5, 2.34, 0.2), (-0.5, 2.54, 0.2), 0.024, sides=14)
    for z in (0.40, 0.46):
        m.tube("copper", [(-1.30, 0.30, z), (-1.36, 0.32, z), (-1.40, 0.9, z), (-1.40, 1.6, z), (-1.30, 1.75, z)], 0.017, sides=8, steps=5)
    m.save(0.35)

    m = Model("generator")
    m.box("iron", (0, 0.10, 0), (2.5, 0.12, 1.12), bevel=0.015)
    for x in (-0.95, 0.95):
        m.box("iron", (x, 0.03, 0), (0.22, 0.06, 1.2), bevel=0.01)
    outline = rounded([(-1.18, 0.17), (1.18, 0.17), (1.18, 1.22), (1.06, 1.38), (-1.06, 1.38), (-1.18, 1.22)], 0.06, 5)
    verts, faces = slab(outline, -0.52, 0.52)
    m.add("flaked", [(z, y, x) for x, y, z in verts], faces, bevel=0.018, segments=3, smooth=32)
    m.box("iron", (-0.42, 0.78, 0.515), (1.18, 0.82, 0.03), bevel=0.012)
    for i in range(12):
        m.box("flaked", (0, 0, 0), (1.10, 0.010, 0.062), at(-0.42, 0.42 + i * 0.066, 0.535, rx=40), bevel=0.002)
    m.box("flaked", (0.66, 0.86, 0.530), (0.74, 0.70, 0.024), bevel=0.010, segments=3)
    m.box("steel", (0.62, 1.00, 0.548), (0.50, 0.30, 0.018), bevel=0.006)
    for i, c in enumerate(("#6aff9a", "#ffd24a", "#ff4a3a")):
        m.lathe("brass", [(0.032, 0), (0.032, 0.014), (0.024, 0.016)], at(0.46 + i * 0.105, 1.075, 0.556, rx=90), 18)
        m.lathe(f"light:{c}:{2.6 if i == 0 else 0.7}", [(0.023, 0.010), (0.016, 0.024), (0, 0.028)], at(0.46 + i * 0.105, 1.075, 0.556, rx=90), 16, smooth=80)
    for i in range(4):
        m.box("rubber", (0.46 + i * 0.085, 0.945, 0.562), (0.030, 0.060, 0.022), at(), bevel=0.005)
    m.box("light:#c8e8d0:0.7", (0.66, 0.70, 0.545), (0.30, 0.10, 0.008), bevel=0)
    m.tube("rubber", [(0.92, 0.55, 0.54), (0.98, 0.42, 0.68), (0.80, 0.10, 0.80), (0.2, 0.02, 0.86), (-0.6, 0.025, 0.92), (-1.6, 0.02, 0.74), (-2.4, 0.02, 0.40)], 0.026, sides=10, steps=8)
    m.lathe("iron", [(0.078, 0), (0.078, 0.10), (0.052, 0.12), (0.052, 0.50), (0.090, 0.52), (0.090, 0.90), (0.052, 0.92), (0.052, 1.12)], at(0.88, 1.36, -0.1), 22, smooth=35)
    m.tube("iron", [(0.88, 2.46, -0.1), (0.88, 2.56, -0.1), (0.88, 2.60, 0.02)], 0.055, sides=18, steps=4)
    for x in (-0.7, 0.35):
        m.tube("iron", [(x - 0.12, 1.37, 0), (x - 0.12, 1.47, 0), (x + 0.12, 1.47, 0), (x + 0.12, 1.37, 0)], 0.016, sides=8, steps=3)
    bolts(m, [(sx, sy, 0.542) for sx in (0.33, 0.99) for sy in (0.55, 1.17)], r=0.013)
    m.save(0.3)

    m = Model("server")
    m.box("iron", (0, 1.23, -0.02), (0.98, 2.38, 0.86), bevel=0.012)
    for x in (-0.46, 0.46):
        m.box("steel", (x, 1.23, 0.425), (0.045, 2.30, 0.03), bevel=0.004)
    rnd = random.Random(3)
    y = 0.14
    while y < 2.30:
        h = rnd.choice((0.075, 0.075, 0.155, 0.235))
        m.box("rubber", (0, y + h / 2, 0.430), (0.86, h - 0.010, 0.030), bevel=0.004)
        for s in (-1, 1):
            m.box("steel", (s * 0.40, y + h / 2, 0.452), (0.016, min(h * 0.6, 0.06), 0.022), bevel=0.003)
        if h > 0.2:
            for i in range(8):
                m.box("steel", (-0.30 + i * 0.080, y + h / 2, 0.449), (0.066, h * 0.80, 0.012), bevel=0.003)
                m.box("light:%s:2.4" % rnd.choice(("#4affc0", "#4aa8ff", "#4affc0")), (-0.30 + i * 0.080, y + h * 0.80, 0.457), (0.010, 0.010, 0.004), bevel=0)
        elif h > 0.1:
            for i in range(16):
                m.box("iron", (-0.32 + i * 0.032, y + h / 2, 0.448), (0.020, h * 0.62, 0.008), bevel=0)
            for i in range(5):
                m.box("light:%s:2.4" % rnd.choice(("#4affc0", "#4aa8ff", "#ffb03a", "#ff5a4a")), (0.24 + i * 0.026, y + h * 0.65, 0.449), (0.010, 0.010, 0.006), bevel=0)
        else:
            for i in range(12):
                m.box("iron", (-0.33 + i * 0.040, y + h / 2, 0.448), (0.030, 0.028, 0.008), bevel=0)
                if rnd.random() < 0.6:
                    m.box("light:%s:2.2" % rnd.choice(("#4affc0", "#ffb03a")), (-0.33 + i * 0.040, y + h * 0.80, 0.448), (0.008, 0.006, 0.006), bevel=0)
            m.box("light:#4aa8ff:1.6", (0.27, y + h / 2, 0.448), (0.12, 0.028, 0.006), bevel=0)
        y += h
    for i in range(6):
        x = -0.36 + i * 0.05
        a, b2 = rnd.uniform(0.4, 1.0), rnd.uniform(1.3, 2.1)
        m.tube(("rubber", "shell", "oilskin")[i % 3], [(x, a, 0.45), (x + 0.02, a - 0.05, 0.52), (x + 0.10, (a + b2) / 2, 0.54), (x + 0.04, b2 - 0.05, 0.52), (x + 0.05, b2, 0.45)], 0.0072, sides=6, steps=6)
    m.save(0.2)

    m = Model("vending")
    m.box("vendbody", (0, 1.0, -0.02), (1.12, 1.92, 0.80), bevel=0.035, segments=4)
    m.box("iron", (0, 0.05, 0), (1.04, 0.10, 0.72), bevel=0.008)
    m.box("chrome", (-0.13, 1.20, 0.385), (0.80, 1.24, 0.03), bevel=0.010, cuts=[box((-0.13, 1.20, 0.40), (0.72, 1.16, 0.10))])
    m.box("light:#dfeeff:0.55", (-0.13, 1.20, 0.383), (0.72, 1.16, 0.012), bevel=0)
    rnd = random.Random(2)
    for r in range(5):
        y = 0.68 + r * 0.225
        m.box("steel", (-0.13, y - 0.012, 0.405), (0.72, 0.014, 0.05), bevel=0.002)
        for c in range(6):
            if rnd.random() < 0.12:
                continue
            x = -0.43 + c * 0.12
            kind = (r + c) % 4
            if r % 2:
                m.lathe(("shell", "brass", "leaf", "oilskin")[kind], [(0.030, 0), (0.036, 0.008), (0.036, 0.110), (0.028, 0.122), (0.028, 0.126), (0.0, 0.124)], at(x, y, 0.415), 16)
            else:
                m.box(("cardboard", "shell", "paint_white", "oilskin")[kind], (x, y + 0.062, 0.412), (0.084, 0.115, 0.026), bevel=0.008)
    m.box("light:#ffd0a0:1.5", (0, 1.905, 0.386), (0.98, 0.085, 0.010), bevel=0)
    m.box("steel", (0.42, 1.10, 0.385), (0.19, 0.62, 0.024), bevel=0.008)
    for i in range(12):
        m.box("rubber", (0.375 + (i % 3) * 0.045, 1.27 - (i // 3) * 0.045, 0.402), (0.033, 0.033, 0.012), bevel=0.004)
    m.box("light:#6affb0:1.8", (0.42, 1.355, 0.399), (0.13, 0.036, 0.004), bevel=0)
    m.box("iron", (0.42, 1.00, 0.400), (0.075, 0.016, 0.010), bevel=0)
    m.box("iron", (0.42, 0.90, 0.392), (0.11, 0.09, 0.024), bevel=0.006)
    m.box("iron", (-0.13, 0.36, 0.385), (0.74, 0.24, 0.03), bevel=0.010)
    m.box("rubber", (0, 0, 0), (0.68, 0.19, 0.014), at(-0.13, 0.36, 0.412, rx=-14), bevel=0.005)
    m.save(0.25)

    m = Model("locker")
    m.box("flaked", (0, 1.05, -0.02), (0.565, 2.10, 0.56), bevel=0.010)
    m.box("flaked", (0, 1.07, 0.272), (0.515, 1.96, 0.030), bevel=0.010, segments=3)
    m.box("flaked", (0, 1.07, 0.286), (0.425, 1.84, 0.014), bevel=0.007)
    for y0 in (0.30, 1.72):
        for i in range(5):
            m.box("iron", (0, y0 + i * 0.036, 0.2945), (0.25, 0.010, 0.006), bevel=0)
            m.box("flaked", (0, 0, 0), (0.27, 0.007, 0.026), at(0, y0 + 0.010 + i * 0.036, 0.300, rx=30), bevel=0.001)
    m.box("steel", (0.19, 1.10, 0.300), (0.052, 0.17, 0.020), bevel=0.006)
    m.tube("steel", [(0.19, 1.15, 0.305), (0.19, 1.13, 0.335), (0.19, 1.06, 0.335)], 0.0095, sides=8, steps=4)
    m.box("paint_white", (-0.05, 1.60, 0.296), (0.13, 0.055, 0.005), bevel=0.001)
    m.box("iron", (0, 0.03, 0), (0.53, 0.06, 0.50), bevel=0.004)
    m.save(0.2)

    m = Model("console")
    side = rounded([(0.52, 0.0), (0.52, 0.10), (0.42, 0.14), (0.42, 0.74), (0.56, 0.80), (0.56, 0.88), (-0.02, 1.13), (-0.10, 1.62), (-0.24, 2.18), (-0.44, 2.18), (-0.44, 0.0)], 0.02, 3)
    m.slab("plate", side, -1.38, 1.38, bevel=0.012, segments=3)
    for s in (-1, 1):
        m.slab("iron", rounded([(z * 1.0 + (0.025 if z > 0 else -0.01), y + (0.02 if y > 1 else 0)) for z, y in side], 0.02, 2), s * 1.38, s * 1.43, bevel=0.010)
    desk = at(0, 1.005, 0.27, rx=23.3)
    m.box("iron", (0, 0.004, 0), (2.62, 0.016, 0.52), desk, bevel=0.004)
    rnd = random.Random(8)
    for block in range(4):
        x0 = -1.12 + block * 0.66
        for i in range(6):
            for j in range(4):
                c = rnd.choice(("rubber", "steel", "rubber", "light:#ff5a4a:2.0", "light:#4affa0:2.0", "light:#ffd24a:2.0", "ceramic"))
                m.box(c, (x0 + i * 0.066, 0.022, -0.16 + j * 0.066), (0.048, 0.024, 0.048), desk, bevel=0.008)
        for i in range(4):
            m.box("rubber", (x0 + i * 0.105, 0.014, 0.175), (0.012, 0.006, 0.11), desk, bevel=0)
            m.box("steel", (x0 + i * 0.105, 0.028, 0.145 + 0.018 * ((i * 3) % 4)), (0.034, 0.030, 0.020), desk, bevel=0.006)
        for i in range(3):
            m.lathe("rubber", [(0.024, 0), (0.022, 0.026), (0.0, 0.028)], desk @ at(x0 + 0.43, 0.012, -0.14 + i * 0.09), 16)
    for x in (-0.86, 0.0, 0.86):
        t = at(x, 1.66, -0.135, rx=-15.5)
        m.box("iron", (0, 0, 0.012), (0.80, 0.62, 0.06), t, bevel=0.018, segments=3, cuts=[box((0, 0, 0.05), (0.70, 0.52, 0.06))])
        rings = [[(u * 0.35 * k, v * 0.26 * k, 0.018 + 0.016 * (1 - k)) for u, v in rounded([(-1, -1), (1, -1), (1, 1), (-1, 1)], 0.12, 4)] for k in (1.0, 0.7, 0.35, 0.02)]
        m.loft("light:#2c7f96:0.9", rings, t, smooth=70)
        for i in range(7):
            w = rnd.uniform(0.12, 0.50)
            m.box("light:#a8f0ff:1.8", (-0.28 + w / 2, 0.18 - i * 0.055, 0.042), (w, 0.012, 0.002), t, bevel=0)
    for i in range(10):
        m.box("iron", (0, 0, 0), (0.9, 0.012, 0.03), at(-0.6 + 1.2 * (i % 2), 0.26 + (i // 2) * 0.07, 0.428, rx=35), bevel=0.002)
    m.save(0.3)


def hearth():
    m = Model("fireplace")
    m.box("ashlar", (0, 0.05, 0.10), (3.3, 0.10, 1.10), bevel=0.02, segments=3)
    for s in (-1, 1):
        m.box("ashlar", (s * 1.20, 1.05, -0.22), (0.62, 1.90, 0.84), bevel=0.02, segments=3)
        m.lathe("sculpture", [(0.15, 0.10), (0.15, 0.17), (0.115, 0.20), (0.120, 0.24), (0.095, 0.28), (0.088, 1.56), (0.115, 1.60), (0.105, 1.64), (0.15, 1.70), (0.15, 1.78)], at(s * 1.14, 0, 0.30), 28, wobble=lambda a, y: 1 - (0.05 * abs(math.sin(a * 8)) if 0.3 < y < 1.54 else 0))
        m.box("ashlar", (s * 1.14, 1.83, 0.26), (0.44, 0.10, 0.44), bevel=0.014, segments=3)
    arch = [(-0.92, 1.90), (-0.92, 1.05)] + [(0.90 * math.cos(a), 1.05 + 0.44 * math.sin(a)) for a in np.linspace(math.pi, 0, 17)] + [(0.92, 1.05), (0.92, 1.90)]
    m.slab("ashlar", arch, -0.20, 0.62, at(ry=90), bevel=0.014, segments=3)
    m.box("rock", (0, 0.85, -0.62), (1.84, 1.60, 0.10), bevel=0.01)
    for s in (-1, 1):
        m.box("rock", (s * 0.90, 0.85, -0.25), (0.06, 1.60, 0.76), bevel=0.01)
    for y, h, w, d in ((1.95, 0.12, 3.10, 0.95), (2.05, 0.08, 3.30, 1.08), (2.13, 0.09, 3.46, 1.20)):
        m.box("sculpture", (0, y, -0.02 + (d - 0.95) * 0.35), (w, h, d), bevel=0.022, segments=4)
    m.box("ashlar", (0, 2.62, -0.36), (2.36, 0.90, 0.60), bevel=0.02, segments=3)
    # Carved keystone and swags.
    m.field("sculpture", lambda X, Y, Z: np.maximum(blend(blend(d_ellipsoid(X, Y, Z, (0, 1.62, 0.24), (0.115, 0.145, 0.09)), d_ellipsoid(X, Y, Z, (0, 1.56, 0.31), (0.050, 0.038, 0.05)), 0.03), np.sqrt((np.sqrt(X ** 2 + (Y - 1.62) ** 2) - 0.150) ** 2 + (Z - 0.22) ** 2) - 0.040 - 0.012 * np.sin(np.arctan2(X, Y - 1.62) * 14), 0.02), -np.minimum(np.minimum(d_ellipsoid(X, Y, Z, (0.045, 1.655, 0.335), (0.028, 0.018, 0.035)), d_ellipsoid(X, Y, Z, (-0.045, 1.655, 0.335), (0.028, 0.018, 0.035))), d_ellipsoid(X, Y, Z, (0, 1.525, 0.350), (0.032, 0.012, 0.04)))), (-0.22, 1.42, 0.12), (0.22, 1.82, 0.40), 0.0095, triangles=4200)
    for s in (-1, 1):
        for i in range(9):
            t = i / 8
            x = s * (0.24 + 0.60 * t)
            y = 1.74 - 0.11 * math.sin(t * math.pi)
            m.lathe("sculpture", [(0.0, -0.034), (0.030, -0.018), (0.036, 0), (0.028, 0.020), (0, 0.032)], at(x, y, 0.215, s=0.75 + 0.5 * math.sin(t * math.pi)), 12, smooth=80)
    # Grate, logs and embers.
    for i in range(7):
        m.rod("iron", (-0.51 + i * 0.17, 0.24, -0.35), (-0.51 + i * 0.17, 0.24, 0.12), 0.014, sides=8)
    for s in (-1, 1):
        m.tube("iron", [(s * 0.56, 0.10, 0.20), (s * 0.56, 0.24, 0.16), (s * 0.56, 0.48, 0.17), (s * 0.56, 0.54, 0.20)], [0.026, 0.020, 0.017, 0.030], sides=10, steps=5)
        m.lathe("brass", [(0.0, 0.05), (0.028, 0.036), (0.038, 0.012), (0.026, -0.012), (0.012, -0.022)], at(s * 0.56, 0.58, 0.20), 16)
    for i, (y, z, r) in enumerate(((0.32, -0.20, 0.085), (0.32, 0.0, 0.075), (0.45, -0.10, 0.070))):
        m.tube("bark", [(-0.50, y, z), (0.0, y + 0.02, z + 0.02), (0.48, y - 0.01, z)], r, sides=12, steps=4, wobble=0.2, seed=i)
    m.box("light:#ff5a14:2.2", (0, 0.205, -0.10), (1.05, 0.05, 0.46), bevel=0.01)
    m.save(0.45)


def piano():
    m = Model("piano")
    m.box("ebony", (0, 0.72, -0.13), (1.62, 1.28, 0.42), bevel=0.012, segments=3)
    m.box("ebony", (0, 1.385, -0.12), (1.74, 0.05, 0.50), bevel=0.016, segments=3)
    for s in (-1, 1):
        m.slab("ebony", rounded([(-0.36, 0.0), (0.16, 0.0), (0.16, 0.08), (0.10, 0.12), (0.10, 0.56), (0.40, 0.64), (0.44, 0.74), (0.42, 0.90), (0.32, 0.95), (0.10, 0.98), (0.08, 1.36), (-0.36, 1.36)], 0.035, 5), s * 0.80, s * 0.87, bevel=0.012, segments=3)
        m.lathe("ebony", [(0.040, 0.0), (0.046, 0.03), (0.026, 0.07), (0.034, 0.26), (0.050, 0.42), (0.030, 0.50), (0.048, 0.545), (0.048, 0.60)], at(s * 0.76, 0.02, 0.36), 20)
    m.box("ebony", (0, 0.655, 0.22), (1.62, 0.07, 0.42), bevel=0.010)
    m.box("ebony", (0, 0.722, 0.405), (1.62, 0.07, 0.030), bevel=0.008)
    whites = 36
    rnd = random.Random(7)
    for i in range(whites):
        x = -0.765 + i * 1.53 / (whites - 1)
        down = 0.010 if rnd.random() < 0.08 else 0
        m.box("bone", (x, 0.742 - down, 0.300), (0.0405, 0.024, 0.165), bevel=0.003)
        if i % 7 not in (2, 6) and i < whites - 1:
            m.box("ebony", (x + 0.0219, 0.764, 0.268), (0.021, 0.026, 0.100), bevel=0.004)
    m.box("carpet", (0, 0.763, 0.205), (1.56, 0.012, 0.018), bevel=0.003)
    # Raised fall, music desk, carved panels, pedals.
    m.box("ebony", (0, 0, 0), (1.56, 0.20, 0.022), at(0, 0.855, 0.180, rx=-14), bevel=0.006)
    m.box("ebony", (0, 0, 0), (0.86, 0.26, 0.020), at(0, 1.135, 0.115, rx=-15), bevel=0.008)
    m.box("ebony", (0, 1.005, 0.155), (0.90, 0.022, 0.075), bevel=0.006)
    m.box("paint_white", (0, 0, 0), (0.40, 0.23, 0.004), at(0.03, 1.140, 0.137, rx=-15), bevel=0)
    for i in range(7):
        m.box("ebony", (0, 0, 0), (0.34, 0.0035, 0.002), at(0.03, 1.215 - i * 0.026, 0.1415 + i * 0.0068, rx=-15), bevel=0)
    for x in (-0.60, 0.60):
        m.box("ebony", (x, 1.14, 0.085), (0.32, 0.30, 0.018), bevel=0.010, segments=3)
        m.tube("brass", [(x, 1.14, 0.10), (x, 1.10, 0.17), (x, 1.155, 0.205)], 0.0085, sides=8, steps=5)
        m.lathe("brass", [(0.010, 0), (0.030, 0.012), (0.030, 0.018), (0.015, 0.020), (0.015, 0.03)], at(x, 1.150, 0.205), 16)
        m.lathe("ceramic", [(0.013, 0), (0.013, 0.13), (0.004, 0.137), (0, 0.137)], at(x, 1.170, 0.205), 12)
        m.box("ebony", (x * 0.62, 0.34, 0.086), (0.62, 0.40, 0.016), bevel=0.010, segments=3)
    for x in (-0.07, 0.07):
        m.tube("brass", [(x, 0.09, 0.08), (x, 0.075, 0.18), (x, 0.055, 0.25)], [0.013, 0.015, 0.024], sides=10, steps=4)
    m.save(0.3)


def bed():
    m = Model("bed")
    # Iron ward bed, mattress sunk in the middle, stained sheet, a strap undone.
    for z, h in ((-1.0, 1.12), (0.98, 0.84)):
        m.tube("paint_white", [(-0.45, 0.0, z), (-0.45, h * 0.6, z), (-0.45, h - 0.14, z), (-0.36, h - 0.015, z), (0, h, z), (0.36, h - 0.015, z), (0.45, h - 0.14, z), (0.45, h * 0.6, z), (0.45, 0, z)], 0.0195, sides=12, steps=5)
        m.rod("paint_white", (-0.45, 0.42, z), (0.45, 0.42, z), 0.012, sides=10)
        for i in range(7):
            x = -0.33 + i * 0.11
            m.rod("paint_white", (x, 0.42, z), (x, h - 0.055 - 0.13 * (abs(x) / 0.36) ** 4, z), 0.0075, sides=8)
        for x in (-0.45, 0.45):
            m.rod("rubber", (x - 0.015, 0.035, z), (x + 0.015, 0.035, z), 0.038, sides=16, bevel=0.004)
            m.lathe("brass", [(0.022, -0.012), (0.026, 0), (0.022, 0.012)], at(x, 0.42, z), 14)
    for x in (-0.45, 0.45):
        m.rod("paint_white", (x, 0.36, -1.0), (x, 0.36, 0.98), 0.016, sides=10)

    def mattress(X, Y, Z):
        sag = 0.045 * np.exp(-(X / 0.30) ** 2 - ((Z + 0.1) / 0.55) ** 2)
        q = np.maximum(np.abs(X) / 0.435, np.maximum(np.abs(Y - 0.465 + sag) / 0.088, np.abs(Z) / 0.96))
        k = (np.abs(X / 0.435) ** 9 + np.abs((Y - 0.465 + sag) / 0.088) ** 5 + np.abs(Z / 0.96) ** 16) ** (1 / 7)
        return (k - 1) * 0.075 + noise(X, Y, Z, 6, 3) * 0.007 + np.sin(X * 34) * np.sin(Z * 26) * 0.0032
    m.field("mattress", mattress, (-0.48, 0.34, -1.0), (0.48, 0.60, 1.0), 0.020, triangles=5200)

    def pillow(X, Y, Z):
        x, z = np.abs(X) / 0.30, np.abs(Z + 0.74) / 0.19
        q = (x ** 3 + z ** 3) ** (1 / 3)
        dent = 0.030 * np.exp(-((X - 0.02) / 0.10) ** 2 - ((Z + 0.74) / 0.09) ** 2)
        return np.maximum(np.abs(Y - 0.605) - 0.075 * np.clip(1 - q ** 2.4, 0, 1) ** 0.5 + dent * (Y > 0.6), (q - 1) * 0.15) * 0.6 + noise(X, Y, Z, 12, 2) * 0.004
    m.field("cloth", pillow, (-0.34, 0.50, -0.96), (0.34, 0.70, -0.52), 0.014, triangles=2400)
    # Sheet thrown back, hanging to the floor on one side.
    nx, nz = 46, 30
    verts = []
    for j in range(nz):
        for i in range(nx):
            u, v = i / (nx - 1), j / (nz - 1)
            s = -0.62 + u * 1.55
            z = 0.02 + v * 0.92 + 0.10 * math.sin(u * 5) * (1 - v)
            fold = 0.020 * math.sin(s * 17 + z * 5) + 0.014 * math.sin(z * 21 + s * 4)
            if s < -0.455:
                p = (-0.462 - 0.018 * math.sin(z * 24), 0.555 + (s + 0.455) * 1.0, z)
            elif s > 0.455:
                p = (0.468 + 0.035 * math.sin(z * 19 + s * 3) + 0.02, max(0.03, 0.555 - (s - 0.455) * 1.12), z)
            else:
                p = (s, 0.565 + fold * 0.8 + 0.035 * (1 - v) ** 4 - 0.030 * math.exp(-(s / 0.3) ** 2), z)
            verts.append(p)
    m.add("cloth", verts, [(j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i) for j in range(nz - 1) for i in range(nx - 1)], smooth=70)
    m.tube("leather", [(-0.47, 0.40, -0.30), (-0.475, 0.55, -0.30), (-0.20, 0.572, -0.28), (0.12, 0.560, -0.34), (0.34, 0.585, -0.27)], 0.016, sides=8, steps=6, flat=0.4)
    m.save(0.3)


def fountain():
    m = Model("fountain")
    m.lathe("ashlar", [(1.42, 0.0), (1.42, 0.12), (1.30, 0.14)], sides=8, smooth=20, bevel=0.012)
    m.lathe("ashlar", [(1.26, 0.12), (1.26, 0.17), (1.18, 0.21), (1.16, 0.50), (1.22, 0.55), (1.30, 0.58), (1.31, 0.65), (1.26, 0.68), (1.08, 0.68), (1.03, 0.64), (1.02, 0.34), (0.0, 0.34)], sides=8, smooth=20, bevel=0.012, segments=3)
    for i in range(8):
        a = math.tau * (i + 0.5) / 8
        m.box("ashlar", (0, 0.355, 1.080), (0.62, 0.22, 0.03), at(ry=math.degrees(a)), bevel=0.012, segments=3)
    prof = [(0.34, 0.30), (0.34, 0.42), (0.26, 0.46), (0.15, 0.58), (0.13, 0.76), (0.19, 0.92), (0.15, 1.04), (0.12, 1.12), (0.22, 1.20), (0.52, 1.30), (0.66, 1.42), (0.68, 1.46), (0.64, 1.47), (0.50, 1.38), (0.14, 1.34), (0.09, 1.44), (0.115, 1.60), (0.075, 1.72), (0.13, 1.80), (0.29, 1.87), (0.345, 1.95), (0.32, 1.96), (0.22, 1.91), (0.05, 1.90), (0.045, 2.04)]
    m.lathe("stone", prof, sides=48, smooth=48, wobble=lambda a, y: 1 + (0.045 * abs(math.sin(a * 8)) if 1.2 < y < 1.47 or 1.8 < y < 1.96 else 0.025 * abs(math.sin(a * 6)) if y < 1.1 else 0))
    # Pineapple finial and four gargoyle spouts.
    m.lathe("stone", [(0.045, 2.04), (0.085, 2.09), (0.095, 2.16), (0.070, 2.26), (0.025, 2.32), (0, 2.33)], sides=30, smooth=30, wobble=lambda a, y: 1 + 0.07 * math.sin(a * 9 + y * 90) * math.sin(a * 9 - y * 90))
    for i in range(4):
        t = at(ry=45 + i * 90)
        m.field("stone", lambda X, Y, Z: np.maximum(blend(blend(d_ellipsoid(X, Y, Z, (0, 0.98, 0.21), (0.080, 0.088, 0.085)), d_ellipsoid(X, Y, Z, (0, 0.955, 0.285), (0.052, 0.040, 0.055)), 0.03), np.minimum(d_capsule(X, Y, Z, (0.055, 1.04, 0.20), (0.085, 1.10, 0.17), 0.020, 0.006), d_capsule(X, Y, Z, (-0.055, 1.04, 0.20), (-0.085, 1.10, 0.17), 0.020, 0.006)), 0.015), -np.minimum(d_ellipsoid(X, Y, Z, (0, 0.945, 0.335), (0.030, 0.016, 0.05)), np.minimum(d_ellipsoid(X, Y, Z, (0.034, 1.010, 0.285), (0.018, 0.012, 0.02)), d_ellipsoid(X, Y, Z, (-0.034, 1.010, 0.285), (0.018, 0.012, 0.02))))), (-0.12, 0.86, 0.10), (0.12, 1.13, 0.36), 0.0105, t, triangles=1500)
    m.save(0.4)


# --- Goods, stalls and laboratory ----------------------------------------------------

def bottle(m, material, at_, h=0.32, r=0.040, sides=12):
    m.lathe(material, [(0.0, 0.0), (r * 0.95, 0.0), (r, h * 0.05), (r, h * 0.56), (r * 0.82, h * 0.66), (r * 0.36, h * 0.76), (r * 0.34, h * 0.94), (r * 0.44, h * 0.95), (r * 0.44, h), (0.0, h)], at(*at_), sides, smooth=50)
    m.lathe("paint_white", [(r * 1.015, h * 0.18), (r * 1.015, h * 0.46)], at(*at_), sides)


def jar(m, at_, h, r, inside, lid="steel"):
    """Glass jar with something pale floating in it."""
    x, y, z = at_
    m.lathe("glass", [(r * 0.94, 0.0), (r, 0.015), (r, h * 0.76), (r * 0.80, h * 0.86), (r * 0.80, h * 0.88)], at(*at_), 14, smooth=50)
    m.lathe(lid, [(r * 0.86, h * 0.87), (r * 0.88, h * 0.89), (r * 0.88, h), (r * 0.80, h * 1.02), (0.0, h * 1.02)], at(*at_), 14)
    m.lathe(inside, [(0.0, h * 0.08), (r * 1.004, h * 0.08), (r * 1.004, h * 0.55), (0.0, h * 0.56)], at(*at_), 12, smooth=50)


def tin(m, material, at_, h, r):
    m.lathe("steel", [(0.0, 0.004), (r * 0.94, 0.0), (r, 0.004), (r, h * 0.08), (r * 0.985, h * 0.09), (r * 0.985, h * 0.91), (r, h * 0.92), (r, h), (r * 0.94, h - 0.004), (0.0, h - 0.008)], at(*at_), 14, smooth=30)
    m.lathe(material, [(r * 1.002, h * 0.12), (r * 1.002, h * 0.88)], at(*at_), 14)


def racks():
    for name, wide, high, levels, lab in (("shelf_store", 3.4, 3.0, 5, False), ("shelf_lab", 3.6, 2.6, 4, True)):
        m = Model(name)
        rnd = random.Random(len(name))
        frame = "steel" if lab else "wood"
        for x in (-wide / 2, 0.0, wide / 2):
            for z in (-0.26, 0.26):
                if lab:
                    m.slab(frame, [(z - 0.022, 0), (z + 0.022, 0), (z + 0.022, high), (z - 0.022, high)], x - 0.022, x + 0.022, bevel=0.003)
                    for k in range(int(high / 0.16)):
                        m.box("rubber", (x, 0.10 + k * 0.16, z + 0.0225), (0.010, 0.026, 0.001), bevel=0)
                else:
                    m.box(frame, (x, high / 2, z), (0.075, high, 0.075), bevel=0.007)
        for x in (-wide / 2, wide / 2):
            m.rod(frame, (x, 0.12, -0.26), (x, high * 0.52, 0.26), 0.012, sides=8)
            m.rod(frame, (x, high * 0.52, 0.26), (x, high * 0.95, -0.26), 0.012, sides=8)
        gap = (high - 0.16) / (levels - (0 if lab else 0.35))
        for level in range(levels):
            y = 0.14 + level * gap
            m.box(frame, (0, y, 0), (wide + 0.05, 0.034, 0.58), bevel=0.006)
            m.box(frame, (0, y - 0.004, 0.292), (wide + 0.05, 0.055, 0.014), bevel=0.003)
            y += 0.018
            x = -wide / 2 + 0.16
            while x < wide / 2 - 0.16:
                pick = rnd.random()
                room = gap - 0.09
                if pick < 0.13:
                    x += rnd.uniform(0.12, 0.30)
                elif lab and pick < 0.45 or not lab and pick < 0.30:
                    r = rnd.uniform(0.060, 0.105)
                    jar(m, (x + r, y, rnd.uniform(-0.06, 0.12)), min(room, rnd.uniform(0.20, 0.36)), r, rnd.choice(("flesh", "brass", "coral") if lab else ("brass", "petal", "leaf")), "steel" if lab else "rust")
                    x += r * 2 + 0.03
                elif pick < 0.62:
                    r = rnd.uniform(0.045, 0.062)
                    colour = rnd.choice(("shell", "oilskin", "paint_white", "brass"))
                    for row in range(rnd.randrange(1, 3)):
                        for col in range(2):
                            tin(m, colour, (x + r + col * (r * 2 + 0.008), y + row * 0.125, rnd.uniform(0.02, 0.10)), 0.122, r)
                    x += r * 4 + 0.05
                elif pick < 0.76:
                    for col in range(rnd.randrange(2, 4)):
                        bottle(m, rnd.choice(("glass", "brass", "glass")), (x + 0.045, y, rnd.uniform(-0.05, 0.14)), min(room, rnd.uniform(0.26, 0.34)), 0.038)
                        x += 0.092
                else:
                    w, h = rnd.uniform(0.20, 0.42), rnd.uniform(0.16, min(room, 0.32))
                    tone = "paint_white" if lab and rnd.random() < 0.5 else "cardboard"
                    turn = at(x + w / 2, y + h / 2, 0.02, ry=rnd.uniform(-8, 8))
                    m.box(tone, (0, 0, 0), (w, h, 0.36), turn, bevel=0.006)
                    m.box("rope", (0, h / 2 + 0.001, 0), (w * 1.004, 0.002, 0.045), turn, bevel=0)
                    m.box("shell" if tone == "paint_white" else "paint_white", (0, 0, 0.181), (w * 0.45, h * 0.40, 0.002), turn, bevel=0)
                    x += w + 0.04
        m.save(0.25)


def bookcase():
    m = Model("bookcase")
    rnd = random.Random(11)
    w, h = 3.2, 3.6
    m.box("panel", (0, h / 2, -0.21), (w, h, 0.05), bevel=0)
    for s in (-1, 1):
        m.box("panel", (s * w / 2, h / 2, 0), (0.10, h, 0.48), bevel=0.01)
        for z, d in ((0.245, 0.03), (0.262, 0.018)):
            m.box("panel", (s * w / 2, h / 2 + 0.05, z), (0.13 if d > 0.02 else 0.075, h - 0.42, d), bevel=0.007)
        m.box("panel", (s * w / 2, 0.16, 0.02), (0.19, 0.32, 0.56), bevel=0.014)
        m.lathe("panel", [(0.0, -0.05), (0.035, -0.035), (0.05, 0), (0.035, 0.035), (0, 0.05)], at(s * w / 2, h + 0.20, 0.10), 14)
    m.box("panel", (0, 0.10, 0.02), (w, 0.20, 0.52), bevel=0.012)
    for y, z, d, t in ((h, 0.02, 0.58, 0.07), (h + 0.065, 0.04, 0.66, 0.06), (h + 0.125, 0.05, 0.74, 0.05)):
        m.box("panel", (0, y, z), (w + d - 0.36, t, d), bevel=0.014, segments=3)
    for level in range(6):
        y = 0.22 + level * 0.555
        m.box("panel", (0, y, 0), (w, 0.036, 0.44), bevel=0.004)
        y += 0.018
        x = -w / 2 + 0.07
        while x < w / 2 - 0.10:
            pick = rnd.random()
            if pick < 0.05:
                x += rnd.uniform(0.05, 0.16)
                continue
            if pick < 0.09 and x < w / 2 - 0.45:
                for k in range(rnd.randrange(2, 5)):
                    m.box(rnd.choice(("leather", "carpet", "timber")), (x + 0.14, y + 0.022 + k * 0.044, 0.04), (rnd.uniform(0.24, 0.28), 0.040, 0.20), bevel=0.006)
                x += 0.32
                continue
            # A run of the same edition, then a loner.
            same = rnd.choice((1, 1, 1, 2, 4, 6))
            tone = rnd.choice(("leather", "leather", "carpet", "timber", "oilskin", "cloth"))
            tall, thick, deep = rnd.uniform(0.26, 0.44), rnd.uniform(0.026, 0.066), rnd.uniform(0.20, 0.27)
            lean = rnd.uniform(4, 12) if same == 1 and rnd.random() < 0.16 else 0.0
            for _ in range(same):
                if x > w / 2 - 0.12:
                    break
                turn = at(x + thick / 2 + math.sin(math.radians(lean)) * tall / 2, y + tall / 2, 0.05 + rnd.uniform(-0.015, 0.02), rz=-lean)
                spine = [(-thick / 2, -deep / 2), (thick / 2, -deep / 2), (thick / 2, deep / 2 - 0.012), (0, deep / 2), (-thick / 2, deep / 2 - 0.012)]
                m.loft(tone, [[(px, py, pz) for px, pz in spine] for py in (-tall / 2, tall / 2)], turn, smooth=70)
                m.box("paint_white", (0, tall / 2 - 0.004, -0.004), (thick * 0.72, 0.012, deep * 0.9), turn, bevel=0)
                for band in (-0.32, 0.33):
                    m.box("brass", (0, tall * band, deep / 2 - 0.005), (thick * 0.95, 0.006, 0.011), turn, bevel=0)
                x += thick + 0.003 + math.sin(math.radians(lean)) * tall
    m.save(0.2)


def stalls():
    m = Model("stall")
    rnd = random.Random(5)
    for i in range(10):
        m.box("wood", (-1.35 + i * 0.30, 0.46, 0.46), (0.285, 0.84, 0.030), bevel=0.006)
    m.box("timber", (0, 0.46, 0.0), (2.9, 0.86, 0.86), bevel=0)
    for x in (-1.45, 1.45):
        for z in (-0.44, 0.44):
            m.box("timber", (x, 1.18, z), (0.075, 2.36 + (0.5 if z < 0 else 0), 0.075), bevel=0.008)
    # Tilted crates with fruit gone soft.
    for i in range(4):
        x = -1.08 + i * 0.72
        tray = at(x, 1.00, 0.02, rx=14)
        for s in (-1, 1):
            m.box("wood", (s * 0.33, 0.05, 0), (0.018, 0.15, 0.86), tray, bevel=0.003)
            m.box("wood", (0, 0.05, s * 0.43), (0.67, 0.15, 0.018), tray, bevel=0.003)
        m.box("wood", (0, -0.02, 0), (0.67, 0.02, 0.86), tray, bevel=0)
        for col in range(4):
            for row in range(5):
                c = (-0.235 + col * 0.157 + rnd.uniform(-0.012, 0.012), 0.065 + rnd.uniform(0, 0.02), -0.32 + row * 0.16 + rnd.uniform(-0.012, 0.012))
                r = rnd.uniform(0.066, 0.080)
                if i == 1:
                    m.lathe("leaf", [(0.0, -r), (r * 0.8, -r * 0.7), (r * 1.15, 0), (r * 0.95, r * 0.7), (r * 0.3, r * 0.95), (0, r * 0.8)], tray @ at(*c, rx=rnd.uniform(-20, 20)), 12, smooth=60, wobble=lambda a, y: 1 + 0.10 * math.sin(a * 5 + y * 30))
                else:
                    tone = ("petal", "", "brass", "rust")[i]
                    m.lathe(tone, [(0.0, -r * 0.92), (r * 0.62, -r * 0.82), (r, -r * 0.1), (r * 0.80, r * 0.66), (r * 0.30, r * 0.88), (0.0, r * 0.70)], tray @ at(*c, rx=rnd.uniform(-40, 40), rz=rnd.uniform(-40, 40)), 12, smooth=80)
    # Awning with a scalloped edge, sagging between the ribs.
    n = 45
    rows = []
    for j in range(8):
        t = j / 6
        row = []
        for i in range(n):
            u = i / (n - 1)
            sag = 0.05 * math.sin(math.pi * min(t, 1)) * abs(math.sin(u * math.pi * 4))
            y = 2.90 - 0.66 * min(t, 1.0) - sag
            z = -0.62 + 1.46 * min(t, 1.0)
            if j == 7:
                y -= 0.10 + 0.07 * abs(math.sin(u * math.pi * 10))
                z += 0.015
            row.append((-1.72 + u * 3.44, y, z))
        rows.append(row)
    m.loft("awning", rows, closed=False, caps=False, smooth=50)
    m.rod("timber", (-1.7, 2.22, 0.82), (1.7, 2.22, 0.82), 0.022, sides=8)
    # Hanging scale.
    m.rod("iron", (0.95, 2.30, 0.55), (0.95, 1.98, 0.55), 0.005, sides=6)
    m.lathe("paint_white", [(0.0, -0.02), (0.11, -0.02), (0.115, 0.0), (0.11, 0.02), (0.0, 0.02)], at(0.95, 1.88, 0.55, rx=90), 20)
    for k in range(3):
        a = math.tau * k / 3
        m.rod("iron", (0.95, 1.78, 0.55), (0.95 + math.sin(a) * 0.17, 1.48, 0.55 + math.cos(a) * 0.17), 0.003, sides=5)
    m.lathe("steel", [(0.0, 1.40), (0.10, 1.41), (0.18, 1.47), (0.185, 1.485), (0.175, 1.475), (0.10, 1.42), (0, 1.41)], at(0.95, 0, 0.55), 20)
    m.save(0.3)

    m = Model("booth")
    for i in range(12):
        m.box("paint_red" if i % 2 else "paint_white", (-1.512 + i * 0.275, 0.52, 0.62), (0.268, 0.94, 0.03), bevel=0.006)
    m.box("timber", (0, 0.50, 0.35), (3.2, 0.94, 0.46), bevel=0)
    m.box("wood", (0, 1.03, 0.42), (3.5, 0.055, 0.66), bevel=0.012, segments=3)
    for x in (-1.6, 1.6):
        m.lathe("paint_white", [(0.075, 0.0), (0.075, 0.08), (0.05, 0.12), (0.045, 1.0), (0.062, 1.05), (0.045, 1.10), (0.040, 2.70), (0.07, 2.76), (0.07, 2.86)], at(x, 0, 0.72), 18, wobble=lambda a, y: 1 + 0.10 * math.sin(a * 3 + y * 16))
        m.box("paint_white", (x, 1.45, -0.55), (0.10, 2.90, 0.10), bevel=0.01)
    m.box("oilskin", (0, 1.95, -0.60), (3.2, 1.90, 0.03), bevel=0)
    for y in (1.35, 1.95):
        m.box("wood", (0, y, -0.44), (3.1, 0.030, 0.26), bevel=0.004)
    # Striped canopy with a gilded valance and bulbs.
    for i in range(12):
        x0, x1 = -1.80 + i * 0.30, -1.50 + i * 0.30
        tone = "paint_red" if i % 2 else "cloth"
        rows = []
        for j in range(8):
            t = min(j / 6, 1.0)
            y = 3.95 - 1.10 * t ** 0.85 - 0.05 * math.sin(math.pi * t)
            z = -0.66 + 1.70 * t
            ring = []
            for k in range(7):
                u = k / 6
                drop = (0.16 + 0.13 * math.sin(math.pi * u)) if j == 7 else 0
                ring.append((x0 + (x1 - x0) * u, y - drop + 0.022 * math.sin(math.pi * u), z + (0.02 if j == 7 else 0)))
            rows.append(ring)
        m.loft(tone, rows, closed=False, caps=False, smooth=50)
        m.lathe("light:%s:3.2" % ("#ffd24a" if i % 2 else "#ff6a5a"), [(0.0, -0.05), (0.032, -0.03), (0.040, 0.0), (0.022, 0.035), (0.018, 0.055)], at(x0 + 0.15, 2.52, 1.07), 10, smooth=80)
    # Prizes: a row of bears, targets above.
    for i in range(5):
        bear(m, at(-1.2 + i * 0.6, 1.365, -0.42, ry=(i * 37) % 40 - 20, s=0.86), ("cardboard", "petal", "mattress", "leather", "cloth")[i], i)
    for i in range(6):
        t = at(-1.25 + i * 0.5, 2.28, -0.56, rx=90)
        for r, y, tone in ((0.19, 0.0, "paint_white"), (0.145, 0.006, "paint_red"), (0.095, 0.010, "paint_white"), (0.045, 0.014, "paint_red")):
            m.lathe(tone, [(r, y), (r, y + 0.012), (0.0, y + 0.012)], t, 24)
    m.save(0.3)

    m = Model("popcorn")
    m.box("paint_red", (0, 0.72, 0), (1.26, 0.66, 0.74), bevel=0.02, segments=3)
    for s in (-1, 1):
        m.box("paint_white", (0, 0.72, s * 0.375), (1.06, 0.46, 0.012), bevel=0.004)
        m.box("paint_red", (0, 0.72, s * 0.383), (0.98, 0.38, 0.010), bevel=0.003)
    m.box("brass", (0, 1.07, 0), (1.34, 0.045, 0.82), bevel=0.012)
    for x in (-0.58, 0.58):
        for z in (-0.32, 0.32):
            m.lathe("brass", [(0.026, 1.09), (0.026, 1.13), (0.016, 1.15), (0.016, 1.86), (0.026, 1.88), (0.026, 1.92)], at(x, 0, z), 12)
    m.field("mattress", lambda X, Y, Z: np.maximum(d_ellipsoid(X, Y, Z, (0.05, 1.05, 0), (0.60, 0.46, 0.34)) + noise(X, Y, Z, 19, 2) * 0.030 + noise(X, Y, Z, 38, 3) * 0.018, np.abs(X) - 0.575), (-0.6, 1.08, -0.35), (0.6, 1.56, 0.35), 0.017, triangles=4200)
    m.lathe("steel", [(0.0, 0.0), (0.13, 0.0), (0.16, 0.05), (0.16, 0.16), (0.15, 0.17)], at(-0.18, 1.62, 0, rz=16), 22)
    m.rod("steel", (-0.18, 1.78, 0), (-0.18, 1.90, 0), 0.010, sides=8)
    m.box("light:#ffe2a0:1.3", (0, 1.895, 0), (0.98, 0.012, 0.5), bevel=0)
    m.box("paint_red", (0, 1.94, 0), (1.34, 0.06, 0.82), bevel=0.012)
    rows = [[(x * k, y, z * k) for x, z in rounded([(-0.74, -0.46), (0.74, -0.46), (0.74, 0.46), (-0.74, 0.46)], 0.08, 5)] for k, y in ((1.0, 1.95), (0.96, 2.02), (0.55, 2.24), (0.16, 2.36), (0.10, 2.38))]
    m.loft("carpet", rows, smooth=40)
    m.lathe("brass", [(0.05, 2.37), (0.02, 2.42), (0.045, 2.47), (0.0, 2.54)], sides=14)
    for s in (-1, 1):
        x, z = 0.30, s * 0.46
        for r, w in ((0.36, 0.017), (0.31, 0.008)):
            m.tube("brass", [(x + math.cos(a) * r, 0.38 + math.sin(a) * r, z) for a in np.linspace(0, math.tau, 41)], w, sides=8, steps=1)
        for k in range(12):
            a = math.tau * k / 12
            m.rod("paint_red", (x, 0.38, z), (x + math.cos(a) * 0.345, 0.38 + math.sin(a) * 0.345, z), 0.008, sides=6)
        m.lathe("brass", [(0.05, -0.03), (0.05, 0.02), (0.02, 0.045), (0, 0.05)], at(x, 0.38, z, rx=90 * s), 14)
        m.tube("brass", [(-0.62, 0.95, s * 0.28), (-0.80, 1.00, s * 0.28), (-0.98, 0.98, s * 0.28)], 0.017, sides=8, steps=4)
        m.rod("timber", (-0.52, 0.0, s * 0.30), (-0.50, 0.42, s * 0.30), 0.028, sides=8)
    m.rod("timber", (-0.98, 0.98, -0.32), (-0.98, 0.98, 0.32), 0.024, sides=10)
    m.save(0.3)


def bear(m, t, tone, seed):
    """Fairground bear, a little crushed."""
    def body(X, Y, Z):
        d = d_ellipsoid(X, Y, Z, (0, 0.17, 0), (0.115, 0.135, 0.095))
        d = blend(d, d_ellipsoid(X, Y, Z, (0.008 * seed, 0.355, 0.012), (0.095, 0.088, 0.085)), 0.022)
        d = blend(d, d_ellipsoid(X, Y, Z, (0.008 * seed, 0.335, 0.090), (0.044, 0.036, 0.035)), 0.012)
        for s in (-1, 1):
            d = blend(d, d_ellipsoid(X, Y, Z, (s * 0.074 + 0.008 * seed, 0.432, 0.0), (0.035, 0.036, 0.020)), 0.010)
            d = blend(d, d_capsule(X, Y, Z, (s * 0.10, 0.235, 0.02), (s * 0.165, 0.135, 0.075), 0.040, 0.036), 0.012)
            d = blend(d, d_capsule(X, Y, Z, (s * 0.068, 0.050, 0.04), (s * 0.105, 0.045, 0.165), 0.047, 0.043), 0.014)
        return d + noise(X, Y, Z, 48, seed) * 0.004
    m.field(tone, body, (-0.24, -0.01, -0.12), (0.28, 0.49, 0.23), 0.0145, t, triangles=1500)
    for s in (-1, 1):
        m.lathe("rubber", [(0.011, 0), (0.008, 0.007), (0, 0.010)], t @ at(s * 0.034 + 0.008 * seed, 0.378, 0.088, rx=90), 8, smooth=80)
    m.lathe("rubber", [(0.015, 0), (0.010, 0.010), (0, 0.013)], t @ at(0.008 * seed, 0.350, 0.120, rx=90), 8, smooth=80)


def bar():
    m = Model("bar")
    m.box("panel", (0, 0.56, 0.18), (4.2, 1.06, 0.50), bevel=0.008)
    m.box("panel", (0, 0.07, 0.24), (4.26, 0.14, 0.56), bevel=0.012)
    for i in range(6):
        x = -1.75 + i * 0.70
        for w, h, z in ((0.58, 0.74, 0.440), (0.44, 0.60, 0.452)):
            m.box("panel", (x, 0.58, z), (w, h, 0.022), bevel=0.010, segments=3)
        m.lathe("panel", [(0.035, 0.16), (0.045, 0.20), (0.028, 0.26), (0.034, 0.60), (0.026, 0.92), (0.042, 0.98), (0.042, 1.04)], at(x + 0.35, 0, 0.455), 14)
    m.box("wood", (0, 1.13, 0.27), (4.42, 0.055, 0.80), bevel=0.018, segments=3)
    m.box("wood", (0, 1.085, 0.27), (4.32, 0.040, 0.72), bevel=0.010)
    m.rod("brass", (-2.1, 0.20, 0.62), (2.1, 0.20, 0.62), 0.024, sides=12)
    for x in (-1.9, -0.65, 0.65, 1.9):
        m.tube("brass", [(x, 0.20, 0.62), (x, 0.13, 0.56), (x, 0.13, 0.45)], 0.014, sides=8, steps=3)
    for i in range(4):
        x = -1.5 + i
        m.lathe("chrome", [(0.20, 0.0), (0.20, 0.018), (0.05, 0.05), (0.028, 0.07), (0.028, 0.70)], at(x, 0, 0.98), 24)
        m.tube("chrome", [(x + math.cos(a) * 0.15, 0.27, 0.98 + math.sin(a) * 0.15) for a in np.linspace(0, math.tau, 25)], 0.010, sides=7, steps=1)
        m.rod("chrome", (x - 0.15, 0.27, 0.98), (x + 0.15, 0.27, 0.98), 0.008, sides=6)
        m.lathe("chrome", [(0.19, 0.70), (0.195, 0.715), (0.195, 0.745)], at(x, 0, 0.98), 26)
        m.lathe("leather", [(0.190, 0.735), (0.205, 0.765), (0.195, 0.80), (0.150, 0.815), (0.0, 0.812)], at(x, 0, 0.98), 26, smooth=60)
    # Back shelves, mirror, bottles; beer taps and glasses on the counter.
    m.box("panel", (0, 1.95, -0.74), (4.3, 1.70, 0.05), bevel=0.01)
    m.box("chrome", (0, 1.95, -0.712), (3.9, 1.36, 0.006), bevel=0)
    rnd = random.Random(3)
    for level, y in enumerate((1.50, 2.05)):
        m.box("wood", (0, y, -0.60), (4.1, 0.034, 0.24), bevel=0.006)
        m.box("barlight", (0, y - 0.022, -0.50), (4.0, 0.010, 0.02), bevel=0)
        for i in range(24):
            if rnd.random() < 0.10:
                continue
            bottle(m, rnd.choice(("glass", "brass", "leaf", "shell", "glass", "petal")), (-1.93 + i * 0.168, y + 0.017, -0.60 + rnd.uniform(-0.04, 0.04)), rnd.uniform(0.27, 0.38), rnd.uniform(0.034, 0.050), 10)
    m.tube("brass", [(-0.50, 1.15, 0.12), (-0.50, 1.45, 0.12), (-0.38, 1.52, 0.12), (0.18, 1.52, 0.12), (0.30, 1.45, 0.12), (0.30, 1.15, 0.12)], 0.030, sides=14, steps=5)
    for i in range(3):
        x = -0.35 + i * 0.25
        m.tube("brass", [(x, 1.50, 0.13), (x, 1.48, 0.24), (x, 1.40, 0.26)], 0.012, sides=8, steps=4)
        m.lathe("ebony", [(0.010, 0.0), (0.020, 0.03), (0.024, 0.12), (0.012, 0.15), (0, 0.155)], at(x, 1.54, 0.13), 10)
    for x, z in ((1.0, 0.35), (1.14, 0.25), (-1.35, 0.4), (1.75, 0.3)):
        m.lathe("glass", [(0.032, 0.0), (0.036, 0.13), (0.034, 0.13), (0.030, 0.01)], at(x, 1.158, z), 14)
    m.save(0.3)


def lab():
    m = Model("tank")
    # Machined base and lid around a cylinder of liquid, with a specimen.
    m.lathe("plate", [(0.0, 0.0), (0.90, 0.0), (0.92, 0.03), (0.92, 0.10), (0.86, 0.13), (0.84, 0.40), (0.88, 0.43), (0.88, 0.50), (0.74, 0.56), (0.70, 0.62), (0.0, 0.62)], sides=48, smooth=28)
    m.lathe("plate", [(0.0, 2.74), (0.70, 2.74), (0.74, 2.80), (0.88, 2.86), (0.88, 2.95), (0.83, 2.98), (0.80, 3.14), (0.66, 3.28), (0.34, 3.36), (0.30, 3.50), (0.0, 3.50)], sides=48, smooth=28)
    for y in (0.62, 1.68, 2.72):
        m.lathe("steel", [(0.60, -0.035), (0.665, -0.035), (0.672, 0.0), (0.665, 0.035), (0.60, 0.035)], at(0, y, 0), 48)
    for i in range(6):
        a = math.tau * (i + 0.5) / 6
        x, z = math.sin(a) * 0.71, math.cos(a) * 0.71
        m.rod("steel", (x, 0.50, z), (x, 2.90, z), 0.026, sides=12)
        for y in (0.56, 2.82):
            m.rod("iron", (x, y - 0.02, z), (x, y + 0.02, z), 0.050, sides=8)
    for i in range(14):
        a = math.tau * i / 14
        m.rod("iron", (math.sin(a) * 0.80, 0.52, math.cos(a) * 0.80), (math.sin(a) * 0.80, 0.545, math.cos(a) * 0.80), 0.020, sides=6)
    m.box("iron", (0, 0.27, 0.845), (0.46, 0.22, 0.06), bevel=0.012)
    m.box("light:#7affd0:1.4", (-0.08, 0.29, 0.878), (0.22, 0.11, 0.006), bevel=0)
    for i in range(3):
        m.lathe("light:%s:2.0" % ("#ff5a4a", "#ffd24a", "#6aff9a")[i], [(0.014, 0), (0.010, 0.010), (0, 0.013)], at(0.10 + i * 0.045, 0.31, 0.876, rx=90), 8)
    for s in (-1, 1):
        m.tube("rubber", [(s * 0.80, 0.30, 0.30), (s * 1.10, 0.28, 0.42), (s * 1.18, 0.05, 0.50), (s * 1.5, 0.03, 0.2), (s * 1.6, 0.03, -0.6)], 0.045, sides=10, steps=6)
        m.tube("copper", [(s * 0.50, 3.20, 0.40), (s * 0.62, 3.55, 0.45), (s * 0.55, 3.9, 0.10), (s * 0.55, 5.4, -0.10)], 0.035, sides=10, steps=6)
    m.tube("rust", [(0, 3.45, 0), (0, 5.4, 0)], 0.14, sides=20, steps=1)

    def specimen(X, Y, Z):
        d = d_ellipsoid(X, Y, Z, (0, 2.22, 0.10), (0.145, 0.175, 0.170))
        d = blend(d, d_ellipsoid(X, Y, Z, (0, 2.10, 0.20), (0.075, 0.075, 0.065)), 0.04)
        for s in (-1, 1):
            d = np.maximum(d, -d_ellipsoid(X, Y, Z, (s * 0.052, 2.185, 0.268), (0.034, 0.024, 0.04)))
        d = blend(d, d_path(X, Y, Z, [(0, 2.08, 0.02), (0, 1.88, -0.06), (0, 1.58, -0.10), (0, 1.34, -0.02)], [0.055, 0.135, 0.120, 0.115], 5), 0.05)
        d = d + np.sin(Y * 62) * 0.006 * np.interp(Y, [1.45, 1.55, 1.85, 1.92], [0, 1, 1, 0])
        for s in (-1, 1):
            d = blend(d, d_path(X, Y, Z, [(s * 0.13, 1.93, -0.03), (s * 0.27, 1.70, 0.05), (s * 0.17, 1.56, 0.25), (s * 0.05, 1.70, 0.30)], [0.055, 0.040, 0.033, 0.026], 5), 0.03)
            d = blend(d, d_path(X, Y, Z, [(s * 0.08, 1.36, 0.0), (s * 0.17, 1.44, 0.28), (s * 0.13, 1.10, 0.18), (s * 0.10, 0.92, 0.24)], [0.085, 0.060, 0.042, 0.026], 5), 0.04)
            for f in range(3):
                d = blend(d, d_capsule(X, Y, Z, (s * 0.05, 1.70, 0.30), (s * (0.02 + f * 0.03), 1.82 + 0.01 * f, 0.31), 0.013, 0.006), 0.008)
        return d + noise(X, Y, Z, 14, 6) * 0.012
    m.field("specimen", specimen, (-0.36, 0.86, -0.28), (0.36, 2.44, 0.42), 0.0165, triangles=9000)
    m.tube("specimen", [(0, 1.50, 0.02), (0.10, 1.32, 0.30), (-0.16, 1.60, 0.40), (0.05, 2.0, 0.36), (0.2, 2.74, 0.1)], [0.022, 0.020, 0.018, 0.016, 0.02], sides=8, steps=7)
    m.save(0.35)

    m = Model("vat")
    m.lathe("copper", [(0.0, 0.16), (0.80, 0.16), (1.02, 0.30), (1.10, 0.55), (1.12, 1.10), (1.10, 1.70), (1.05, 1.96), (1.10, 2.00), (1.14, 2.04), (1.12, 2.08), (1.03, 2.07), (1.00, 1.90), (0.0, 1.90)], sides=56, smooth=40)
    for y in (0.62, 1.55):
        m.lathe("iron", [(1.10, -0.045), (1.135, -0.045), (1.135, 0.045), (1.10, 0.045)], at(0, y, 0), 56)
        for i in range(20):
            a = math.tau * i / 20
            m.lathe("iron", [(0.018, 0), (0.014, 0.012), (0, 0.016)], at(math.sin(a) * 1.13, y, math.cos(a) * 1.13, ry=math.degrees(a)) @ at(rx=90), 8, smooth=80)
    for i in range(4):
        a = math.pi / 4 + i * math.pi / 2
        m.tube("iron", [(math.sin(a) * 0.95, 0.50, math.cos(a) * 0.95), (math.sin(a) * 1.10, 0.25, math.cos(a) * 1.10), (math.sin(a) * 1.06, 0.0, math.cos(a) * 1.06)], [0.06, 0.045, 0.07], sides=10, steps=4)
    m.lathe("brass", [(0.16, 0), (0.165, 0.03), (0.145, 0.045), (0.14, 0.035), (0.0, 0.035)], at(0, 1.12, 1.10, rx=90), 28)
    m.box("shell", (0.03, 1.15, 1.142), (0.10, 0.010, 0.004), at(), bevel=0)
    m.tube("copper", [(0.55, 0.20, 0.72), (0.62, 0.14, 0.98), (0.62, 0.30, 1.15), (0.62, 0.42, 1.20), (0.62, 0.40, 1.34), (0.62, 0.30, 1.36)], 0.035, sides=12, steps=5)
    m.tube("iron", [(0.62 + math.cos(a) * 0.08, 0.55, 1.20 + math.sin(a) * 0.08) for a in np.linspace(0, math.tau, 17)], 0.010, sides=6, steps=1)
    m.rod("iron", (0.62, 0.42, 1.20), (0.62, 0.56, 1.20), 0.012, sides=8)
    m.tube("copper", [(-0.9, 2.0, -0.4), (-1.15, 2.5, -0.5), (-1.1, 3.4, -0.6), (-1.1, 5.2, -0.6)], 0.075, sides=16, steps=6)
    m.save(0.35)

    m = Model("cage")
    m.box("iron", (0, 0.05, 0), (3.1, 0.08, 1.24), bevel=0.01)
    m.box("iron", (0, 2.72, 0), (3.1, 0.08, 1.24), bevel=0.01)
    for z in (-0.55, 0.55):
        for x in (-1.5, 1.5):
            m.box("iron", (x, 1.38, z), (0.075, 2.62, 0.075), bevel=0.008)
    for i in range(17):
        x = -1.36 + i * 0.17
        if 10 <= i <= 14:
            continue
        # Two bars bent apart from the inside.
        bow = {4: -0.09, 5: 0.10}.get(i, 0.0)
        m.tube("iron", [(x, 0.08, 0.55), (x + bow * 0.4, 0.75, 0.55 + abs(bow) * 0.3), (x + bow, 1.30, 0.55 + abs(bow) * 0.9), (x + bow * 0.3, 1.95, 0.55 + abs(bow) * 0.2), (x, 2.70, 0.55)], 0.017, sides=8, steps=1 if not bow else 5)
    for x in (-1.5, 1.5):
        for i in range(5):
            m.rod("iron", (x, 0.08, -0.38 + i * 0.19), (x, 2.70, -0.38 + i * 0.19), 0.016, sides=8)
    for y in (0.62, 2.10):
        m.box("iron", (-0.62, y, 0.55), (1.72, 0.055, 0.020), bevel=0.004)
    # Door ajar, with its lock.
    door = at(1.10, 0, 0.55, ry=-34)
    for x in (0.0, -0.80):
        m.box("rust", (x, 1.38, 0), (0.055, 2.50, 0.045), door, bevel=0.006)
    for y in (0.16, 1.30, 2.60):
        m.box("rust", (-0.40, y, 0), (0.80, 0.060, 0.045), door, bevel=0.006)
    for i in range(5):
        m.rod("rust", (-0.13 - i * 0.135, 0.16, 0), (-0.13 - i * 0.135, 2.60, 0), 0.015, sides=8, m=door)
    m.box("steel", (-0.74, 1.30, 0.035), (0.15, 0.20, 0.05), door, bevel=0.010)
    m.tube("steel", [(-0.76, 1.20, 0.08), (-0.76, 1.08, 0.09), (-0.72, 1.02, 0.09), (-0.68, 1.08, 0.09), (-0.68, 1.12, 0.09)], 0.010, sides=7, steps=4, m=door)
    # What is left inside.
    for x, z, turn in ((-0.9, -0.1, 30), (0.3, 0.15, -50)):
        skull(m, at(x, 0.09, z, ry=turn, rx=-8))
    rnd = random.Random(6)
    for i in range(9):
        x, z, a = rnd.uniform(-1.2, 0.9), rnd.uniform(-0.35, 0.35), rnd.uniform(0, math.tau)
        w = Vector((math.cos(a), 0, math.sin(a))) * rnd.uniform(0.10, 0.19)
        c = Vector((x, 0.115 + 0.02 * (i % 2), z))
        m.tube("bone", [c - w * 1.05, c - w * 0.85, c, c + w * 0.85, c + w * 1.05], [0.024, 0.015, 0.012, 0.015, 0.026], sides=7, steps=3)
    m.tube("iron", [(-1.44, 1.2, -0.3), (-1.30, 0.6, -0.2), (-1.0, 0.13, 0.0), (-0.6, 0.11, 0.1)], 0.014, sides=6, steps=6)
    m.save(0.3)


def skull(m, t):
    def body(X, Y, Z):
        d = d_ellipsoid(X, Y, Z, (0, 0.115, -0.015), (0.072, 0.078, 0.092))
        d = blend(d, d_ellipsoid(X, Y, Z, (0, 0.062, 0.050), (0.046, 0.048, 0.040)), 0.022)
        d = blend(d, d_ellipsoid(X, Y, Z, (0, 0.024, 0.048), (0.038, 0.022, 0.036)), 0.010)
        cut = d_ellipsoid(X, Y, Z, (0, 0.072, 0.095), (0.011, 0.017, 0.020))
        for s in (-1, 1):
            cut = np.minimum(cut, d_ellipsoid(X, Y, Z, (s * 0.030, 0.098, 0.078), (0.021, 0.019, 0.026)))
            d = blend(d, d_capsule(X, Y, Z, (s * 0.056, 0.080, 0.050), (s * 0.066, 0.080, 0.0), 0.009), 0.008)
        d = np.maximum(d, -cut)
        return np.maximum(d, -(np.abs(Y - 0.040) - 0.0022 - 0.0016 * np.cos(X * 480)) * (Z > 0.055) - 0.02 * (Z <= 0.055))
    m.field("bone", body, (-0.09, -0.01, -0.12), (0.09, 0.20, 0.10), 0.0062, t, triangles=2400)


def office():
    m = Model("monitor")
    rnd = random.Random(2)
    front = [(x, y) for x, y in rounded([(-0.29, -0.23), (0.29, -0.23), (0.29, 0.23), (-0.29, 0.23)], 0.03, 5)]
    m.loft("mattress", [[(x * k, 0.33 + y * k + dy, z) for x, y in front] for z, k, dy in ((0.20, 0.98, 0), (0.215, 1.0, 0), (0.05, 1.0, 0), (-0.02, 0.94, 0), (-0.26, 0.62, -0.03), (-0.28, 0.60, -0.03))], smooth=35, bevel=0.004, cuts=[box((0, 0.345, 0.24), (0.47, 0.35, 0.12))])
    m.loft("screen", [[(x * 0.405 * 2 * k, 0.345 + y * 0.385 * 2 * k, 0.183 + 0.022 * (1 - k * k)) for x, y in front] for k in (1.0, 0.72, 0.38, 0.03)], smooth=80)
    for i in range(7):
        w = rnd.uniform(0.08, 0.30)
        m.box("light:#c8fff0:1.7", (-0.18 + w / 2, 0.455 - i * 0.032, 0.2075), (w, 0.010, 0.002), bevel=0)
    m.lathe("mattress", [(0.17, 0.0), (0.18, 0.012), (0.15, 0.035), (0.07, 0.05), (0.07, 0.10)], sides=24)
    for i in range(3):
        m.rod("rubber", (0.15 + i * 0.035, 0.137, 0.213), (0.15 + i * 0.035, 0.137, 0.221), 0.010, sides=8)
    m.box("light:#6aff9a:2.0", (-0.24, 0.137, 0.216), (0.018, 0.008, 0.004), bevel=0)
    # Keyboard, lamp, papers, telephone.
    m.box("mattress", (0, 0.018, 0.42), (0.46, 0.030, 0.17), at(), bevel=0.006)
    for r in range(4):
        for c in range(14):
            m.box("bone", (-0.202 + c * 0.031, 0.040, 0.365 + r * 0.034), (0.026, 0.014, 0.027), bevel=0)
    m.lathe("brass", [(0.0, 0.0), (0.095, 0.0), (0.095, 0.014), (0.02, 0.03), (0.012, 0.05)], at(-0.62, 0, 0.0), 20)
    m.tube("brass", [(-0.62, 0.04, 0.0), (-0.64, 0.24, -0.05), (-0.58, 0.40, 0.0), (-0.52, 0.42, 0.10)], 0.010, sides=8, steps=6)
    m.lathe("leaf", [(0.03, 0.10), (0.045, 0.085), (0.095, 0.0), (0.090, 0.0), (0.03, 0.09)], at(-0.52, 0.34, 0.14, rx=12), 20)
    m.lathe("light:#ffd890:3.0", [(0.0, 0.0), (0.030, 0.012), (0.018, 0.05)], at(-0.52, 0.350, 0.14, rx=12), 10)
    for i in range(14):
        m.box("paint_white", (0, 0, 0), (0.215, 0.004, 0.30), at(0.56 + rnd.uniform(-0.03, 0.03), 0.004 + i * 0.0045, 0.12 + rnd.uniform(-0.03, 0.03), ry=rnd.uniform(-14, 14)), bevel=0)
    m.box("cardboard", (0, 0, 0), (0.24, 0.012, 0.32), at(0.30, 0.008, 0.42, ry=-22), bevel=0.002)
    m.lathe("ceramic", [(0.0, 0.004), (0.034, 0.0), (0.038, 0.01), (0.040, 0.092), (0.036, 0.092), (0.034, 0.012), (0, 0.010)], at(0.78, 0, 0.34), 18)
    m.tube("ceramic", [(0.818, 0.075, 0.34), (0.848, 0.070, 0.34), (0.850, 0.035, 0.34), (0.818, 0.025, 0.34)], 0.006, sides=6, steps=4)
    m.save(0.15)

    m = Model("turnstile")
    for i in range(3):
        x = -1.1 + i * 1.1
        shape = rounded([(-0.55, 0.0), (0.55, 0.0), (0.55, 0.86), (0.46, 0.98), (-0.46, 0.98), (-0.55, 0.86)], 0.05, 4)
        m.slab("steel", shape, x - 0.14, x + 0.14, bevel=0.010, segments=3)
        for s in (-1, 1):
            m.slab("flaked", rounded([(-0.44, 0.12), (0.44, 0.12), (0.44, 0.74), (-0.44, 0.74)], 0.04, 4), x + s * 0.138, x + s * 0.150, bevel=0.004)
        m.box("rubber", (x, 0.985, 0.28), (0.20, 0.014, 0.26), bevel=0.004)
        m.box("light:#6aff9a:1.8", (x, 0.995, 0.34), (0.12, 0.006, 0.08), bevel=0)
        m.box("iron", (x, 0.994, 0.21), (0.10, 0.008, 0.012), bevel=0)
        hub = at(x + 0.145, 0.80, 0.0, rz=-90)
        m.lathe("chrome", [(0.085, 0.0), (0.085, 0.05), (0.06, 0.075), (0, 0.08)], hub, 20)
        for k in range(3):
            a = math.radians(90 + k * 120)
            m.rod("chrome", (x + 0.19, 0.80, 0.0), (x + 0.30 + 0.36 * (1 if k == 0 else 0.45), 0.80 + 0.40 * math.sin(a) * (0.0 if k == 0 else 1.0), 0.40 * math.cos(a)), 0.019, sides=12)
    m.save(0.25)

    m = Model("conveyor")
    for s in (-1, 1):
        m.box("steel", (0, 0.80, s * 0.50), (4.2, 0.16, 0.045), bevel=0.008)
        m.box("steel", (0, 0.888, s * 0.52), (4.2, 0.018, 0.085), bevel=0.005)
        for i in range(16):
            m.rod("iron", (-1.95 + i * 0.26, 0.80, s * 0.522), (-1.95 + i * 0.26, 0.80, s * 0.534), 0.020, sides=6)
    for i in range(16):
        m.rod("steel", (-1.95 + i * 0.26, 0.82, -0.48), (-1.95 + i * 0.26, 0.82, 0.48), 0.040, sides=14)
    m.box("rubber", (0, 0.868, 0), (4.16, 0.016, 0.90), bevel=0.004)
    for x in (-1.75, 0, 1.75):
        for z in (-0.46, 0.46):
            m.box("iron", (x, 0.38, z), (0.07, 0.76, 0.07), bevel=0.006)
            m.box("iron", (x, 0.01, z), (0.15, 0.02, 0.15), bevel=0.004)
        m.box("iron", (x, 0.28, 0), (0.05, 0.05, 0.90), bevel=0.005)
    m.box("flaked", (1.3, 0.50, 0.52), (0.52, 0.36, 0.28), bevel=0.02, segments=3)
    m.rod("iron", (1.3, 0.50, 0.66), (1.3, 0.50, 0.72), 0.12, sides=20, bevel=0.01)
    m.box("paint", (-1.9, 1.02, 0.60), (0.12, 0.26, 0.10), bevel=0.012)
    m.lathe("shell", [(0.030, 0), (0.042, 0.020), (0.042, 0.036), (0, 0.042)], at(-1.9, 1.07, 0.65, rx=90), 16)
    m.save(0.3)


ALL = {
    "angel": angel, "headstones": headstones, "rocks": rocks, "column": column, "barrel": barrel, "crate": crate, "carton": carton, "chair": chair,
    "tables": tables, "bench": bench, "pew": pew, "coffin": coffin, "boards": boards, "hay": hay, "sandbag": sandbag, "carcass": carcass, "egg": egg,
    "tree": tree, "plants": plants, "knight": knight, "lamp": drum_lamp, "firebarrel": fence_items, "seat": seat, "car": car, "machines": machines,
    "hearth": hearth, "piano": piano, "bed": bed, "fountain": fountain,
    "racks": racks, "bookcase": bookcase, "stalls": stalls, "bar": bar, "lab": lab, "office": office,
}

if __name__ == "__main__":
    for name in sys.argv[1:] or ALL:
        ALL[name]()
