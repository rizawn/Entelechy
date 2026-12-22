"""Synthesises the game's foley and prepares the bird recording.

    python -I bake_audio.py <reveil.ogg> <out dir>     (needs numpy and ffmpeg)

Strikes are modal synthesis (decaying partials plus a noise burst), so they are original
work. The birds are "Reveil des oiseaux" by Joseph Sardin, CC0, Wikimedia Commons.
"""
import subprocess, sys
import numpy as np

SRC, OUT = sys.argv[1], sys.argv[2]
SR = 44100
R = np.random.default_rng(20261223)


def t(sec):
    return np.arange(int(sec * SR)) / SR


def band(x, lo, hi, soft=0.25):
    """Band-pass by FFT; seamless on loops because it is circular."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    g = 1 / (1 + (lo / np.maximum(f, 1)) ** (2 / soft)) / (1 + (f / hi) ** (2 / soft))
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def noise(sec):
    return R.standard_normal(int(sec * SR))


def modes(sec, parts):
    x = t(sec)
    return sum(a * np.exp(-x / d) * np.sin(2 * np.pi * f * x + R.uniform(0, 6)) for f, a, d in parts)


def burst(sec, lo, hi, attack, decay):
    x = t(sec)
    n = band(noise(sec), lo, hi)
    return n / np.abs(n).max() * np.minimum(x / attack, 1) * np.exp(-x / decay)


def at(length, *events):
    out = np.zeros(int(length * SR))
    for when, snd in events:
        i = int(when * SR)
        s = snd[: len(out) - i]
        out[i : i + len(s)] += s
    return out


def save(name, x, peak=0.8):
    if not name.endswith("loop"):
        fade = min(len(x) // 8, 400)
        x = x.copy()
        x[-fade:] *= np.linspace(1, 0, fade)
    x = x / np.abs(x).max() * peak
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/{name}.ogg"], input=pcm, check=True)


def many(n, length, lo, hi, dur, decay, span, gain):
    return at(length, *[(R.uniform(*span), burst(dur, lo, hi, 0.001, decay) * R.uniform(*gain)) for _ in range(n)])


for i in range(4):
    v = R.uniform(0.9, 1.12)
    thud = at(0.32, (0.0, burst(0.12, 60, 240 * v, 0.006, 0.03)), (0.09, burst(0.12, 70, 300 * v, 0.008, 0.03) * 0.6))
    save(f"step_grass_{i}", thud * 0.7 + many(14, 0.32, 2200 * v, 8500, 0.05, 0.012, (0, 0.2), (0.1, 0.35)), 0.5)
    grit = many(26, 0.32, 900, 5200 * v, 0.03, 0.006, (0, 0.16), (0.1, 0.4))
    save(f"step_dirt_{i}", thud + grit, 0.5)
    heel = at(0.32, (0, burst(0.08, 180, 1500 * v, 0.001, 0.012)), (0.07, burst(0.06, 250, 2400, 0.001, 0.01) * 0.6))
    save(f"step_stone_{i}", heel + grit * 0.6, 0.5)
for i in range(3):
    v = R.uniform(0.93, 1.08)
    wood = [(172 * v, 1.0, 0.055), (318 * v, 0.7, 0.045), (545 * v, 0.5, 0.03), (905 * v, 0.35, 0.02), (1480 * v, 0.2, 0.012)]
    save(f"chop_{i}", modes(0.5, wood) + at(0.5, (0, burst(0.05, 900, 6000, 0.0005, 0.007) * 1.3))
         + many(7, 0.5, 1500, 7000, 0.02, 0.004, (0.03, 0.2), (0.1, 0.3)))
    rock = [(2150 * v, 0.5, 0.09), (3410 * v, 0.4, 0.06), (5230 * v, 0.25, 0.04), (640 * v, 0.4, 0.02)]
    save(f"mine_{i}", modes(0.6, rock) * 0.6 + at(0.6, (0, burst(0.08, 300, 5000, 0.0005, 0.014) * 1.5))
         + many(12, 0.6, 1200, 5000, 0.02, 0.005, (0.06, 0.4), (0.1, 0.3)))
    tap = [(410 * v, 0.9, 0.03), (780 * v, 0.6, 0.025), (2650 * v, 0.25, 0.05), (4300 * v, 0.12, 0.04)]
    save(f"tap_{i}", modes(0.3, tap) + at(0.3, (0, burst(0.03, 1000, 6000, 0.0005, 0.004))))
    save(f"stones_{i}", at(0.55, *[(k * 0.05 + R.uniform(0, 0.03), modes(0.08, [(R.uniform(500, 1500), 0.6, 0.012),
         (R.uniform(1800, 3000), 0.4, 0.008)]) * R.uniform(0.3, 1)) for k in range(7)]), 0.6)
    env = np.convolve(np.abs(noise(0.6)), np.hanning(1800), "same")
    save(f"rustle_{i}", band(noise(0.6), 1500, 7500) * (env / env.max()) ** 3 * np.sin(np.pi * t(0.6) / 0.6), 0.5)

save("land", at(0.35, (0, burst(0.2, 40, 260, 0.004, 0.05)), (0.02, burst(0.1, 900, 5000, 0.004, 0.02) * 0.25)), 0.6)
fall = many(30, 3.2, 700, 5000, 0.05, 0.01, (1.4, 2.2), (0.2, 0.8))
fall += at(3.2, (1.5, burst(1.2, 35, 220, 0.01, 0.22) * 2.2), (1.42, burst(1.6, 900, 7000, 0.12, 0.35) * 0.9))
when = 0.0
while when < 1.35:  # stick-slip fibres, faster and louder as the trunk goes over
    fall += at(3.2, (when, modes(0.09, [(R.uniform(230, 420), 1, 0.012), (R.uniform(700, 1500), 0.6, 0.008)]) * (0.2 + when * 0.5)))
    when += R.uniform(0.02, 0.09) * (1.5 - when * 0.8)
save("tree_fall", fall, 0.85)

# Machine loops: one second is one turn of the shaft, so pitch_scale = rpm / 60 keeps step.
x = t(1.0)
rumble = band(noise(1.0), 45, 190)
shaft = rumble / rumble.std() * (0.6 + 0.4 * np.sin(2 * np.pi * x))
squeak = band(noise(1.0), 900, 1500) * np.exp(-(((x - 0.3) / 0.05) ** 2))
knock = np.roll(burst(1.0, 200, 900, 0.004, 0.03), int(0.6 * SR))
save("shaft_loop", shaft * 0.25 + squeak / np.abs(squeak).max() * 0.22 + 0.12 * knock, 0.5)
teeth = np.zeros(SR)
for k in range(24):
    s = modes(0.08, [(R.uniform(760, 880), 1, 0.011), (R.uniform(1640, 1820), 0.6, 0.008), (3100, 0.25, 0.006)]) * R.uniform(0.6, 1)
    teeth[(np.arange(len(s)) + int(k * SR / 24)) % SR] += s
save("gears_loop", teeth + shaft * 0.12, 0.5)
grind = np.zeros(SR * 2)
for k in range(110):
    s = burst(0.07, R.uniform(200, 900), R.uniform(1800, 5000), 0.001, R.uniform(0.004, 0.02)) * R.uniform(0.1, 1) ** 2
    grind[(np.arange(len(s)) + R.integers(0, SR * 2)) % (SR * 2)] += s
low = band(noise(2.0), 50, 320)
save("crusher_loop", grind + low / low.std() * 0.12, 0.7)

wind = band(noise(24.0), 90, 620)
leaves = band(noise(24.0), 2200, 8000)
spec = np.fft.rfft(noise(24.0)) * (np.fft.rfftfreq(24 * SR, 1 / SR) < 0.35)
gust = np.fft.irfft(spec, 24 * SR)
g = 0.45 + 0.55 * (gust - gust.min()) / np.ptp(gust)
save("wind_loop", wind / wind.std() * g**1.5 + leaves / leaves.std() * 0.16 * g**3, 0.6)

# Sawmill blade: a steady ring over motor-less wood rasp; belt: soft slaps; river: broad babble.
x = t(1.0)
ring = sum(a * np.sin(2 * np.pi * f * x) for f, a in [(612, 0.5), (1224, 0.35), (1836, 0.16)])
rasp = band(noise(1.0), 1400, 6800) * (0.65 + 0.35 * np.sign(np.sin(2 * np.pi * 36 * x)))
save("saw_loop", rasp / rasp.std() * 0.22 + ring * 0.10 + shaft * 0.10, 0.5)
slap = np.zeros(SR)
for k in range(4):
    s = burst(0.09, 120, 900, 0.003, 0.018) * R.uniform(0.6, 1)
    slap[(np.arange(len(s)) + int(k * SR / 4)) % SR] += s
save("belt_loop", slap * 0.6 + rumble / rumble.std() * 0.10, 0.45)
flow = band(noise(9.0), 260, 2600)
babble = np.zeros(9 * SR)
for _ in range(900):
    s = modes(0.05, [(R.uniform(380, 1500), 1, R.uniform(0.006, 0.018))]) * R.uniform(0.1, 1) ** 2
    babble[(np.arange(len(s)) + R.integers(0, 9 * SR)) % (9 * SR)] += s
save("water_loop", flow / flow.std() * 0.2 + babble * 0.35, 0.6)

# Birds: 70 s of the recording, low rumble removed, ends cross-faded so it loops.
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", "40", "-t", "76", "-i", SRC, "-filter_complex",
                "[0]highpass=f=700,asplit[a][b];[a]atrim=6:76,asetpts=PTS-STARTPTS[m];[b]atrim=0:6,asetpts=PTS-STARTPTS[h];"
                "[m][h]acrossfade=d=6:c1=tri:c2=tri,alimiter=limit=0.7", "-c:a", "libvorbis", "-q:a", "3",
                f"{OUT}/birds_loop.ogg"], check=True)
