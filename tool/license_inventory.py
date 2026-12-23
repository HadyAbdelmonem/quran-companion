#!/usr/bin/env python3
"""Generate the full locked-dependency licence inventory (LC-01).

Reads pubspec.lock + rust/Cargo.lock and classifies each package's
licence from the LICENSE file in the local pub cache / the
`license` field in the local cargo registry. Offline only: a
package whose licence cannot be determined locally is reported as
UNVERIFIED and the script exits non-zero, so it can never silently
pass. Output replaces the marked section in LICENSES.md.

Usage: python3 tool/license_inventory.py [--check]
  --check: fail if LICENSES.md is stale instead of rewriting it.
"""
import os
import re
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BEGIN = "<!-- BEGIN GENERATED LOCKED INVENTORY (tool/license_inventory.py) -->"
END = "<!-- END GENERATED LOCKED INVENTORY -->"

SDK_PACKAGES = {
    "flutter", "flutter_localizations", "flutter_test",
    "flutter_web_plugins", "sky_engine",
}
OWN_PACKAGES = {"rust_lib_quran_companion", "quran_core"}


def classify(text: str) -> str | None:
    t = text.lower()
    if "mozilla public license" in t:
        return "MPL-2.0"
    if "apache license" in t and "version 2.0" in t:
        return "Apache-2.0"
    if "redistribution and use in source and binary forms" in t:
        # BSD family: 3-clause adds the non-endorsement clause.
        if "neither the name" in t or "nor the names" in t:
            return "BSD-3-Clause"
        return "BSD-2-Clause"
    if "permission is hereby granted, free of charge" in t:
        return "MIT"
    if "isc license" in t or "permission to use, copy, modify" in t:
        return "ISC"
    if "zlib license" in t or "this software is provided 'as-is'" in t:
        return "Zlib"
    if "the unlicense" in t or "free and unencumbered software" in t:
        return "Unlicense"
    if "cc0" in t or "creative commons" in t:
        return "CC0-1.0"
    if "sil open font license" in t:
        return "OFL-1.1"
    if "boost software license" in t:
        return "BSL-1.0"
    return None


def pub_packages():
    import yaml

    lock = yaml.safe_load((ROOT / "pubspec.lock").read_text())
    out = []
    for name, info in sorted(lock["packages"].items()):
        out.append((name, str(info["version"]), info["dependency"]))
    return out


def pub_licence(name: str, version: str) -> str:
    if name in SDK_PACKAGES:
        return "BSD-3-Clause (Flutter SDK)"
    if name in OWN_PACKAGES:
        return "own code (D-19 undecided)"
    cache = Path.home() / ".pub-cache" / "hosted" / "pub.dev"
    pkg = cache / f"{name}-{version}"
    if not pkg.is_dir():
        return "UNVERIFIED (not in local pub cache)"
    for fname in ("LICENSE", "LICENSE.md", "LICENSE.txt", "license"):
        f = pkg / fname
        if f.is_file():
            lic = classify(f.read_text(errors="ignore"))
            if lic:
                return lic
            return "UNVERIFIED (unrecognised LICENSE text)"
    return "UNVERIFIED (no LICENSE file)"


def cargo_packages():
    lock = tomllib.loads((ROOT / "rust" / "Cargo.lock").read_text())
    return sorted((p["name"], p["version"]) for p in lock["package"])


def cargo_licence(name: str, version: str) -> str:
    if name in OWN_PACKAGES:
        return "own code (D-19 undecided)"
    roots = [
        Path(os.environ.get("CARGO_HOME", Path.home() / ".cargo")),
        Path.home() / "toolchains" / "cargo",
    ]
    for root in roots:
        for crate in (root / "registry" / "src").glob(f"*/{name}-{version}"):
            toml = crate / "Cargo.toml"
            if toml.is_file():
                m = re.search(
                    r'^license\s*=\s*"([^"]+)"',
                    toml.read_text(errors="ignore"),
                    re.M,
                )
                if m:
                    return m.group(1)
                for fname in ("LICENSE", "LICENSE-MIT", "LICENSE-APACHE"):
                    f = crate / fname
                    if f.is_file():
                        lic = classify(f.read_text(errors="ignore"))
                        if lic:
                            return lic
                return "UNVERIFIED (no license field/file)"
    return "UNVERIFIED (not in local cargo registry)"


def generate() -> tuple[str, list[str]]:
    problems = []
    lines = [
        BEGIN,
        "",
        "## جرد مقفل مولّد — Locked inventory (generated, LC-01)",
        "",
        "مولّد آليًا من `pubspec.lock` و`rust/Cargo.lock` بأداة",
        "`tool/license_inventory.py` (تصنيف من ملف LICENSE المحلي /",
        "حقل license في سجل cargo المحلي، دون شبكة). أي بند",
        "`UNVERIFIED` يفشل الأداة ولا يُشحن. التبعيات المباشرة",
        "موثقة أيضًا في الجدول أعلاه بملاحظاتها.",
        "",
        "### Dart / Flutter (`pubspec.lock`)",
        "",
        "| الحزمة | الإصدار | النوع | الترخيص |",
        "|---|---|---|---|",
    ]
    for name, version, dep in pub_packages():
        lic = pub_licence(name, version)
        if lic.startswith("UNVERIFIED"):
            problems.append(f"pub {name} {version}: {lic}")
        lines.append(f"| `{name}` | {version} | {dep} | {lic} |")
    lines += [
        "",
        "### Rust (`rust/Cargo.lock`)",
        "",
        "| الحزمة | الإصدار | الترخيص |",
        "|---|---|---|",
    ]
    for name, version in cargo_packages():
        lic = cargo_licence(name, version)
        if lic.startswith("UNVERIFIED"):
            problems.append(f"cargo {name} {version}: {lic}")
        lines.append(f"| `{name}` | {version} | {lic} |")
    lines += ["", END]
    return "\n".join(lines), problems


def main() -> int:
    section, problems = generate()
    licenses = ROOT / "LICENSES.md"
    text = licenses.read_text()
    if BEGIN in text and END in text:
        new = re.sub(
            re.escape(BEGIN) + r".*?" + re.escape(END),
            section.replace("\\", "\\\\"),
            text,
            flags=re.S,
        )
    else:
        new = text.rstrip() + "\n\n" + section + "\n"
    if "--check" in sys.argv:
        if new != text:
            print("FAIL: LICENSES.md generated inventory is stale; "
                  "run tool/license_inventory.py")
            return 1
        print("PASS: LICENSES.md generated inventory is current")
    else:
        licenses.write_text(new)
        print("LICENSES.md generated inventory updated")
    for p in problems:
        print("FAIL:", p)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
