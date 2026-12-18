#!/usr/bin/env python3
"""Google Flow (Lyria) soundtrack mastering, seamless-loop & provenance importer.

Decodes WAV/MP3/FLAC/M4A/OGG tracks to 44.1 kHz stereo float32 PCM, trims
leading/trailing dead air, applies equal-power tail-to-head loop crossfading
(for looping contexts) or smooth fade-in/out (for ending/death cues), masters to
the soundtrack_manifest.json RMS/peak targets (-19.0 dBFS RMS / -3.0 dBFS peak),
encodes OGG Vorbis (libvorbis -q:a 5), and updates soundtrack_manifest.json +
asset_provenance.json only for the tracks actually imported.
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import subprocess
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
MANIFEST_PATH = ROOT / "content" / "presentation" / "soundtrack_manifest.json"
PROVENANCE_PATH = ROOT / "content" / "presentation" / "asset_provenance.json"
DEFAULT_SRC = ROOT / "staging" / "flow_music"
SR = 44100
CHANNELS = 2
AUDIO_EXTS = (".wav", ".mp3", ".flac", ".m4a", ".ogg")


def res_to_path(res_path: str) -> Path:
    rel = res_path.removeprefix("res://")
    return ROOT / rel


def decode_audio(src_path: Path) -> np.ndarray:
    cmd = [
        "ffmpeg", "-v", "error", "-i", str(src_path),
        "-f", "f32le", "-ac", str(CHANNELS), "-ar", str(SR), "pipe:1",
    ]
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
    raw = np.frombuffer(proc.stdout, dtype="<f4")
    if raw.size == 0:
        raise ValueError(f"Decoded audio is empty: {src_path}")
    frames = raw.size // CHANNELS
    return raw[: frames * CHANNELS].reshape((frames, CHANNELS)).copy()


def trim_silence(samples: np.ndarray, thresh_db: float = -52.0, pad_ms: float = 15.0) -> np.ndarray:
    if len(samples) == 0:
        return samples
    thresh = 10.0 ** (thresh_db / 20.0)
    mono_env = np.max(np.abs(samples), axis=1)
    idx = np.flatnonzero(mono_env >= thresh)
    if idx.size == 0:
        return samples
    pad = int(round(pad_ms * SR / 1000.0))
    start = max(0, int(idx[0]) - pad)
    end = min(len(samples), int(idx[-1]) + 1 + pad)
    return samples[start:end].copy()


def make_seamless_loop(samples: np.ndarray, crossfade_sec: float) -> np.ndarray:
    n = len(samples)
    xfade_n = min(int(round(crossfade_sec * SR)), n // 5)
    if xfade_n < 64:
        fade_n = min(int(0.02 * SR), n // 4)
        if fade_n > 0:
            ramp = np.linspace(0.0, 1.0, fade_n)[:, None]
            out = samples.copy()
            out[:fade_n] *= ramp
            out[-fade_n:] *= ramp[::-1]
            return out
        return samples
    theta = np.linspace(0.0, np.pi * 0.5, xfade_n, endpoint=False)[:, None]
    fade_in = np.sin(theta)
    fade_out = np.cos(theta)
    body = samples[: n - xfade_n].copy()
    tail = samples[n - xfade_n :]
    body[:xfade_n] = body[:xfade_n] * fade_in + tail * fade_out
    return body


def apply_oneshot_fades(samples: np.ndarray, fade_in_s: float = 0.02, fade_out_s: float = 0.8) -> np.ndarray:
    out = samples.copy()
    n = len(out)
    fin = min(int(round(fade_in_s * SR)), n // 6)
    fout = min(int(round(fade_out_s * SR)), n // 3)
    if fin > 1:
        out[:fin] *= np.linspace(0.0, 1.0, fin)[:, None]
    if fout > 1:
        t = np.linspace(0.0, np.pi * 0.5, fout, endpoint=False)[:, None]
        out[-fout:] *= np.cos(t)
    return out


def master_stereo(samples: np.ndarray, target_rms_db: float, peak_db: float) -> tuple[np.ndarray, float, float]:
    pk = float(np.max(np.abs(samples)))
    if pk < 1e-6:
        return samples, -120.0, -120.0
    mono_abs = np.max(np.abs(samples), axis=1)
    active = samples[mono_abs >= pk * 0.01]
    rms = float(np.sqrt(np.mean(active * active))) if len(active) else pk * 0.5
    target_rms = 10.0 ** (target_rms_db / 20.0)
    gain = min(target_rms / max(rms, 1e-6), 12.0)
    y = samples * gain

    peak_lim = 10.0 ** (peak_db / 20.0)
    knee = peak_lim * 0.82
    over = np.abs(y) > knee
    if np.any(over):
        sign = np.sign(y[over])
        excess = (np.abs(y[over]) - knee) / max(peak_lim - knee, 1e-4)
        y[over] = sign * (knee + (peak_lim - knee) * np.tanh(excess))
    y = np.clip(y, -peak_lim, peak_lim)

    out_pk = float(np.max(np.abs(y)))
    out_active = y[np.max(np.abs(y), axis=1) >= max(out_pk * 0.01, 1e-6)]
    out_rms = float(np.sqrt(np.mean(out_active * out_active))) if len(out_active) else out_pk
    rms_db = 20.0 * float(np.log10(max(out_rms, 1e-7)))
    pk_db = 20.0 * float(np.log10(max(out_pk, 1e-7)))
    return y, rms_db, pk_db


def encode_ogg(out_path: Path, samples: np.ndarray, loop: bool, quality: int) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    pcm = np.clip(samples * 32767.0, -32768, 32767).astype("<i2")
    cmd = [
        "ffmpeg", "-y", "-v", "error",
        "-f", "s16le", "-ar", str(SR), "-ac", str(CHANNELS), "-i", "pipe:0",
        "-c:a", "libvorbis", "-q:a", str(quality),
    ]
    if loop:
        cmd += ["-metadata", "LOOP=true"]
    cmd.append(str(out_path))
    subprocess.run(cmd, input=pcm.tobytes(), stderr=subprocess.PIPE, check=True)


def collect_inputs(src_dir: Path, direct_tracks: list[str], valid_ids: set[str], only_ids: set[str] | None) -> dict[str, Path]:
    matched: dict[str, Path] = {}
    if src_dir.is_dir():
        for p in sorted(src_dir.iterdir()):
            if not p.is_file() or p.suffix.lower() not in AUDIO_EXTS:
                continue
            cid = p.stem.lower().strip()
            if cid in valid_ids and cid not in matched:
                matched[cid] = p
    for spec in direct_tracks:
        if "=" not in spec:
            raise ValueError(f"Invalid --track '{spec}' (expected CONTEXT_ID=PATH)")
        cid, raw_path = spec.split("=", 1)
        cid = cid.strip()
        if cid not in valid_ids:
            raise ValueError(f"Unknown context_id '{cid}' (not in soundtrack_manifest.json)")
        p = Path(raw_path).expanduser().resolve()
        if not p.is_file():
            raise FileNotFoundError(f"Track file not found for {cid}: {p}")
        matched[cid] = p
    if only_ids is not None:
        matched = {k: v for k, v in matched.items() if k in only_ids}
    return matched


def update_manifests(imported: dict[str, dict], status_tag: str) -> None:
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    for ctx in manifest.get("contexts", []):
        cid = str(ctx.get("context_id", ""))
        if cid in imported:
            ctx["status"] = status_tag
            ctx["license_status"] = "google-flow-lyria-owner-generated"
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")

    if PROVENANCE_PATH.is_file():
        prov = json.loads(PROVENANCE_PATH.read_text(encoding="utf-8"))
        today = dt.date.today().isoformat()
        by_id = {str(e.get("asset_id", "")): e for e in prov.get("entries", []) if isinstance(e, dict)}
        for cid, info in imported.items():
            aid = f"music_{cid}"
            entry = by_id.get(aid)
            if entry is None:
                entry = {
                    "asset_id": aid,
                    "path": info["track_path"],
                    "associated_entities": [f"soundtrack:{cid}"],
                    "modification_history": [],
                }
                prov.setdefault("entries", []).append(entry)
            entry["source"] = "Google Flow Music (Lyria, SynthID watermarked)"
            entry["author_or_method"] = (
                "Google Flow (Lyria) + tools/import_soundtrack.py "
                "(44.1kHz stereo seamless-loop RMS-mastered OGG)"
            )
            entry["license_status"] = "google-flow-lyria-owner-generated"
            entry["approval_status"] = "approved"
            hist = entry.setdefault("modification_history", [])
            hist.append(
                f"Imported Flow track ({today}, {info['dur_out']:.1f}s, "
                f"{info['rms_db']:.1f} dBFS RMS, {info['pk_db']:.1f} dBFS peak)"
            )
        PROVENANCE_PATH.write_text(json.dumps(prov, indent=2) + "\n", encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Master and import Google Flow soundtrack stems into Abyssal Sovereign.")
    ap.add_argument("--src", type=Path, default=DEFAULT_SRC, help="Directory scanned for <context_id>.{wav,mp3,flac,m4a,ogg}")
    ap.add_argument("--track", action="append", default=[], help="Explicit mapping CONTEXT_ID=PATH (repeatable)")
    ap.add_argument("--only", type=str, default="", help="Comma-separated context_id subset to process")
    ap.add_argument("--crossfade", type=float, default=3.0, help="Loop crossfade seconds for loop=true tracks (default 3.0)")
    ap.add_argument("--quality", type=int, default=5, help="libvorbis -q:a quality 0..10 (default 5)")
    ap.add_argument("--status", type=str, default="approved_flow_lyria", help="Manifest status for imported tracks")
    ap.add_argument("--out-dir", type=Path, default=None, help="Optional override output directory (for dry/test runs)")
    ap.add_argument("--update-manifests", action="store_true", help="Force manifest update even when --out-dir is set")
    ap.add_argument("--dry-run", action="store_true", help="Print planned imports without modifying files")
    args = ap.parse_args(argv)

    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    contexts = {str(c["context_id"]): c for c in manifest.get("contexts", []) if isinstance(c, dict) and "context_id" in c}
    mastering = manifest.get("mastering", {})
    target_rms = float(mastering.get("target_rms_dbfs", -19.0))
    peak_ceil = float(mastering.get("peak_ceiling_dbfs", -3.0))

    only_ids = {s.strip() for s in args.only.split(",") if s.strip()} if args.only.strip() else None
    if only_ids is not None:
        unknown = only_ids - set(contexts.keys())
        if unknown:
            print(f"ERROR: unknown --only context_id(s): {sorted(unknown)}", file=sys.stderr)
            return 2

    matched = collect_inputs(args.src, args.track, set(contexts.keys()), only_ids)
    if not matched:
        print(f"No matching audio inputs found in {args.src} (expected <context_id>.wav/.mp3 or --track CONTEXT_ID=PATH).")
        return 1

    imported_meta: dict[str, dict] = {}
    for cid, src_path in matched.items():
        ctx = contexts[cid]
        want_loop = bool(ctx.get("loop", True))
        track_res = str(ctx.get("track_path", f"res://assets/audio/music/{cid}.ogg"))
        out_path = (args.out_dir / f"{cid}.ogg") if args.out_dir is not None else res_to_path(track_res)

        if args.dry_run:
            mode_str = f"loop(xfade={args.crossfade:.1f}s)" if want_loop else "one-shot"
            print(f"[DRY-RUN] {cid}: {src_path} -> {out_path} ({mode_str}, q={args.quality})")
            continue

        raw = decode_audio(src_path)
        dur_in = len(raw) / float(SR)
        trimmed = trim_silence(raw)
        shaped = make_seamless_loop(trimmed, args.crossfade) if want_loop else apply_oneshot_fades(trimmed)
        mastered, rms_db, pk_db = master_stereo(shaped, target_rms, peak_ceil)
        encode_ogg(out_path, mastered, loop=want_loop, quality=args.quality)
        dur_out = len(mastered) / float(SR)
        size_kb = out_path.stat().st_size / 1024.0
        print(
            f"[OK] {cid}: {src_path.name} ({dur_in:.1f}s) -> {out_path.name} "
            f"({dur_out:.1f}s, {rms_db:.1f} dBFS RMS, {pk_db:.1f} dBFS peak, {size_kb:.1f} KB)"
        )
        imported_meta[cid] = {
            "track_path": track_res,
            "dur_out": dur_out,
            "rms_db": rms_db,
            "pk_db": pk_db,
        }

    if not args.dry_run and imported_meta:
        should_update = args.out_dir is None or args.update_manifests
        if should_update:
            update_manifests(imported_meta, args.status)
            print(f"Updated manifests for {len(imported_meta)} track(s): {', '.join(sorted(imported_meta))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
