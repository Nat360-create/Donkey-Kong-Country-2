#!/usr/bin/env python3
"""
Simple SFX generator (no external deps).
Generates WAV files into game/assets/audio/:
 - jump.wav (ascending beep)
 - stomp.wav (short low thud)
 - collect.wav (short sparkle)
 - music_loop.wav (very short background loop)

Run:
  python3 tools/generate_sfx.py

"""
import math
import wave
import struct
from pathlib import Path

OUT_DIR = Path(__file__).resolve().parents[1] / 'game' / 'assets' / 'audio'
OUT_DIR.mkdir(parents=True, exist_ok=True)

SAMPLE_RATE = 44100

def write_wav(path: Path, samples, sampwidth=2, nchannels=1, framerate=SAMPLE_RATE):
    with wave.open(str(path), 'wb') as wf:
        wf.setnchannels(nchannels)
        wf.setsampwidth(sampwidth)
        wf.setframerate(framerate)
        # pack as signed 16-bit
        data = b''.join(struct.pack('<h', int(max(-32767, min(32767, s)))) for s in samples)
        wf.writeframes(data)

def envelope(length, attack_ratio=0.02, release_ratio=0.2):
    attack = int(length * attack_ratio)
    release = int(length * release_ratio)
    sustain = length - attack - release
    env = []
    for i in range(attack):
        env.append(i / max(1, attack))
    for i in range(sustain):
        env.append(1.0)
    for i in range(release):
        env.append(1.0 - (i / max(1, release)))
    return env

# simple sine generator
def sine(freq, length_s, amp=0.8):
    n = int(SAMPLE_RATE * length_s)
    env = envelope(n)
    samples = [amp * env[i] * math.sin(2 * math.pi * freq * (i / SAMPLE_RATE)) * 32767 for i in range(n)]
    return samples

# jump: short ascending arpeggio
def gen_jump():
    parts = []
    freqs = [440, 550, 660]
    for f in freqs:
        parts += sine(f, 0.06, amp=0.6)
    return parts

# stomp: low thud (low sine + quick noise)
def gen_stomp():
    n = int(SAMPLE_RATE * 0.18)
    samples = []
    for i in range(n):
        t = i / SAMPLE_RATE
        # low sine
        s = 0.9 * math.sin(2 * math.pi * 90 * t)
        # quick exponential decay
        s *= math.exp(-6 * t)
        samples.append(s * 32767)
    return samples

# collect: short high sparkle (two sine harmonics)
def gen_collect():
    n = int(SAMPLE_RATE * 0.14)
    samples = []
    for i in range(n):
        t = i / SAMPLE_RATE
        s = 0.6 * math.sin(2*math.pi*1200*t) + 0.3*math.sin(2*math.pi*1800*t)
        s *= math.exp(-8 * t)
        samples.append(s * 32767)
    return samples

# simple music loop: repeating short melody
def gen_music_loop():
    notes = [330, 392, 494, 392]
    parts = []
    for n in notes:
        parts += sine(n, 0.28, amp=0.45)
    # fade out to make loop seam
    l = len(parts)
    for i in range(l):
        parts[i] = parts[i] * (0.9 if i < l else 1)
    return parts


def main():
    print('Generating SFX into', OUT_DIR)
    write_wav(OUT_DIR / 'jump.wav', gen_jump())
    write_wav(OUT_DIR / 'stomp.wav', gen_stomp())
    write_wav(OUT_DIR / 'collect.wav', gen_collect())
    write_wav(OUT_DIR / 'music_loop.wav', gen_music_loop())
    print('Done: files written: jump.wav, stomp.wav, collect.wav, music_loop.wav')

if __name__ == '__main__':
    main()
