# Python 3, standard library. Usage: python scripts/05_securite_V04.py /path/to/35100178_selection.csv
import csv, sys, re
from pathlib import Path
src = Path(sys.argv[1])
target = Path("data/public/statcan_codiac_securite_2015_2025.csv")
with target.open(encoding="utf-8", newline="") as f:
    reference = list(csv.DictReader(f))
codes = {r["code_duc"] for r in reference}
selected = {}
metrics = {"Actual incidents": "affaires_reelles", "Rate per 100,000 population": "taux_100000"}
with src.open(encoding="utf-8-sig", newline="") as f:
    for r in csv.DictReader(f):
        if not r["GEO"].endswith("[13709]") or not 2015 <= int(r["REF_DATE"]) <= 2025:
            continue
        code = re.search(r"\[(\d+)\]$", r["Violations"])
        if not code or code[1] not in codes or r["Statistics"] not in metrics:
            continue
        key = (code[1], r["REF_DATE"], metrics[r["Statistics"]])
        assert key not in selected, key
        selected[key] = r
assert len(selected) == 374
assert len(reference) == 187
assert len({(r["code_duc"], r["annee"]) for r in reference}) == 187
def same(a,b):
    return (not a and not b) or (bool(a) and bool(b) and abs(float(a)-float(b)) < 1e-8)
for r in reference:
    for m in metrics.values():
        raw = selected[r["code_duc"], r["annee"], m]
        assert same(r[m], raw["VALUE"]), (r["code_duc"], r["annee"], m)
        if m == "affaires_reelles":
            assert r["statut_affaires"] == raw["STATUS"]
print("V04: 374 valeurs et 187 statuts vérifiés contre les extraits originaux.")
