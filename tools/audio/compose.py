#!/usr/bin/env python3
"""Music, weather, weapons and creatures, all synthesised here: no recording and
no quotation of an existing score. Writes assets/audio/*.ogg.
Needs numpy, scipy and soundfile.

Run: python tools/audio/compose.py [name...]
"""
import os
import sys
import zlib
from concurrent.futures import ProcessPoolExecutor

import numpy as np
import soundfile
from scipy.signal import butter, fftconvolve, sosfilt

RATE = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "audio")


def hertz(note):
    return 440.0 * 2 ** ((note - 69) / 12)


def clock(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def band(x, low=None, high=None, order=2):
    if low and high:
        return sosfilt(butter(order, [low, high], "band", fs=RATE, output="sos"), x, axis=0)
    return sosfilt(butter(order, low or high, "high" if low else "low", fs=RATE, output="sos"), x, axis=0)


def swell(t, rise, length, fall):
    return np.clip(t / rise, 0, 1) * np.clip((length + fall - t) / fall, 0, 1)


def saw(phase):
    return 2 * (phase % 1) - 1


def room(rng, seconds, dark=4200):
    """Impulse of a stone room, one per ear."""
    t = clock(seconds)
    tail = rng.standard_normal((t.size, 2)) * np.exp(-6.0 * t / seconds)[:, None]
    tail[: int(0.012 * RATE)] = 0
    tail = band(tail, 160, dark)
    return tail / np.sqrt((tail ** 2).sum(0))


# --- Instruments: (rng, midi note, seconds, strength) -> mono -----------------------

def bass(rng, note, length, strength):
    t = clock(length + 0.12)
    f = hertz(note)
    raw = saw(f * t) * 0.6 + saw(f * 1.006 * t + 0.3) * 0.5 + np.sin(np.pi * f * t) * 0.5
    dull, bright = band(raw, high=240), band(raw, high=1500)
    bite = np.exp(-7 * t)
    return np.tanh((dull * (1 - bite) + bright * bite) * 1.6) * swell(t, 0.004, length, 0.1) * strength


def pad(rng, note, length, strength):
    t = clock(length + 1.4)
    f = hertz(note)
    raw = sum(saw(f * d * t + rng.random() + 0.0018 * np.sin(2 * np.pi * (4.6 + d) * t)) for d in (0.994, 0.999, 1.003, 1.008))
    return band(raw, high=950 + 500 * strength, order=2) * swell(t, 0.9, length, 1.4) * 0.22 * strength


def strings(rng, note, length, strength):
    t = clock(length + 0.3)
    f = hertz(note)
    raw = sum(saw(f * d * t + rng.random() + 0.003 * np.sin(2 * np.pi * 5.4 * t)) for d in (0.997, 1.0, 1.004))
    return band(raw, 180, 3800) * swell(t, 0.035, length, 0.28) * 0.3 * strength


def choir(rng, note, length, strength):
    """Voices on an open vowel, by its formants."""
    t = clock(length + 1.2)
    f = hertz(note)
    raw = sum(saw(f * d * t + rng.random() + 0.004 * np.sin(2 * np.pi * w * t)) for d, w in ((0.996, 4.8), (1.0, 5.3), (1.005, 5.9)))
    voice = sum(band(raw, c - w, c + w, 1) * g for c, w, g in ((640, 70, 1.0), (1080, 90, 0.6), (2600, 160, 0.22)))
    breath = band(rng.standard_normal(t.size), 1800, 5200) * 0.03
    return (voice + breath) * swell(t, 0.5, length, 1.1) * 0.6 * strength


def organ(rng, note, length, strength):
    t = clock(length + 0.35)
    f = hertz(note)
    pipes = sum(g * np.sin(2 * np.pi * f * m * t + rng.random() * 6) for m, g in ((0.5, 0.5), (1, 1), (2, 0.6), (3, 0.3), (4, 0.32), (6, 0.12), (8, 0.14)))
    chiff = band(rng.standard_normal(t.size), 1200, 4000) * np.exp(-40 * t) * 0.2
    return (pipes * 0.3 + chiff) * swell(t, 0.03, length, 0.3) * strength


def bell(rng, note, length, strength):
    t = clock(max(length, 3.2))
    f = hertz(note)
    parts = ((0.5, 0.5, 0.8), (1, 1, 1.1), (1.19, 0.6, 1.5), (1.5, 0.35, 1.9), (2.0, 0.6, 2.2), (2.74, 0.35, 3.2), (3.76, 0.22, 4.5), (5.4, 0.12, 7))
    return sum(g * np.sin(2 * np.pi * f * m * t) * np.exp(-d * t) for m, g, d in parts) * 0.35 * strength


def musicbox(rng, note, length, strength):
    t = clock(1.6)
    f = hertz(note)
    return (np.sin(2 * np.pi * f * t) * np.exp(-3.4 * t) + 0.4 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-11 * t) + 0.15 * np.sin(2 * np.pi * f * 9.2 * t) * np.exp(-28 * t)) * 0.4 * strength


def pluck(rng, note, length, strength, damp=0.996):
    """Karplus-Strong string, computed one period at a time."""
    count = int((length + 0.25) * RATE)
    period = max(2, int(round(RATE / hertz(note) - 0.5)))
    ring = band(rng.standard_normal(period * 3), high=6000)[period:period * 2]
    out = np.empty(count + period)
    for start in range(0, count, period):
        out[start:start + period] = ring
        ring = damp * 0.5 * (ring + np.roll(ring, 1))
    out = out[:count]
    return out * swell(clock(length + 0.25)[:count], 0.001, length, 0.2) * strength * 0.8


def guitar(rng, note, length, strength):
    chord = pluck(rng, note, length, 1, 0.999) + pluck(rng, note + 7, length, 0.9, 0.999) + pluck(rng, note + 12, length, 0.6, 0.999)
    return band(np.tanh(chord * 7), 90, 4300) * 0.34 * strength


def wah(rng, note, length, strength):
    t = clock(length + 0.05)
    raw = saw(hertz(note) * t) + saw(hertz(note) * 1.01 * t)
    low, mid, high = band(raw, 300, 700, 1), band(raw, 700, 1500, 1), band(raw, 1500, 3000, 1)
    open_ = np.clip(np.sin(np.pi * np.clip(t / max(length, 0.05), 0, 1)), 0, 1)
    return np.tanh(low * (1 - open_) + mid * open_ * 1.6 + high * open_ ** 3) * swell(t, 0.003, length, 0.04) * 0.45 * strength


def theremin(rng, note, length, strength):
    t = clock(length + 0.4)
    bend = np.exp(-6 * t) * -1.2 + 0.28 * np.sin(2 * np.pi * 5.8 * t) * np.clip(t * 2, 0, 1)
    phase = np.cumsum(hertz(note + bend)) / RATE
    return (np.sin(2 * np.pi * phase) + 0.18 * np.sin(4 * np.pi * phase)) * swell(t, 0.12, length, 0.35) * 0.3 * strength


def pulse(rng, note, length, strength):
    t = clock(length + 0.05)
    raw = saw(hertz(note) * t) - saw(hertz(note) * t + 0.35)
    return band(raw, high=900 + 2400 * strength) * np.exp(-9 * t) * 0.4 * strength


def kick(rng, note, length, strength):
    t = clock(0.38)
    return np.tanh((np.sin(2 * np.pi * (46 * t + 5.2 * (1 - np.exp(-28 * t)))) * np.exp(-9 * t) + rng.standard_normal(t.size) * np.exp(-300 * t) * 0.4) * 1.8) * strength


def snare(rng, note, length, strength):
    t = clock(0.3)
    return (band(rng.standard_normal(t.size), 1200, 8500) * np.exp(-17 * t) * 0.75 + np.sin(2 * np.pi * 186 * t) * np.exp(-24 * t) * 0.6) * strength


def hat(rng, note, length, strength):
    t = clock(0.05 + length)
    return band(rng.standard_normal(t.size), low=7200) * np.exp(-t * 4.5 / (0.05 + length)) * 0.35 * strength


def tom(rng, note, length, strength):
    t = clock(0.7)
    f = hertz(note)
    return np.tanh((np.sin(2 * np.pi * (f * t + 2.2 * (1 - np.exp(-16 * t)))) * np.exp(-6 * t) + band(rng.standard_normal(t.size), high=900) * np.exp(-30 * t)) * 1.4) * strength


def anvil(rng, note, length, strength):
    t = clock(1.1)
    return sum(np.sin(2 * np.pi * f * t + rng.random()) * np.exp(-d * t) for f, d in ((523, 5), (811, 6), (1377, 8), (2113, 11), (3391, 16))) * 0.22 * strength


# --- Scores -------------------------------------------------------------------------

MINOR = (0, 2, 3, 5, 7, 8, 10)
PHRYGIAN = (0, 1, 3, 5, 7, 8, 10)
HARMONIC = (0, 2, 3, 5, 7, 8, 11)
DORIAN = (0, 2, 3, 5, 7, 9, 10)
LOCRIAN = (0, 1, 3, 5, 6, 8, 10)

# tempo, root, scale, chords by degree, beat, bass, chords on, lead, second voice, reverb
STYLES = {
    "arcade": (122, 38, HARMONIC, (0, 5, 3, 4, 0, 5, 1, 4), "break", bass, organ, strings, bell, 1.8),
    "black_tide": (84, 36, PHRYGIAN, (0, 1, 0, 6, 0, 1, 5, 4), "tribal", bass, pad, bell, choir, 3.4),
    "saga_2": (128, 40, MINOR, (0, 5, 6, 4, 0, 3, 5, 6), "break", bass, pad, pulse, strings, 1.6),
    "saga_3": (104, 37, LOCRIAN, (0, 1, 0, 3, 0, 6, 1, 0), "machine", bass, pad, pulse, theremin, 2.4),
    "saga_4": (134, 38, PHRYGIAN, (0, 0, 1, 6, 0, 5, 1, 4), "machine", bass, strings, pulse, choir, 1.8),
    "saga_overkill": (106, 40, DORIAN, (0, 0, 3, 0, 0, 6, 3, 4), "funk", pluck, wah, theremin, organ, 1.1),
    "saga_dawn": (92, 38, HARMONIC, (0, 5, 3, 4, 2, 5, 1, 4), "tribal", bass, strings, choir, musicbox, 3.0),
    "saga_revenge": (142, 40, MINOR, (0, 0, 5, 6, 0, 3, 5, 4), "rock", bass, guitar, guitar, strings, 1.2),
}
BEATS = {  # sixteenths of a bar: kick, snare, hat
    "break": ("x.....x..x..x...", "....x..o.o..x..o", "x.xxx.x.x.xxx.x."),
    "tribal": ("x.......x.x.....", "............o...", "....x.......x..."),
    "machine": ("x...x...x...x...", "....x.......x.x.", "xxxxxxxxxxxxxxxx"),
    "funk": ("x..x..x...x..x..", "....x..o.o..x...", "xxxxx.xxxxxxx.xx"),
    "rock": ("x..xx...x.xx....", "....x.......x..o", "x.x.x.x.x.x.x.x."),
}


def score(campaign, fight):
    rng = np.random.default_rng(zlib.crc32(campaign.encode()))
    tempo, root, scale, degrees, beat, low, chord, lead, second, wet = STYLES[campaign]
    tempo *= 1.12 if fight else 1.0
    step = 60 / tempo / 4
    bars = 16 if fight else 32
    total = int(round(bars * 16 * step * RATE))
    mix, sent = np.zeros((total, 2)), np.zeros((total, 2))

    def pitch(degree, octave=0):
        return root + 12 * (octave + degree // 7) + scale[degree % 7]

    def play(instrument, sixteenth, note, sixteenths, strength, pan=0.0, echo=0.3):
        sound = instrument(rng, note, sixteenths * step, strength)
        start = int(sixteenth * step * RATE)
        spot = (start + np.arange(sound.size)) % total  # the tail wraps: the loop has no seam
        ears = sound[:, None] * np.sqrt(np.array([1 - pan, 1 + pan]) / 2)
        np.add.at(mix, spot, ears)
        np.add.at(sent, spot, ears * echo)

    # One motif, answered, then varied: what the ear holds on to.
    motif = [(0, int(rng.integers(2, 5)))]
    while motif[-1][0] < 12:
        motif.append((motif[-1][0] + int(rng.choice((2, 2, 3, 4))), motif[-1][1] + int(rng.choice((-2, -1, -1, 1, 1, 2)))))
    walk = [int(rng.choice((0, 0, 0, 4, 7, 6))) if (i % 4 == 0 or rng.random() < (0.55 if fight else 0.35)) else None for i in range(16)]
    walk[0] = 0
    beats = BEATS[beat]
    for bar in range(bars):
        at = bar * 16
        degree = degrees[(bar // (1 if fight else 2)) % 8]
        part = 3 if fight else bar // 8  # calm, rising, full, broken down
        full = fight or part == 2
        if fight or bar % 2 == 0:
            for voice, tone in enumerate((0, 2, 4)):
                if chord in (wah, guitar):
                    continue
                play(chord, at, pitch(degree + tone, 1), 15 if fight else 30, 0.5 if part in (0, 3) and not fight else 0.62, (voice - 1) * 0.5, 0.5)
        if chord is guitar and (full or part == 1):
            for i in (0, 3, 6, 8, 11, 14) if full else (0, 8):
                play(guitar, at + i, pitch(degree, 0), 2 if full else 7, 0.75, -0.45 if i % 2 else 0.45, 0.12)
        if chord is wah and part != 0 or chord is wah and fight:
            for i in (2, 5, 7, 10, 13):
                if rng.random() < 0.8:
                    play(wah, at + i, pitch(degree + int(rng.choice((0, 2, 4))), 2), 1.3, 0.5, 0.35, 0.15)
        for i, jump in enumerate(walk):
            if jump is not None and (part > 0 or i % 8 == 0):
                play(low, at + i, pitch(degree, -1) + (jump if jump in (0, 7) else scale[jump % 7]), 1.7 if part or fight else 7, 0.62, 0, 0.04)
        if part > 0 or beat == "tribal":
            for i in range(16):
                gain = 1.0 if full else 0.65
                if beats[0][i] == "x":
                    play(kick, at + i, 0, 1, 0.75 * gain, 0, 0.05)
                if beats[1][i] != "." and (full or beats[1][i] == "x"):
                    play(snare, at + i, 0, 1, (0.55 if beats[1][i] == "x" else 0.2) * gain, 0.05, 0.2)
                if beats[2][i] == "x" and full:
                    play(hat, at + i, 0, 0.6 if i % 8 != 6 else 2.4, 0.4 if i % 4 == 0 else 0.26, 0.3, 0.05)
            if beat == "tribal" or fight:
                for i, note in ((0, 41), (3, 41), (6, 45), (10, 38), (13, 45), (14, 41)):
                    if rng.random() < (0.95 if full else 0.55):
                        play(tom, at + i, note - 5, 1, 0.42 if full else 0.3, -0.4 + i / 16, 0.4)
            if bar % 4 == 3 and full:
                for i in range(12, 16):
                    play(tom, at + i, 52 - (i - 12) * 4, 1, 0.55, (i - 13.5) * 0.4, 0.3)
        if beat == "machine" and bar % 2 == 1:
            play(anvil, at + 10, 0, 1, 0.4, -0.5, 0.6)
        sings = bar % 4 < (3 if full else 2) if part else bar % 8 == 4
        if sings:
            answer = (0, -1, 2, -2)[bar % 4]
            for index, (when, tone) in enumerate(motif):
                until = motif[index + 1][0] if index + 1 < len(motif) else 16
                voice = lead if part != 3 or fight else second
                play(voice, at + when, pitch(degree + tone + answer, 2 if voice is not guitar else 1), max(1, until - when - 0.3), 0.5, 0.2, 0.45)
        if full and bar % 2 == 0:
            for i, tone in enumerate((4, 6, 7)):
                play(second, at + i * 5, pitch(degree + tone, 2), 6, 0.3, -0.4, 0.6)
        if not fight and part in (0, 3) and bar % 4 == 2:
            play(second, at + 8, pitch(degree + 4, 2), 8, 0.32, -0.5, 0.8)
    echo = room(rng, wet)
    tail = np.stack([fftconvolve(sent[:, ear], echo[:, ear]) for ear in (0, 1)], 1)
    for start in range(0, len(tail), total):
        piece = tail[start:start + total]
        mix[:len(piece)] += piece * 1.6
    # Glue: slow gain that eases the loud bars, then a soft limit.
    twice = np.concatenate([mix, mix])  # filtered over two turns, so that the loop keeps no seam
    twice = band(twice - 0.6 * band(twice, high=115) + 0.8 * band(twice, low=700) + 1.8 * band(twice, low=2200), low=34)
    mix = twice[total:]
    level = np.sqrt(np.convolve(np.r_[(mix ** 2).mean(1), (mix ** 2).mean(1)[:8820]], np.ones(8820) / 8820, "valid")[:total] + 1e-6)
    mix *= (np.maximum(level / np.median(level), 0.5) ** -0.35)[:, None]
    return np.tanh(mix / np.sqrt((mix ** 2).mean()) * 0.17 * 1.25) / 1.25


# --- Places and weather ---------------------------------------------------------------

def loop_noise(rng, seconds, low, high, slope=0.0):
    """Coloured noise that loops by construction (built in frequency)."""
    count = int(seconds * RATE)
    f = np.fft.rfftfreq(count, 1 / RATE)
    size = np.where((f > low) & (f < high), np.maximum(f, 1.0) ** slope, 0)
    size *= np.clip((f - low) / (low * 0.3 + 1), 0, 1) * np.clip((high - f) / (high * 0.3), 0, 1)
    x = np.stack([np.fft.irfft(size * np.exp(2j * np.pi * rng.random(f.size)), count) for _ in (0, 1)], 1)
    return x / x.std()


def drops(rng, seconds, count, make, loud=(0.2, 1.0)):
    total = int(seconds * RATE)
    out = np.zeros((total, 2))
    for _ in range(count):
        sound = make() * rng.uniform(*loud)
        pan = rng.uniform(-0.9, 0.9)
        np.add.at(out, (rng.integers(total) + np.arange(sound.size)) % total, sound[:, None] * np.sqrt(np.array([1 - pan, 1 + pan]) / 2))
    return out


def echoed(rng, x, seconds, amount):
    echo, total = room(rng, seconds), len(x)
    out = x.copy()
    tail = np.stack([fftconvolve(x[:, ear], echo[:, ear]) for ear in (0, 1)], 1)
    for start in range(0, len(tail), total):
        out[:len(tail[start:start + total])] += tail[start:start + total] * amount
    return out


def ambience(kind):
    rng = np.random.default_rng(zlib.crc32(kind.encode()))
    long = 18.0
    t = clock(long)
    turn = lambda times, phase=0.0: (0.5 + 0.5 * np.sin(2 * np.pi * (times * t / long + phase)))[:, None]

    def chirp(low, high, length, decay):
        s = clock(length)
        f = rng.uniform(low, high)
        return np.sin(2 * np.pi * f * s * (1 + rng.uniform(-0.1, 0.25) * s / length)) * np.exp(-decay * s)

    def crackle():
        s = clock(0.03)
        return band(rng.standard_normal(s.size), rng.uniform(500, 2500), 9000) * np.exp(-s * rng.uniform(150, 600))

    def groan_wood():
        s = clock(rng.uniform(0.5, 1.4))
        f = rng.uniform(70, 170) * (1 + 0.25 * np.sin(s * rng.uniform(3, 7)))
        return band(saw(np.cumsum(f) / RATE) * (rng.standard_normal(s.size) * 0.3 + 0.7), 200, 1600) * np.sin(np.pi * s / s[-1]) ** 2 * 0.3

    wind = lambda low, high: loop_noise(rng, long, low, high, -0.7)
    if kind == "rain":
        x = loop_noise(rng, long, 500, 9000, -0.35) * 0.5 + loop_noise(rng, long, 60, 400, -0.6) * 0.18 + drops(rng, long, 900, lambda: chirp(900, 3400, 0.03, 160), (0.1, 0.9)) * 0.6
    elif kind == "wind":
        x = wind(90, 700) * (0.25 + 0.75 * turn(2)) * 0.7 + wind(500, 1900) * (turn(3, 0.3) ** 3) * 0.5 + wind(1500, 5000) * turn(2, 0.6) ** 4 * 0.12
    elif kind == "fire":
        x = loop_noise(rng, long, 40, 500, -0.5) * (0.6 + 0.4 * turn(7)) * 0.5 + drops(rng, long, 420, crackle, (0.1, 1.6)) * 0.7
    elif kind == "sea":
        x = sum(loop_noise(rng, long, 80, 3500, -0.75) * turn(n, p) ** 2 * g for n, p, g in ((3, 0, 0.8), (4, 0.4, 0.5))) + wind(120, 600) * 0.2
    elif kind == "garden":
        s = clock(0.5)
        cricket = lambda: np.sin(2 * np.pi * 4300 * s) * (np.sin(2 * np.pi * 15 * s) > 0.2) * np.sin(np.pi * s / 0.5) * 0.12
        owl = lambda: np.concatenate([np.sin(2 * np.pi * 390 * clock(d)) * np.sin(np.pi * clock(d) / d) for d in (0.25, 0.12, 0.6)]) * 0.35
        x = wind(120, 900) * (0.3 + 0.5 * turn(2)) * 0.4 + drops(rng, long, 22, cricket) + echoed(rng, drops(rng, long, 2, owl, (0.5, 0.7)), 2.5, 1.0)
    elif kind == "mansion":
        x = wind(60, 260) * (0.5 + 0.5 * turn(2)) * 0.45 + echoed(rng, drops(rng, long, 6, groan_wood), 2.4, 1.0) * 0.8
        tick = drops(rng, 1.0, 1, lambda: crackle() * 0.6, (0.5, 0.5))
        x += echoed(rng, np.tile(tick, (18, 1)), 1.2, 0.8) * 0.5
    elif kind == "sewer":
        x = loop_noise(rng, long, 200, 2600, -0.6) * 0.28 + echoed(rng, drops(rng, long, 26, lambda: chirp(700, 1900, 0.09, 45)), 3.2, 1.2) * 0.7 + wind(40, 160) * 0.3
    elif kind == "roof":
        x = wind(80, 800) * (0.3 + 0.7 * turn(3)) * 0.7 + loop_noise(rng, long, 70, 300, -0.8) * 0.2 + echoed(rng, drops(rng, long, 3, lambda: anvil(rng, 0, 1, 0.25)), 3, 0.9)
    else:  # laboratory
        hum = sum(np.sin(2 * np.pi * round(f * long) / long * t) * g for f, g in ((50, 0.5), (100, 0.35), (150, 0.14), (300, 0.07), (1210, 0.012)))
        x = hum[:, None] * 0.7 + loop_noise(rng, long, 250, 3000, -0.4) * 0.16 + echoed(rng, drops(rng, long, 9, lambda: chirp(1500, 1510, 0.09, 12) * 0.25), 1.4, 0.8)
    x = x / np.sqrt((x ** 2).mean()) * 0.09
    return np.tanh(x)


# --- Weapons and creatures --------------------------------------------------------------

def shot(rng, long, low, crack, weight, wet=0.5, metal=0.0):
    t = clock(long)
    noise = rng.standard_normal(t.size)
    x = band(noise, 700, 9500) * np.exp(-crack * t) * 1.1
    x += band(noise, 90, 1100) * np.exp(-crack * 0.38 * t) * weight
    x += np.sin(2 * np.pi * (low * t + low / 28 * (1 - np.exp(-30 * t)))) * np.exp(-crack * 0.22 * t) * weight
    if metal:
        s = np.maximum(t - 0.05, 0)
        x += sum(np.sin(2 * np.pi * f * s) * np.exp(-34 * s) for f in (1830, 2740, 4120)) * metal * (t > 0.05)
    x = np.tanh(x * 2.4) * np.clip((long - t) / (long * 0.4), 0, 1)
    return echoed(rng, np.repeat(np.r_[x, np.zeros(int(0.7 * RATE))][:, None], 2, 1), 0.9, wet)


def clicks(rng, marks, long):
    out = np.zeros(int(long * RATE))
    for when, pitch_, gain in marks:
        s = clock(0.09)
        sound = (sum(np.sin(2 * np.pi * pitch_ * m * s) * np.exp(-d * s) for m, d in ((1, 60), (1.7, 80), (2.6, 110))) * 0.4 + band(rng.standard_normal(s.size), 1500, 9000) * np.exp(-90 * s)) * gain
        start = int(when * RATE)
        out[start:start + s.size] += sound[:out.size - start]
    return out


def throat(rng, long, pitch_, rough, vowels, rise=0.12):
    """Undead voice: a ragged buzz through a mouth that changes shape."""
    t = clock(long)
    drift = np.interp(t, np.linspace(0, long, 9), rng.uniform(0.82, 1.2, 9)) * np.interp(t, [0, long * 0.35, long], [0.85, 1.12, 0.72])
    phase = np.cumsum(pitch_ * drift * (1 + band(rng.standard_normal(t.size), high=40) * rough * 3)) / RATE
    buzz = saw(phase) * (0.7 + 0.5 * saw(phase * 0.5)) + band(rng.standard_normal(t.size), 300, 4500) * rough * 1.4
    out = np.zeros(t.size)
    marks = np.linspace(0, long, len(vowels))
    for index, vowel in enumerate(vowels):
        here = np.interp(t, marks, np.eye(len(vowels))[index])
        out += here * sum(band(buzz, c * 0.86, c * 1.16, 1) * g for c, g in zip(vowel, (1.0, 0.6, 0.25)))
    out = np.tanh(out * 2.2) * np.clip(t / rise, 0, 1) * np.clip((long - t) / (long * 0.4), 0, 1)
    return echoed(rng, np.repeat(np.r_[out, np.zeros(int(0.4 * RATE))][:, None], 2, 1), 0.8, 0.4)


A, O, U, E = (700, 1150, 2500), (460, 820, 2400), (320, 720, 2200), (480, 1750, 2500)


def effect(name):
    rng = np.random.default_rng(zlib.crc32(name.encode()))
    if name.startswith("groan"):
        k = int(name[-1])
        x = throat(rng, 1.1 + 0.25 * k, (74, 92, 61, 108)[k], 0.16 + 0.04 * k, ((U, O, A, U), (O, A, O), (U, U, O), (E, A, U))[k])
    elif name.startswith("snarl"):
        k = int(name[-1])
        x = throat(rng, 0.62, (128, 98, 150)[k], 0.34, ((E, A, A), (O, A, E), (A, E, A))[k], 0.03)
    elif name.startswith("dying"):
        k = int(name[-1])
        x = throat(rng, 1.25, (118, 84, 136)[k], 0.3, ((A, O, U, U), (A, A, U), (E, O, U))[k], 0.02)
    elif name == "thunder":
        t = clock(4.5)
        n = rng.standard_normal((t.size, 2))
        x = band(n, 30, 240) * (np.exp(-1.0 * t) * (0.6 + 0.4 * np.sin(2 * np.pi * 1.7 * t + 1)))[:, None] * 2.4 + band(n, 300, 5000) * np.exp(-7 * t)[:, None] * 0.7
        x = np.tanh(x * 1.6) * np.clip((4.5 - t) / 2, 0, 1)[:, None]
    elif name == "hit":
        t = clock(0.3)
        n = rng.standard_normal(t.size)
        x = np.tanh((np.sin(2 * np.pi * (70 * t + 2 * (1 - np.exp(-40 * t)))) * np.exp(-16 * t) + band(n, 250, 1600) * np.exp(-26 * t) * 1.4 + band(n, 1500, 5000) * np.exp(-40 * t + 6 * np.sin(170 * t)) * 0.25) * 1.5)
    elif name == "reload":
        x = clicks(rng, ((0.02, 900, 0.7), (0.13, 620, 0.8), (0.2, 1500, 0.4), (0.31, 1150, 1.0)), 0.5)
    elif name == "empty":
        x = clicks(rng, ((0.0, 1700, 0.7), (0.045, 1100, 0.35)), 0.2)
    elif name == "door":
        t = clock(1.3)
        x = np.repeat(clicks(rng, ((0.0, 420, 1.0), (0.07, 300, 0.8)), 1.3)[:, None], 2, 1)
        creak = band(saw(np.cumsum(95 + 60 * t + 20 * np.sin(9 * t)) / RATE), 300, 2400) * np.sin(np.pi * np.clip((t - 0.15) / 1.0, 0, 1)) ** 1.5 * 0.5
        x = echoed(rng, x + creak[:, None], 1.6, 0.6)
    elif name == "shot_crossbow":
        t = clock(0.4)
        x = pluck(rng, 41, 0.2, 1.3)[:t.size]
        x = np.r_[x, np.zeros(t.size - x.size)] + band(rng.standard_normal(t.size), 900, 6000) * np.exp(-((t - 0.06) / 0.035) ** 2) * 0.6 + clicks(rng, ((0.0, 700, 0.8),), 0.4)
    elif name == "shot_tesla":
        t = clock(0.5)
        gate = np.repeat(rng.random(int(0.5 * 240) + 1) > 0.35, RATE // 240 + 1)[:t.size]
        x = np.tanh((saw(118 * t) + band(rng.standard_normal(t.size), 1800, 9000) * 1.6) * gate * 1.5) * np.exp(-8 * t)
        x = echoed(rng, np.repeat(x[:, None], 2, 1), 0.7, 0.4)
    else:
        x = shot(rng, *{"shot": (0.3, 74, 26, 0.7, 0.45, 0.12), "shot_magnum": (0.5, 58, 17, 1.1, 0.7, 0.1), "shot_shotgun": (0.6, 47, 13, 1.4, 0.7, 0.0),
                        "shot_smg": (0.12, 96, 48, 0.5, 0.2, 0.18), "shot_launcher": (0.9, 36, 7, 1.7, 0.9, 0.0)}[name])
    if x.ndim == 1:
        x = np.repeat(x[:, None], 2, 1)
    x = x / np.abs(x).max() * 0.8
    x[-400:] *= np.linspace(1, 0, 400)[:, None]
    return x.mean(1) if name != "thunder" else x


SOUNDS = {f"music_{c}{'_fight' if f else ''}": (score, c, f) for c in STYLES for f in (False, True)}
SOUNDS |= {f"place_{k}": (ambience, k) for k in ("garden", "mansion", "sewer", "roof", "laboratory", "rain", "wind", "fire", "sea")}
SOUNDS |= {k: (effect, k) for k in ("shot", "shot_magnum", "shot_shotgun", "shot_smg", "shot_crossbow", "shot_launcher", "shot_tesla", "reload", "empty", "hit", "door", "thunder",
                                    *(f"groan{i}" for i in range(4)), *(f"snarl{i}" for i in range(3)), *(f"dying{i}" for i in range(3)))}


def write(name):
    maker, *asked = SOUNDS[name]
    sound = maker(*asked)
    path = os.path.join(OUT, name + ".ogg")
    with soundfile.SoundFile(path, "w", RATE, 1 if sound.ndim == 1 else 2, format="OGG", subtype="VORBIS", compression_level=0.62) as out:
        for start in range(0, len(sound), 65536):
            out.write(sound[start:start + 65536])
    seam = np.abs(sound[0] - sound[-1]).max()
    return f"{name:28s} {len(sound) / RATE:6.1f} s  rms {np.sqrt((sound ** 2).mean()):.3f}  peak {np.abs(sound).max():.2f}  seam {seam:.3f}  {os.path.getsize(path) // 1024} KB"


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(4) as pool:
        for line in pool.map(write, sys.argv[1:] or SOUNDS):
            print(line, flush=True)
