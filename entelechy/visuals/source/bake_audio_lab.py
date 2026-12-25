"""Synthesises the sounds of the laboratory and of the electronics machines: original work, nothing is recorded.

    python -I bake_audio_lab.py <out dir>     (needs only Python)
"""
import array, math, random, sys, wave

SR = 22050
R = random.Random(20261225)


def write(name, x, peak):
    top = max(abs(v) for v in x)
    data = array.array('h', (int(v / top * peak * 32767) for v in x))
    with wave.open(f'{sys.argv[1]}/{name}.wav', 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes(data.tobytes())


def click(pitch, second):
    """A contact closes: two short strikes of springy metal, the second weaker."""
    n = int(0.09 * SR); x = [0.0] * n
    for at, loud in ((0.0, 1.0), (second, 0.45)):
        ph = [R.uniform(0, 6) for _ in range(4)]
        for i in range(int(at * SR), n):
            s = i / SR - at
            x[i] += loud * (sum(a * math.exp(-s / d) * math.sin(2 * math.pi * f * pitch * s + p)
                                for (f, a, d), p in zip(((2100, 1, .006), (3650, .7, .004), (5200, .4, .003), (640, .5, .010)), ph))
                            + 0.8 * R.gauss(0, 1) * math.exp(-s / 0.0012))
    return x


def loop(seconds, tones, hiss, cut, wobble):
    """Tones with whole periods in the loop, and noise that is filtered around the seam, so that no click is heard."""
    n = int(seconds * SR)
    x = [0.0] * n
    for f, a in tones:
        k = round(f * seconds)
        p = R.uniform(0, 6)
        for i in range(n):
            u = i / n
            x[i] += a * (1 + wobble * math.sin(2 * math.pi * 3 * u + p)) * math.sin(2 * math.pi * k * u + p)
    raw = [R.gauss(0, 1) for _ in range(n)]
    k = 1 - math.exp(-2 * math.pi * cut / SR)
    y = z = 0.0
    for turn in range(2):  # the first turn only brings the filter to where the loop ends
        for i in range(n):
            y += k * (raw[i] - y)
            z += k * (y - z)
            if turn:
                x[i] += hiss * z * 6
    return x


for i, (p, s) in enumerate(((1.0, 0.017), (1.12, 0.013), (0.91, 0.021))):
    write(f'click_{i}', click(p, s), 0.7)
write('oven_loop', loop(2.0, ((50, .5), (100, 1), (200, .35), (300, .16)), .30, 900, .06), 0.5)
write('fine_loop', loop(2.0, ((75, .5), (150, .8), (612, .22), (1224, .10), (1830, .05)), .25, 2400, .12), 0.5)
write('fan_loop', loop(2.0, ((98, .25), (196, .20), (15625 / 16, .02)), .9, 1100, .05), 0.4)
