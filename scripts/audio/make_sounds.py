"""Make the few sounds of chapter 1 from noise and sine waves, so they need no licence.
Runs in Blender's Python, which has numpy:  blender -b --factory-startup --python-exit-code 1 -P make_sounds.py -- out_folder"""
import os, sys, wave
import numpy as np
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1]); R = 32000; rng = np.random.default_rng(3)
os.makedirs(OUT, exist_ok=True)

def band(seconds, low, high, tilt=1.0):
    """Noise between two frequencies. It loops without a click, because it is built from whole waves."""
    n = int(seconds * R); f = np.fft.rfftfreq(n, 1 / R); s = (rng.standard_normal(len(f)) + 1j * rng.standard_normal(len(f))) * ((f > low) & (f < high)) / np.maximum(f, 1) ** tilt
    x = np.fft.irfft(s, n); return x / np.abs(x).max()
def save(name, x, peak):
    x = x / np.abs(x).max() * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())
    print("RESULT", name, round(len(x) / R, 1), "s")

t = np.arange(int(9 * R)) / R                                     # a church bell: the usual five partials and a few high ones, each beating a little
bell = sum(a * np.exp(-t / d) * (np.sin(2 * np.pi * 196 * m * t) + .5 * np.sin(2 * np.pi * 196 * m * 1.003 * t)) for m, a, d in ((.5, .6, 4.5), (1, .8, 3), (1.19, .55, 2.2), (1.5, .3, 1.6), (2, .6, 1.5), (2.66, .22, .8), (3.01, .2, .6), (4.1, .13, .35)))
save("bell", bell * np.minimum(1, t / .004) * np.minimum(1, (9 - t) / .5), .8)

n = int(8 * R); fire = band(8, 60, 900, .9) * .30                 # a low roar and dry cracks
for at in rng.integers(0, n, 150):
    k = int(rng.uniform(.002, .02) * R); crack = rng.standard_normal(k) * np.exp(-np.arange(k) / (k * .2)) * rng.pareto(2.2) * .10; fire[(at + np.arange(k)) % n] += np.clip(crack, -.9, .9)
save("fire", fire, .7)

t = np.arange(12 * R) / R; swell = .35 + .65 * np.maximum(0, np.sin(2 * np.pi * t / 6)) ** 2                       # waves on shingle
save("sea", band(12, 80, 700, .8) * swell + band(12, 1500, 7000, .5) * swell ** 3 * .25, .6)

t = np.arange(int(2.2 * R)) / R; save("burn", band(2.2, 900, 9000, .4) * np.minimum(1, t / .05) * np.exp(-t / .7) + band(2.2, 50, 200) * np.exp(-t / .5) * .6, .7)
t = np.arange(int(1.8 * R)) / R; save("murmur", band(1.8, 250, 2600, .8) * np.sin(np.pi * t / 1.8) ** 2, .5)      # a breath close to the ear
t = np.arange(int(.9 * R)) / R; creak = sum(np.sin(2 * np.pi * np.cumsum(f * (1 + .35 * np.sin(np.pi * t / .9))) / R) / k for k, f in enumerate((95, 191, 287, 520, 910), 1))                  # a floor board
save("creak", creak * (np.sin(2 * np.pi * (26 + 14 * t) * t) > -.2) * np.sin(np.pi * t / .9) ** .7 + band(.9, 300, 3000)[:len(t)] * .15, .45)
t = np.arange(int(.45 * R)) / R; save("scratch", band(.45, 1800, 9000, .2) * np.sin(np.pi * t / .45) * (.6 + .4 * np.sin(2 * np.pi * 38 * t)), .35)                      # a nail on plaster
n = int(2.4 * R); fall = band(2.4, 40, 400) * np.exp(-np.arange(n) / R / .35) * .8                                  # plaster comes down
for at in (rng.beta(1.3, 3, 220) * (n - 3000)).astype(int):
    k = int(rng.uniform(.004, .05) * R); fall[at:at + k] += rng.standard_normal(k) * np.exp(-np.arange(k) / (k * .25)) * rng.uniform(.05, .45)
save("crumble", np.convolve(fall, np.ones(5) / 5, "same"), .7)
# the tune: Hanno hums it, Tam whistles it later in the story. (half tones above A2, beats)
TUNE = ((0, 1), (3, 1), (7, 1.5), (5, .5), (3, 1), (2, 1), (0, 2), (3, 1), (7, 1), (10, 1.5), (8, .5), (7, 3), (None, 2)); beat = .62
out = []
for half, beats in TUNE:
    n = int(beats * beat * R); s = np.arange(n) / R
    if half is None: out.append(np.zeros(n)); continue
    f = 110 * 2 ** (half / 12) * (1 + .006 * np.sin(2 * np.pi * 4.8 * s) * np.minimum(1, s / .4)); ph = 2 * np.pi * np.cumsum(f) / R
    out.append((np.sin(ph) + .35 * np.sin(2 * ph) + .10 * np.sin(3 * ph)) * np.minimum(1, s / .09) * np.minimum(1, (s[-1] - s) / .12))
save("hum", np.concatenate(out), .5)
