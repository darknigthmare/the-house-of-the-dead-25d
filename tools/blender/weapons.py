"""The seven weapons and the gloved hand that holds them. Muzzle toward -Z.

Run: python tools/blender/weapons.py [name...]
Outlines are (forward, height); `f` flips them into the game's axes.
"""
import math
import sys

import numpy as np

from shapes import Model, at, blend, box, d_capsule, d_ellipsoid, d_path, noise, oval, rod, slab


def f(outline):
    return [(-z, y) for z, y in outline]


def rounded(points, r=0.006, count=4):
    """Outline with its corners cut round."""
    out = []
    n = len(points)
    for i, p in enumerate(points):
        a, b = points[i - 1], points[(i + 1) % n]
        da, db = (math.dist(p, a), math.dist(p, b))
        ra, rb = min(r, da * 0.45), min(r, db * 0.45)
        s = (p[0] + (a[0] - p[0]) * ra / da, p[1] + (a[1] - p[1]) * ra / da)
        e = (p[0] + (b[0] - p[0]) * rb / db, p[1] + (b[1] - p[1]) * rb / db)
        for k in range(count + 1):
            t = k / count
            out.append(((1 - t) ** 2 * s[0] + 2 * t * (1 - t) * p[0] + t * t * e[0], (1 - t) ** 2 * s[1] + 2 * t * (1 - t) * p[1] + t * t * e[1]))
    return out


def plate(m, part, outline, half, bevel=0.0022, r=0.006, cuts=(), x=0.0, segments=3):
    m.slab(part, f(rounded(outline, r)), x - half, x + half, bevel=bevel, segments=segments, cuts=cuts, smooth=32)


def barrel(m, part, y, z0, z1, r, bore=0.0, sides=28, bevel=0.0012, x=0.0, cuts=()):
    cuts = list(cuts)
    if bore:
        cuts.append(rod((x, y, -(z1 - 0.03)), (x, y, -(z1 + 0.01)), bore, bore, 20))
    m.rod(part, (x, y, -z0), (x, y, -z1), r, sides=sides, bevel=bevel, cuts=cuts, smooth=32)


def screw(m, x, y, z, r=0.0042):
    side = 1 if x > 0 else -1
    m.rod("trim", (x - side * 0.002, y, -z), (x + side * 0.0012, y, -z), r, sides=14, bevel=0.0006,
          cuts=[box((x + side * 0.0015, y, -z), (0.0016, r * 0.35, r * 3))])


def guard(m, z, y, long=0.062, deep=0.040):
    """Trigger guard and curved trigger; z is the front of the grip."""
    m.tube("body", [(0, y, -z), (0, y - deep, -(z + 0.012)), (0, y - deep - 0.003, -(z + long * 0.55)), (0, y - deep * 0.75, -(z + long * 0.95)), (0, y, -(z + long))], 0.0042, sides=8, steps=6, flat=1.5)
    m.tube("trim", [(0, y, -(z + 0.026)), (0, y - 0.014, -(z + 0.032)), (0, y - 0.029, -(z + 0.027))], [0.0045, 0.0038, 0.0028], sides=8, steps=4, flat=1.4)


def pistol_grip(m, z, y=0.0, long=0.115, half=0.0165, deep=0.028, part="grip"):
    """Shaped handle: palm swell, front strap with finger waves."""
    rings = []
    for i in range(15):
        t = i / 14
        swell = 1.0 + 0.16 * math.sin(t * math.pi) - 0.05 * t
        wave = 1.0 + 0.045 * math.cos(t * math.tau * 3)
        rings.append(oval((0, y - long * t, -(z - 0.036 * t - 0.012 * math.sin(t * math.pi))), half * swell, deep * wave * (1.0 + 0.07 * t), 2.9, 28))
    m.loft(part, rings, smooth=50)
    foot = rings[-1]
    m.loft("trim", [[p.copy() for p in foot], [p + (p - sum(foot, foot[0] * 0) / 28) * 0.10 for p in foot], [p + (p - sum(foot, foot[0] * 0) / 28) * 0.10 - foot[0].__class__((0, 0.008, 0)) for p in foot]], smooth=30)
    for side in (-1, 1):
        # Chequered panel.
        for a in range(9):
            for b in range(5):
                t = 0.2 + a * 0.068
                m.box(part, (0, 0, 0), (0.0042, 0.0042, 0.0042), at(side * half * (1.0 + 0.16 * math.sin(t * math.pi)) * 0.985, y - long * t, -(z - 0.036 * t - 0.012 * math.sin(t * math.pi) - 0.016 + b * 0.0066 + (a % 2) * 0.0033), rx=45), bevel=0)
        screw(m, side * half * 1.16, y - long * 0.13, z - 0.006)


def stock(m, z0, y0, z1, y1, h0, h1, half=0.021):
    """Wooden stock from the receiver to the shoulder, with a rubber pad."""
    rings = []
    for i in range(18):
        t = i / 17
        h = h0 + (h1 - h0) * t ** 1.4 - 0.018 * math.sin(min(1, t * 1.7) * math.pi)
        y = y0 + (y1 - y0) * t
        w = half * (0.82 + 0.28 * math.sin(t * math.pi * 0.62))
        ring = []
        for k in range(26):
            a = math.tau * k / 26
            c, s = math.cos(a), math.sin(a)
            ring.append(type(_v(0, 0, 0))((w * math.copysign(abs(c) ** 0.8, c), y + h * 0.5 * math.copysign(abs(s) ** 0.72, s), -(z0 + (z1 - z0) * t))))
        rings.append(ring)
    m.loft("grip", rings, smooth=50)
    last = rings[-1]
    back = _v(0, 0, 0.016)
    m.loft("rubber", [last, [p + back for p in last]], smooth=30, bevel=0.002)
    for side in (-1, 1):
        m.rod("trim", (side * half * 0.7, y1, -(z1 + 0.07)), (side * half * 0.95, y1, -(z1 + 0.07)), 0.007, sides=16, bevel=0.0008)


def _v(x, y, z):
    from mathutils import Vector
    return Vector((x, y, z))


def serrations(z, y, count, gap, high, half, lean=0.0, deep=0.0014, wide=0.0021):
    """Slanted grooves cut on both sides of a slide."""
    out = []
    for i in range(count):
        for side in (-1, 1):
            c = z - i * gap
            out.append(slab(f([(c - wide / 2 + lean, y + high / 2), (c + wide / 2 + lean, y + high / 2), (c + wide / 2 - lean, y - high / 2), (c - wide / 2 - lean, y - high / 2)]), side * half - deep, side * half + deep))
    return out


def hand(m, z=0.0, y=0.0, trigger=(0.045, -0.018), wide=0.0165):
    """Leather glove closed around a grip that starts at (z, y), and a sleeve."""
    lean = 0.31

    def p(x, fwd, h):
        return (x, y + h, -(z + fwd + lean * h))
    reach = wide + 0.0125

    def glove(X, Y, Z):
        d = d_ellipsoid(X, Y, Z, p(0.020, -0.040, -0.058), (0.027, 0.047, 0.030))
        d = blend(d, d_ellipsoid(X, Y, Z, p(0.004, -0.052, -0.038), (0.024, 0.026, 0.022)), 0.014)
        d = blend(d, d_ellipsoid(X, Y, Z, p(0.008, -0.055, -0.080), (0.026, 0.034, 0.024)), 0.014)
        for i in range(3):
            h = -0.043 - i * 0.0225
            r = (0.0112, 0.0110, 0.0100)[i]
            finger = d_path(X, Y, Z, [p(0.028, -0.036, h + 0.004), p(reach + 0.006, 0.004, h), p(reach - 0.003, 0.034, h - 0.001), p(-0.006, 0.040, h - 0.002), p(-reach + 0.001, 0.022, h - 0.002), p(-reach + 0.001, 0.002, h - 0.002)], [r * 1.12, r * 1.08, r, r * 1.04, r * 0.95, r * 0.88], 4)
            d = blend(d, finger, 0.0045)
        t0, t1 = trigger
        index = d_path(X, Y, Z, [p(0.028, -0.030, -0.022), (reach + 0.006, y - 0.018, -(z + 0.008)), (reach + 0.002, y + t1, -(z + t0 - 0.008)), (0.008, y + t1, -(z + t0 + 0.006)), (-0.008, y + t1, -(z + t0 + 0.002))], [0.0122, 0.0116, 0.0105, 0.0098, 0.0090], 4)
        d = blend(d, index, 0.005)
        thumb = d_path(X, Y, Z, [p(0.004, -0.052, -0.030), p(-0.019, -0.040, -0.020), p(-reach - 0.003, -0.008, -0.012), p(-reach - 0.001, 0.024, -0.010), p(-reach, 0.040, -0.011)], [0.0160, 0.0142, 0.0120, 0.0110, 0.0092], 4)
        d = blend(d, thumb, 0.007)
        wrist = d_path(X, Y, Z, [p(0.012, -0.062, -0.072), p(0.013, -0.110, -0.090), p(0.014, -0.150, -0.092)], [0.030, 0.0275, 0.031], 4)
        d = blend(d, wrist, 0.018)
        # Knuckles, and the folds of leather where the joints bend.
        for i in range(4):
            d = blend(d, d_ellipsoid(X, Y, Z, p(0.034, -0.022 - i * 0.002, -0.020 - i * 0.0225), (0.010, 0.0088, 0.012)), 0.006)
        folds = np.sin((Z + X * 0.5) * 420 + noise(X, Y, Z, 40, 3) * 2.2) * 0.00045
        return d + folds * (noise(X, Y, Z, 26, 5) > 0.0) + noise(X, Y, Z, 70, 7) * 0.0007

    m.field("leather", glove, (-0.05, y - 0.16, -(z + 0.075)), (0.07, y + 0.02, -(z - 0.24)), 0.0017, triangles=9000)
    # Cuff with its strap, then the coat sleeve, folded.
    a, b = _v(*p(0.014, -0.150, -0.092)), _v(*p(0.022, -0.34, -0.135))
    m.tube("leather", [a - (b - a) * 0.12, a, a + (b - a) * 0.12], [0.0335, 0.0365, 0.040], sides=30, steps=4)
    m.tube("trim", [a - (b - a) * 0.02, a + (b - a) * 0.05], [0.0385, 0.0385], sides=30, steps=1, smooth=30)
    rings = []
    for i in range(34):
        t = i / 33
        c = a + (b - a) * (0.06 + t * 1.5)
        ring = []
        for k in range(40):
            g = math.tau * k / 40
            r = 0.043 + 0.020 * t + 0.0022 * math.sin(t * 27 + 3.1 * math.sin(g + t * 5) + 1.7 * math.sin(2 * g - t * 9)) * (0.4 + 0.6 * math.sin(t * 7 + g) ** 2) + 0.0030 * math.sin(3 * g + t * 5)
            r *= 1.0 - 0.10 * (1 - min(1, t * 9))
            ring.append(c + _v(math.cos(g) * r, math.sin(g) * r, 0))
        rings.append(ring)
    m.loft("sleeve", rings, smooth=70)


def pistol():
    m = Model("weapon_none")
    hw = 0.0145
    port = slab(f(rounded([(0.095, 0.092), (0.150, 0.092), (0.150, 0.074), (0.095, 0.074)], 0.003)), 0.004, 0.03)
    # Slide: flat sides, chamfered top, serrated behind and in front.
    plate(m, "body", [(-0.050, 0.052), (0.292, 0.052), (0.292, 0.080), (0.284, 0.094), (-0.044, 0.094), (-0.050, 0.086)], hw, 0.0034, 0.004,
          cuts=serrations(-0.012, 0.073, 8, 0.0052, 0.036, hw, 0.002) + serrations(0.262, 0.073, 5, 0.0052, 0.036, hw, 0.002) + [port])
    m.box("trim", (0.0085, 0.083, -0.122), (0.006, 0.016, 0.05), bevel=0.001)
    # Frame, dust cover with its rail, beaver tail.
    plate(m, "body", [(-0.060, 0.050), (0.262, 0.051), (0.262, 0.030), (0.120, 0.024), (0.105, 0.012), (0.030, 0.006), (0.028, -0.006), (-0.034, -0.006), (-0.046, 0.022), (-0.066, 0.040)], 0.0128, 0.002, 0.005)
    for i in range(4):
        m.box("body", (0, 0.0265, -(0.155 + i * 0.027)), (0.0275, 0.007, 0.014), bevel=0.0012)
    barrel(m, "trim", 0.073, 0.25, 0.306, 0.0095, 0.0058)
    m.rod("trim", (0, 0.058, -0.27), (0, 0.058, -0.296), 0.0048, sides=16, bevel=0.001)
    # Sights with tritium dots, hammer, levers, magazine base.
    plate(m, "trim", [(0.268, 0.093), (0.286, 0.093), (0.284, 0.103), (0.274, 0.105)], 0.0022, 0.0006, 0.001)
    m.box("trim", (0, 0.099, 0.034), (0.024, 0.011, 0.016), bevel=0.001, cuts=[box((0, 0.105, 0.034), (0.005, 0.010, 0.03))])
    m.rod("light:#7dffb0:2.4", (0, 0.0995, -0.266), (0, 0.0995, -0.2672), 0.0014, sides=10)
    for x in (-0.0065, 0.0065):
        m.rod("light:#7dffb0:2.0", (x, 0.100, 0.0425), (x, 0.100, 0.0415), 0.0013, sides=10)
    plate(m, "trim", [(-0.050, 0.060), (-0.062, 0.078), (-0.070, 0.074), (-0.060, 0.050)], 0.004, 0.001, 0.003)
    for side in (-1, 1):
        plate(m, "trim", rounded([(0.040, 0.046), (0.086, 0.043), (0.086, 0.038), (0.050, 0.036)], 0.002), 0.0018, 0.0006, 0.002, x=side * 0.0138)
        plate(m, "trim", [(-0.030, 0.045), (-0.008, 0.045), (-0.008, 0.036), (-0.030, 0.033)], 0.0018, 0.0006, 0.002, x=side * 0.0138)
        screw(m, side * 0.0128, 0.030, 0.012, 0.003)
    guard(m, 0.030, 0.008)
    pistol_grip(m, 0.0, 0.004)
    hand(m, 0.0, 0.004, (0.056, -0.018))
    m.save(0.06, False)


def magnum():
    m = Model("weapon_magnum")
    c = (0.055, 0.055)
    plate(m, "body", [(-0.030, 0.095), (0.150, 0.102), (0.150, 0.004), (0.040, 0.004), (0.020, -0.012), (-0.020, -0.012), (-0.052, 0.030), (-0.050, 0.060)], 0.0165, 0.003, 0.010,
          cuts=[slab(f([(0.024, 0.090), (0.118, 0.090), (0.118, 0.012), (0.024, 0.012)]), -0.05, 0.05)])
    # Fluted cylinder with its six chambers.
    cuts = []
    for i in range(6):
        a = math.tau * i / 6
        cuts.append(rod((math.cos(a) * 0.0185, c[1] - 0.005 + math.sin(a) * 0.0185, -0.09), (math.cos(a) * 0.0185, c[1] - 0.005 + math.sin(a) * 0.0185, -0.13), 0.0064, sides=16))
        a += math.tau / 12
        cuts.append(rod((math.cos(a) * 0.0345, c[1] - 0.005 + math.sin(a) * 0.0345, -0.060), (math.cos(a) * 0.0315, c[1] - 0.005 + math.sin(a) * 0.0315, -0.13), 0.0075, 0.0062, sides=16))
    m.rod("trim", (0, c[1] - 0.005, -0.027), (0, c[1] - 0.005, -0.115), 0.0305, sides=48, bevel=0.0016, cuts=cuts, smooth=32)
    for i in range(6):
        a = math.tau * i / 6
        m.rod("brass", (math.cos(a) * 0.0185, 0.05 + math.sin(a) * 0.0185, -0.0245), (math.cos(a) * 0.0185, 0.05 + math.sin(a) * 0.0185, -0.029), 0.0070, sides=16, bevel=0.0008)
    # Heavy barrel, full underlug, ventilated rib.
    barrel(m, "body", 0.076, 0.145, 0.505, 0.0155, 0.0078)
    plate(m, "body", [(0.148, 0.064), (0.498, 0.064), (0.505, 0.048), (0.496, 0.034), (0.148, 0.030)], 0.0118, 0.005, 0.006)
    m.rod("trim", (0, 0.046, -0.14), (0, 0.046, -0.47), 0.0055, sides=14)
    holes = [slab(f(rounded([(0.172 + i * 0.047, 0.1015), (0.204 + i * 0.047, 0.1015), (0.204 + i * 0.047, 0.0935), (0.172 + i * 0.047, 0.0935)], 0.004)), -0.02, 0.02) for i in range(7)]
    plate(m, "body", [(0.140, 0.108), (0.504, 0.108), (0.504, 0.086), (0.140, 0.086)], 0.0048, 0.0012, 0.003, cuts=holes)
    plate(m, "trim", [(0.450, 0.107), (0.500, 0.107), (0.494, 0.128), (0.486, 0.128)], 0.0020, 0.0006, 0.002)
    m.box("trim", (0, 0.109, 0.004), (0.022, 0.014, 0.030), bevel=0.0014, cuts=[box((0, 0.117, 0.004), (0.0045, 0.010, 0.05))])
    # Hammer with its spur, cylinder latch, screws.
    plate(m, "trim", [(-0.026, 0.060), (-0.034, 0.100), (-0.056, 0.116), (-0.064, 0.108), (-0.052, 0.094), (-0.048, 0.058)], 0.0045, 0.0014, 0.005)
    plate(m, "trim", [(-0.022, 0.060), (0.006, 0.062), (0.010, 0.050), (-0.022, 0.046)], 0.004, 0.0014, 0.004, x=-0.0185)
    for side in (-1, 1):
        for y, z in ((0.022, 0.010), (0.010, 0.050), (0.018, 0.134)):
            screw(m, side * 0.0165, y, z, 0.0038)
    guard(m, 0.036, 0.004, 0.066)
    pistol_grip(m, 0.0, -0.006, 0.130, 0.019, 0.031)
    hand(m, 0.0, -0.004, (0.060, -0.012), 0.019)
    m.save(0.07, False)


def shotgun():
    m = Model("weapon_shotgun")
    port = slab(f(rounded([(0.010, 0.088), (0.100, 0.088), (0.100, 0.060), (0.010, 0.060)], 0.008)), 0.012, 0.05)
    plate(m, "body", [(-0.120, 0.080), (-0.090, 0.112), (0.150, 0.112), (0.150, 0.014), (0.060, 0.002), (-0.110, 0.002), (-0.128, 0.040)], 0.021, 0.005, 0.014, cuts=[port])
    m.rod("trim", (0.012, 0.076, -0.012), (0.012, 0.076, -0.098), 0.012, sides=18)
    m.rod("trim", (0.018, 0.070, 0.0), (0.040, 0.066, 0.004), 0.0045, 0.0060, sides=12, bevel=0.0012)
    barrel(m, "body", 0.092, 0.14, 0.775, 0.0135, 0.0100)
    barrel(m, "body", 0.045, 0.14, 0.640, 0.0140)
    m.rod("trim", (0, 0.045, -0.632), (0, 0.045, -0.656), 0.0160, sides=26, bevel=0.003)
    holes = [slab(f([(0.160 + i * 0.05, 0.1125), (0.196 + i * 0.05, 0.1125), (0.196 + i * 0.05, 0.1065), (0.160 + i * 0.05, 0.1065)]), -0.02, 0.02) for i in range(12)]
    plate(m, "body", [(0.130, 0.1165), (0.770, 0.1165), (0.770, 0.103), (0.130, 0.103)], 0.0040, 0.0008, 0.002, cuts=holes)
    m.lathe("brass", [(0.0, 0.0085), (0.0024, 0.007), (0.0034, 0.004), (0.0034, 0.0)], at(0, 0.1165, -0.757), 12)
    for z in (0.612, 0.52):
        m.box("body", (0, 0.069, -z), (0.020, 0.074, 0.016), bevel=0.003, cuts=[rod((0, 0.092, -z - 0.02), (0, 0.092, -z + 0.02), 0.0136), rod((0, 0.045, -z - 0.02), (0, 0.045, -z + 0.02), 0.0141)])
    # Ribbed fore-end.
    rings = []
    for i in range(50):
        t = i / 49
        groove = 1.0 - (0.055 if 0.14 < t < 0.88 and i % 4 == 0 else 0.0)
        end = 1.0 - 0.16 * max(0, abs(t - 0.5) * 2 - 0.86) / 0.14
        rings.append([_v(q.x, 0.042 + (q.z) , -(0.300 + t * 0.215)) for q in oval((0, 0, 0), 0.0285 * groove * end, 0.0255 * groove * end, 2.7, 30)])
    m.loft("grip", rings, smooth=28)
    # Shells in the side carrier.
    m.box("trim", (0.0222, 0.040, 0.040), (0.003, 0.046, 0.150), bevel=0.001)
    for i in range(5):
        z = -0.022 + i * 0.030
        m.rod("shell", (0.0325, 0.012, z), (0.0325, 0.058, z), 0.0102, sides=18, bevel=0.0012)
        m.rod("brass", (0.0325, 0.000, z), (0.0325, 0.013, z), 0.0108, sides=18, bevel=0.0012)
    for side in (-1, 1):
        for y, z in ((0.018, -0.08), (0.018, 0.10), (0.094, 0.13)):
            screw(m, side * 0.021, y, z, 0.0044)
    guard(m, -0.044, 0.004, 0.070, 0.042)
    pistol_grip(m, -0.075, 0.004, 0.105)
    stock(m, -0.118, 0.045, -0.400, 0.000, 0.066, 0.120)
    hand(m, -0.075, 0.004, (0.056, -0.018))
    m.save(0.08, False)


def smg():
    m = Model("weapon_smg")
    port = slab(f(rounded([(0.100, 0.086), (0.165, 0.086), (0.165, 0.062), (0.100, 0.062)], 0.004)), 0.010, 0.05)
    # Upper tube receiver on a pressed lower frame.
    plate(m, "body", [(-0.125, 0.062), (-0.118, 0.098), (0.258, 0.098), (0.264, 0.062)], 0.0205, 0.0075, 0.006, cuts=[port] + serrations(-0.07, 0.080, 6, 0.009, 0.020, 0.0205, 0.0, 0.002, 0.004))
    plate(m, "body", [(-0.110, 0.063), (0.250, 0.063), (0.250, 0.026), (0.200, 0.004), (0.196, -0.036), (0.128, -0.036), (0.122, 0.004), (-0.066, 0.004), (-0.100, 0.034)], 0.0172, 0.0028, 0.008)
    m.box("trim", (0.0125, 0.074, -0.132), (0.006, 0.022, 0.060), bevel=0.001)
    m.rod("trim", (-0.018, 0.084, -0.21), (-0.044, 0.084, -0.21), 0.0050, 0.0062, sides=14, bevel=0.0014)
    # Barrel jacket pierced all around.
    cuts = []
    for i in range(6):
        for k in range(6):
            a = math.tau * (k + (i % 2) * 0.5) / 6
            z = -(0.284 + i * 0.024)
            cuts.append(rod((0, 0.072, z), (math.cos(a) * 0.05, 0.072 + math.sin(a) * 0.05, z), 0.0068, sides=12))
    m.rod("body", (0, 0.072, -0.258), (0, 0.072, -0.430), 0.0190, sides=36, bevel=0.002, cuts=cuts + [rod((0, 0.072, -0.24), (0, 0.072, -0.44), 0.0155)], smooth=30)
    barrel(m, "trim", 0.072, 0.25, 0.470, 0.0092, 0.0055)
    m.rod("body", (0, 0.072, -0.440), (0, 0.072, -0.505), 0.0135, sides=24, bevel=0.002, cuts=[rod((0, 0.072, -0.47), (0, 0.072, -0.52), 0.0070)] + [box((0, 0.082, -(0.456 + i * 0.013)), (0.05, 0.010, 0.005)) for i in range(4)])
    # Curved magazine with ribs, rounds visible at the lips.
    rings = []
    for i in range(16):
        t = i / 15
        rings.append(oval((0, -0.030 - 0.205 * t, -(0.162 + 0.055 * t * t)), 0.0118, 0.0245, 5.0, 28, tilt=-14 * t))
    m.loft("body", rings, smooth=36)
    for i in range(5):
        t = 0.24 + i * 0.16
        m.loft("trim", [oval((0, -0.030 - 0.205 * t - d, -(0.162 + 0.055 * t * t)), 0.0128, 0.0255, 5.0, 28, tilt=-14 * t) for d in (0, 0.0035)], smooth=30)
    m.loft("trim", [oval((0, -0.235 - d, -0.218), 0.0145, 0.0275, 5.0, 28, tilt=-14) for d in (0, 0.008)], smooth=30)
    # Rail with teeth, red dot sight, fore grip, wire stock.
    m.box("trim", (0, 0.1005, -0.075), (0.021, 0.006, 0.330), bevel=0.001, cuts=[box((0, 0.1035, 0.080 - i * 0.0125), (0.03, 0.004, 0.0055)) for i in range(26)])
    m.box("body", (0, 0.110, -0.07), (0.026, 0.014, 0.060), bevel=0.003)
    m.box("body", (0, 0.132, -0.07), (0.036, 0.036, 0.046), bevel=0.006, cuts=[box((0, 0.133, -0.07), (0.026, 0.026, 0.09))], segments=3)
    m.box("scope", (0, 0.133, -0.074), (0.0262, 0.0262, 0.0015), bevel=0)
    m.rod("light:#ff3a2a:3.5", (0, 0.133, -0.0725), (0, 0.133, -0.0715), 0.0012, sides=10)
    pistol_grip(m, 0.235, 0.022, 0.085, 0.0145, 0.018)
    for side in (-0.016, 0.016):
        m.tube("trim", [(side, 0.070, 0.10), (side, 0.066, 0.20), (side, 0.060, 0.31), (side, 0.030, 0.335), (side, -0.040, 0.335)], 0.0052, sides=10, steps=6)
    m.rod("rubber", (-0.020, -0.040, 0.335), (0.020, -0.040, 0.335), 0.0075, sides=14, bevel=0.001)
    guard(m, 0.020, 0.006)
    pistol_grip(m, -0.012, 0.004)
    hand(m, -0.012, 0.004, (0.058, -0.018))
    m.save(0.07, False)


def crossbow():
    m = Model("weapon_crossbow")
    # Carved tiller with a bolt groove.
    rings = []
    for i in range(30):
        t = i / 29
        z = -0.120 + t * 0.560
        h = 0.040 + 0.016 * math.cos(t * math.pi) + 0.006 * math.sin(t * 9)
        rings.append([_v(q.x, 0.052 - h * 0.5 + q.z, -z) for q in oval((0, 0, 0), 0.0215 - 0.004 * t, h * 0.5, 3.2, 28)])
    m.loft("grip", rings, smooth=45, cuts=[box((0, 0.056, -0.20), (0.008, 0.014, 0.66))])
    m.box("trim", (0, 0.0535, -0.175), (0.026, 0.005, 0.500), bevel=0.0012, cuts=[box((0, 0.056, -0.175), (0.009, 0.008, 0.6))])
    # Recurved limbs, laminated, with cams and string.
    for side in (-1, 1):
        for n, (part, thick) in enumerate((("body", 0.0055), ("grip", 0.0050), ("body", 0.0045))):
            o = n * 0.0062
            m.tube(part, [(side * 0.018, 0.045, -0.425 - o), (side * 0.120, 0.050, -0.440 - o), (side * 0.225, 0.056, -0.395 - o), (side * 0.300, 0.060, -0.315 - o), (side * 0.322, 0.062, -0.300 - o * 1.4)], [thick, thick, thick * 0.9, thick * 0.75, thick * 0.6], sides=10, steps=7, flat=2.6)
        m.rod("trim", (side * 0.312, 0.046, -0.302), (side * 0.312, 0.078, -0.302), 0.0165, sides=24, bevel=0.002, cuts=[rod((side * 0.312 + math.cos(a) * 0.009, 0.03, -0.302 + math.sin(a) * 0.009), (side * 0.312 + math.cos(a) * 0.009, 0.09, -0.302 + math.sin(a) * 0.009), 0.0036, sides=10) for a in (0, 2.09, 4.18)])
        m.tube("rope", [(side * 0.312, 0.066, -0.288), (side * 0.004, 0.072, -0.030)], 0.0022, sides=7, steps=1)
        m.tube("rope", [(side * 0.312, 0.054, -0.312), (-side * 0.300, 0.050, -0.318)], 0.0016, sides=6, steps=1)
        m.box("body", (side * 0.024, 0.045, -0.420), (0.022, 0.030, 0.050), bevel=0.004)
        for z in (0.405, 0.435):
            m.rod("trim", (side * 0.024, 0.060, -z), (side * 0.024, 0.064, -z), 0.0050, sides=6, bevel=0.0006)
    m.tube("rope", [(-0.020, 0.071, -0.042), (0, 0.073, -0.027), (0.020, 0.071, -0.042)], 0.0046, sides=8, steps=4)
    # Foot stirrup.
    m.tube("body", [(-0.020, 0.040, -0.445), (-0.045, 0.038, -0.485), (-0.040, 0.036, -0.525), (0, 0.035, -0.536), (0.040, 0.036, -0.525), (0.045, 0.038, -0.485), (0.020, 0.040, -0.445)], 0.0048, sides=9, steps=6)
    # Bolt with vanes and a broad head.
    m.rod("shaftwood", (0, 0.079, -0.035), (0, 0.079, -0.560), 0.0046, sides=12)
    for a in (90, 210, 330):
        m.slab("fletch", [(0.0, 0.004), (-0.012, 0.019), (-0.060, 0.019), (-0.085, 0.004)], -0.0006, 0.0006, at(0, 0.079, -0.045, rz=a - 90))
    m.rod("trim", (0, 0.079, -0.548), (0, 0.079, -0.570), 0.0062, sides=12, bevel=0.001)
    for a in (0, 90):
        m.slab("trim", f([(0.565, -0.019), (0.560, 0.0), (0.565, 0.019), (0.630, 0.0)]), -0.0011, 0.0011, at(0, 0.079, 0, rz=a), bevel=0.0004)
    # Scope on two rings.
    m.rod("body", (0, 0.128, 0.030), (0, 0.128, -0.150), 0.0125, sides=28, bevel=0.001)
    for a, b, r0, r1 in ((0.030, 0.075, 0.0128, 0.0185), (-0.150, -0.205, 0.0128, 0.0215)):
        m.rod("body", (0, 0.128, a), (0, 0.128, b), r0, r1, sides=28, bevel=0.0012, cuts=[rod((0, 0.128, b - math.copysign(0.012, b - a)), (0, 0.128, b + math.copysign(0.01, b - a)), r1 - 0.0025, sides=28)])
        m.rod("scope", (0, 0.128, b - math.copysign(0.013, b - a)), (0, 0.128, b - math.copysign(0.011, b - a)), r1 - 0.0026, sides=28)
    m.rod("trim", (0, 0.138, -0.060), (0, 0.153, -0.060), 0.0085, sides=20, bevel=0.0014)
    for z in (0.000, -0.120):
        m.rod("trim", (0, 0.128, z - 0.006), (0, 0.128, z + 0.006), 0.0165, sides=24, bevel=0.002)
        m.box("trim", (0, 0.093, z), (0.012, 0.048, 0.012), bevel=0.0015)
    guard(m, -0.045, 0.014, 0.070, 0.044)
    pistol_grip(m, -0.078, 0.012, 0.105)
    stock(m, -0.112, 0.034, -0.380, -0.010, 0.056, 0.120)
    hand(m, -0.078, 0.012, (0.056, -0.018))
    m.save(0.08, False)


def launcher():
    m = Model("weapon_launcher")
    plate(m, "body", [(-0.120, 0.030), (-0.105, 0.108), (0.060, 0.122), (0.060, 0.000), (-0.100, 0.000)], 0.025, 0.006, 0.014)
    plate(m, "body", [(0.040, 0.134), (0.245, 0.134), (0.245, 0.118), (0.040, 0.118)], 0.013, 0.003, 0.004)
    plate(m, "body", [(0.040, -0.026), (0.245, -0.026), (0.245, -0.040), (0.040, -0.040)], 0.011, 0.003, 0.004)
    m.rod("body", (0, 0.048, -0.232), (0, 0.048, -0.250), 0.060, sides=36, bevel=0.004)
    cuts = []
    for i in range(6):
        a = math.tau * (i + 0.5) / 6
        x, y = math.cos(a) * 0.043, 0.048 + math.sin(a) * 0.043
        cuts.append(rod((x, y, -0.05), (x, y, -0.26), 0.0212, sides=22))
        b = math.tau * i / 6
        cuts.append(rod((math.cos(b) * 0.079, 0.048 + math.sin(b) * 0.079, -0.085), (math.cos(b) * 0.079, 0.048 + math.sin(b) * 0.079, -0.26), 0.016, sides=18))
        m.rod("brass", (x, y, -0.060), (x, y, -0.105), 0.0205, sides=22, bevel=0.0014)
        m.rod("trim", (x, y, -0.058), (x, y, -0.061), 0.0070, sides=14, bevel=0.0006)
        m.lathe("shell", [(0.0205, 0.0), (0.0200, 0.018), (0.0150, 0.034), (0.0, 0.042)], at(x, y, -0.185, rx=-90), 22)
    m.rod("body", (0, 0.048, -0.066), (0, 0.048, -0.226), 0.0735, sides=54, bevel=0.003, cuts=cuts, smooth=30)
    m.rod("trim", (0, 0.048, -0.050), (0, 0.048, -0.236), 0.0100, sides=20)
    barrel(m, "body", 0.070, 0.24, 0.585, 0.0335, 0.0245, sides=40, bevel=0.002)
    m.rod("body", (0, 0.070, -0.535), (0, 0.070, -0.597), 0.0385, sides=40, bevel=0.003, cuts=[rod((0, 0.070, -0.50), (0, 0.070, -0.61), 0.0246, sides=30)] + [box((0, 0.070 + 0.036 * math.sin(a), -0.566), (0.012 + abs(math.sin(a)) * 0.1, 0.012, 0.030)) for a in (math.pi / 2,)])
    for i in range(3):
        m.rod("trim", (0, 0.070, -(0.262 + i * 0.012)), (0, 0.070, -(0.268 + i * 0.012)), 0.0365, sides=40, bevel=0.001)
    # Heat shield, ladder sight, vertical fore grip, sling ring.
    m.slab("body", f([(0.31, 0.112), (0.52, 0.112), (0.52, 0.104), (0.31, 0.104)]), -0.017, 0.017, bevel=0.0015, cuts=[slab(f(rounded([(0.325 + i * 0.038, 0.12), (0.350 + i * 0.038, 0.12), (0.350 + i * 0.038, 0.09), (0.325 + i * 0.038, 0.09)], 0.004)), -0.009, 0.009) for i in range(5)])
    m.box("trim", (0, 0.160, -0.100), (0.040, 0.056, 0.005), bevel=0.0015, cuts=[box((0, 0.160, -0.100), (0.028, 0.044, 0.02))])
    for i in range(3):
        m.box("trim", (0, 0.148 + i * 0.012, -0.100), (0.030, 0.002, 0.003), bevel=0)
    m.box("trim", (0, 0.032, -0.36), (0.026, 0.020, 0.110), bevel=0.003)
    pistol_grip(m, 0.365, 0.024, 0.115, 0.0165, 0.020)
    for side in (-1, 1):
        for y, z in ((0.020, -0.08), (0.092, -0.08), (0.020, 0.036), (0.100, 0.036)):
            screw(m, side * 0.025, y, z, 0.0052)
    guard(m, -0.044, 0.002, 0.074, 0.046)
    pistol_grip(m, -0.078, 0.002, 0.112, 0.0175, 0.030)
    stock(m, -0.112, 0.056, -0.370, 0.010, 0.078, 0.128, 0.023)
    hand(m, -0.078, 0.002, (0.058, -0.018), 0.0175)
    m.save(0.09, False)


def tesla():
    m = Model("weapon_tesla")
    plate(m, "body", [(-0.080, 0.020), (-0.072, 0.112), (0.040, 0.118), (0.130, 0.100), (0.140, 0.012), (0.110, 0.000), (-0.060, 0.000)], 0.027, 0.007, 0.016,
          cuts=[slab(f(rounded([(-0.040, 0.092), (0.030, 0.092), (0.030, 0.056), (-0.040, 0.056)], 0.008)), s * 0.024, s * 0.05) for s in (-1, 1)])
    for side in (-1, 1):
        # Glowing tube behind a cage.
        m.rod("light:#9fe0ff:2.0", (side * 0.0245, 0.074, 0.036), (side * 0.0245, 0.074, -0.026), 0.0085, sides=16)
        for i in range(4):
            m.box("brass", (side * 0.028, 0.074, 0.030 - i * 0.0175), (0.003, 0.042, 0.004), bevel=0.0006)
        for y, z in ((0.018, -0.05), (0.018, 0.108), (0.090, 0.108)):
            screw(m, side * 0.027, y, z, 0.0048)
        # Cables from the back of the case to the coil.
        m.tube("rubber", [(side * 0.020, 0.030, 0.060), (side * 0.048, 0.010, 0.030), (side * 0.050, 0.024, -0.080), (side * 0.036, 0.060, -0.165)], 0.0062, sides=10, steps=8)
        # Fork that holds the spark.
        m.tube("body", [(side * 0.026, 0.070, -0.420), (side * 0.046, 0.078, -0.470), (side * 0.040, 0.076, -0.530), (side * 0.013, 0.071, -0.566)], [0.0072, 0.0068, 0.0052, 0.0022], sides=12, steps=7)
    m.rod("ceramic", (0, 0.070, -0.130), (0, 0.070, -0.420), 0.0185, sides=26, bevel=0.002)
    # Stacked insulators, then the copper winding.
    m.lathe("ceramic", [(0.018, 0)] + [p for i in range(4) for p in ((0.040, 0.004 + i * 0.015), (0.041, 0.008 + i * 0.015), (0.024, 0.0145 + i * 0.015))], at(0, 0.070, -0.135, rx=-90), 36, smooth=40)
    spiral = [(math.cos(k * 0.52) * 0.0300, 0.070 + math.sin(k * 0.52) * 0.0300, -(0.205 + k * 0.00098)) for k in range(186)]
    m.tube("copper", spiral, 0.0050, sides=8, steps=1, smooth=60)
    for z in (0.200, 0.398):
        m.rod("body", (0, 0.070, -z), (0, 0.070, -(z + 0.010)), 0.0400, sides=36, bevel=0.002)
    m.lathe("brass", [(0.020, 0), (0.024, 0.006), (0.024, 0.022), (0.014, 0.034), (0.010, 0.062), (0.0, 0.066)], at(0, 0.070, -0.415, rx=-90), 28)
    m.lathe("light:#9fe0ff:2.4", [(0.0, -0.021), (0.0148, -0.0148), (0.021, 0), (0.0148, 0.0148), (0.0, 0.021)], at(0, 0.070, -0.520), 18, smooth=180)
    # Voltmeter and two valves on the top.
    m.rod("brass", (0, 0.114, 0.010), (0, 0.124, 0.010), 0.0190, sides=28, bevel=0.0015)
    m.rod("light:#ffe9bd:0.9", (0, 0.1238, 0.010), (0, 0.1246, 0.010), 0.0160, sides=28)
    m.box("iron", (0.003, 0.1252, 0.005), (0.0012, 0.001, 0.016), at(), bevel=0)
    for z in (0.045, 0.078):
        m.rod("body", (0, 0.108, -z), (0, 0.118, -z), 0.0110, sides=20, bevel=0.001)
        m.lathe("light:#ffb45e:1.7", [(0.0085, 0), (0.0095, 0.012), (0.0088, 0.030), (0.0045, 0.038), (0.0, 0.040)], at(0, 0.117, -z), 18, smooth=80)
    guard(m, 0.030, 0.002, 0.070, 0.044)
    pistol_grip(m, -0.004, 0.002, 0.112, 0.0175, 0.029)
    hand(m, -0.004, 0.002, (0.058, -0.018), 0.0175)
    m.save(0.07, False)


ALL = {"none": pistol, "magnum": magnum, "shotgun": shotgun, "smg": smg, "crossbow": crossbow, "launcher": launcher, "tesla": tesla}

if __name__ == "__main__":
    for name in sys.argv[1:] or ALL:
        ALL[name]()
