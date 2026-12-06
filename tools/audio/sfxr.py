"""Síntese procedural no estilo sfxr/jsfxr (algoritmo público do sfxr de DrPetter), só com a
biblioteca padrão. Cada som é um JSON de parâmetros em audio-src/sfx/jsfxr/<id>.json (as mesmas
chaves do jsfxr) e vira assets/audio/sfx/sfx_<id>.wav: 16 bits, 44,1 kHz, mono, pico em -1 dBFS.

Extras nos JSON (fora do jsfxr):
  "note": "C5"      frequência base pela nota (substitui p_base_freq); a escala é a pentatônica de dó.
  "layers": [...]   lista de outros JSON (objetos) somados ao som principal, cada um com "delay" em s.
  "seed": 1         semente do ruído (o mesmo JSON gera sempre o mesmo WAV).

Uso: python -I tools/audio/sfxr.py [id ...]   (sem ids, gera todos)
"""
import json
import math
import random
import struct
import sys
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "audio-src" / "sfx" / "jsfxr"
OUT = ROOT / "assets" / "audio" / "sfx"
RATE = 44100
PEAK_DB = -1.0

SQUARE, SAW, SINE, NOISE = 0, 1, 2, 3
NOTES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

DEFAULTS = {
    "wave_type": SQUARE, "p_env_attack": 0.0, "p_env_sustain": 0.3, "p_env_punch": 0.0,
    "p_env_decay": 0.4, "p_base_freq": 0.3, "p_freq_limit": 0.0, "p_freq_ramp": 0.0,
    "p_freq_dramp": 0.0, "p_vib_strength": 0.0, "p_vib_speed": 0.0, "p_arp_mod": 0.0,
    "p_arp_speed": 0.0, "p_duty": 0.0, "p_duty_ramp": 0.0, "p_repeat_speed": 0.0,
    "p_pha_offset": 0.0, "p_pha_ramp": 0.0, "p_lpf_freq": 1.0, "p_lpf_ramp": 0.0,
    "p_lpf_resonance": 0.0, "p_hpf_freq": 0.0, "p_hpf_ramp": 0.0, "sound_vol": 0.5,
}


def note_freq(name: str) -> float:
    """'C5' -> Hz (lá 4 = 440)."""
    semis = NOTES[name[0]] + (1 if "#" in name else 0)
    octave = int(name[-1])
    midi = 12 * (octave + 1) + semis
    return 440.0 * 2 ** ((midi - 69) / 12)


def base_param(freq: float) -> float:
    # No sfxr, com 8 subamostras: freq = 44100 * 8 * (p^2 + 0.001) / 100.
    return math.sqrt(max(0.0, freq / (RATE * 8 / 100) - 0.001))


def synth(params: dict) -> list:
    p = dict(DEFAULTS)
    p.update(params)
    if "note" in p:
        p["p_base_freq"] = base_param(note_freq(p["note"]))
    rng = random.Random(p.get("seed", 1))
    out = []

    def reset(restart: bool):
        nonlocal fperiod, fmaxperiod, fslide, fdslide, square_duty, square_slide, arp_mod, arp_time, arp_limit
        fperiod = 100.0 / (p["p_base_freq"] ** 2 + 0.001)
        fmaxperiod = 100.0 / (p["p_freq_limit"] ** 2 + 0.001)
        fslide = 1.0 - p["p_freq_ramp"] ** 3 * 0.01
        fdslide = -p["p_freq_dramp"] ** 3 * 0.000001
        square_duty = 0.5 - p["p_duty"] * 0.5
        square_slide = -p["p_duty_ramp"] * 0.00005
        a = p["p_arp_mod"]
        arp_mod = 1.0 - a * a * 0.9 if a >= 0 else 1.0 + a * a * 10.0
        arp_time = 0
        arp_limit = int((1.0 - p["p_arp_speed"]) ** 2 * 20000 + 32)
        if p["p_arp_speed"] == 1.0:
            arp_limit = 0

    fperiod = fmaxperiod = fslide = fdslide = square_duty = square_slide = arp_mod = 0.0
    arp_time = arp_limit = 0
    reset(False)

    fltp = fltdp = fltphp = 0.0
    fltw = p["p_lpf_freq"] ** 3 * 0.1
    fltw_d = 1.0 + p["p_lpf_ramp"] * 0.0001
    fltdmp = min(0.8, 5.0 / (1.0 + p["p_lpf_resonance"] ** 2 * 20.0) * (0.01 + fltw))
    flthp = p["p_hpf_freq"] ** 2 * 0.1
    flthp_d = 1.0 + p["p_hpf_ramp"] * 0.0003
    vib_phase = 0.0
    vib_speed = p["p_vib_speed"] ** 2 * 0.01
    vib_amp = p["p_vib_strength"] * 0.5
    env_length = [p["p_env_attack"] ** 2 * 100000.0, p["p_env_sustain"] ** 2 * 100000.0, p["p_env_decay"] ** 2 * 100000.0]
    env_length = [max(1.0, v) for v in env_length]
    env_stage, env_time = 0, 0
    fphase = p["p_pha_offset"] ** 2 * 1020.0 * (1 if p["p_pha_offset"] >= 0 else -1)
    fdphase = p["p_pha_ramp"] ** 2 * (1 if p["p_pha_ramp"] >= 0 else -1)
    iphase = abs(int(fphase))
    ipp = 0
    phaser = [0.0] * 1024
    noise = [rng.uniform(-1, 1) for _ in range(32)]
    rep_time = 0
    rep_limit = int((1.0 - p["p_repeat_speed"]) ** 2 * 20000 + 32)
    if p["p_repeat_speed"] == 0.0:
        rep_limit = 0
    phase = 0
    wave_type = p["wave_type"]

    while True:
        rep_time += 1
        if rep_limit and rep_time >= rep_limit:
            rep_time = 0
            reset(True)
        arp_time += 1
        if arp_limit and arp_time >= arp_limit:
            arp_limit = 0
            fperiod *= arp_mod
        fslide += fdslide
        fperiod *= fslide
        if fperiod > fmaxperiod:
            fperiod = fmaxperiod
            if p["p_freq_limit"] > 0.0:
                break
        rfperiod = fperiod
        if vib_amp > 0.0:
            vib_phase += vib_speed
            rfperiod = fperiod * (1.0 + math.sin(vib_phase) * vib_amp)
        period = max(8, int(rfperiod))
        square_duty = min(0.5, max(0.0, square_duty + square_slide))

        env_time += 1
        if env_time > env_length[env_stage]:
            env_time = 0
            env_stage += 1
            if env_stage == 3:
                break
        if env_stage == 0:
            env_vol = env_time / env_length[0]
        elif env_stage == 1:
            env_vol = 1.0 + (1.0 - env_time / env_length[1]) * 2.0 * p["p_env_punch"]
        else:
            env_vol = 1.0 - env_time / env_length[2]

        fphase += fdphase
        iphase = min(1023, abs(int(fphase)))
        if flthp_d != 1.0:
            flthp = min(0.1, max(0.00001, flthp * flthp_d))

        ssample = 0.0
        for _ in range(8):
            phase += 1
            if phase >= period:
                phase %= period
                if wave_type == NOISE:
                    noise = [rng.uniform(-1, 1) for _ in range(32)]
            fp = phase / period
            if wave_type == SQUARE:
                sample = 0.5 if fp < square_duty else -0.5
            elif wave_type == SAW:
                sample = 1.0 - fp * 2.0
            elif wave_type == SINE:
                sample = math.sin(fp * 2.0 * math.pi)
            else:
                sample = noise[int(phase * 32 / period) % 32]
            pp = fltp
            fltw = min(0.1, max(0.0, fltw * fltw_d))
            if p["p_lpf_freq"] != 1.0:
                fltdp += (sample - fltp) * fltw
                fltdp -= fltdp * fltdmp
            else:
                fltp = sample
                fltdp = 0.0
            fltp += fltdp
            fltphp += fltp - pp
            fltphp -= fltphp * flthp
            sample = fltphp
            phaser[ipp & 1023] = sample
            sample += phaser[(ipp - iphase + 1024) & 1023]
            ipp = (ipp + 1) & 1023
            ssample += sample * env_vol
        ssample = ssample / 8.0 * 0.05 * 2.0 * p["sound_vol"]
        out.append(ssample)
    return out


def render(params: dict) -> list:
    """O som principal mais as camadas ("layers"), cada uma com o seu atraso."""
    mix = synth(params)
    for layer in params.get("layers", []):
        start = int(layer.get("delay", 0.0) * RATE)
        samples = synth(layer)
        if len(mix) < start + len(samples):
            mix.extend([0.0] * (start + len(samples) - len(mix)))
        for i, s in enumerate(samples):
            mix[start + i] += s
    return mix


def write_wav(path: Path, samples: list) -> None:
    peak = max((abs(s) for s in samples), default=0.0)
    gain = (10 ** (PEAK_DB / 20)) / peak if peak > 0 else 0.0
    # 5 ms de fade no fim para não estalar.
    fade = min(len(samples), int(RATE * 0.005))
    frames = bytearray()
    for i, s in enumerate(samples):
        k = 1.0 if i < len(samples) - fade else (len(samples) - i) / fade
        frames += struct.pack("<h", int(max(-1.0, min(1.0, s * gain * k)) * 32767))
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(bytes(frames))


def main(ids: list) -> None:
    files = sorted(SRC.glob("*.json"))
    if ids:
        files = [f for f in files if f.stem in ids]
    for f in files:
        samples = render(json.loads(f.read_text(encoding="utf-8")))
        out = OUT / f"sfx_{f.stem}.wav"
        write_wav(out, samples)
        print(f"{f.stem}: {len(samples) / RATE:.2f} s -> {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main(sys.argv[1:])
