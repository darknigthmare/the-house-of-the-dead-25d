"""Tileable texture sets the project had no picture for: albedo, normal, ORM.

Everything is computed, nothing is sampled from a third party.
Needs numpy, scipy and pillow.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree

OUT = Path(__file__).resolve().parents[2] / "assets" / "materials"
N = 1024


def spectrum(seed, falloff=1.6, stretch=(1.0, 1.0), low=1.0, high=512.0):
    """Periodic noise 0..1; stretch > 1 draws it out along that axis (x, y)."""
    rng = np.random.default_rng(seed)
    fy, fx = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N, indexing="ij")
    f = np.sqrt((fx * stretch[0]) ** 2 + (fy * stretch[1]) ** 2)
    keep = (f >= low) & (f <= high)
    amp = np.where(keep, 1.0 / np.maximum(f, 1.0) ** falloff, 0.0)
    out = np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * amp).real
    out = (out - out.mean()) / (out.std() + 1e-9)
    return np.clip(out * 0.2 + 0.5, 0, 1)


def cells(seed, count, stretch=(1.0, 1.0)):
    """Periodic Voronoi: distance to the nearest seam, and a value per cell."""
    rng = np.random.default_rng(seed)
    pts = rng.random((count, 2))
    ids = np.tile(np.arange(count), 9)
    many = np.concatenate([pts + (i, j) for i in (-1, 0, 1) for j in (-1, 0, 1)]) * stretch
    y, x = np.meshgrid(np.arange(N) / N, np.arange(N) / N, indexing="ij")
    warp = 0.02
    q = np.stack([x + (spectrum(seed + 1, 2.0) - 0.5) * warp, y + (spectrum(seed + 2, 2.0) - 0.5) * warp], -1) * stretch
    d, i = cKDTree(many).query(q.reshape(-1, 2), k=2)
    seam = (d[:, 1] - d[:, 0]).reshape(N, N) * np.sqrt(count)
    return seam, rng.random(count)[ids[i[:, 0]]].reshape(N, N)


def mix(a, b, t):
    t = np.clip(t, 0, 1)[..., None]
    return np.array(a) * (1 - t) + np.array(b) * t


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def save(name, color, height, rough, metal, depth):
    folder = OUT / name
    folder.mkdir(parents=True, exist_ok=True)
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * depth
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * depth
    n = np.stack([-gx, gy, np.ones_like(gx)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    wide = gaussian_filter(height, 10, mode="wrap")
    occlusion = np.clip(1.0 - np.maximum(wide - height, 0) * 2.6, 0.25, 1)
    orm = np.stack([occlusion, np.clip(rough, 0.04, 1), np.clip(metal, 0, 1)], -1)
    for kind, data, size in (("albedo", color * (0.6 + 0.4 * occlusion[..., None]), N), ("normal", n * 0.5 + 0.5, N), ("orm", orm, 512)):
        picture = Image.fromarray((np.clip(data, 0, 1) * 255).astype(np.uint8))
        picture.resize((size, size), Image.LANCZOS).save(folder / f"{name}_{kind}.png", optimize=True)
    print("TEXTURE", name, flush=True)


def bark():
    seam, tone = cells(3, 190, (3.4, 1.0))
    ridge = step(0.0, 0.55, seam + (spectrum(5, 1.2, (0.7, 3.0)) - 0.5) * 0.7)
    fibre = spectrum(6, 0.9, (0.4, 5.0))
    height = ridge * 0.75 + fibre * 0.35 * ridge
    moss = step(0.58, 0.75, spectrum(8, 2.0)) * ridge
    color = mix((0.055, 0.043, 0.035), (0.36, 0.30, 0.24), ridge * (0.55 + 0.45 * fibre)) * (0.75 + 0.5 * tone[..., None])
    save("prop_bark", mix_in(color, (0.20, 0.24, 0.12), moss * 0.55), height, 0.95 - ridge * 0.15, height * 0, 14)


def mix_in(color, other, t):
    t = np.clip(t, 0, 1)[..., None]
    return color * (1 - t) + np.array(other) * t


def marble():
    warp = spectrum(11, 2.0)
    vein = np.abs(np.sin((spectrum(12, 1.9) + warp * 0.6) * 22))
    thin = step(0.10, 0.0, vein) * step(0.42, 0.62, spectrum(13, 1.8))
    pits = step(0.74, 0.86, spectrum(14, 0.5, low=30))
    streak = step(0.5, 0.8, spectrum(15, 1.5, (0.5, 4.0)))
    color = mix((0.60, 0.60, 0.57), (0.84, 0.83, 0.78), spectrum(16, 1.5))
    color = mix_in(mix_in(color, (0.34, 0.35, 0.34), thin * 0.6), (0.23, 0.25, 0.20), streak * 0.42 + pits * 0.5)
    save("prop_marble", color, 0.6 - pits * 0.5 - thin * 0.1 + spectrum(17, 0.7, low=20) * 0.12, 0.55 + streak * 0.3 + pits * 0.3, vein * 0, 9)


def weave():
    y, x = np.meshgrid(np.arange(N) / N, np.arange(N) / N, indexing="ij")
    count = 96
    over = (np.floor(x * count) + np.floor(y * count)) % 2
    a = np.sqrt(np.clip(1 - (np.mod(x * count, 1) * 2 - 1) ** 2, 0, 1))
    b = np.sqrt(np.clip(1 - (np.mod(y * count, 1) * 2 - 1) ** 2, 0, 1))
    thread = np.where(over > 0, a * (0.5 + 0.5 * b), b * (0.5 + 0.5 * a))
    slub = spectrum(22, 0.9, (0.3, 6.0)) * 0.5 + spectrum(23, 0.9, (6.0, 0.3)) * 0.5
    fold = spectrum(24, 2.2, low=2)
    dirt = step(0.5, 0.78, spectrum(25, 1.7))
    color = mix((0.40, 0.37, 0.32), (0.80, 0.76, 0.68), thread * 0.6 + slub * 0.5)
    save("prop_weave", mix_in(color, (0.22, 0.17, 0.11), dirt * 0.55), thread * 0.35 * (0.6 + slub * 0.8) + fold * 2.2, 0.92 - thread * 0.1, thread * 0, 5)


def leather():
    seam, tone = cells(31, 2600)
    grain = step(0.0, 0.5, seam)
    crease = step(0.09, 0.0, np.abs(spectrum(32, 1.7) - 0.5)) * step(0.5, 0.65, spectrum(33, 1.8))
    rub = step(0.55, 0.8, spectrum(34, 1.6))
    color = mix((0.10, 0.075, 0.055), (0.30, 0.215, 0.15), grain * 0.7 + tone * 0.2)
    save("prop_leather", mix_in(color, (0.46, 0.34, 0.24), rub * 0.5) * (1 - crease[..., None] * 0.4), grain * 0.4 + spectrum(35, 2.0) * 1.4 - crease * 0.35, 0.62 - rub * 0.2 + crease * 0.2, grain * 0, 5)


def gunmetal():
    rng = np.random.default_rng(41)
    brushed = spectrum(42, 0.5, (0.12, 7.0), low=2)
    scratch = np.zeros((N, N))
    for _ in range(150):
        p, a, long = rng.random(2) * N, rng.normal(0, 0.55), int(rng.integers(30, 260))
        t = np.arange(long)
        scratch[(p[1] + t * np.sin(a)).astype(int) % N, (p[0] + t * np.cos(a)).astype(int) % N] = rng.random() * 0.8 + 0.2
    scratch = np.clip(gaussian_filter(scratch, 0.7, mode="wrap") * 2.0, 0, 1)
    smear = spectrum(43, 1.8)
    spots = step(0.80, 0.92, spectrum(44, 1.0, low=8))
    color = mix((0.36, 0.37, 0.39), (0.56, 0.57, 0.58), brushed * 0.6 + smear * 0.4)
    color = mix_in(mix_in(color, (0.85, 0.85, 0.83), scratch * 0.7), (0.30, 0.19, 0.12), spots * 0.5)
    save("prop_gunmetal", color, brushed * 0.10 - scratch * 0.20 + spots * 0.1, 0.36 + smear * 0.3 + spots * 0.3 - scratch * 0.1, 1.0 - spots * 0.5, 4)


def rust():
    patch = spectrum(51, 1.5)
    flake = step(0.47, 0.53, patch + (spectrum(52, 1.0, low=12) - 0.5) * 0.35)
    run = step(0.45, 0.8, spectrum(53, 1.3, (0.35, 5.0)))
    pit = spectrum(54, 0.7, low=24)
    old = mix((0.16, 0.065, 0.03), (0.50, 0.22, 0.09), pit * 0.7 + spectrum(55, 1.4) * 0.4)
    paint = mix((0.42, 0.43, 0.42), (0.60, 0.61, 0.59), spectrum(56, 1.6))
    paint = mix_in(paint, (0.40, 0.20, 0.10), run * 0.55)
    color = old * (1 - flake[..., None]) + paint * flake[..., None]
    save("prop_paint", color, flake * 0.55 + pit * 0.25 * (1 - flake) + spectrum(57, 2.2) * 0.8, 0.9 - flake * 0.45 + run * 0.15, flake * 0.25, 7)


def straw():
    a, b, c = spectrum(61, 0.7, (0.2, 9.0), low=3), spectrum(62, 0.7, (0.28, 7.0), low=3), spectrum(63, 0.8, (0.9, 4.0), low=3)
    height = np.maximum(np.maximum(a, b), c * 0.95)
    lit = step(0.48, 0.78, height)
    color = mix((0.14, 0.09, 0.035), (0.72, 0.56, 0.29), lit * (0.7 + 0.5 * spectrum(64, 1.2)))
    save("prop_straw", color, height * 1.4, 0.95 - lit * 0.15, height * 0, 9)


def cardboard():
    flute = 0.5 + 0.5 * np.sin(np.arange(N) / N * np.pi * 2 * 90)[None, :].repeat(N, 0)
    fibre = spectrum(71, 0.8, (0.7, 1.6), low=8)
    stain = step(0.55, 0.62, spectrum(72, 2.0)) * 0.5 + step(0.62, 0.75, spectrum(73, 1.8)) * 0.5
    crease = step(0.03, 0.0, np.abs(spectrum(74, 2.2) - 0.5))
    color = mix((0.40, 0.27, 0.155), (0.60, 0.43, 0.27), fibre * 0.7 + flute * 0.12)
    save("prop_cardboard", mix_in(color, (0.24, 0.15, 0.085), stain * 0.7) * (1 - crease[..., None] * 0.2), flute * 0.05 + fibre * 0.12 + spectrum(75, 2.4) * 1.2 - crease * 0.1, 0.9 - stain * 0.2, fibre * 0, 6)


def leaf():
    seam, tone = cells(81, 420, (1.0, 1.7))
    vein = step(0.0, 0.22, seam)
    spot = step(0.68, 0.8, spectrum(82, 1.2, low=4))
    color = mix((0.10, 0.17, 0.05), (0.27, 0.40, 0.13), spectrum(83, 1.5) * 0.8 + tone * 0.25)
    color = mix_in(mix_in(color, (0.36, 0.46, 0.20), (1 - vein) * 0.5), (0.29, 0.17, 0.06), spot * 0.7)
    save("prop_leaf", color, vein * 0.3 + spectrum(84, 2.0) * 1.2, 0.5 + spot * 0.4, vein * 0, 7)


def meat():
    fibre = spectrum(91, 1.0, (0.25, 5.0), low=2)
    marbling = step(0.10, 0.0, np.abs(spectrum(92, 1.5, (0.5, 2.0)) - 0.52)) * step(0.4, 0.6, spectrum(93, 1.7))
    fat = step(0.60, 0.72, spectrum(94, 1.8))
    color = mix((0.22, 0.025, 0.02), (0.62, 0.13, 0.10), fibre * 0.8 + spectrum(95, 1.6) * 0.3)
    save("prop_meat", mix_in(mix_in(color, (0.80, 0.60, 0.50), marbling * 0.8), (0.78, 0.62, 0.46), fat * 0.75), fibre * 0.6 + fat * 0.4 + spectrum(96, 2.2) * 1.5, 0.42 + fat * 0.15 - fibre * 0.1, fibre * 0, 6)


if __name__ == "__main__":
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor(4) as pool:
        for job in [pool.submit(t) for t in (bark, marble, weave, leather, gunmetal, rust, straw, cardboard, leaf, meat)]:
            job.result()
