"""Musik dan efek suara preview, dibuat dari nol. Jalankan: python music.py -> music.wav"""
import os
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, fftconvolve

SR, DUR = 48000, 15.0
N = int(SR * DUR)
rng = np.random.default_rng(7)
BEAT, DROP = 0.5, 2.5  # 120 BPM, ketukan masuk saat HP muncul


def tt(d):
    return np.arange(int(SR * d)) / SR


def hz(m):
    return 440 * 2 ** ((m - 69) / 12)


def filt(x, kind, fc, order=2):
    return sosfilt(butter(order, fc, kind, fs=SR, output="sos"), x)


class Bus:
    def __init__(self):
        self.x = np.zeros((N + SR * 3, 2))

    def add(self, t, s, g=1.0, pan=0.0):
        i = int(round(t * SR))
        if i < 0 or i >= N:
            return
        a = (pan + 1) * np.pi / 4
        self.x[i:i + len(s)] += (s * g)[:, None] * [np.cos(a), np.sin(a)]


# ---------- Suara
def pluck(m, d=0.55, bright=1.0):
    """Marimba kayu: nada dasar, harmonik ke-4, dan ketukan pemukul."""
    t, f = tt(d), hz(m)
    s = np.sin(2 * np.pi * f * t) * np.exp(-t * 7)
    s += 0.32 * bright * np.sin(2 * np.pi * f * 3.98 * t) * np.exp(-t * 22)
    s += 0.12 * bright * np.sin(2 * np.pi * f * 9.7 * t) * np.exp(-t * 60)
    return s * np.minimum(1, t / 0.002) * np.minimum(1, (d - t) / 0.03)


def bell(m, d=1.4):
    t, f = tt(d), hz(m)
    mod = np.sin(2 * np.pi * f * 3.5 * t) * 1.6 * np.exp(-t * 6)
    return np.sin(2 * np.pi * f * t + mod) * np.exp(-t * 3.6) * np.minimum(1, t / 0.002)


def bass(m, d):
    t, f = tt(d), hz(m)
    s = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(4 * np.pi * f * t) + 0.15 * np.sin(6 * np.pi * f * t)
    return np.tanh(s * 1.4) * np.minimum(1, t / 0.006) * np.minimum(1, (d - t) / 0.04) * np.exp(-t * 1.5)


def pad(notes, d, fc=1800):
    t, out = tt(d), 0
    for m in notes:
        for cents in (-9, 0, 8):
            f = hz(m + cents / 100)
            out = out + 2 * ((t * f + rng.random()) % 1) - 1
    env = np.minimum(1, t / 0.12) * np.minimum(1, (d - t) / 0.25)
    return filt(out / (3 * len(notes)), "low", fc) * env


def kick():
    t = tt(0.34)
    return np.tanh(1.6 * np.sin(2 * np.pi * (48 * t + 11 * (1 - np.exp(-t * 32))))) * np.exp(-t * 11)


def clap():
    t = tt(0.24)
    env = sum(np.where(t >= o, np.exp(-(t - o) * k), 0) for o, k in ((0, 160), (0.011, 160), (0.022, 24)))
    return filt(rng.standard_normal(len(t)), "band", [900, 5200]) * env


def hat(d=0.05):
    t = tt(d + 0.05)
    return filt(rng.standard_normal(len(t)), "high", 8000) * np.exp(-t / d * 3.5)


def tom(f):
    t = tt(0.3)
    return np.sin(2 * np.pi * (f * t + f * 0.02 * (1 - np.exp(-t * 40)))) * np.exp(-t * 14) + 0.25 * filt(rng.standard_normal(len(t)), "low", 1500) * np.exp(-t * 70)


def whoosh(d, up=True):
    t = tt(d)
    n, out = rng.standard_normal(len(t)), np.zeros(len(t))
    p = t / d if up else 1 - t / d
    for lo, hi, c in ((300, 900, .15), (900, 2500, .5), (2500, 7000, .85)):
        out += filt(n, "band", [lo, hi]) * np.exp(-((p - c) / .28) ** 2)
    return out * np.sin(np.pi * t / d) ** 1.4


def pop(f=520, d=0.09):
    t = tt(d)
    return np.sin(2 * np.pi * (f * t + f * 4 * t ** 2)) * np.exp(-t * 38) * np.minimum(1, t / 0.0015)


def click():
    t = tt(0.05)
    return np.sin(2 * np.pi * 1900 * t) * np.exp(-t * 130) + 0.4 * filt(rng.standard_normal(len(t)), "high", 3000) * np.exp(-t * 220)


drums, low, keys, pads, sfx = Bus(), Bus(), Bus(), Bus(), Bus()

# ---------- Musik: C, G, Am, F, jeda di Dm, naik ke G, selesai di C
BARS = [(2.5, 36, [60, 64, 67, 71]), (4.5, 31, [59, 62, 67, 69]), (6.5, 33, [60, 64, 67, 69]), (8.5, 29, [57, 60, 64, 65])]
RIFF = {0: 0, 1: 2, 3: 3, 4: 1, 6: 2, 7: 3, 8: 0, 10: 3, 11: 2, 13: 1, 14: 2, 15: 3}  # posisi 1/16 -> nada akor

# Pembuka: petikan pelan yang makin ramai
for i, m in enumerate([60, 67, 64, 67, 60, 67, 65, 67, 69, 71]):
    keys.add(i * 0.25, pluck(m, bright=.6), 0.35 + i * .05, -.25 if i % 2 else .25)
for b in range(1, 5, 2):
    drums.add(b * BEAT, clap(), 0.35)

for start, root, chord in BARS:
    pads.add(start, pad(chord, 2.1), 1.0)
    for b in range(4):
        t = start + b * BEAT
        drums.add(t, kick(), 1.0)
        if b % 2:
            drums.add(t, clap(), 0.62)
        drums.add(t + .25, hat(.09), 0.34, .15)
        for q in (0, .125, .375):
            drums.add(t + q, hat(.03), 0.15, -.2)
    for off, oct_, d in ((0, 0, .3), (.375, 0, .12), (.5, 12, .14), (.75, 0, .22), (1.0, 0, .3), (1.375, 12, .12), (1.5, 7, .2), (1.75, 0, .2)):
        low.add(start + off, bass(root + oct_, d), 1.0)
    for step, n in RIFF.items():
        keys.add(start + step * .125, pluck(chord[n] + 12), 0.85 if step % 4 == 0 else 0.6, .35 * (-1) ** step)

# Adegan malam: drum berhenti, tinggal pad, nadi, dan bunyi tombol meteran
pads.add(10.5, pad([50, 57, 60, 65], 2.1, 900), 1.0)
for b in range(4):
    drums.add(10.5 + b * BEAT, kick(), 0.5 if b % 2 == 0 else 0.0)
    keys.add(10.5 + b * BEAT, pluck([62, 65, 69, 72][b], bright=.4), 0.45, .3 * (-1) ** b)
low.add(10.5, bass(38, 1.9), 0.8)
drums.add(11.9, whoosh(.6), 0.5)

# Lampu menyala, lalu akor penutup tepat saat maskot mendarat
pads.add(12.5, pad([55, 59, 62, 67], 1.55, 2600), 1.1)
low.add(12.5, bass(31, .45), 1.0)
for i in range(3):
    drums.add(12.5 + i * BEAT, kick(), 1.0)
    low.add(12.5 + i * BEAT + .25, bass(31 + 12 * (i % 2), .2), .9)
for i in range(8):
    drums.add(13.0 + i * .125, clap(), 0.12 + i * .06)
for i, m in enumerate([67, 71, 74, 79, 74, 79, 83, 86, 79, 83, 86, 91]):
    keys.add(12.5 + i * .125, pluck(m), 0.5 + i * .02, .4 * (-1) ** i)
drums.add(14.0, kick(), 1.15)
drums.add(14.0, clap(), 0.8)
low.add(14.0, bass(36, .95), 1.1)
pads.add(14.0, pad([60, 64, 67, 72], 1.0, 3000), 1.2)
for i, m in enumerate([72, 76, 79, 84]):
    keys.add(14.0 + i * .02, bell(m, 1.6), 0.4, -.3 + i * .2)
for i, m in enumerate([84, 88, 91]):
    keys.add(14.375 + i * .125, pluck(m), 0.5, .2 * i)

# ---------- Efek, mengikuti waktu di motion.html
for i, t0 in enumerate([.1, .22, .36, .55, .62, .74, .86, 1.02, 1.12, 1.24]):  # barang mendarat
    sfx.add(t0 + .385, tom([82, 98, 90, 150, 165, 135, 145, 170, 185, 175][i]), 0.95 if i < 3 else 0.6, [-.5, .5, 0, -.7, .7, -.3, .2, .6, -.5, 0][i])
sfx.add(2.02, whoosh(.5), 0.8)  # maskot melompat
sfx.add(2.3, pop(360, .14), 0.8)
sfx.add(2.5, whoosh(.8, False), 0.6)
for i, (d, m) in enumerate([(0, 72), (1, 76), (2, 79), (5, 84), (6, 88), (7, 91)]):  # barang masuk tombol setor
    sfx.add(3.34 + i * .06, bell(m, .5), 0.32, -.4 + i * .16)
for t in (4.2, 4.55, 4.85, 5.2, 6.42, 7.18, 10.98):  # ketukan jari
    sfx.add(t, click(), 0.75)
    sfx.add(t + .02, pop(640), 0.4)
for t in (5.42, 7.12, 10.35):
    sfx.add(t, whoosh(.6), 0.5)
for i in range(4):  # pin jatuh
    sfx.add(6.02 + i * .09, pop(430 + i * 90), 0.55, [.2, -.5, .6, -.6][i])
for i in range(2):  # QR terpindai
    sfx.add(8.36 + i * .09, np.sin(2 * np.pi * hz(88 + i * 5) * tt(.07)) * np.hanning(int(SR * .07)), 0.4)
for i in range(14):  # koin
    sfx.add(8.72 + i * .085 + rng.random() * .03, bell([84, 88, 91, 96, 93][i % 5], .7), 0.3 * .94 ** i, rng.uniform(-.8, .8))
for i in range(4):  # tombol meteran
    sfx.add(11.02 + (.65 + .4 * i) / 1.75, np.sin(2 * np.pi * hz([74, 77, 81, 86][i]) * tt(.1)) * np.hanning(int(SR * .1)), 0.55)
for i, m in enumerate([79, 83, 86, 91, 95]):  # lampu menyala
    sfx.add(12.46 + i * .035, bell(m, 1.2), 0.3, -.4 + i * .2)
sfx.add(12.85, whoosh(.7), 0.8)
for i in range(6):  # lemparan juggling, tangan bergantian
    sfx.add(13.5 + i * .25, pop([520, 660][i % 2], .11), 0.55, [-.5, .5][i % 2])


# ---------- Mix
def level(bus, db):
    """Samakan RMS bagian yang berbunyi, supaya keseimbangan antar-bus terukur."""
    x = bus.x[:N]
    loud = np.sqrt((x ** 2).mean(1))
    rms = np.sqrt((x[loud > loud.max() * .02] ** 2).mean())
    bus.x *= 10 ** (db / 20) / rms


for bus, db in ((drums, -17), (low, -19), (keys, -20), (pads, -27), (sfx, -20)):
    level(bus, db)

duck = np.ones(N + SR * 3)
for t in [s + b * BEAT for s, *_ in BARS for b in range(4)] + [12.5, 13.0, 13.5, 14.0]:
    i, e = int(t * SR), tt(.26)
    duck[i:i + len(e)] = np.minimum(duck[i:i + len(e)], .35 + .65 * (e / .26) ** 1.4)
low.x *= duck[:, None] ** .7
pads.x *= duck[:, None]

t = tt(1.5)
space = np.stack([filt(rng.standard_normal(len(t)), "band", [350, 7000]) * np.exp(-t * 5.2) for _ in range(2)], 1)
space /= np.sqrt((space ** 2).sum(0))
send = keys.x * .32 + sfx.x * .26 + pads.x * .3 + drums.x * .05
wet = np.stack([fftconvolve(send[:, c], space[:, c])[:len(send)] for c in range(2)], 1)

mix = (drums.x + low.x + keys.x + pads.x + sfx.x + wet)[:N]
mix = np.stack([filt(mix[:, c], "high", 32) for c in range(2)], 1)
mix = np.tanh(mix * 1.5) / 1.5
fade = np.minimum(1, (DUR - np.arange(N) / SR) / .35)[:, None]
mix *= fade * np.minimum(1, np.arange(N) / SR / .005)[:, None]
mix *= .84 / np.abs(mix).max()
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "music.wav")
wavfile.write(out, SR, (mix * 32767).astype(np.int16))
print("ok", mix.shape, "rms per detik:", [round(20 * np.log10(np.sqrt((mix[i * SR:(i + 1) * SR] ** 2).mean()) + 1e-9), 1) for i in range(15)])
