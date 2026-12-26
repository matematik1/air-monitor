"""Build the bundled airport directory.

Sources (checked 2026-12-26):
  * OurAirports airports.csv - Public Domain - https://ourairports.com/data/
  * Wikidata (P238 IATA code, P931 place served, labels) - CC0 -
    https://www.wikidata.org/wiki/Wikidata:Licensing

Usage:
  python tools/data/build_airports.py <airports.csv> <wikidata.json> <out.tsv>

Row: iata, country, rank, city_en, city_uk, name_en (tab separated, UTF-8).
Rank 0 = large, 1 = medium, 2 = small. Ukrainian airports are kept although
they have no scheduled service at present.
"""
import csv
import json
import re
import sys
from collections import defaultdict

CYRILLIC = re.compile(r"[А-ЩЬЮЯЄІЇҐа-щьюяєіїґ]")
RUSSIAN_ONLY = re.compile(r"[ыэъёЫЭЪЁ]")
RANK = {"large_airport": 0, "medium_airport": 1, "small_airport": 2}

# Hand-checked names where Wikidata lists several served places.
UK_OVERRIDES = {
    "KBP": "Київ", "IEV": "Київ", "GML": "Київ", "LTN": "Лондон", "STN": "Лондон",
    "LGW": "Лондон", "LHR": "Лондон", "LCY": "Лондон", "SEN": "Лондон",
    "CDG": "Париж", "ORY": "Париж", "BVA": "Париж", "WAW": "Варшава", "WMI": "Варшава",
    "FCO": "Рим", "CIA": "Рим", "MXP": "Мілан", "LIN": "Мілан", "BGY": "Мілан",
    "IST": "Стамбул", "SAW": "Стамбул", "BER": "Берлін", "ARN": "Стокгольм",
    "JFK": "Нью-Йорк", "LGA": "Нью-Йорк", "EWR": "Нью-Йорк",
}

EN_OVERRIDES = {
    "Київ": "Kyiv", "Лондон": "London", "Париж": "Paris", "Рим": "Rome", "Мілан": "Milan",
    "Стамбул": "Istanbul", "Стокгольм": "Stockholm", "Нью-Йорк": "New York",
}


def clean(text):
    return re.sub(r"\s+", " ", (text or "").strip())


def main(csv_path, wd_path, out_path):
    names = defaultdict(set)
    with open(wd_path, encoding="utf-8") as f:
        for b in json.load(f)["results"]["bindings"]:
            uk = clean(b.get("cityUk", {}).get("value"))
            if uk and CYRILLIC.search(uk) and not RUSSIAN_ONLY.search(uk):
                en = clean(b.get("cityEn", {}).get("value"))
                names[b["iata"]["value"].strip().upper()].add((en, uk))

    rows, by_city = [], {}
    with open(csv_path, encoding="utf-8") as f:
        for r in csv.DictReader(f):
            iata = r["iata_code"].strip().upper()
            if not re.fullmatch(r"[A-Z]{3}", iata) or r["type"] not in RANK:
                continue
            if r["scheduled_service"] != "yes" and r["iso_country"] != "UA":
                continue
            city = clean(re.split(r"[(/,]", r["municipality"])[0]) or clean(r["name"])
            options = sorted(names.get(iata, ()))
            exact = [uk for en, uk in options if en.lower() == city.lower()]
            uk = UK_OVERRIDES.get(iata) or (exact or [u for _, u in options] or [""])[0]
            if not exact:
                # The municipality is often a suburb (Balice for Krakow); use
                # the served city's own English name when Wikidata has it.
                served = [en for en, u in options if u == uk and en]
                city = EN_OVERRIDES.get(uk) or (served or [city])[0]
            if exact:
                by_city.setdefault((r["iso_country"], city.lower()), exact[0])
            rows.append([iata, r["iso_country"], RANK[r["type"]], city, uk, clean(r["name"]), bool(exact)])

    seen = set()
    rows.sort(key=lambda x: (x[2], x[0]))
    with open(out_path, "w", encoding="utf-8", newline="\n") as out:
        for iata, cc, rank, city, uk, name, exact in rows:
            if iata in seen:
                continue
            seen.add(iata)
            uk = UK_OVERRIDES.get(iata) or by_city.get((cc, city.lower())) or uk
            out.write("\t".join([iata, cc, str(rank), city, uk, name]) + "\n")
    print(f"{len(seen)} airports, {sum(1 for r in rows if r[4])} with a Ukrainian city name")


if __name__ == "__main__":
    main(*sys.argv[1:4])
