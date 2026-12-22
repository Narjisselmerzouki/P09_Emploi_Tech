"""Conversion brute xlsx -> csv (aucun nettoyage)."""
import csv, sys
from datetime import date, datetime
from pathlib import Path
from openpyxl import load_workbook

jour = sys.argv[1] if len(sys.argv) > 1 else date.today().isoformat()
dossier = Path(__file__).resolve().parent.parent / "raw" / jour

def texte(v):
    if v is None:
        return ""
    if isinstance(v, datetime):   # vraie cellule date Excel
        return v.date().isoformat()
    return str(v)

for nom in ("offres_portail_A", "offres_salon_emploi_Fes_2025"):
    feuille = load_workbook(dossier / f"{nom}.xlsx", read_only=True, data_only=True).active
    n = 0
    with open(dossier / f"{nom}.csv", "w", encoding="utf-8", newline="") as f:
        sortie = csv.writer(f, lineterminator="\n")
        for ligne in feuille.iter_rows(values_only=True):
            sortie.writerow([texte(v) for v in ligne])
            n += 1
    print(f"{nom}.csv : {n - 1} lignes de données")
