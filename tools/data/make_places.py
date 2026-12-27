"""Writes services/price-worker/src/places.ts from the app's airport list.

Run from the repository root after airports.tsv or MetroArea changes:
  python tools/data/make_places.py
"""
import re
from pathlib import Path

target = Path("services/price-worker/src/places.ts")
airports = Path("apps/air_monitor/assets/data/airports.tsv").read_text(encoding="utf8")
areas = Path("packages/air_monitor_core/lib/src/directory/airport_directory.dart").read_text(encoding="utf8")

codes = {line.split("\t")[0] for line in airports.splitlines()}
codes = {code for code in codes if re.fullmatch("[A-Z]{3}", code)}
codes |= set(re.findall(r"MetroArea\('([A-Z]{3})'", areas))
text = "".join(sorted(codes))
lines = "\n".join(f'  "{text[i:i + 96]}",' for i in range(0, len(text), 96))

source = target.read_text(encoding="utf8")
source, count = re.subn(r"const CODES = \[\n.*?\n\]", lambda _: f"const CODES = [\n{lines}\n]", source, flags=re.S)
if count != 1:
    raise SystemExit("places.ts looks different than expected")
target.write_text(source, encoding="utf8", newline="\n")
print(len(codes), "codes")
