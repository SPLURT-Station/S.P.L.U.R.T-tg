#!/usr/bin/env python3
"""Audit genital sprite .dmi files for coverage holes (issue #109).

Reads DMI icon-state names from the PNG zTXt "Description" chunk (stdlib
only, no BYOND tooling needed) and reports, per sprite family:
  * size-sequence gaps   - e.g. sizes 0,1,3 present but 2 missing
  * greyscale/skintone pairing gaps - a state with `_s` but no plain twin
    or vice versa (only where the file uses `_s` variants at all)
  * duplicate state names inside one file

This does not draw sprites; it gives spriters an exact, regenerable
checklist of the holes the bounty asks to fill.

Usage: audit.py [repo-root] [--json]
Exit code 1 when holes are found, 0 when clean.
"""
import json
import re
import struct
import sys
import zlib
from collections import defaultdict
from pathlib import Path

DMI_GLOBS = [
    "modular_skyrat/master_files/icons/obj/genitals/*.dmi",
    "modular_skyrat/master_files/icons/mob/sprite_accessory/genitals/*.dmi",
    "modular_zzplurt/icons/mob/human/genitals/*.dmi",
    "modular_zzplurt/icons/mob/sprite_accessories/genitals/*.dmi",
    "modular_zzplurt/icons/obj/medical/organs/butt.dmi",
]
SIZE_RE = re.compile(r"^(.*?)(\d+)(.*)$")


def dmi_states(path: Path) -> list[str]:
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        return []
    desc, i = None, 8
    while i + 8 <= len(data):
        length, typ = struct.unpack(">I4s", data[i : i + 8])
        chunk = data[i + 8 : i + 8 + length]
        if typ == b"zTXt":
            key, rest = chunk.split(b"\x00", 1)
            if key == b"Description":
                desc = zlib.decompress(rest[1:]).decode("latin1")
        i += 12 + length
    if not desc:
        return []
    return [m.group(1) for m in re.finditer(r'^state = "(.*)"', desc, re.M)]


def audit_file(path: Path, root: Path) -> dict:
    states = [s for s in dmi_states(path) if s]
    findings = {"file": str(path.relative_to(root)), "states": len(states),
                "size_gaps": [], "pairing_gaps": [], "duplicates": []}
    seen = set()
    for s in states:
        if s in seen:
            findings["duplicates"].append(s)
        seen.add(s)
    # Size gaps: group by (prefix, suffix) around the FIRST number that is
    # followed by _ or end, i.e. the size slot in m_<organ>_<style>_<size>_...
    families: dict[tuple[str, str], set[int]] = defaultdict(set)
    for s in seen:
        m = re.match(r"^(.*_?)(\d+)((?:_.*)?)$", s)
        if m:
            families[(m.group(1), m.group(3))].add(int(m.group(2)))
    for (prefix, suffix), sizes in sorted(families.items()):
        if len(sizes) < 3:
            continue
        for n in range(min(sizes), max(sizes) + 1):
            if n not in sizes:
                findings["size_gaps"].append(f"{prefix}{n}{suffix}")
    # Layer asymmetry: FRONT/BEHIND/ADJ variants of one family should cover
    # the same sizes (e.g. belly BEHIND missing small sizes FRONT has).
    layers: dict[str, dict[str, set[int]]] = defaultdict(lambda: defaultdict(set))
    for s in seen:
        m = re.match(r"^(.*_?)(\d+)((?:_.*)?)$", s)
        if not m:
            continue
        for layer in ("FRONT", "BEHIND", "ADJ"):
            if f"_{layer}" in m.group(3) or m.group(3).endswith(layer):
                key = m.group(1) + "#" + m.group(3).replace(layer, "@")
                layers[key][layer].add(int(m.group(2)))
    for key, by_layer in sorted(layers.items()):
        if len(by_layer) < 2:
            continue
        union = set().union(*by_layer.values())
        for layer, sizes in sorted(by_layer.items()):
            for n in sorted(union - sizes):
                findings["size_gaps"].append(key.replace("#", str(n)).replace("@", layer) + " (layer asymmetry)")
    findings["size_gaps"] = sorted(set(findings["size_gaps"]))
    # _s pairing: only if this file uses skintone variants at all.
    if any("_s_" in s or s.endswith("_s") for s in seen):
        for s in sorted(seen):
            if "_s_" in s:
                twin = s.replace("_s_", "_", 1)
                if twin not in seen:
                    findings["pairing_gaps"].append(f"{s} has no greyscale twin {twin}")
            elif s.endswith("_s"):
                if s[:-2] not in seen:
                    findings["pairing_gaps"].append(f"{s} has no greyscale twin {s[:-2]}")
    return findings


def main(argv: list[str]) -> int:
    root = Path(argv[1]) if len(argv) > 1 and not argv[1].startswith("-") else Path.cwd()
    files = sorted({p for g in DMI_GLOBS for p in root.glob(g)})
    report = [audit_file(p, root) for p in files]
    holes = sum(len(r["size_gaps"]) + len(r["pairing_gaps"]) + len(r["duplicates"]) for r in report)
    if "--json" in argv:
        print(json.dumps({"files": report, "holes": holes}, indent=2))
    else:
        for r in report:
            print(f"{r['file']}: {r['states']} states")
            for label in ("size_gaps", "pairing_gaps", "duplicates"):
                for item in r[label]:
                    print(f"  {label}: {item}")
        print(f"\n{len(report)} files, {holes} hole(s) found")
    return 1 if holes else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
