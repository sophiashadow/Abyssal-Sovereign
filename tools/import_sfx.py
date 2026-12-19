#!/usr/bin/env python3
"""Master and import licensed SFX into Abyssal Sovereign.

Reads tools/sfx_mapping.json (slot -> source archive path + trim window), decodes
44.1 kHz mono PCM, trims dead air, applies a short tail fade, RMS-masters to the
per-cue targets originally used by tools/gen_audio.py, soft-limits the peak, and
encodes OGG Vorbis into assets/audio/sfx/. Provenance is updated only for cues
actually imported; source archives remain outside the repository.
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
MAPPING_PATH = ROOT / "tools" / "sfx_mapping.json"
PROVENANCE_PATH = ROOT / "content" / "presentation" / "asset_provenance.json"
SFX_DIR = ROOT / "assets" / "audio" / "sfx"
SR = 44100
# -2.5 dBFS leaves headroom for the ~+1 dB reconstruction overshoot of
# libvorbis, so decoded samples stay inside [-1, 1] in Godot's audio playback.
PEAK_DB = -2.5

# Per-cue active-RMS targets inherited from tools/gen_audio.py so the loudness
# balance of the existing mix is preserved after swapping the sources.
RMS_TARGETS: dict[str, float] = {
    "step_stone": -20.0, "step_water": -19.0, "step_grate": -19.0,
    "melee_hit": -14.5, "melee_crit": -13.5, "melee_miss": -19.5,
    "ranged_fire": -15.5, "spell_cast": -16.0, "heal": -16.5,
    "door_open": -16.0, "trap_trigger": -14.5, "chain_strike": -15.0,
    "seal_break": -14.5, "discovery": -16.5, "identify": -17.0,
    "relic_work": -15.5, "relic_transmute": -15.0, "mask_switch": -16.0,
    "contract_sign": -15.5, "boss_attack": -13.5, "ui_click": -20.5,
    "ui_confirm": -17.5, "death": -14.5, "victory": -15.0,
}


def decode_window(src_path: Path, start_s: float, max_s: float) -> np.ndarray:
    cmd = ["ffmpeg", "-v", "error", "-i", str(src_path)]
    if start_s > 0:
        cmd += ["-ss", f"{start_s:.6f}"]
    if max_s > 0:
        cmd += ["-t", f"{max_s:.6f}"]
    cmd += ["-f", "f32le", "-ac", "1", "-ar", str(SR), "pipe:1"]
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
    raw = np.frombuffer(proc.stdout, dtype="<f4").astype(np.float64)
    if raw.size == 0:
        raise ValueError(f"Decoded audio is empty: {src_path} (start={start_s}, max={max_s})")
    return raw


def trim_silence(samples: np.ndarray, thresh_db: float = -52.0, pad_ms: float = 5.0) -> np.ndarray:
    thresh = 10.0 ** (thresh_db / 20.0)
    idx = np.flatnonzero(np.abs(samples) >= thresh)
    if idx.size == 0:
        return samples
    pad = int(round(pad_ms * SR / 1000.0))
    start = max(0, int(idx[0]) - pad)
    end = min(len(samples), int(idx[-1]) + 1 + pad)
    return samples[start:end].copy()


def fade_tail(samples: np.ndarray, fade_s: float = 0.008) -> np.ndarray:
    n = len(samples)
    out = samples.copy()
    fade_n = min(int(round(fade_s * SR)), max(1, n // 5))
    if fade_n > 1:
        out[-fade_n:] *= np.linspace(1.0, 0.0, fade_n)
    return out


def master_mono(samples: np.ndarray, target_rms_db: float, peak_db: float) -> tuple[np.ndarray, float, float]:
    # Measure RMS across all non-silent samples (absolute -60 dBFS floor), not
    # just the loudest 1% of the peak: recorded SFX have long quiet tails that
    # must count toward loudness, otherwise they land 4-7 dB under target.
    floor = 10.0 ** (-60.0 / 20.0)
    active = samples[np.abs(samples) >= floor]
    if active.size == 0:
        return samples, -120.0, -120.0
    rms = float(np.sqrt(np.mean(active * active)))
    target_rms = 10.0 ** (target_rms_db / 20.0)
    gain = min(target_rms / max(rms, 1e-6), 16.0)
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
    out_active = y[np.abs(y) >= floor]
    out_rms = float(np.sqrt(np.mean(out_active * out_active))) if out_active.size else out_pk
    rms_db = 20.0 * float(np.log10(max(out_rms, 1e-7)))
    pk_db = 20.0 * float(np.log10(max(out_pk, 1e-7)))
    return y, rms_db, pk_db


def encode_ogg(out_path: Path, samples: np.ndarray, quality: int) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    pcm = np.clip(samples * 32767.0, -32768, 32767).astype("<i2")
    cmd = [
        "ffmpeg", "-y", "-v", "error",
        "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "pipe:0",
        "-c:a", "libvorbis", "-q:a", str(quality), str(out_path),
    ]
    subprocess.run(cmd, input=pcm.tobytes(), stderr=subprocess.PIPE, check=True)


def update_provenance(imported: dict[str, dict]) -> None:
    prov = json.loads(PROVENANCE_PATH.read_text(encoding="utf-8"))
    today = dt.date.today().isoformat()
    by_id = {str(e.get("asset_id", "")): e for e in prov.get("entries", []) if isinstance(e, dict)}
    for slot, info in imported.items():
        entry = by_id.get(f"sfx_{slot}")
        if entry is None:
            print(f"WARNING: no provenance entry for sfx_{slot}; skipping metadata update", file=sys.stderr)
            continue
        entry["source"] = info["supplier"]
        entry["author_or_method"] = (
            f"{info['supplier']}; tools/import_sfx.py "
            "(44.1kHz mono trim/RMS-master/tail-fade OGG Vorbis)"
        )
        entry["license_status"] = info["license"]
        entry["approval_status"] = "approved"
        hist = entry.setdefault("modification_history", [])
        # Keep re-runs idempotent: only the latest licensed-SFX import is kept.
        entry["modification_history"] = [
            h for h in hist if not str(h).startswith("Imported licensed SFX (")
        ]
        entry["modification_history"].append(
            f"Imported licensed SFX ({today}, {info['dur_out']:.2f}s, "
            f"{info['rms_db']:.1f} dBFS RMS, {info['pk_db']:.1f} dBFS peak, "
            f"{info['size_kb']:.1f} KB); source: {info['source']}"
        )
    PROVENANCE_PATH.write_text(json.dumps(prov, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Master licensed SFX into Abyssal Sovereign.")
    ap.add_argument("--only", default="", help="Comma-separated slot subset to process")
    ap.add_argument("--track", action="append", default=[], help="Override SLOT=PATH (repeatable)")
    ap.add_argument("--source-root", type=Path, default=None, help="Override mapping source_root")
    ap.add_argument("--quality", type=int, default=6, help="libvorbis -q:a (default 6)")
    ap.add_argument("--out-dir", type=Path, default=None, help="Output directory override (dry/test runs)")
    ap.add_argument("--dry-run", action="store_true", help="Print plan without writing audio")
    ap.add_argument("--no-provenance", action="store_true", help="Do not update asset_provenance.json")
    args = ap.parse_args(argv)

    mapping = json.loads(MAPPING_PATH.read_text(encoding="utf-8"))
    cues: dict[str, dict] = mapping.get("cues", {})
    source_root = (args.source_root or Path(mapping.get("source_root", "~"))).expanduser().resolve()

    expected = {p.stem for p in SFX_DIR.glob("*.ogg")}
    missing = sorted(expected - set(cues))
    unknown = sorted(set(cues) - expected)
    if missing or unknown:
        print(f"ERROR: mapping mismatch; missing={missing}, unknown={unknown}", file=sys.stderr)
        return 2

    overrides: dict[str, Path] = {}
    for spec in args.track:
        if "=" not in spec:
            raise ValueError(f"Invalid --track '{spec}' (expected SLOT=PATH)")
        slot, raw = spec.split("=", 1)
        if slot not in cues:
            raise ValueError(f"Unknown slot '{slot}'")
        overrides[slot] = Path(raw).expanduser().resolve()

    only = {s.strip() for s in args.only.split(",") if s.strip()} if args.only.strip() else set(expected)
    if unknown_only := (only - set(cues)):
        print(f"ERROR: unknown --only slot(s): {sorted(unknown_only)}", file=sys.stderr)
        return 2

    imported: dict[str, dict] = {}
    for slot in sorted(expected & only):
        cue = cues[slot]
        src = overrides.get(slot, source_root / cue["source"])
        if not src.is_file():
            print(f"ERROR: source not found for {slot}: {src}", file=sys.stderr)
            return 2
        start_s = float(cue.get("start_s", 0.0))
        max_s = float(cue.get("max_s", 0.0))
        out = (args.out_dir / f"{slot}.ogg") if args.out_dir else (SFX_DIR / f"{slot}.ogg")
        target = RMS_TARGETS.get(slot, -16.0)
        if args.dry_run:
            print(f"[DRY-RUN] {slot:<18} {src.name[:52]:<52} win={start_s:.2f}+{max_s:.2f}s "
                  f"target={target:.1f} dBFS RMS -> {out}")
            continue

        raw = decode_window(src, start_s, max_s)
        trimmed = trim_silence(raw)
        shaped = fade_tail(trimmed)
        mastered, rms_db, pk_db = master_mono(shaped, target, PEAK_DB)
        encode_ogg(out, mastered, args.quality)
        dur_out = len(mastered) / float(SR)
        size_kb = out.stat().st_size / 1024.0
        print(f"[OK] {slot:<18} {src.name[:52]:<52} {dur_out:5.2f}s  "
              f"{rms_db:6.1f} dBFS RMS  {pk_db:6.1f} dBFS peak  {size_kb:5.1f} KB")
        imported[slot] = {
            "source": str(src.relative_to(source_root)) if src.is_relative_to(source_root) else str(src),
            "supplier": cue.get("supplier", ""),
            "license": cue.get("license", ""),
            "dur_out": dur_out, "rms_db": rms_db, "pk_db": pk_db, "size_kb": size_kb,
        }

    if imported and not args.no_provenance and args.out_dir is None:
        update_provenance(imported)
        print(f"Updated provenance for {len(imported)} cue(s): {', '.join(sorted(imported))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
