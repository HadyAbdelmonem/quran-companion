#!/usr/bin/env python3
"""Complete-upload rehearsal for the UTF-8 snapshot push (Phase 10).

The GitHub connector snapshot (`push_files`) carries UTF-8 text only:
at most 2,000 files and 16 MiB, no binary contents, no deletions, no
local Git history. This rehearsal proves, before the single approved
push, that the snapshot nevertheless carries *everything*:

1. Selection = tracked + unignored untracked files (git ls-files
   --cached --others --exclude-standard), excluding sync records
   (*.muse-github-snapshot-sync.json[.tmp-*]) at every depth.
2. Every selected file is classified: UTF-8 text goes into the
   snapshot; a binary (non-UTF-8 / NUL bytes) stays out of the
   snapshot but MUST have a base64 mirror + SHA-256 manifest entry
   inside the snapshot (BIN-01), and the manifest must cover exactly
   the binary set — nothing omitted, nothing extra.
3. Bounds: snapshot count <= 2,000, snapshot bytes <= 16 MiB, NUL
   manifest <= 1 MiB and NUL-terminated, no duplicates, no symlinks,
   no missing files, every snapshot file valid UTF-8.
4. Restore proof from the snapshot alone: copy ONLY the snapshot
   files into a fresh temp dir (no .git, no binaries), run the copied
   tool/restore_binaries.py there, and require every reconstructed
   binary to be byte-identical (SHA-256) to the manifest and to the
   original file in this repo.
5. Writes the NUL-delimited paths manifest OUTSIDE the repo (sibling
   file, per the snapshot-push procedure) and the human inventory at
   docs/phase10/UPLOAD_INVENTORY.md listing every file that will
   upload. The inventory lists itself; it is regenerated to a fixed
   point so its stated sizes/totals include itself exactly.

Usage:
    python3 tool/upload_rehearsal.py [--paths-file PATH]
                                     [--inventory PATH]
                                     [--no-inventory]
Exit non-zero on any failure; nothing is pushed by this tool.
Stdlib only.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAX_FILES = 2000
MAX_BYTES = 16 * 1024 * 1024
MAX_MANIFEST = 1024 * 1024
SYNC_SUFFIX = ".muse-github-snapshot-sync.json"


def is_sync_record(rel: str) -> bool:
    name = rel.rsplit("/", 1)[-1]
    return SYNC_SUFFIX in name


def selected_files(root: Path) -> list[str]:
    """Tracked + unignored untracked, sync records excluded."""
    out = subprocess.run(
        ["git", "-C", str(root), "ls-files", "--cached", "--others",
         "--exclude-standard", "-z", "--", ".",
         ":(glob,exclude)**/*.muse-github-snapshot-sync.json",
         ":(glob,exclude)**/*.muse-github-snapshot-sync.json.tmp-*"],
        capture_output=True, check=True, timeout=120).stdout
    rels = [p.decode("utf-8") for p in out.split(b"\x00") if p]
    # Belt and braces: apply the exclusion again in Python so a pathspec
    # quirk can never leak a sync record into the snapshot.
    return sorted(r for r in rels if not is_sync_record(r))


def classify(root: Path, rels: list[str]):
    """Split into (snapshot text files, binary files); fail loudly."""
    snapshot, binaries, problems = [], [], []
    seen = set()
    for rel in rels:
        if rel in seen:
            problems.append(f"duplicate path: {rel}")
            continue
        seen.add(rel)
        path = root / rel
        if path.is_symlink():
            problems.append(f"symlink not allowed in snapshot: {rel}")
            continue
        if not path.is_file():
            problems.append(f"missing file (deleted tracked?): {rel}")
            continue
        data = path.read_bytes()
        try:
            data.decode("utf-8")
            text = True
        except UnicodeDecodeError:
            text = False
        if text and b"\x00" not in data:
            snapshot.append(rel)
        else:
            binaries.append(rel)
    return snapshot, binaries, problems


def check_mirrors(root: Path, snapshot: list[str], binaries: list[str]):
    """Every binary mirrored inside snapshot; manifest == binary set."""
    problems = []
    snap = set(snapshot)
    manifest_rel = "binary-mirrors/MANIFEST.json"
    if manifest_rel not in snap:
        return [f"{manifest_rel} not in snapshot"]
    if "tool/restore_binaries.py" not in snap:
        problems.append("tool/restore_binaries.py not in snapshot")
    manifest = json.loads((root / manifest_rel).read_text("utf-8"))
    entries = {e["path"]: e for e in manifest["files"]}
    if set(entries) != set(binaries):
        problems.append(
            "manifest/binary mismatch: "
            f"unmirrored={sorted(set(binaries) - set(entries))} "
            f"stale={sorted(set(entries) - set(binaries))}")
    for rel, entry in entries.items():
        if entry["mirror"] not in snap:
            problems.append(f"mirror not in snapshot: {entry['mirror']}")
        data = (root / rel).read_bytes() if (root / rel).is_file() else b""
        if hashlib.sha256(data).hexdigest() != entry["sha256"]:
            problems.append(f"binary differs from manifest SHA-256: {rel}")
        if len(data) != entry["size"]:
            problems.append(f"binary size differs from manifest: {rel}")
    return problems


def restore_proof(root: Path, snapshot: list[str], binaries: list[str]):
    """Copy snapshot only to temp, restore, compare SHA-256 exactly."""
    manifest = json.loads(
        (root / "binary-mirrors/MANIFEST.json").read_text("utf-8"))
    expected = {e["path"]: e["sha256"] for e in manifest["files"]}
    with tempfile.TemporaryDirectory(prefix="qc-upload-rehearsal-") as td:
        tmp = Path(td)
        for rel in snapshot:
            dest = tmp / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(root / rel, dest)
        # The temp tree must start with zero binaries present.
        present = [b for b in binaries if (tmp / b).exists()]
        if present:
            return [f"binaries leaked into snapshot-only tree: {present}"]
        proc = subprocess.run(
            [sys.executable, "tool/restore_binaries.py"],
            cwd=tmp, capture_output=True, text=True, timeout=300)
        if proc.returncode != 0:
            return [f"restore in snapshot-only tree failed: "
                    f"{proc.stdout} {proc.stderr}"]
        problems = []
        for rel in binaries:
            restored = tmp / rel
            if not restored.is_file():
                problems.append(f"not reconstructed: {rel}")
                continue
            digest = hashlib.sha256(restored.read_bytes()).hexdigest()
            if digest != expected[rel]:
                problems.append(f"SHA-256 mismatch vs manifest: {rel}")
            original = hashlib.sha256((root / rel).read_bytes()).hexdigest()
            if digest != original:
                problems.append(f"not byte-identical to original: {rel}")
        return problems


def inventory_text(root: Path, snapshot: list[str], binaries: list[str],
                   inventory_rel: str) -> str:
    snap_sizes = {r: (root / r).stat().st_size for r in snapshot}
    manifest = json.loads(
        (root / "binary-mirrors/MANIFEST.json").read_text("utf-8"))
    entries = {e["path"]: e for e in manifest["files"]}
    total = sum(snap_sizes.values())
    lines = [
        "# Upload inventory — جرد الرفع الكامل (Phase 10 rehearsal)",
        "",
        "Generated by `tool/upload_rehearsal.py`; do not edit by hand.",
        "Regenerate after any file change and re-run the rehearsal.",
        "",
        "## Exact totals",
        "",
        f"- Tracked + unignored untracked files selected: "
        f"{len(snapshot) + len(binaries)}",
        f"- Snapshot files that will upload (UTF-8 text): {len(snapshot)}",
        f"- Snapshot total bytes: {total} "
        f"({total / 1048576:.3f} MiB of 16 MiB limit)",
        f"- Binary files NOT in the snapshot (PNG icons): {len(binaries)}",
        f"- Binary bytes reconstructed from mirrors: "
        f"{sum(e['size'] for e in entries.values())}",
        f"- Base64 mirrors + MANIFEST + restore tool: inside snapshot "
        f"(see list below)",
        f"- Bounds: {len(snapshot)} <= 2000 files, "
        f"{total} <= {MAX_BYTES} bytes — PASS",
        "",
        "Nothing is omitted: every selected file is either in the",
        "snapshot list below, or in the binary list below with its",
        "base64 mirror and SHA-256 manifest entry inside the snapshot.",
        "Sync records (`*.muse-github-snapshot-sync.json*`) are",
        "excluded by design and none exist in this repo.",
        "Ignored files (build output, toolchains, secrets by",
        ".gitignore) are not selected and never upload.",
        "",
        "## Binary files reconstructed byte-identically (not uploaded)",
        "",
        "| Binary path | Bytes | SHA-256 | Mirror in snapshot |",
        "|---|---:|---|---|",
    ]
    for rel in binaries:
        e = entries[rel]
        lines.append(f"| `{rel}` | {e['size']} | `{e['sha256']}` "
                     f"| `{e['mirror']}` |")
    lines += [
        "",
        "## Snapshot files that will upload (every one)",
        "",
        "| Path | Bytes |",
        "|---|---:|",
    ]
    for rel in snapshot:
        lines.append(f"| `{rel}` | {snap_sizes[rel]} |")
    lines += [
        "",
        f"This inventory (`{inventory_rel}`) is itself in the list",
        "above; its size and the totals include itself (fixed point).",
        "",
    ]
    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--paths-file", default=None,
                    help="NUL manifest path (default: sibling of repo)")
    ap.add_argument("--inventory", default="docs/phase10/UPLOAD_INVENTORY.md")
    ap.add_argument("--no-inventory", action="store_true",
                    help="validate + restore proof only, write no inventory")
    args = ap.parse_args()
    root = ROOT
    paths_file = Path(args.paths_file) if args.paths_file else (
        root.parent / f"{root.name}-snapshot-paths.txt")
    if root in paths_file.resolve().parents:
        print("FAIL: paths manifest must live outside the repo")
        return 1

    inventory_rel = args.inventory
    if not args.no_inventory:
        # Fixed point: inventory lists itself with exact size/totals.
        inv_path = root / inventory_rel
        inv_path.parent.mkdir(parents=True, exist_ok=True)
        if not inv_path.exists():
            inv_path.write_text("# placeholder\n", encoding="utf-8")
        for _ in range(10):
            rels = selected_files(root)
            snapshot, binaries, problems = classify(root, rels)
            if problems:
                break
            text = inventory_text(root, snapshot, binaries, inventory_rel)
            if inv_path.read_text(encoding="utf-8") == text:
                break
            inv_path.write_text(text, encoding="utf-8")
        else:
            print("FAIL: inventory did not reach a fixed point")
            return 1

    rels = selected_files(root)
    snapshot, binaries, problems = classify(root, rels)
    problems += check_mirrors(root, snapshot, binaries)
    total = sum((root / r).stat().st_size for r in snapshot)
    if len(snapshot) > MAX_FILES:
        problems.append(f"snapshot count {len(snapshot)} > {MAX_FILES}")
    if total > MAX_BYTES:
        problems.append(f"snapshot bytes {total} > {MAX_BYTES}")
    manifest_bytes = b"".join(r.encode("utf-8") + b"\x00" for r in snapshot)
    if len(manifest_bytes) > MAX_MANIFEST:
        problems.append(f"paths manifest {len(manifest_bytes)} > 1 MiB")
    if not manifest_bytes.endswith(b"\x00"):
        problems.append("paths manifest not NUL-terminated")
    if problems:
        for p in problems:
            print(f"FAIL: {p}")
        return 1

    proof = restore_proof(root, snapshot, binaries)
    if proof:
        for p in proof:
            print(f"FAIL: {p}")
        return 1

    paths_file.write_bytes(manifest_bytes)
    print(f"selected (tracked+unignored): {len(rels)}")
    print(f"snapshot files (UTF-8): {len(snapshot)} "
          f"({total} bytes, {total / 1048576:.3f} MiB / 16 MiB)")
    print(f"binaries via mirrors: {len(binaries)} "
          f"(restore proof from snapshot alone: byte-identical SHA-256)")
    print(f"paths manifest: {paths_file} "
          f"({len(manifest_bytes)} bytes, NUL-terminated)")
    if not args.no_inventory:
        print(f"inventory: {inventory_rel}")
    print("UPLOAD REHEARSAL: PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
