# Python 3, bibliothèque standard. Depuis la racine du dépôt.
# Facultatif : chemin de 35100178_selection.csv en premier argument
import csv, sys, re
from pathlib import Path
def lire(p):
    with open(p, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))
def ecrire(p, h, lignes):
    with open(p, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f); w.writerow(h); w.writerows(lignes)
x = lire("data/public/V07_codiac_classement_categories.csv")
x = {(int(r["annee"]), r["code_duc"]): (int(r["affaires_reelles"]), int(r["affaires_classees"])) for r in x}
assert len(x) == 132
codes = sorted({k[1] for k in x})
if len(sys.argv) > 1:
    ref = {}
    with open(sys.argv[1], encoding="utf-8-sig", newline="") as f:
        for r in csv.DictReader(f):
            if not r["GEO"].endswith("[13709]") or r["Statistics"] not in ("Actual incidents", "Total cleared"):
                continue
            m = re.search(r"\[(\d+)\]$", r["Violations"])
            if not m: continue
            k = (int(r["REF_DATE"]), m[1])
            if k not in x: continue
            j = 0 if r["Statistics"] == "Actual incidents" else 1
            assert (k,j) not in ref
            ref[k,j] = float(r["VALUE"])
    assert len(ref) == 264
    assert all(ref[k,j] == x[k][j] for k in x for j in (0,1))
panel = {int(r["annee"]): (int(r["affaires"]), int(r["classees"])) for r in lire("results/V03_panel_criminalite.csv") if r["geo_code"]=="13709"}
for a in range(2015,2026):
    assert tuple(sum(x[a,k][j] for k in codes) for j in (0,1)) == panel[a]
summary, detail = [], []
for a in (2015,2019,2021,2024):
    A, C = panel[a]; B, D = panel[2025]
    mix = intra = 0
    for k in codes:
        n0,c0 = x[a,k]; n1,c1 = x[2025,k]
        assert (n0>0 and n1>0) or (n0==n1==c0==c1==0)
        w0,w1 = n0/A,n1/B
        r0,r1 = c0/n0 if n0 else 0,c1/n1 if n1 else 0
        m = 100*(w1-w0)*(r1+r0)/2
        i = 100*(r1-r0)*(w1+w0)/2
        mix += m; intra += i
        detail.append([a,2025,k,n0,n1,c0,c1,round(m,6),round(i,6)])
    delta = 100*(D/B-C/A)
    assert abs(delta-mix-intra)<1e-9
    summary.append([a,2025,round(delta,6),round(mix,6),round(intra,6)])
out=Path("qa/V07_reproduction");out.mkdir(parents=True,exist_ok=True)
ecrire(out/"V07_decomposition_classement.csv",["debut","fin","variation_ratio_pp","composition_pp","intracategorie_pp"],summary)
ecrire(out/"V07_decomposition_classement_detail.csv",["debut","fin","code_duc","n_debut","n_fin","classees_debut","classees_fin","composition_pp","intracategorie_pp"],detail)
# Vérifier les résultats publiés, indépendamment de l'ordre des lignes.
for filename, rows, keys in [("V07_decomposition_classement.csv",summary,2),("V07_decomposition_classement_detail.csv",detail,3)]:
    expected = {tuple(str(v) for v in r[:keys]): tuple(float(v) for v in r[keys:]) for r in rows}
    with open(Path("results")/filename,encoding="utf-8",newline="") as f:
        reader=csv.reader(f);next(reader)
        actual={tuple(r[:keys]):tuple(float(v) for v in r[keys:]) for r in reader}
    assert actual.keys()==expected.keys()
    assert all(all(abs(a-b)<1e-6 for a,b in zip(actual[k],expected[k])) for k in expected)
print("V07 : totaux 11/11, décompositions 4/4, concordance des tableaux publiés.")
