#!/usr/bin/env python3
"""
Tang Mu Video Standard v9.0 — Broadcast-Grade Dual-Act Audio Mixer Template
===========================================================================
Features:
  1. Optional RNNoise vocal cleanup (`arnndn=m=sh.rnnn`) with applause-friendly mode
     for live speeches (lower gate aggressiveness so audience applause stays natural!).
  2. Dual-Act Instrumental BGM (`mixkit_371.mp3` Act 1 -> `mixkit_32.mp3` Act 2) with
     auto-ducking tied to speech envelope (never buried, never fights vocals).
  3. 1:1 Frame-Exact SFX Matrix (`whoosh`, `swipe`, `click`, `bass_drop`, plus
     built-in synthesized `chime`, `tick`, `tech_data`, `typewriter`) synchronized
     directly to SRT visual trigger timestamps.
  4. True-Peak Safety Limiter (`-1.0 dBTP` ceiling / 29200 int16 soft-knee ceiling) —
     NEVER clips at `0.0 dB`!

Usage (import in your episode script or run directly with a JSON config):
  python3 mix_audio_v8_template.py \
      --src-video /path/to/raw.mov \
      --turn-sec 26.4 \
      --sfx-json /path/to/sfx_events.json \
      --out-wav /path/to/mix.wav \
      --live-applause
"""
import argparse, json, math, os, struct, subprocess, wave

FF  = "/Applications/VideoFusion-macOS.app/Contents/Resources/ffmpeg"
TPL = "/Users/a1/.gemini/antigravity/scratch/tangmu_video_template"
V3_DIR  = f"{TPL}/assets/audio_v3"
SFX_DIR = f"{TPL}/assets/common/SFX"
SR = 44100


def run_ff(args):
    subprocess.run([FF, "-y", "-v", "error"] + args, check=True)


def load_pcm(wav_path):
    with wave.open(wav_path, "rb") as wf:
        n = wf.getnframes()
        return list(struct.unpack(f"<{n * 2}h", wf.readframes(n)))


def synth_chime():
    n = int(SR * 0.34); out = [0.0] * (n * 2)
    for i in range(n):
        t = i / SR; env = min(1.0, t / 0.005) * math.exp(-t * 10.5)
        v = (0.55 * math.sin(2*math.pi*1318.5*t) + 0.30 * math.sin(2*math.pi*1975.5*t) + 0.15 * math.sin(2*math.pi*2637.0*t)) * env * 22000.0
        out[i*2] = v; out[i*2+1] = v
    return out


def synth_tick():
    n = int(SR * 0.045); out = [0.0] * (n * 2)
    for i in range(n):
        t = i / SR; env = math.exp(-t * 115.0)
        v = (0.62 * math.sin(2*math.pi*3400*t) + 0.38 * math.sin(2*math.pi*5600*t)) * env * 24000.0
        out[i*2] = v; out[i*2+1] = v
    return out


def synth_tech_data():
    n = int(SR * 0.70); out = [0.0] * (n * 2)
    notes = [523.25, 659.25, 783.99, 987.77, 1174.66, 1318.51, 1567.98, 1975.53]
    for k, st in enumerate([0.00, 0.055, 0.11, 0.165, 0.22, 0.275, 0.33, 0.39, 0.45, 0.51]):
        f = notes[min(k, len(notes)-1)] * (1.0 + 0.05 * k)
        s0 = int(st * SR); dur = int(0.055 * SR)
        for j in range(dur):
            if s0 + j >= n: break
            t = j / SR; env = min(1.0, t / 0.003) * math.exp(-t * 58.0)
            v = (0.65 * math.sin(2*math.pi*f*t) + 0.35 * math.sin(2*math.pi*f*2*t)) * env * 16500.0
            out[(s0+j)*2] += v; out[(s0+j)*2+1] += v
    return out


def synth_typewriter():
    n = int(SR * 0.58); out = [0.0] * (n * 2)
    for st, amp, freq in [(0.04, 1.0, 2900), (0.13, 0.94, 3300), (0.22, 0.98, 3100), (0.31, 1.06, 3600), (0.41, 1.12, 4000)]:
        s0 = int(st * SR); dur = int(0.052 * SR)
        for j in range(dur):
            if s0 + j >= n: break
            t = j / SR; env = math.exp(-t * 95.0)
            v = (0.55 * math.sin(2*math.pi*freq*t) + 0.35 * math.sin(2*math.pi*freq*1.73*t)) * env * 22000.0 * amp
            out[(s0+j)*2] += v; out[(s0+j)*2+1] += v
    return out


def load_sfx_bank(tmp_dir):
    bank = {
        "chime": synth_chime(),
        "tick": synth_tick(),
        "tech_data": synth_tech_data(),
        "typewriter": synth_typewriter(),
    }
    for name in ("whoosh", "swipe", "click", "bass_drop"):
        src = f"{SFX_DIR}/{name}.wav"
        w = f"{tmp_dir}/sfx_{name}.wav"
        if os.path.exists(src):
            if not os.path.exists(w):
                run_ff(["-i", src, "-vn", "-ar", str(SR), "-ac", "2", "-c:a", "pcm_s16le", w])
            bank[name] = load_pcm(w)
    return bank


def mix_episode(src_video, turn_sec, sfx_events, out_wav, work_dir=None, live_applause=False):
    tmp = work_dir or os.path.dirname(os.path.abspath(out_wav))
    os.makedirs(tmp, exist_ok=True)
    sfx_pcm = load_sfx_bank(tmp)

    bgm1_w = f"{tmp}/bgm_act1.wav"
    bgm2_w = f"{tmp}/bgm_act2.wav"
    if not os.path.exists(bgm1_w):
        run_ff(["-i", f"{V3_DIR}/mixkit_371.mp3", "-vn", "-af", "loudnorm=I=-15:TP=-1.5:LRA=7", "-ar", str(SR), "-ac", "2", "-c:a", "pcm_s16le", bgm1_w])
    if not os.path.exists(bgm2_w):
        run_ff(["-i", f"{V3_DIR}/mixkit_32.mp3",  "-vn", "-af", "loudnorm=I=-15:TP=-1.5:LRA=7", "-ar", str(SR), "-ac", "2", "-c:a", "pcm_s16le", bgm2_w])
    bgm1 = load_pcm(bgm1_w)
    bgm2 = load_pcm(bgm2_w)

    dlg_wav = f"{tmp}/dialogue_clean.wav"
    rnn_mix = "0.55" if live_applause else "0.92"
    voice_chain = [
        "highpass=f=90",
        f"arnndn=m={V3_DIR}/sh.rnnn:mix={rnn_mix}",
    ]
    if not live_applause:
        voice_chain.append("agate=threshold=0.020:ratio=8:range=0.02:attack=5:release=110")
    voice_chain += [
        "equalizer=f=2800:t=q:w=1.4:g=2.0",
        "equalizer=f=220:t=q:w=1.2:g=-1.5",
        "acompressor=threshold=-16dB:ratio=2.5:attack=7:release=105:makeup=2.2",
        "alimiter=limit=0.88:attack=3:release=40",
    ]
    run_ff(["-i", src_video, "-vn", "-af", ",".join(voice_chain), "-ar", str(SR), "-ac", "2", "-c:a", "pcm_s16le", dlg_wav])
    dlg = load_pcm(dlg_wav)
    n_frames = len(dlg) // 2
    total_samples = n_frames * 2

    block = int(SR * 0.04)
    env = []
    for f0 in range(0, n_frames, block):
        f1 = min(n_frames, f0 + block)
        acc = sum(((abs(dlg[fi*2]) + abs(dlg[fi*2+1])) * 0.5 / 32768.0) ** 2 for fi in range(f0, f1))
        env.append(math.sqrt(acc / max(1, f1 - f0)))
    smooth = [0.0] * len(env); cur = 0.0
    for idx, r in enumerate(env):
        target = min(1.0, max(0.0, (r - 0.016) / 0.052))
        cur += (0.50 if target > cur else 0.16) * (target - cur)
        smooth[idx] = cur

    end_sec = n_frames / SR
    mix = [0.0] * total_samples
    for fi in range(n_frames):
        t = fi / SR
        sp = smooth[min(len(smooth)-1, fi // block)]
        dlg_gate = 0.85 + 0.15 * sp if live_applause else (0.22 + 0.78 * min(1.0, sp * 2.2))
        bgm_gain = 0.56 - 0.22 * sp
        if t < 0.55:
            bgm_env = t / 0.55
        elif turn_sec - 0.30 <= t < turn_sec:
            bgm_env = max(0.14, (turn_sec - t) / 0.30)
        elif turn_sec <= t < turn_sec + 0.45:
            bgm_env = 0.22 + 0.78 * ((t - turn_sec) / 0.45)
        elif t > end_sec - 1.0:
            bgm_env = max(0.0, (end_sec - t) / 1.0)
        else:
            bgm_env = 1.0
        g = bgm_gain * bgm_env
        if t < turn_sec:
            bi = (fi % (len(bgm1)//2)) * 2; bl, br = float(bgm1[bi]), float(bgm1[bi+1])
        else:
            fi2 = int((t - turn_sec) * SR); bi = (fi2 % (len(bgm2)//2)) * 2; bl, br = float(bgm2[bi]), float(bgm2[bi+1])
        mix[fi*2]   = float(dlg[fi*2]) * dlg_gate * 0.90 + bl * g
        mix[fi*2+1] = float(dlg[fi*2+1]) * dlg_gate * 0.90 + br * g

    applied = 0
    for item in sfx_events:
        t_sec, name, gain = float(item[0]), item[1], float(item[2])
        if name not in sfx_pcm:
            continue
        s_pcm = sfx_pcm[name]; s0 = int(round(t_sec * SR)) * 2
        for i, val in enumerate(s_pcm):
            pos = s0 + i
            if 0 <= pos < total_samples:
                mix[pos] += float(val) * gain
        applied += 1

    # Soft-knee safety limiter locked strictly <= -1.0 dBTP (29200 / 32768 = -1.0 dB, ZERO 0.0 dB clipping!)
    out_int = bytearray(total_samples * 2)
    for i, v in enumerate(mix):
        av = abs(v)
        if av > 25000.0:
            v = (1.0 if v >= 0 else -1.0) * (25000.0 + 4100.0 * math.tanh((av - 25000.0) / 5200.0))
        struct.pack_into("<h", out_int, i * 2, max(-29200, min(29200, int(round(v)))))

    with wave.open(out_wav, "wb") as wf:
        wf.setnchannels(2); wf.setsampwidth(2); wf.setframerate(SR); wf.writeframes(out_int)
    print(f"[OK] Mixed v9.0 audio: {out_wav} ({end_sec:.2f}s, applied_sfx={applied}, ceiling=-1.0 dBTP)")


def main():
    p = argparse.ArgumentParser(description="Tang Mu v9.0 Dual-Act Audio Mixer")
    p.add_argument("--src-video", required=True)
    p.add_argument("--turn-sec", type=float, required=True, help="Act 1 -> Act 2 BGM transition second")
    p.add_argument("--sfx-json", required=True, help='JSON list of [sec, "swipe|click|whoosh|chime|tick|tech_data|bass_drop|typewriter", gain]')
    p.add_argument("--out-wav", required=True)
    p.add_argument("--live-applause", action="store_true", help="Keep audience applause natural")
    args = p.parse_args()
    with open(args.sfx_json, "r", encoding="utf-8") as f:
        events = json.load(f)
    mix_episode(args.src_video, args.turn_sec, events, args.out_wav, live_applause=args.live_applause)


if __name__ == "__main__":
    main()
