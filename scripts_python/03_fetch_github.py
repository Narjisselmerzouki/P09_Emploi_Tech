"""15 technologies, 30 dépôts chacune."""
import json, os, sys, time
from datetime import date
from pathlib import Path
import requests

racine = Path(__file__).resolve().parent.parent
dossier = racine / "raw" / (sys.argv[1] if len(sys.argv) > 1 else date.today().isoformat())
dossier.mkdir(parents=True, exist_ok=True)
cible = dossier / "github_repos.json"
if cible.exists():
    sys.exit("Fichier déjà présent.")

jeton = os.getenv("GITHUB_TOKEN", "")
env = racine / ".env"
if not jeton and env.exists():
    for ligne in env.read_text(encoding="utf-8").splitlines():
        if ligne.startswith("GITHUB_TOKEN="):
            jeton = ligne.split("=", 1)[1].strip()

langages = ["python", "java", "csharp", "javascript", "typescript"]
sujets = ["sql", "react", "angular", "nodejs", "docker", "kubernetes",
          "spark", "azure", "aws", "powerbi"]
requetes = [(t, f"language:{t}") for t in langages] + [(t, f"topic:{t}") for t in sujets]

entetes = {"Accept": "application/vnd.github+json"}
if jeton:
    entetes["Authorization"] = f"Bearer {jeton}"

resultats = []
for techno, q in requetes:
    r = requests.get("https://api.github.com/search/repositories", headers=entetes,
                     params={"q": q, "sort": "stars", "per_page": 30}, timeout=60)
    r.raise_for_status()
    resultats.append({"technologie": techno, "requete": q, "reponse": r.json()})
    print(techno, "OK")
    time.sleep(2 if jeton else 7)   # sans jeton : 10 recherches/minute

cible.write_text(json.dumps(resultats, ensure_ascii=False, indent=1), encoding="utf-8")
print("Enregistré :", cible)
