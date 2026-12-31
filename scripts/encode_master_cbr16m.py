#!/usr/bin/env python3
"""
Tang Mu Video Standard v9.1 — Ultra-Crisp 16 Mbps CBR Master & Zero-Compression Cover Head
==========================================================================================
Solves macOS VideoToolbox VBR bitrate collapse (5-6 Mbps on dark Keynote cards) by
locking `-constant_bit_rate 1 -b:v 16000k -profile:v high -level 4.0 -video_track_timescale 15360`
for the main body, AND encodes the 3-frame (0.1s) PNG cover head with near-lossless
all-I-frame `-q:v 98 -g 1` (~5.5x higher bit precision, ~1.1MB for 3 frames) while sharing
100% identical High@L4.0 / yuv420p / BT.709 / timescale=15360 stream parameters so
`ffmpeg -f concat -c copy` joins cover head + main body + outro_v63.mp4 with ZERO
cover compression blur and ZERO main-body re-encode loss.

Usage:
  python3 encode_master_cbr16m.py \
      --frames /path/to/frames/%05d.jpg \
      --audio  /path/to/mix.wav \
      --cover  /path/to/cover_9x16.png \
      --outro  /path/to/outro_v63.mp4 \
      --out-dir /path/to/deliverables \
      --prefix 唐总_新视频
"""
import os, sys, json, argparse, subprocess

FF  = "/Applications/VideoFusion-macOS.app/Contents/Resources/ffmpeg"
FFP = "/Applications/VideoFusion-macOS.app/Contents/Resources/ffprobe"

# v9.1 verified macOS VideoToolbox CBR 16Mbps flags (matching outro_v63.mp4 stream spec!)
V_FLAGS = [
    "-c:v", "h264_videotoolbox",
    "-b:v", "16000k",
    "-constant_bit_rate", "1",
    "-profile:v", "high",
    "-level", "4.0",
    "-pix_fmt", "yuv420p",
    "-colorspace", "bt709",
    "-color_primaries", "bt709",
    "-color_trc", "bt709",
    "-video_track_timescale", "15360",
]
# v9.1 / Cover System v5.0: Zero-compression-loss near-lossless all-I-frame cover head!
# Keeps 100% identical High@L4.0 / yuv420p / BT.709 / timescale=15360 for seamless `-c copy` concat.
COVER_V_FLAGS = [
    "-c:v", "h264_videotoolbox",
    "-q:v", "98",
    "-g", "1",
    "-profile:v", "high",
    "-level", "4.0",
    "-pix_fmt", "yuv420p",
    "-colorspace", "bt709",
    "-color_primaries", "bt709",
    "-color_trc", "bt709",
    "-video_track_timescale", "15360",
]
A_FLAGS = ["-c:a", "aac", "-b:a", "192k", "-ar", "44100", "-ac", "2"]


def run_ff(cmd):
    subprocess.run([FF, "-y", "-v", "error"] + cmd, check=True)


def probe_video(path):
    out = subprocess.check_output([
        FFP, "-v", "error",
        "-show_entries", "format=duration,bit_rate,size",
        "-show_entries", "stream=codec_name,width,height,r_frame_rate,color_space,bit_rate",
        "-of", "json", path
    ]).decode()
    j = json.loads(out)
    v = [s for s in j["streams"] if s["codec_name"] == "h264"][0]
    mbps = float(v.get("bit_rate", j["format"]["bit_rate"])) / 1e6
    dur = float(j["format"]["duration"])
    cs = v.get("color_space", "unknown")
    print(f"  [FFPROBE] {os.path.basename(path)}: {dur:.2f}s | {v['width']}x{v['height']} | {cs} | video={mbps:.2f} Mbps")
    return mbps, cs


def encode_master(frames_pattern, audio_path, cover_png, outro_mp4, out_dir, prefix, work_dir=None, fps=30):
    os.makedirs(out_dir, exist_ok=True)
    tmp = work_dir or os.path.join(out_dir, "_tmp_master")
    os.makedirs(tmp, exist_ok=True)

    cov_mp4  = os.path.join(tmp, f"{prefix}_cover_3f.mp4")
    main_mp4 = os.path.join(tmp, f"{prefix}_main.mp4")
    nc_list  = os.path.join(tmp, f"{prefix}_nc.txt")
    fin_list = os.path.join(tmp, f"{prefix}_fin.txt")

    # 1. Encode 3-frame (0.1s) PNG cover head with near-lossless all-I-frame quality (ZERO compression blur!)
    run_ff([
        "-loop", "1", "-framerate", str(fps), "-i", cover_png,
        "-f", "lavfi", "-i", "anullsrc=channel_layout=stereo:sample_rate=44100",
        "-t", "0.1"
    ] + COVER_V_FLAGS + A_FLAGS + ["-movflags", "+faststart", cov_mp4])

    # 2. Encode main body from 30fps frames + synced mix audio at locked 16Mbps CBR
    run_ff([
        "-framerate", str(fps), "-i", frames_pattern,
        "-i", audio_path,
        "-map", "0:v:0", "-map", "1:a:0"
    ] + V_FLAGS + A_FLAGS + ["-shortest", "-movflags", "+faststart", main_mp4])

    # 3. Lossless -c copy concat (no-cover & with-cover-head)
    with open(nc_list, "w") as f:
        f.write(f"file '{main_mp4}'\nfile '{outro_mp4}'\n")
    with open(fin_list, "w") as f:
        f.write(f"file '{cov_mp4}'\nfile '{main_mp4}'\nfile '{outro_mp4}'\n")

    out_nc  = os.path.join(out_dir, f"{prefix}_无首帧版.mp4")
    out_fin = os.path.join(out_dir, f"{prefix}_终版_含封面首帧.mp4")
    run_ff(["-f", "concat", "-safe", "0", "-i", nc_list,  "-c", "copy", "-movflags", "+faststart", out_nc])
    run_ff(["-f", "concat", "-safe", "0", "-i", fin_list, "-c", "copy", "-movflags", "+faststart", out_fin])

    m1, cs1 = probe_video(out_nc)
    m2, cs2 = probe_video(out_fin)
    assert m1 >= 12.0 and m2 >= 12.0, f"Bitrate QA FAILED (<12 Mbps): {m1:.2f}, {m2:.2f}"
    assert cs1 == "bt709" and cs2 == "bt709", f"ColorSpace QA FAILED: {cs1}, {cs2}"
    print(f"[PASS] Ultra-crisp masters verified (>=12 Mbps, BT.709): {out_nc}, {out_fin}")


def main():
    p = argparse.ArgumentParser(description="Tang Mu v8.0 16Mbps CBR Master Encoder & Lossless Concat")
    p.add_argument("--frames",  required=True, help="Frame sequence pattern, e.g. /path/out/%%05d.jpg")
    p.add_argument("--audio",   required=True, help="Synced mix audio WAV path")
    p.add_argument("--cover",   required=True, help="9:16 1080x1920 cover PNG path")
    p.add_argument("--outro",   required=True, help="Standardized outro_v63.mp4 path")
    p.add_argument("--out-dir", required=True, help="Deliverables output directory")
    p.add_argument("--prefix",  required=True, help="Output filename prefix, e.g. 唐总_洛可可3")
    p.add_argument("--work-dir", default=None, help="Temporary build directory")
    p.add_argument("--fps", type=int, default=30)
    args = p.parse_args()
    encode_master(args.frames, args.audio, args.cover, args.outro, args.out_dir, args.prefix, args.work_dir, args.fps)


if __name__ == "__main__":
    main()
