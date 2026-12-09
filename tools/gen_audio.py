#!/usr/bin/env python3
"""Render the placeholder sound set into assets/audio/ (stdlib only, deterministic).

Everything here is synthesized: a bansuri-style flute over a tanpura drone,
koel and small-bird calls, crickets, wind, a cow, footsteps and a UI tap.
These are stand-ins until real recordings replace them.

Usage: python3 tools/gen_audio.py
"""

import math
import os
import random
import struct

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
TAU = 2.0 * math.pi
PEAK = 10 ** (-1.0 / 20.0)  # -1 dBFS


# ---------------------------------------------------------------- helpers


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def mix_into(dst, src, start, gain=1.0):
    for i, v in enumerate(src):
        j = start + i
        if 0 <= j < len(dst):
            dst[j] += v * gain


def lowpass(x, cutoff):
    a = 1.0 - math.exp(-TAU * cutoff / RATE)
    y, out = 0.0, []
    for v in x:
        y += a * (v - y)
        out.append(y)
    return out


def highpass(x, cutoff):
    lp = lowpass(x, cutoff)
    return [a - b for a, b in zip(x, lp)]


def noise(n, rng):
    return [rng.uniform(-1.0, 1.0) for _ in range(n)]


def normalize(x, peak=PEAK):
    mean = sum(x) / len(x)
    x = [v - mean for v in x]
    top = max(abs(v) for v in x) or 1.0
    return [v * peak / top for v in x]


def loop_crossfade(x, seconds=0.5):
    """Fold the tail into the head so the end flows into the start."""
    n = int(seconds * RATE)
    body = x[: len(x) - n]
    tail = x[len(x) - n :]
    for i in range(n):
        t = i / n
        body[i] = body[i] * math.sin(t * math.pi / 2) + tail[i] * math.cos(t * math.pi / 2)
    return body


def env_adsr(n, attack, release):
    a, r = int(attack * RATE), int(release * RATE)
    out = []
    for i in range(n):
        g = 1.0
        if i < a:
            g = i / max(a, 1)
        if i > n - r:
            g = min(g, (n - i) / max(r, 1))
        out.append(g)
    return out


def write_wav(name, x, loop=False):
    """16-bit mono WAV. Loops get a 'smpl' chunk so Godot imports them looping."""
    os.makedirs(OUT, exist_ok=True)
    data = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32767)) for v in x)
    chunks = [b"fmt " + struct.pack("<IHHIIHH", 16, 1, 1, RATE, RATE * 2, 2, 16)]
    if loop:
        smpl = struct.pack(
            "<9I", 0, 0, int(1e9 / RATE), 60, 0, 0, 0, 1, 0
        ) + struct.pack("<6I", 0, 0, 0, len(x) - 1, 0, 0)
        chunks.append(b"smpl" + struct.pack("<I", len(smpl)) + smpl)
    chunks.append(b"data" + struct.pack("<I", len(data)) + data)
    body = b"WAVE" + b"".join(chunks)
    with open(os.path.join(OUT, name + ".wav"), "wb") as f:
        f.write(b"RIFF" + struct.pack("<I", len(body)) + body)
    edge = abs(x[0] - x[-1]) if loop else 0.0
    peak = max(abs(v) for v in x)
    print("%-16s %6.2fs peak %.2f%s" % (name, len(x) / RATE, peak, "  loop edge %.3f" % edge if loop else ""))


# ---------------------------------------------------------------- music


def midi_hz(m):
    return 440.0 * 2 ** ((m - 69) / 12.0)


def tanpura(seconds, sa_midi, rng):
    """Karplus-Strong plucks in the classic Pa, Sa', Sa', Sa cycle."""
    out = silence(seconds)
    cycle = [sa_midi - 5, sa_midi + 12, sa_midi + 12, sa_midi]
    t, k = 0.0, 0
    while t < seconds:
        hz = midi_hz(cycle[k % 4] - 12)
        period = int(RATE / hz)
        buf = [rng.uniform(-1, 1) for _ in range(period)]
        n = int(3.5 * RATE)
        pluck = []
        for i in range(n):
            v = buf[i % period]
            nxt = buf[(i + 1) % period]
            buf[i % period] = 0.4985 * (v + nxt)
            pluck.append(v)
        mix_into(out, lowpass(pluck, 1800), int(t * RATE), 0.22)
        t += 1.1
        k += 1
    return out


def flute(phrase, sa_midi, beat, rng):
    """phrase: list of (semitones above Sa or None for a breath, beats).
    One continuous tone with meend (glides), vibrato and breath noise."""
    total = int(sum(b for _, b in phrase) * beat * RATE)
    freq = [0.0] * total
    amp = [0.0] * total
    pos = 0
    for note, beats in phrase:
        n = int(beats * beat * RATE)
        if note is None:
            for i in range(n):
                freq[pos + i] = freq[pos - 1] if pos else midi_hz(sa_midi)
            pos += n
            continue
        hz = midi_hz(sa_midi + note)
        env = env_adsr(n, 0.07, 0.12)
        for i in range(n):
            freq[pos + i] = hz
            amp[pos + i] = env[i]
        pos += n
    # Glide between notes, and smooth the amplitude.
    glide = 1.0 - math.exp(-TAU * 9.0 / RATE)
    smooth = 1.0 - math.exp(-TAU * 30.0 / RATE)
    f, a, phase, held = freq[0] or midi_hz(sa_midi), 0.0, 0.0, 0
    breath = lowpass(highpass(noise(total, rng), 900), 3500)
    out = []
    for i in range(total):
        f += glide * (freq[i] - f)
        a += smooth * (amp[i] - a)
        held = held + 1 if amp[i] > 0.5 else 0
        depth = min(held / (0.45 * RATE), 1.0) * 0.006
        vib = 1.0 + depth * math.sin(TAU * 5.2 * i / RATE)
        phase += TAU * f * vib / RATE
        tone = math.sin(phase) + 0.22 * math.sin(2 * phase) + 0.07 * math.sin(3 * phase)
        out.append(a * (tone * 0.8 + breath[i] * 0.25))
    return out


def music(name, phrase, sa_midi, bpm, seed):
    rng = random.Random(seed)
    beat = 60.0 / bpm
    melody = flute(phrase, sa_midi, beat, rng)
    seconds = len(melody) / RATE + 0.5
    track = tanpura(seconds, sa_midi, rng)
    mix_into(track, melody, 0, 0.55)
    write_wav(name, normalize(loop_crossfade(track)), loop=True)


# Bhupali-like morning phrase (Sa Re Ga Pa Dha), bansuri in D.
MORNING = [
    (None, 2), (4, 1), (2, 1), (0, 2), (2, 1), (4, 1), (7, 3), (None, 1),
    (9, 1), (7, 1), (4, 1), (2, 1), (0, 3), (None, 1),
    (4, 1), (7, 1), (9, 1), (12, 2), (9, 1), (7, 1), (4, 3), (None, 1),
    (2, 1), (4, 1), (2, 1), (0, 4), (None, 2),
]
# Yaman-like evening phrase (Ni Re Ga Ma# Dha), slower and lower.
EVENING = [
    (None, 2), (-1, 1), (2, 1), (4, 3), (None, 1),
    (6, 1), (4, 1), (2, 1), (4, 1), (7, 3), (None, 1),
    (9, 1), (7, 1), (6, 1), (4, 1), (2, 2), (-1, 1), (0, 4), (None, 2),
]


# ---------------------------------------------------------------- ambience


def wind(seconds, rng, level=1.0):
    n = int(seconds * RATE)
    w = lowpass(lowpass(noise(n, rng), 500), 700)
    rustle = highpass(noise(n, rng), 2500)
    out = []
    g = 0.0
    for i in range(n):
        t = i / RATE
        swell = 0.55 + 0.45 * math.sin(TAU * t / seconds * 3 + 1.3) * math.sin(TAU * t / seconds * 2)
        if rng.random() < 0.0004:
            g = 1.0
        g *= 0.9993
        out.append((w[i] * 6.0 * swell + rustle[i] * 0.05 * g) * level)
    return out


def crickets(seconds, rng):
    out = silence(seconds)
    for hz, rate, pulses in [(4300, 0.9, 3), (3900, 1.3, 4), (4700, 0.7, 2)]:
        t = rng.uniform(0, 0.5)
        while t < seconds - 0.5:
            for p in range(pulses):
                n = int(0.018 * RATE)
                start = int((t + p * 0.045) * RATE)
                burst = [math.sin(TAU * hz * i / RATE) * math.sin(math.pi * i / n) for i in range(n)]
                mix_into(out, burst, start, 0.35)
            t += rate * rng.uniform(0.85, 1.15)
    return out


def ambience_day():
    rng = random.Random(21)
    write_wav("amb_day", normalize(loop_crossfade(wind(16.5, rng)), 0.5), loop=True)


def ambience_evening():
    rng = random.Random(22)
    x = wind(16.5, rng, 0.6)
    mix_into(x, crickets(16.5, rng), 0, 1.0)
    write_wav("amb_evening", normalize(loop_crossfade(x), 0.5), loop=True)


# ---------------------------------------------------------------- one-shots


def tone_sweep(f0, f1, seconds, harmonics=(1.0, 0.15)):
    n = int(seconds * RATE)
    out, phase = [], 0.0
    for i in range(n):
        t = i / n
        f = f0 + (f1 - f0) * t
        phase += TAU * f / RATE
        g = math.sin(math.pi * t) ** 0.6
        out.append(g * sum(h * math.sin((k + 1) * phase) for k, h in enumerate(harmonics)))
    return out


def koel():
    """Rising 'ku-oo' call, repeated a little higher each time."""
    out = silence(3.4)
    for k in range(3):
        lift = 1.0 + 0.07 * k
        start = int(k * 1.05 * RATE)
        mix_into(out, tone_sweep(820 * lift, 900 * lift, 0.22), start, 0.7)
        mix_into(out, tone_sweep(1020 * lift, 1300 * lift, 0.42), start + int(0.3 * RATE), 0.9)
    write_wav("bird_koel", normalize(out, 0.8))


def chirps(name, seed):
    rng = random.Random(seed)
    out = silence(1.4)
    t = 0.05
    for _ in range(rng.randint(3, 6)):
        f0 = rng.uniform(3600, 5200)
        d = rng.uniform(0.04, 0.09)
        mix_into(out, tone_sweep(f0, f0 * rng.uniform(0.6, 0.8), d, (1.0,)), int(t * RATE), 0.8)
        t += d + rng.uniform(0.03, 0.12)
    write_wav(name, normalize(out, 0.7))


def cow_moo():
    rng = random.Random(31)
    seconds = 1.6
    n = int(seconds * RATE)
    phases = [0.0] * 40
    out = []
    breath = lowpass(noise(n, rng), 900)
    for i in range(n):
        t = i / n
        f0 = 92 + 38 * math.sin(math.pi * min(t * 1.4, 1.0)) - 10 * t
        vowel = min(t * 2.0, 1.0)
        f1 = 320 + 380 * vowel
        f2 = 850 + 250 * vowel
        v = 0.0
        for k in range(40):
            hz = f0 * (k + 1)
            if hz > 4000:
                break
            phases[k] += TAU * hz / RATE
            w = math.exp(-(((hz - f1) / 160) ** 2)) + 0.5 * math.exp(-(((hz - f2) / 220) ** 2)) + 0.15 / (k + 1)
            v += w * math.sin(phases[k])
        g = min(t / 0.08, 1.0) * min((1 - t) / 0.25, 1.0)
        out.append(g * (v + breath[i] * 2.0))
    write_wav("cow_moo", normalize(out, 0.85))


def footstep(name, seed, cutoff):
    rng = random.Random(seed)
    n = int(0.16 * RATE)
    x = lowpass(noise(n, rng), cutoff)
    out = []
    for i in range(n):
        t = i / RATE
        g = min(t / 0.004, 1.0) * math.exp(-t / 0.035)
        thump = math.sin(TAU * 75 * t) * math.exp(-t / 0.02) * 0.4
        out.append(g * x[i] * 3.0 + thump)
    write_wav(name, normalize(out, 0.6))


def ui_tap():
    n = int(0.22 * RATE)
    out = []
    for i in range(n):
        t = i / RATE
        out.append(
            math.sin(TAU * 784 * t) * math.exp(-t / 0.06)
            + 0.35 * math.sin(TAU * 784 * 4 * t) * math.exp(-t / 0.012)
        )
    write_wav("ui_tap", normalize(out, 0.6))


def grain_scatter():
    rng = random.Random(61)
    out = silence(0.9)
    for _ in range(70):
        n = int(0.012 * RATE)
        tick = highpass(noise(n, rng), 3000)
        g = [tick[i] * math.exp(-i / (0.003 * RATE)) for i in range(n)]
        mix_into(out, g, int(rng.uniform(0.0, 0.75) * RATE), rng.uniform(0.3, 1.0))
    write_wav("grain_scatter", normalize(out, 0.6))


def cut_rice():
    """Three sickle swishes, each ending in a crackle of snapped stalks."""
    rng = random.Random(63)
    out = silence(1.2)
    for k in range(3):
        start = 0.05 + k * 0.38
        n = int(0.22 * RATE)
        sw = highpass(lowpass(noise(n, rng), 3500), 900)
        env = [math.sin(math.pi * (i / n) ** 0.7) ** 2 for i in range(n)]
        mix_into(out, [s * e for s, e in zip(sw, env)], int(start * RATE), 0.7)
        for _ in range(9):
            m = int(0.01 * RATE)
            tick = highpass(noise(m, rng), 2500)
            g = [tick[i] * math.exp(-i / (0.002 * RATE)) for i in range(m)]
            mix_into(out, g, int((start + rng.uniform(0.14, 0.3)) * RATE), rng.uniform(0.3, 0.8))
    write_wav("cut_rice", normalize(out, 0.55))


def water_pour():
    rng = random.Random(62)
    n = int(1.6 * RATE)
    x = lowpass(highpass(noise(n, rng), 600), 4000)
    out = []
    for i in range(n):
        t = i / RATE
        g = min(t / 0.1, 1.0) * min((1.6 - t) / 0.3, 1.0)
        burble = 0.7 + 0.3 * math.sin(TAU * 7.0 * t + math.sin(TAU * 2.3 * t))
        out.append(x[i] * g * burble)
    write_wav("water_pour", normalize(out, 0.55))


def fill_water():
    rng = random.Random(63)
    out = silence(1.1)
    t = 0.0
    while t < 1.0:
        f = rng.uniform(300, 700) * (1.0 + t * 0.6)
        mix_into(out, tone_sweep(f, f * 1.6, 0.05, (1.0,)), int(t * RATE), 0.5)
        t += rng.uniform(0.03, 0.09)
    mix_into(out, [v * 0.3 for v in lowpass(noise(len(out), rng), 1200)], 0)
    write_wav("fill_water", normalize(out, 0.55))


def splash():
    rng = random.Random(64)
    n = int(0.7 * RATE)
    x = lowpass(noise(n, rng), 2500)
    out = []
    for i in range(n):
        t = i / RATE
        out.append(x[i] * min(t / 0.01, 1.0) * math.exp(-t / 0.15))
    write_wav("splash", normalize(out, 0.7))


def chime():
    n = int(0.9 * RATE)
    out = silence(0.9)
    for k, (hz, start) in enumerate([(784, 0.0), (988, 0.09), (1319, 0.18)]):
        s0 = int(start * RATE)
        note = [
            (math.sin(TAU * hz * i / RATE) + 0.3 * math.sin(TAU * hz * 2 * i / RATE)) * math.exp(-i / (0.25 * RATE))
            for i in range(n - s0)
        ]
        mix_into(out, note, s0, 0.6)
    write_wav("chime", normalize(out, 0.6))


def cluck():
    out = silence(0.6)
    for k, t in enumerate([0.0, 0.16, 0.28]):
        f = 520 + 60 * k
        mix_into(out, tone_sweep(f, f * 0.7, 0.08, (1.0, 0.5, 0.3, 0.2)), int(t * RATE), 0.8)
    write_wav("cluck", normalize(out, 0.6))


def formant_voice(n, f0_of, f1, f2, rng, breath=0.0, max_hz=5000):
    """Glottal-ish harmonic stack shaped by two formants; f0_of(t) gives pitch."""
    phases = [0.0] * 60
    out = []
    air = lowpass(noise(n, rng), 3000) if breath else [0.0] * n
    for i in range(n):
        t = i / n
        f0 = f0_of(t)
        v = 0.0
        for k in range(60):
            hz = f0 * (k + 1)
            if hz > max_hz:
                break
            phases[k] += TAU * hz / RATE
            w = math.exp(-(((hz - f1) / 220) ** 2)) + 0.7 * math.exp(-(((hz - f2) / 300) ** 2)) + 0.1 / (k + 1)
            v += w * math.sin(phases[k])
        out.append(v + air[i] * breath)
    return out


def goat_bleat():
    rng = random.Random(61)
    n = int(0.95 * RATE)
    # Nasal "meeeh" with a fast wobble, pitch sagging at the end.
    voice = formant_voice(
        n,
        lambda t: 430 - 70 * t + 22 * math.sin(t * 70.0),
        900, 1900, rng, breath=0.5,
    )
    out = [v * min(i / (0.06 * RATE), 1.0) * min((n - i) / (0.3 * RATE), 1.0) for i, v in enumerate(voice)]
    write_wav("goat_bleat", normalize(out, 0.7))


def duck_quack():
    rng = random.Random(62)
    out = silence(0.55)
    for start, f in [(0.0, 330), (0.2, 300)]:
        n = int(0.14 * RATE)
        voice = formant_voice(n, lambda t, f=f: f - 70 * t, 1100, 2300, rng, breath=0.9)
        env = [math.sin(math.pi * (i / n)) ** 0.5 for i in range(n)]
        mix_into(out, [v * e for v, e in zip(voice, env)], int(start * RATE))
    write_wav("duck_quack", normalize(out, 0.6))


def main():
    music("music_morning", MORNING, 62, 72, 1)
    music("music_evening", EVENING, 57, 58, 2)
    ambience_day()
    ambience_evening()
    koel()
    chirps("bird_chirp_a", 41)
    chirps("bird_chirp_b", 42)
    cow_moo()
    footstep("step_1", 51, 1200)
    footstep("step_2", 52, 1500)
    footstep("step_3", 53, 1000)
    ui_tap()
    grain_scatter()
    water_pour()
    fill_water()
    splash()
    chime()
    cluck()
    goat_bleat()
    duck_quack()
    cut_rice()


if __name__ == "__main__":
    main()
