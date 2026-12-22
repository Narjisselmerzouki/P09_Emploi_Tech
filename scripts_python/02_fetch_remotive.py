"""Un seul appel Remotive par jour, réponse enregistrée telle quelle."""
import sys
from datetime import date
from pathlib import Path
import requests

dossier = Path(__file__).resolve().parent.parent / "raw" / date.today().isoformat()
dossier.mkdir(parents=True, exist_ok=True)
cible = dossier / "remotive_jobs.json"
if cible.exists():
    sys.exit("Fichier déjà présent : pas de nouvel appel aujourd'hui.")

r = requests.get("https://remotive.com/api/remote-jobs",
                 params={"category": "software-dev"}, timeout=60)
r.raise_for_status()
cible.write_bytes(r.content)
print(len(r.json()["jobs"]), "offres enregistrées dans", cible)
