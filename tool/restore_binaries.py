#!/usr/bin/env python3
"""Base64 text mirrors of every binary file, byte-identical restore.

Why: the GitHub connector snapshot push is UTF-8 text only
(`push_files` / `create_or_update_file` take string content; the
server base64-encodes it itself, so raw binary bytes cannot be sent
and pre-encoded base64 would be stored as literal text). The owner
requires the upload to contain everything, icons included, exactly.
So every binary file in the repo also exists as a base64 text mirror
under binary-mirrors/ plus a SHA-256 manifest; the text snapshot
carries the mirrors, and one command reconstructs the binaries
byte-identically before any build:

    python3 tool/restore_binaries.py            # restore + verify
    python3 tool/restore_binaries.py --check    # verify sync only
    python3 tool/restore_binaries.py --check --require-present
    python3 tool/restore_binaries.py --update   # refresh mirrors
        (after changing/adding a binary, e.g. regenerating icons)

--check fails when: a mirror is missing/corrupt/tampered (SHA-256),
a present binary differs from its mirror, or a binary file exists
in the repo with no manifest entry (mirror would go stale). It is
wired into tool/verify.sh so mirrors cannot silently drift.

Stdlib only. Paths in the manifest are repo-relative and validated
(no absolute paths, no "..", mirrors stay under binary-mirrors/).
"""

from __future__ import annotations

import argparse
import base64
import binascii
import hashlib
import json
import subprocess
import sys
from pathlib import Path

MIRROR_DIR = "binary-mirrors"
MANIFEST_NAME = "MANIFEST.json"
SKIP_DIRS = {".git", "build", ".dart_tool", "__pycache__", MIRROR_DIR,
             "Pods", ".gradle", "DerivedData"}


def _is_binary(path: Path) -> bool:
    try:
        data = path.read_bytes()
    except OSError:
        return False
    if b"\x00" in data:
        return True
    try:
        data.decode("utf-8")
    except UnicodeDecodeError:
        return True
    return False


def find_binary_files(root: Path) -> list[str]:
    """Repo-relative paths of binary files that belong in the upload.

    Prefers git's view (tracked + unignored untracked, so ignored
    build output and secrets-by-gitignore never enter the mirrors);
    falls back to a tree walk outside a git checkout.
    """
    rels: list[str] | None = None
    if (root / ".git").exists():
        try:
            out = subprocess.run(
                ["git", "-C", str(root), "ls-files", "-z", "--cached",
                 "--others", "--exclude-standard"],
                capture_output=True, check=True, timeout=60).stdout
            rels = [p.decode("utf-8", "surrogateescape")
                    for p in out.split(b"\x00") if p]
        except (OSError, subprocess.SubprocessError):
            rels = None
    if rels is None:
        rels = []
        for path in sorted(root.rglob("*")):
            if any(part in SKIP_DIRS for part in path.relative_to(root).parts):
                continue
            if path.is_file() and not path.is_symlink():
                rels.append(path.relative_to(root).as_posix())
    found = []
    for rel in rels:
        if rel.startswith(MIRROR_DIR + "/"):
            continue
        path = root / rel
        if path.is_file() and not path.is_symlink() and _is_binary(path):
            found.append(rel)
    return sorted(found)


def _safe_rel(rel: str) -> bool:
    parts = Path(rel).parts
    return (bool(parts) and not Path(rel).is_absolute()
            and ".." not in parts and rel == Path(rel).as_posix())


def load_manifest(root: Path) -> dict:
    path = root / MIRROR_DIR / MANIFEST_NAME
    manifest = json.loads(path.read_text(encoding="utf-8"))
    if manifest.get("version") != 1 or manifest.get("algorithm") != "sha256":
        raise ValueError(f"{path}: unsupported manifest version/algorithm")
    seen = set()
    for entry in manifest["files"]:
        rel, mirror = entry["path"], entry["mirror"]
        if not _safe_rel(rel) or rel in seen:
            raise ValueError(f"{path}: unsafe or duplicate path {rel!r}")
        if mirror != f"{MIRROR_DIR}/{rel}.b64" or not _safe_rel(mirror):
            raise ValueError(f"{path}: mirror mismatch for {rel!r}")
        seen.add(rel)
    return manifest


def _decode_mirror(root: Path, entry: dict) -> bytes:
    text = (root / entry["mirror"]).read_text(encoding="ascii")
    try:
        data = base64.b64decode("".join(text.split()), validate=True)
    except (binascii.Error, ValueError) as exc:
        raise ValueError(f"{entry['mirror']}: invalid base64 ({exc})")
    digest = hashlib.sha256(data).hexdigest()
    if len(data) != entry["size"] or digest != entry["sha256"]:
        raise ValueError(
            f"{entry['mirror']}: SHA-256/size mismatch "
            f"(manifest {entry['sha256'][:12]}…/{entry['size']}, "
            f"mirror {digest[:12]}…/{len(data)})")
    return data


def update(root: Path) -> int:
    rels = find_binary_files(root)
    entries = []
    for rel in rels:
        data = (root / rel).read_bytes()
        mirror = root / MIRROR_DIR / (rel + ".b64")
        mirror.parent.mkdir(parents=True, exist_ok=True)
        encoded = base64.encodebytes(data).decode("ascii")
        mirror.write_text(encoded, encoding="ascii")
        entries.append({
            "path": rel,
            "mirror": f"{MIRROR_DIR}/{rel}.b64",
            "size": len(data),
            "sha256": hashlib.sha256(data).hexdigest(),
        })
    # Remove stale mirrors so the mirror tree matches the manifest.
    keep = {e["mirror"] for e in entries}
    mirror_root = root / MIRROR_DIR
    if mirror_root.exists():
        for stale in sorted(mirror_root.rglob("*.b64")):
            if stale.relative_to(root).as_posix() not in keep:
                stale.unlink()
                print(f"removed stale mirror {stale.relative_to(root)}")
    manifest = {
        "version": 1,
        "algorithm": "sha256",
        "note": ("Base64 text mirrors of every binary file; restore "
                 "byte-identically with tool/restore_binaries.py. "
                 "Refresh with --update after changing a binary."),
        "files": entries,
    }
    mirror_root.mkdir(parents=True, exist_ok=True)
    (mirror_root / MANIFEST_NAME).write_text(
        json.dumps(manifest, indent=1, ensure_ascii=False) + "\n",
        encoding="utf-8")
    total = sum(e["size"] for e in entries)
    print(f"mirrored {len(entries)} binary files, {total} bytes total")
    return 0


def check(root: Path, require_present: bool = False) -> int:
    try:
        manifest = load_manifest(root)
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as exc:
        print(f"FAIL manifest: {exc}")
        return 1
    failures = missing = 0
    for entry in manifest["files"]:
        try:
            _decode_mirror(root, entry)
        except (OSError, ValueError) as exc:
            print(f"FAIL {exc}")
            failures += 1
            continue
        path = root / entry["path"]
        if not path.exists():
            missing += 1
            print(f"MISSING {entry['path']} (run tool/restore_binaries.py)")
            continue
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if digest != entry["sha256"]:
            print(f"FAIL {entry['path']}: binary differs from mirror; "
                  "run --update if the change is intended")
            failures += 1
    unmirrored = sorted(set(find_binary_files(root))
                         - {e["path"] for e in manifest["files"]})
    for rel in unmirrored:
        print(f"FAIL {rel}: binary file with no mirror; run --update")
        failures += 1
    if require_present and missing:
        failures += missing
    print(f"check: {len(manifest['files'])} mirrored, "
          f"{missing} missing, {failures} failures")
    return 1 if failures else 0


def restore(root: Path) -> int:
    try:
        manifest = load_manifest(root)
        # Validate every mirror before writing anything.
        payloads = [(entry["path"], _decode_mirror(root, entry))
                    for entry in manifest["files"]]
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as exc:
        print(f"FAIL {exc}")
        return 1
    for rel, data in payloads:
        path = root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        entry = next(e for e in manifest["files"] if e["path"] == rel)
        status = "OK " if digest == entry["sha256"] else "BAD"
        print(f"{status} restored {rel} {len(data)} bytes "
              f"sha256 {digest[:12]}…")
        if digest != entry["sha256"]:
            return 1
    print(f"restored {len(payloads)} binary files, all SHA-256 verified")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", type=Path,
                    default=Path(__file__).resolve().parent.parent,
                    help="repo root (default: parent of tool/)")
    ap.add_argument("--check", action="store_true",
                    help="verify mirrors/manifest/binaries are in sync")
    ap.add_argument("--require-present", action="store_true",
                    help="with --check, missing binaries also fail")
    ap.add_argument("--update", action="store_true",
                    help="regenerate mirrors + manifest from binaries")
    args = ap.parse_args(argv)
    root = args.root.resolve()
    if args.update:
        return update(root)
    if args.check:
        return check(root, require_present=args.require_present)
    return restore(root)


if __name__ == "__main__":
    sys.exit(main())
