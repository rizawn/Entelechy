"""Sounds of water, fire, steam and current, synthesised with the helpers of bake_audio.py.

    python -I bake_audio_steam.py <out dir>     (needs numpy and ffmpeg)
"""
import pathlib, sys

HELPERS = (pathlib.Path(__file__).parent / "bake_audio.py").read_text(encoding="utf8").split("\nfor i in range(4):")[0]
sys.argv = [sys.argv[0], "", sys.argv[1]]
exec(HELPERS)

for i in range(3):
    v = R.uniform(0.9, 1.1)
    drops = many(40, 0.9, 700 * v, 3800, 0.05, 0.012, (0.05, 0.75), (0.05, 0.4))
    save(f"splash_{i}", at(0.9, (0, burst(0.5, 180, 1900 * v, 0.012, 0.11) * 1.4)) + drops, 0.6)
    env = np.sin(np.pi * t(0.7) / 0.7) ** 2
    save(f"swim_{i}", band(noise(0.7), 240, 1500 * v) * env + many(16, 0.7, 700, 2600, 0.04, 0.01, (0.1, 0.5), (0.01, 0.05)), 0.4)
for i in range(2):
    gulp = np.zeros(int(1.1 * SR))
    for k in range(26):
        s = modes(0.07, [(R.uniform(320, 900) * (1 + k / 40), 1, R.uniform(0.012, 0.03))]) * R.uniform(0.2, 1)
        n = int((0.05 + k * 0.034) * SR)
        gulp[n : n + len(s)] += s[: len(gulp) - n]
    save(f"pour_{i}", gulp * 0.5 + band(noise(1.1), 400, 3200) * np.sin(np.pi * t(1.1) / 1.1) * 0.5, 0.55)

# One second is one turn of the crankshaft: the piston lets steam out twice.
x = t(1.0)
chuff = np.zeros(SR)
for when in (0.05, 0.55):
    s = burst(0.42, 500, 5200, 0.012, 0.085) + burst(0.42, 70, 260, 0.006, 0.05) * 0.8
    chuff[(np.arange(len(s)) + int(when * SR)) % SR] += s
low = band(noise(1.0), 50, 180)
save("chuff_loop", chuff + low / low.std() * 0.05, 0.55)
hiss = band(noise(4.0), 1800, 9000)
save("hiss_loop", hiss / hiss.std() * (1 + 0.12 * np.sin(2 * np.pi * 3 * t(4.0))), 0.35)
fire = band(noise(8.0), 60, 420)
crackle = np.zeros(8 * SR)
for _ in range(150):
    s = burst(0.03, 900, 6500, 0.0004, R.uniform(0.002, 0.007)) * R.uniform(0.1, 1) ** 2
    crackle[(np.arange(len(s)) + R.integers(0, 8 * SR)) % (8 * SR)] += s
save("fire_loop", fire / fire.std() * 0.13 + crackle * 0.8, 0.5)
hum = sum(a * np.sin(2 * np.pi * f * x + p) for f, a, p in [(100, 1, 0), (200, 0.5, 1), (300, 0.3, 2), (700, 0.12, 0.5), (1100, 0.05, 1.4)])
save("hum_loop", hum * (1 + 0.1 * np.sin(2 * np.pi * 2 * x)) + band(noise(1.0), 1500, 4000) * 0.3, 0.35)

# Electric: a bell with its hammer, a contactor that falls in, wheels over two rail joints a second.
bell = np.zeros(SR)
for k in range(10):
    s = modes(0.5, [(1480, 1, 0.09), (2210, 0.7, 0.07), (3950, 0.35, 0.04), (5700, 0.15, 0.02)])
    bell[(np.arange(len(s)) + k * SR // 10) % SR] += s
save("bell_loop", bell, 0.45)
clunk = modes(0.25, [(170, 1, 0.03), (420, 0.8, 0.02), (1900, 0.4, 0.006)])
save("clunk", clunk + at(0.25, (0, burst(0.1, 900, 5000, 0.0005, 0.006) * 0.8), (0.018, burst(0.1, 700, 4000, 0.0005, 0.005) * 0.4)), 0.5)
roll = band(noise(1.0), 60, 700)
rail = roll / roll.std() * 0.08
for when in (0.1, 0.22, 0.6, 0.72):
    s = modes(0.2, [(210, 1, 0.03), (640, 0.5, 0.02), (1500, 0.2, 0.01)]) + burst(0.2, 400, 2500, 0.001, 0.01) * 0.4
    rail[(np.arange(len(s)) + int(when * SR)) % SR] += s * 0.7
save("rail_loop", rail, 0.45)
