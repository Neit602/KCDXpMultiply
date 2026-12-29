#!/usr/bin/env python3
"""Pack src/ into fivefold_leveling/ (the folder you copy into the game's Mods/)."""
import pathlib
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent
SRC = ROOT / "src"
OUT = ROOT / "fivefold_leveling"

(OUT / "Data").mkdir(parents=True, exist_ok=True)
(OUT / "mod.manifest").write_bytes((SRC / "mod.manifest").read_bytes())
pak = OUT / "Data" / "fivefold_leveling.pak"
with zipfile.ZipFile(pak, "w", zipfile.ZIP_DEFLATED) as z:
    for f in sorted(SRC.rglob("*")):
        if f.is_file() and f.name != "mod.manifest":
            z.write(f, f.relative_to(SRC).as_posix())
print(f"built {pak.relative_to(ROOT)}")
