#!/usr/bin/env python3
"""Composes the six-pose sheets of the saga campaigns from art already in the
repository, plus assets/saga_campaigns/sprites.json (feet row, zones, height).
Poses: idle, stride A, stride B, wind-up, strike, recoil. Needs Pillow, numpy."""
import glob, json, os
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
OUT = os.path.join(ROOT, 'assets/saga_campaigns')
SAGA = os.path.join(ROOT, 'assets/dossier_curien')
SIDE = 1254  # largest source canvas

ATLAS = ('mutant_bat sam_a1 neil_a2 cyril_a3 kageo_b1 bourbon_b2 ebitan_a_b3 ebitan_b_b4 samson_c1 bentley_c2 burner_c3 '
         'simon_d1 gilmore_d2 harris_d3 robert_d4 rubin_e1 drake_e2 moody_e3 parlor_e4 kenfis_f1 saruzou_f2 bouere_f3 '
         'devilon_f4 murrer_g1 name_g2 taran_g3 scientist_male_blue scientist_male_gray scientist_female_lab dbr_scientist').split()
POSED = 'saga/hierophant saga/emperor saga/death saga/wheel saga/justice saga/world saga/jasper saga/moon magician chariot'.split()
BOSSES = ('kuarl tower strength fool sun hermit high_priestess screamer nigel_sebastian lobber brutus hangedman_scarlet_dawn '
          'lovers_ex_guard empress_ex_guard temperance_ex_guard star_ex_guard uds03_idle nikelle_idle neclien_idle uds06b_idle '
          'black_magician_idle crawler coco meat_katie sindy zeal hangedman zed_idle shell_hedlin_idle uds02_idle uds_tpii_00_idle uds_tpii_01_idle').split()
SINGLE = ('bat_zombie biff buddy factory_worker_1 factory_worker_2 frog hedgeros hedlin hedrian hermonkey latch mansion_zombie_1 '
          'mansion_zombie_2 mccoy mecha_zombie mummy yukio_creature sophie_zombie clement_darling researcher_saturn sophie_saturn').split()


def find(name):
    for tail in ('_base.png', '.png'):
        hits = glob.glob(f'{SAGA}/**/{name}{tail}', recursive=True)
        if hits:
            return sorted(hits)[0]
    raise FileNotFoundError(name)


def canvas(image, feet, middle):
    """Puts the feet at (SIDE, 1.5 SIDE) of a canvas every pose fits in."""
    big = Image.new('RGBA', (SIDE * 2, SIDE * 2))
    big.paste(image, (SIDE - middle, SIDE * 3 // 2 - feet))
    return big


def box(image):
    alpha = np.asarray(image)[..., 3] > 40
    rows, columns = np.where(alpha.any(1))[0], np.where(alpha.any(0))[0]
    return columns[0], rows[0], columns[-1] + 1, rows[-1] + 1


def lean(image, shear, high=1.0, wide=1.0, lift=0):
    """Affine pose around the feet: shear is the head's travel per height."""
    x, y = SIDE, SIDE * 1.5
    return image.transform(image.size, Image.AFFINE,
        (1 / wide, shear / wide, x - x / wide - shear * y / wide, 0, 1 / high, y - (y - lift) / high), Image.BICUBIC)


def moves(idle):
    return [idle, lean(idle, .035, .985), lean(idle, -.03, 1.01), lean(idle, -.13, .95, 1.03), lean(idle, .2, .97, 1.12), lean(idle, -.24, .93)]


def poses(kind, name):
    if kind == 'atlas':
        entry = next(a for a in json.load(open(f'{ROOT}/data/assets/sprite_manifest.json'))['assets'] if a['id'] == name)
        sheet = Image.open(ROOT + '/' + entry['path'][6:]).convert('RGBA')
        cells = [sheet.crop((c * 256, 0, c * 256 + 256, 256)) for c in (0, 1, 3, 4, 5, 6)]
        feet = box(cells[0])[3]
        return [canvas(unkey(c), feet, 128) for c in cells]
    if kind == 'posed':
        art = [Image.open(f'{SAGA}/{name}_{p}.png').convert('RGBA') for p in ('guard', 'windup', 'contact', 'recoil')]
        if art[0].width != art[1].width:
            art = [a.resize((SIDE, SIDE), Image.LANCZOS) for a in art]
        left, _, right, feet = box(art[0])
        idle, windup, contact, recoil = [canvas(a, feet, (left + right) // 2) for a in art]
        return [idle, lean(idle, .03, .99), lean(idle, -.025, 1.01), windup, contact, recoil]
    art = Image.open(find(name)).convert('RGBA')
    left, _, right, feet = box(art)
    return moves(canvas(art, feet, (left + right) // 2))


def unkey(cell):
    """The generated atlases keep a green rim from their key colour."""
    a = np.asarray(cell).astype(np.int16).copy()
    solid = a[..., 3] > 200
    inner = solid.copy()
    for axis in (0, 1):
        for step in (-2, -1, 1, 2):
            inner &= np.roll(solid, step, axis)
    rim = ~inner
    a[..., 1][rim] = np.minimum(a[..., 1], np.maximum(a[..., 0], a[..., 2]))[rim]
    return Image.fromarray(a.astype(np.uint8), 'RGBA')


def build(kind, name, body):
    frames = poses(kind, name)
    boxes = [box(f) for f in frames]
    low, high = boxes[0][1], boxes[0][3]
    near, far = min(b[0] for b in boxes) - 6, max(b[2] for b in boxes) + 6
    top, bottom = min(b[1] for b in boxes) - 6, max(b[3] for b in boxes) + 6
    # Six frames must fit in a 4096 px texture.
    scale = min(1.0, body / (high - low), 680 / (far - near))
    size = (round((far - near) * scale), round((bottom - top) * scale))
    sheet = Image.new('RGBA', (size[0] * 6, size[1]))
    for index, frame in enumerate(frames):
        sheet.paste(frame.crop((near, top, far, bottom)).resize(size, Image.LANCZOS), (index * size[0], 0))
    short = os.path.basename(name).replace('_base', '').replace('_idle', '').replace('_guard', '')
    sheet.save(f'{OUT}/{short}.webp', quality=90, method=6)
    # Head and trunk of the idle pose, as (x from the middle, height, width, tall) over the body height.
    mask = np.asarray(frames[0])[..., 3] > 40
    tall = high - low
    part = lambda a, b: np.where(mask[int(low + a * tall):int(low + b * tall)].any(0))[0]
    head, trunk = part(0.02, 0.14), part(0.25, 0.55)
    middle = lambda p: float((np.median(p) - SIDE) / tall)
    bounds = boxes[0]
    return short, {
        'ground_row': round((high - top) * scale), 'body': round(tall * scale), 'shift': round(((near + far) / 2 - SIDE) * scale), 'side': kind != 'atlas',
        'box': [round((bounds[0] - SIDE) / tall, 3), round((bounds[2] - SIDE) / tall, 3)],
        'head': round(middle(head), 3), 'trunk': round(middle(trunk), 3),
    }


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    jobs = [('atlas', n, 250) for n in ATLAS] + [('posed', n, 430) for n in POSED] + [('single', n, 430) for n in BOSSES] + [('single', n, 300) for n in SINGLE]
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor() as pool:
        made = dict(pool.map(build, *zip(*jobs)))
    # The one thing thrown that the arcade library lacks: a lump of rubble.
    y, x = np.mgrid[-1:1:128j, -1:1:128j]
    angle, radius = np.arctan2(y, x), np.hypot(x, y)
    edge = .78 + .07 * np.sin(angle * 5 + 1) + .05 * np.sin(angle * 11) + .03 * np.sin(angle * 23)
    shade = np.clip(1.05 - .55 * (x * .5 + y * .8) - radius * .35 + .12 * np.sin(x * 19 + np.sin(y * 13) * 2) * np.sin(y * 17), .2, 1.3)
    stone = np.dstack([np.clip(shade * c, 0, 255) for c in (146, 130, 112)] + [np.where(radius < edge, 255, 0)]).astype(np.uint8)
    Image.fromarray(stone, 'RGBA').save(f'{OUT}/rock.webp', quality=92)
    json.dump(made, open(f'{OUT}/sprites.json', 'w'), indent=1, sort_keys=True)
    print(len(made), 'sheets')
