"""Synthesises the sounds of the loom, the resin kettle and the horn of the signal tower: original work, nothing is
recorded.

    python -I bake_audio_era5.py <out dir>     (needs only Python)
"""
import array, math, random, sys, wave

SR = 22050
R = random.Random(20270101)


def write(name, x, peak):
    top = max(abs(v) for v in x)
    data = array.array('h', (int(v / top * peak * 32767) for v in x))
    with wave.open(f'{sys.argv[1]}/{name}.wav', 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes(data.tobytes())


def strike(x, at, loud, modes, hiss, last):
    """Something wooden or metal is hit; what still rings at the end of the loop goes on at its beginning."""
    n = len(x); a = int(at * SR)
    ph = [R.uniform(0, 6) for _ in modes]
    for i in range(int(last * SR)):
        s = i / SR
        v = sum(m * math.exp(-s / d) * math.sin(2 * math.pi * f * s + p) for (f, m, d), p in zip(modes, ph))
        x[(a + i) % n] += loud * (v + hiss * R.gauss(0, 1) * math.exp(-s / 0.004))


def loom():
    """Shuttle, beam, heddles: two beats of a loom, with the motor below."""
    seconds = 1.6
    n = int(seconds * SR)
    x = [0.10 * math.sin(2 * math.pi * 80 * i / n) + 0.05 * math.sin(2 * math.pi * 160 * i / n) for i in range(n)]
    wood = ((180, 1, .030), (410, .6, .018), (930, .3, .010))
    iron = ((1450, .4, .012), (2600, .3, .008), (610, .5, .016))
    for beat in range(2):
        at = 0.8 * beat
        strike(x, at + 0.02, 1.0, wood, 0.7, 0.2)
        strike(x, at + 0.30, 0.35, iron, 0.5, 0.1)
        strike(x, at + 0.42, 0.55, wood, 0.4, 0.2)
        strike(x, at + 0.66, 0.30, iron, 0.4, 0.1)
    return x


def kettle():
    """A stirrer at 100 Hz of the mains and slow bubbles in something thick."""
    seconds = 3.0
    n = int(seconds * SR)
    x = [0.0] * n
    for f, a in ((50, .22), (100, .35), (150, .10)):
        k = round(f * seconds)
        for i in range(n):
            x[i] += a * math.sin(2 * math.pi * k * i / n)
    for _ in range(16):
        a = R.randrange(n); f0 = R.uniform(90, 190); loud = R.uniform(.25, .7); p = 0.0
        long_ = int(R.uniform(.06, .13) * SR)
        for i in range(long_):
            u = i / long_
            p += 2 * math.pi * f0 * (1 + 1.4 * u) / SR
            x[(a + i) % n] += loud * math.sin(math.pi * u) ** 2 * math.sin(p)
    return x


def horn():
    """A small electric horn: half a second of a harsh fifth, half a second of nothing."""
    seconds = 1.0
    n = int(seconds * SR)
    x = [0.0] * n
    for i in range(n):
        s = i / SR
        loud = min(1.0, s / .012) * min(1.0, max(0.0, (.52 - s) / .03))
        for f, a in ((420, 1.0), (630, .7)):
            x[i] += loud * a * sum(math.sin(2 * math.pi * f * h * s) / h for h in (1, 2, 3, 5))
    return x


write('loom_loop', loom(), 0.6)
write('kettle_loop', kettle(), 0.5)
write('horn_loop', horn(), 0.45)
