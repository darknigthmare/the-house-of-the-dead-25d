#!/usr/bin/env python3
"""Motion between the drawn poses of every campaign sheet, for actor.gdshader.

For each direction and each pair of poses a < b, a 32x32 field tells how far the
drawing travels, so the shader can show the positions in between. It invents no
drawing. Red and green hold the travel over the cell, from -0.25 to 0.25.
Needs numpy, Pillow and opencv-python-headless.

Run: python tools/motion/fields.py [name...]
"""
import glob
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import cv2
import numpy as np
from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
OUT = os.path.join(ROOT, "assets", "motion")
GRID = 32
REACH = 0.25
SIDE = 256


def cell(sheet, column, row, columns, rows):
    w, h = sheet.width // columns, sheet.height // rows
    art = np.asarray(sheet.crop((column * w, row * h, column * w + w, row * h + h)).resize((SIDE, SIDE), Image.LANCZOS), np.float32) / 255
    alpha = art[..., 3]
    grey = art[..., :3] @ np.array([0.3, 0.55, 0.15], np.float32)
    # Body lighter than the background, so that the outline guides the match too.
    return ((0.35 + 0.65 * np.sqrt(grey)) * alpha * 255).astype(np.uint8), alpha


def coarse(a, b):
    """Wide moves first, on a small blurred copy."""
    small = [cv2.GaussianBlur(cv2.resize(image, (64, 64), interpolation=cv2.INTER_AREA), (0, 0), 1.2) for image in (a, b)]
    flow = cv2.calcOpticalFlowFarneback(*small, None, 0.5, 4, 19, 8, 7, 1.5, cv2.OPTFLOW_FARNEBACK_GAUSSIAN)
    return cv2.resize(flow, (SIDE, SIDE)) * (SIDE / 64)


def between(a, b):
    """Travel at the halfway point, extended smoothly outside the body."""
    flow = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
    flow.setFinestScale(1)
    go = flow.calc(a[0], b[0], coarse(a[0], b[0]))
    back = flow.calc(b[0], a[0], coarse(b[0], a[0]))
    ys, xs = np.mgrid[0:SIDE, 0:SIDE].astype(np.float32)

    def halfway(field, alpha):
        middle = np.zeros_like(field)
        for _ in range(5):
            middle = cv2.remap(field, xs - middle[..., 0] / 2, ys - middle[..., 1] / 2, cv2.INTER_LINEAR)
        weight = cv2.remap(alpha, xs - middle[..., 0] / 2, ys - middle[..., 1] / 2, cv2.INTER_LINEAR)
        return middle, weight

    one, trust_one = halfway(go, a[1])
    two, trust_two = halfway(back, b[1])
    trust = trust_one + trust_two + 1e-4
    field = (one * trust_one[..., None] - two * trust_two[..., None]) / trust[..., None]
    solid = np.minimum(trust, 1.0)
    out, weight = np.zeros_like(field), np.zeros_like(solid)
    for sigma, share in ((5, 1.0), (16, 0.02), (48, 0.0004)):
        out += cv2.GaussianBlur(field * solid[..., None], (0, 0), sigma) * share
        weight += cv2.GaussianBlur(solid, (0, 0), sigma) * share
    return out / (weight[..., None] + 1e-7)


def build(job):
    name, path, columns, rows = job
    sheet = Image.open(path).convert("RGBA")
    pairs = columns * (columns - 1) // 2
    out = np.full((rows * GRID, pairs * GRID, 3), 128, np.uint8)
    for row in range(rows):
        cells = [cell(sheet, column, row, columns, rows) for column in range(columns)]
        index = 0
        for a in range(columns):
            for b in range(a + 1, columns):
                small = cv2.resize(between(cells[a], cells[b]), (GRID, GRID), interpolation=cv2.INTER_AREA) / SIDE
                out[row * GRID:(row + 1) * GRID, index * GRID:(index + 1) * GRID, :2] = np.clip(np.round(128 + small / REACH * 127), 1, 255)
                index += 1
    Image.fromarray(out).save(os.path.join(OUT, name + ".png"), optimize=True)
    return name


def sheets():
    for entry in json.load(open(f"{ROOT}/data/assets/sprite_manifest.json"))["assets"]:
        yield entry["id"], f"{ROOT}/{entry['path'][6:]}", 8, 8
    for path in sorted(glob.glob(f"{ROOT}/assets/saga_campaigns/*.webp") + glob.glob(f"{ROOT}/assets/black_tide/*.png")):
        name = os.path.basename(path).rsplit(".", 1)[0]
        folder = os.path.basename(os.path.dirname(path))
        width, height = Image.open(path).size
        # Loose objects are single drawings.
        if width % 6 == 0 and width > height * 2:
            yield f"{folder}_{name}", path, 6, 1


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    cv2.setNumThreads(1)
    jobs = [job for job in sheets() if not sys.argv[1:] or job[0] in sys.argv[1:]]
    with ProcessPoolExecutor() as pool:
        for name in pool.map(build, jobs):
            print(name)
