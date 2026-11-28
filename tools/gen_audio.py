#!/usr/bin/env python3
"""Generates placeholder chiptune audio (SFX + music loops) into assets/audio/.

Standard library only (wave, math, random): deterministic output, no external
tools. Final audio can replace the WAV files keeping the same names.

Usage: tools/gen_audio.py
Music loops: the .import files of assets/audio/music/*.wav set edit/loop_mode=2 (forward).
"""
import math
import os
import random
import struct
import wave

RATE = 22050
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SFX_DIR = os.path.join(ROOT, "assets", "audio", "sfx")
MUSIC_DIR = os.path.join(ROOT, "assets", "audio", "music")

# --- Oscillators --------------------------------------------------------------

def square(phase, duty=0.5):
    return 1.0 if (phase % 1.0) < duty else -1.0


def triangle(phase):
    p = phase % 1.0
    return 4.0 * p - 1.0 if p < 0.5 else 3.0 - 4.0 * p


def saw(phase):
    return 2.0 * (phase % 1.0) - 1.0


class Noise:
    """Sample-and-hold noise, `freq` controls the grain (like NES noise)."""

    def __init__(self, seed):
        self.rng = random.Random(seed)
        self.value = 0.0
        self.last = -1

    def sample(self, phase):
        step = int(phase)
        if step != self.last:
            self.last = step
            self.value = self.rng.uniform(-1.0, 1.0)
        return self.value


def note_freq(name):
    """'A4' -> 440 Hz. Sharps with '#'. None/'-' -> rest."""
    if name in (None, "-", ""):
        return 0.0
    names = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    semis = names[name[0]]
    rest = name[1:]
    if rest.startswith("#"):
        semis += 1
        rest = rest[1:]
    elif rest.startswith("b"):
        semis -= 1
        rest = rest[1:]
    octave = int(rest)
    return 440.0 * 2 ** ((semis + (octave - 4) * 12) / 12.0)


# --- Tone rendering -------------------------------------------------------------

def tone(duration, f0, f1=None, wave_fn="square", duty=0.5, volume=0.5, attack=0.005,
         decay=None, vibrato=0.0, noise_seed=1):
    """One voice: frequency slide f0 -> f1, linear attack, exponential-ish decay."""
    f1 = f0 if f1 is None else f1
    n = int(duration * RATE)
    out = [0.0] * n
    phase = 0.0
    noise = Noise(noise_seed)
    decay = duration if decay is None else decay
    for i in range(n):
        t = i / RATE
        k = i / max(n - 1, 1)
        freq = f0 + (f1 - f0) * k
        if vibrato:
            freq *= 1.0 + 0.03 * math.sin(2 * math.pi * vibrato * t)
        phase += freq / RATE
        if wave_fn == "square":
            s = square(phase, duty)
        elif wave_fn == "triangle":
            s = triangle(phase)
        elif wave_fn == "saw":
            s = saw(phase)
        else:
            s = noise.sample(phase)
        env = min(1.0, t / attack) if attack > 0 else 1.0
        env *= max(0.0, 1.0 - t / decay) ** 1.5
        out[i] = s * env * volume
    return out


def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for track in tracks:
        for i, s in enumerate(track):
            out[i] += s
    return out


def seq(*parts, gap=0.0):
    out = []
    for p in parts:
        out.extend(p)
        out.extend([0.0] * int(gap * RATE))
    return out


def arpeggio(notes, step, **kw):
    return seq(*[tone(step, note_freq(n), **kw) for n in notes])


def write(path, samples, peak=0.7):
    """Normalizes to `peak` (consistent loudness across files) and writes 16-bit mono."""
    top = max(1e-6, max(abs(s) for s in samples))
    scale = peak / top
    frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s * scale)) * 32767)) for s in samples)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(frames)


# --- Sound effects --------------------------------------------------------------

def sfx():
    return {
        # Player
        "jump": tone(0.14, 260, 620, duty=0.25, volume=0.45),
        "swing": mix(tone(0.11, 900, 200, "noise", volume=0.5), tone(0.09, 220, 110, duty=0.5, volume=0.25)),
        "card": tone(0.06, 1100, 1600, duty=0.125, volume=0.3),
        "land": tone(0.06, 400, 200, "noise", volume=0.25),
        "hurt": tone(0.24, 420, 140, duty=0.5, volume=0.5, vibrato=30),
        "death": seq(*[tone(0.12, note_freq(n), duty=0.5, volume=0.45) for n in ["E5", "C5", "A4", "F4", "D4", "A3"]]),
        "steam": mix(tone(0.55, 5200, 2400, "noise", volume=0.35, attack=0.03), tone(0.5, 900, 600, "noise", volume=0.15)),
        "dash": mix(tone(0.12, 1800, 500, "noise", volume=0.4), tone(0.1, 330, 660, duty=0.125, volume=0.2)),
        "charge_ready": arpeggio(["E6", "B6"], 0.05, wave_fn="triangle", volume=0.35),
        "charge_full": mix(arpeggio(["E6", "G#6", "B6", "E7"], 0.04, wave_fn="triangle", volume=0.4),
                           tone(0.2, 6000, 3000, "noise", volume=0.15)),
        "charged_shot": mix(tone(0.3, 1400, 200, "saw", volume=0.4), tone(0.28, 220, 60, duty=0.5, volume=0.4),
                            tone(0.2, 5000, 1200, "noise", volume=0.3)),
        "heavy_swing": mix(tone(0.18, 700, 120, "noise", volume=0.55), tone(0.16, 160, 60, duty=0.5, volume=0.4)),
        "parry": mix(tone(0.05, 4000, 2500, "noise", volume=0.35),
                     arpeggio(["A6", "E6", "A6"], 0.045, wave_fn="triangle", volume=0.45)),
        "select_beam": mix(tone(0.32, 1800, 300, "saw", volume=0.35), tone(0.32, 900, 150, duty=0.25, volume=0.25)),
        # Combat
        "hit": mix(tone(0.08, 3000, 600, "noise", volume=0.55), tone(0.07, 180, 90, volume=0.4)),
        "enemy_out": mix(arpeggio(["G5", "E5", "C5", "G4"], 0.06, duty=0.25, volume=0.35),
                         tone(0.3, 5000, 1500, "noise", volume=0.25)),
        "grab": tone(0.16, 110, 90, duty=0.5, volume=0.4, vibrato=12),
        "throw": tone(0.1, 2500, 5000, "noise", volume=0.3),
        "swoop": seq(tone(0.08, note_freq("E6"), wave_fn="triangle", volume=0.4),
                     tone(0.14, note_freq("C6"), wave_fn="triangle", volume=0.4)),
        # Pickups and level
        "coin": seq(tone(0.05, note_freq("B5"), duty=0.25, volume=0.35), tone(0.12, note_freq("E6"), duty=0.25, volume=0.35)),
        "record": arpeggio(["C5", "E5", "G5", "C6"], 0.045, wave_fn="triangle", volume=0.45),
        "patch": arpeggio(["G4", "C5", "E5", "G5"], 0.06, duty=0.5, volume=0.35),
        "badge": arpeggio(["A5", "C#6", "E6"], 0.06, duty=0.25, volume=0.35),
        "backup": arpeggio(["C5", "E5", "G5", "C6", "G5", "C6"], 0.08, duty=0.25, volume=0.4),
        "extension": seq(tone(0.05, 1500, wave_fn="triangle", volume=0.4), tone(0.05, 1000, wave_fn="triangle", volume=0.4), gap=0.08),
        "commit": mix(arpeggio(["D5", "F#5", "A5", "D6"], 0.07, duty=0.5, volume=0.35),
                      tone(0.35, note_freq("D3"), wave_fn="triangle", volume=0.4)),
        "rollback": tone(0.4, 900, 180, "saw", volume=0.35),
        "cabinet": mix(tone(0.12, 1200, 300, "noise", volume=0.4), arpeggio(["E5", "B5"], 0.08, duty=0.25, volume=0.3)),
        "icon": mix(tone(0.25, 8000, 3000, "noise", volume=0.3),
                    seq([0.0] * int(0.1 * RATE), arpeggio(["E6", "B5", "G#5", "E6"], 0.09, wave_fn="triangle", volume=0.4))),
        "deadline_tick": tone(0.03, 2000, wave_fn="square", duty=0.125, volume=0.25),
        # UI
        "menu_move": tone(0.035, 880, duty=0.25, volume=0.3),
        "menu_confirm": seq(tone(0.05, note_freq("A5"), duty=0.25, volume=0.35), tone(0.08, note_freq("E6"), duty=0.25, volume=0.35)),
        "menu_back": tone(0.08, 700, 350, duty=0.25, volume=0.3),
        "coin_insert": mix(tone(0.05, 3000, 2000, "noise", volume=0.3),
                           seq([0.0] * int(0.04 * RATE), arpeggio(["B5", "E6"], 0.08, duty=0.25, volume=0.4))),
        "buy": seq(tone(0.04, 2400, wave_fn="noise", volume=0.3), arpeggio(["C6", "G6"], 0.07, duty=0.25, volume=0.35)),
        "denied": tone(0.2, 150, 120, duty=0.5, volume=0.4),
        # Jingles
        "game_over": seq(*[tone(d, note_freq(n), duty=0.5, volume=0.4, decay=d * 1.2)
                           for n, d in [("A4", 0.3), ("G4", 0.3), ("F4", 0.3), ("E4", 0.6), ("A3", 0.9)]]),
        "level_clear": mix(seq(*[tone(d, note_freq(n), duty=0.25, volume=0.35, decay=d * 1.3)
                                 for n, d in [("C5", 0.15), ("E5", 0.15), ("G5", 0.15), ("C6", 0.45), ("G5", 0.15), ("C6", 0.9)]]),
                           seq(*[tone(d, note_freq(n), wave_fn="triangle", volume=0.4, decay=d * 1.2)
                                 for n, d in [("C3", 0.45), ("G3", 0.45), ("C3", 1.05)]])),
    }


# --- Music ------------------------------------------------------------------------
# Minimal tracker: each track is a list of (note, beats). Channels are mixed.

def render_channel(notes, bpm, wave_fn, duty=0.5, volume=0.3, legato=0.9, noise_seed=3):
    beat = 60.0 / bpm
    out = []
    for name, beats in notes:
        dur = beats * beat
        if name == "-":
            out.extend([0.0] * int(dur * RATE))
            continue
        if name in ("K", "S", "H"):  # kick, snare, hat
            if name == "K":
                part = tone(min(dur, 0.12), 160, 40, "square", duty=0.5, volume=volume * 1.2)
            elif name == "S":
                part = tone(min(dur, 0.14), 3500, 1200, "noise", volume=volume, noise_seed=noise_seed)
            else:
                part = tone(min(dur, 0.04), 9000, 7000, "noise", volume=volume * 0.5, noise_seed=noise_seed + 1)
        else:
            part = tone(dur * legato, note_freq(name), wave_fn=wave_fn, duty=duty, volume=volume,
                        attack=0.004, decay=dur * 1.6)
        part += [0.0] * max(0, int(dur * RATE) - len(part))
        out.extend(part[: int(dur * RATE)])
    return out


def bars(pattern, times):
    return pattern * times


CHORDS = {  # root + triad tones (octave 3) for the arpeggiator
    "Am": ["A3", "C4", "E4"], "Dm": ["D3", "F3", "A3"], "E": ["E3", "G#3", "B3"],
    "F": ["F3", "A3", "C4"], "C": ["C3", "E3", "G3"], "G": ["G3", "B3", "D4"],
}
BASS_ROOT = {"Am": "A1", "Dm": "D2", "E": "E2", "F": "F1", "C": "C2", "G": "G1"}


def octave_up(note, n=1):
    return note[:-1] + str(int(note[-1]) + n)


def zone_a():
    bpm = 96
    intro = ["Am", "Am", "F", "E"]
    part_a = ["Am", "Dm", "E", "Am", "F", "Dm", "E", "E"]
    part_b = ["C", "G", "Am", "E", "F", "C", "Dm", "E"]
    brk = ["Am", "F", "Dm", "E"]
    form = [("intro", intro), ("a", part_a), ("b", part_b), ("break", brk), ("a2", part_a)]

    bass, arp, lead, drums = [], [], [], []
    # Lead motifs (one bar each, 4 beats). Dotted, march-like; G# = harmonic minor.
    motif_a = [
        [("E5", 1.5), ("D5", 0.5), ("C5", 1), ("B4", 1)],
        [("A4", 1.5), ("C5", 0.5), ("F5", 1), ("E5", 1)],
        [("G#4", 1.5), ("B4", 0.5), ("E5", 1), ("D5", 1)],
        [("C5", 1), ("B4", 0.5), ("A4", 0.5), ("A4", 2)],
        [("A4", 1), ("C5", 1), ("F5", 1.5), ("E5", 0.5)],
        [("D5", 1), ("F5", 1), ("A5", 1.5), ("G5", 0.5)],
        [("F5", 1), ("E5", 1), ("D5", 1), ("B4", 1)],
        [("G#4", 2), ("B4", 1), ("E5", 1)],
    ]
    motif_b = [
        [("E5", 1), ("G5", 1), ("C6", 1.5), ("B5", 0.5)],
        [("B5", 1), ("A5", 0.5), ("G5", 0.5), ("D5", 2)],
        [("C5", 1), ("E5", 1), ("A5", 1.5), ("G5", 0.5)],
        [("G#5", 2), ("E5", 1), ("B4", 1)],
        [("A5", 1.5), ("G5", 0.5), ("F5", 1), ("C5", 1)],
        [("E5", 1.5), ("F5", 0.5), ("G5", 1), ("E5", 1)],
        [("F5", 1), ("A5", 1), ("D6", 1), ("C6", 1)],
        [("B5", 2), ("G#5", 1), ("E5", 0.5), ("B4", 0.5)],
    ]
    for section, chords in form:
        for i, chord in enumerate(chords):
            root = BASS_ROOT[chord]
            # Bass: driving octave eighths (softer, sparser in intro and break).
            if section in ("intro", "break"):
                bass += [(root, 1.5), (octave_up(root), 0.5), (root, 2)]
            else:
                bass += [(root, 0.5), (octave_up(root), 0.5)] * 4
            # Arpeggio: sixteenths up and down the triad, an octave up (brightness).
            tones = [octave_up(n) for n in CHORDS[chord]]
            pattern = tones + [octave_up(tones[0])] + tones[::-1][:3] + [tones[1]]
            if section == "intro":
                arp += [(n, 0.5) for n in pattern]
            elif section == "break":
                arp += [("-", 4)]
            else:
                arp += [(n, 0.25) for n in pattern * 2]
            # Lead.
            if section == "a":
                lead += motif_a[i]
            elif section == "b":
                lead += motif_b[i]
            elif section == "a2":
                lead += [(octave_up(n) if n != "-" else n, d) for n, d in motif_a[i]]
            else:
                lead += [("-", 4)]
            # Drums: march (kick 1-3, snare 2-4, hats), roll into each new section.
            last_bar = i == len(chords) - 1
            if section == "intro":
                drums += [("K", 2), ("K", 2)] if not last_bar else [("S", 0.5)] * 8
            elif section == "break":
                drums += [("H", 1)] * 4 if not last_bar else [("S", 0.25)] * 16
            elif last_bar:
                drums += [("K", 1), ("S", 0.5), ("S", 0.5), ("S", 0.25), ("S", 0.25), ("S", 0.25), ("S", 0.25), ("K", 0.5), ("S", 0.5)]
            else:
                drums += [("K", 0.5), ("H", 0.5), ("S", 0.5), ("H", 0.25), ("K", 0.25),
                          ("K", 0.5), ("H", 0.5), ("S", 0.5), ("H", 0.5)]
    song = mix(render_channel(bass, bpm, "triangle", volume=0.5),
               render_channel(arp, bpm, "square", duty=0.125, volume=0.09, legato=0.7),
               render_channel(lead, bpm, "square", duty=0.25, volume=0.22),
               render_channel(drums, bpm, "noise", volume=0.17))
    # Energy arc like the reference: soft intro, full A/B, quieter break, climax.
    gains = {"intro": 0.35, "a": 0.8, "b": 0.95, "break": 0.45, "a2": 1.0}
    bar_samples = int(4 * 60.0 / bpm * RATE)
    curve = []
    for section, chords in form:
        curve += [gains[section]] * (len(chords) * bar_samples)
    curve += [curve[-1]] * max(0, len(song) - len(curve))
    ramp = int(0.4 * RATE)  # smooth section changes
    smooth, acc = [], curve[0]
    for g in curve:
        acc += (g - acc) / ramp
        smooth.append(acc)
    return [x * g for x, g in zip(song, smooth)]


def legacy_theme():
    """The Legacy machine hall: D minor, 84 bpm, a machine ostinato (3+3+2 bass on a
    brassy saw), metal clanks on the off-beats, a horn-like march on top. Same family
    as zone A (minor, march), heavier and slower: the old machinery."""
    bpm = 84
    chords = {"Dm": "D2", "Gm": "G1", "Bb": "A#1", "A": "A1", "F": "F1", "C": "C2"}
    intro = ["Dm", "Dm", "Bb", "A"]
    part_a = ["Dm", "Gm", "Bb", "A", "Dm", "Gm", "A", "A"]
    part_b = ["Bb", "F", "Gm", "A", "Bb", "F", "Gm", "A"]
    form = [("intro", intro), ("a", part_a), ("b", part_b)]
    horn_a = [
        [("D4", 2), ("F4", 1), ("A4", 1)], [("G4", 1.5), ("A#4", 0.5), ("A4", 1), ("G4", 1)],
        [("F4", 1.5), ("D4", 0.5), ("F4", 1), ("A#4", 1)], [("A4", 3), ("C#5", 1)],
        [("D5", 2), ("C5", 1), ("A4", 1)], [("A#4", 1.5), ("A4", 0.5), ("G4", 1), ("D4", 1)],
        [("E4", 1), ("G4", 1), ("C#5", 1), ("E5", 1)], [("D5", 2), ("C#5", 2)],
    ]
    horn_b = [
        [("F4", 1), ("A#4", 1), ("D5", 2)], [("C5", 1.5), ("A4", 0.5), ("F4", 2)],
        [("G4", 1), ("A#4", 1), ("D5", 1), ("G5", 1)], [("E5", 2), ("C#5", 1), ("A4", 1)],
        [("A#4", 1), ("D5", 1), ("F5", 2)], [("E5", 1.5), ("C5", 0.5), ("A4", 2)],
        [("G4", 1), ("A#4", 1), ("D5", 1), ("F5", 1)], [("E5", 2), ("A4", 2)],
    ]
    bass, horn, clank, engine = [], [], [], []
    for section, prog in form:
        for i, chord in enumerate(prog):
            root = chords[chord]
            up = octave_up(root)
            bass += [(root, 0.75), (root, 0.75), (up, 0.5), (root, 0.75), (root, 0.75), (up, 0.5)]
            if section == "a":
                horn += horn_a[i]
            elif section == "b":
                horn += horn_b[i]
            else:
                horn += [("-", 4)]
            # Engine: kick on the 3+3+2 pulse; clank: metal hits on the off-beats.
            engine += [("K", 0.75), ("K", 0.75), ("-", 0.5), ("K", 0.75), ("K", 0.75), ("S", 0.5)]
            clank += [("-", 0.5), ("H", 0.5)] * 4 if section != "intro" else [("-", 1), ("H", 1)] * 2
    song = mix(render_channel(bass, bpm, "saw", volume=0.32, legato=0.8),
               render_channel(horn, bpm, "square", duty=0.5, volume=0.17, legato=0.95),
               render_channel(engine, bpm, "noise", volume=0.2),
               render_channel(clank, bpm, "noise", volume=0.22, noise_seed=11))
    bar_samples = int(4 * 60.0 / bpm * RATE)
    fade_in = len(intro) * bar_samples
    return [x * (0.45 + 0.55 * min(1.0, i / max(1, fade_in))) for i, x in enumerate(song)]


def music():
    tracks = {}
    # Title: slow, epic march in A minor (Am - F - C - G), 100 bpm, 8 bars.
    prog = ["A2", "F2", "C3", "G2"]
    bass = []
    for root in prog * 2:
        bass += [(root, 1), (root, 0.5), (root, 0.5), (root, 1), (root, 1)]
    lead = [("A4", 1.5), ("C5", 0.5), ("E5", 1), ("A5", 1), ("F5", 2), ("E5", 1), ("C5", 1),
            ("E5", 1.5), ("D5", 0.5), ("C5", 1), ("G4", 1), ("B4", 2), ("-", 2),
            ("A4", 1.5), ("C5", 0.5), ("E5", 1), ("A5", 1), ("C6", 2), ("B5", 1), ("A5", 1),
            ("G5", 1.5), ("F5", 0.5), ("E5", 1), ("D5", 1), ("E5", 4)]
    drums = bars([("K", 1), ("H", 0.5), ("H", 0.5), ("S", 1), ("H", 1)], 8)
    tracks["title"] = mix(render_channel(bass, 100, "triangle", volume=0.45),
                          render_channel(lead, 100, "square", duty=0.25, volume=0.22),
                          render_channel(drums, 100, "noise", volume=0.18))
    # Zone A (the client's company). Mood inspired by the reference in
    # docs/reference/audio (A minor, ~96 bpm, harmonic-minor drama, soft intro,
    # mid break, final climax); harmony, melody and rhythm are original.
    # 32 bars: intro 4 | A 8 | B 8 | break 4 | A' 8 (loops back to the intro).
    tracks["zone_a"] = zone_a()
    # Radicle: resolute and brighter, A dorian feel, 120 bpm, 8 bars.
    prog = ["A2", "D3", "G2", "A2"]
    bass = []
    for root in prog * 2:
        bass += [(root, 1), (root, 1), (root, 0.5), (root, 0.5), (root, 1)]
    lead = [("E5", 1), ("A5", 1), ("B5", 1), ("C6", 1), ("D6", 2), ("C6", 1), ("B5", 1),
            ("A5", 1), ("G5", 1), ("A5", 2), ("E5", 2), ("-", 2),
            ("E5", 1), ("A5", 1), ("B5", 1), ("C6", 1), ("D6", 1), ("E6", 1), ("D6", 1), ("C6", 1),
            ("B5", 2), ("G5", 2), ("A5", 4)]
    drums = bars([("K", 1), ("H", 1), ("S", 1), ("H", 0.5), ("K", 0.5)], 8)
    tracks["radicle"] = mix(render_channel(bass, 120, "triangle", volume=0.45),
                            render_channel(lead, 120, "square", duty=0.5, volume=0.18),
                            render_channel(drums, 120, "noise", volume=0.16))
    tracks["legacy"] = legacy_theme()
    tracks["boss"] = boss_theme()
    tracks["finale"] = finale_theme()
    return tracks


def boss_theme():
    """Boss fights: A minor, 144 bpm, relentless eighths, harmonic-minor stabs. 8 bars."""
    bpm = 144
    prog = ["Am", "Am", "F", "E", "Am", "Dm", "E", "E"]
    bass, stabs, lead, drums = [], [], [], []
    riff = [("A4", 0.5), ("C5", 0.5), ("E5", 0.5), ("A5", 0.5), ("G#5", 1), ("E5", 1)]
    riff2 = [("F5", 0.5), ("E5", 0.5), ("D5", 0.5), ("C5", 0.5), ("B4", 1), ("G#4", 1)]
    for i, chord in enumerate(prog):
        root = BASS_ROOT[chord]
        bass += [(root, 0.5), (root, 0.5), (octave_up(root), 0.5), (root, 0.5)] * 2
        tones = [octave_up(n) for n in CHORDS[chord]]
        stabs += [(tones[0], 0.25), ("-", 0.75), (tones[2], 0.25), ("-", 0.75)] * 2
        lead += riff if i % 2 == 0 else riff2
        drums += [("K", 0.5), ("H", 0.5), ("S", 0.5), ("K", 0.5), ("K", 0.5), ("H", 0.5), ("S", 0.5), ("S", 0.5)]
    return mix(render_channel(bass, bpm, "saw", volume=0.3),
               render_channel(stabs, bpm, "square", duty=0.5, volume=0.12),
               render_channel(lead, bpm, "square", duty=0.25, volume=0.2),
               render_channel(drums, bpm, "noise", volume=0.18))


def finale_theme():
    """Joint finale: triumphant A major, 108 bpm, 8 bars (loops under the credits)."""
    bpm = 108
    chords = {"A": ["A3", "C#4", "E4"], "D": ["D3", "F#3", "A3"], "E": ["E3", "G#3", "B3"], "F#m": ["F#3", "A3", "C#4"]}
    roots = {"A": "A1", "D": "D2", "E": "E2", "F#m": "F#1"}
    prog = ["A", "E", "F#m", "D", "A", "D", "E", "A"]
    bass, arp, lead, drums = [], [], [], []
    melody = [
        [("E5", 1), ("A5", 1), ("C#6", 1.5), ("B5", 0.5)], [("B5", 2), ("G#5", 1), ("E5", 1)],
        [("F#5", 1), ("A5", 1), ("C#6", 1), ("E6", 1)], [("D6", 2), ("A5", 2)],
        [("C#6", 1.5), ("B5", 0.5), ("A5", 1), ("E5", 1)], [("F#5", 1), ("A5", 1), ("D6", 2)],
        [("E6", 1), ("D6", 1), ("C#6", 1), ("B5", 1)], [("A5", 4)],
    ]
    for i, chord in enumerate(prog):
        root = roots[chord]
        bass += [(root, 1), (octave_up(root), 1), (root, 1), (octave_up(root), 1)]
        tones = [octave_up(n) for n in chords[chord]]
        arp += [(n, 0.5) for n in tones + [octave_up(tones[0])] + tones[::-1][:3] + [tones[1]]]
        lead += melody[i]
        drums += [("K", 1), ("H", 0.5), ("H", 0.5), ("S", 1), ("H", 0.5), ("K", 0.5)]
    return mix(render_channel(bass, bpm, "triangle", volume=0.45),
               render_channel(arp, bpm, "square", duty=0.125, volume=0.1),
               render_channel(lead, bpm, "square", duty=0.5, volume=0.2),
               render_channel(drums, bpm, "noise", volume=0.15))


def main():
    os.makedirs(SFX_DIR, exist_ok=True)
    os.makedirs(MUSIC_DIR, exist_ok=True)
    for name, samples in sfx().items():
        write(os.path.join(SFX_DIR, name + ".wav"), samples)
    for name, samples in music().items():
        write(os.path.join(MUSIC_DIR, name + ".wav"), samples, peak=0.6)
    print("SFX:", ", ".join(sorted(sfx().keys())))
    print("Music:", ", ".join(sorted(music().keys())))


if __name__ == "__main__":
    main()
