#!/usr/bin/env python3
"""Widgets Quickshell déjà installés : les trouver, y ajouter les retouches de Tokimy, les retirer ou les remettre.

existants.py lister <dossier de réglages de Tokimy> [nom masqué...]
existants.py preparer|origine|retirer|remettre <dossier de réglages> <nom>
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

ICI = Path(__file__).resolve().parent
CONFIGS = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "quickshell"
DONNEES = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "tokimy"
NOM = re.compile(r"[A-Za-z0-9_][A-Za-z0-9._-]*")
RETIRE = "shell.qml.retire-par-tokimy"
MODULE = "tokimy_retouche"
MARQUE = "// ajouté par Tokimy"
FENETRE = re.compile(r"^([^\n/]*\bPanelWindow\s*\{)[ \t]*$", re.M)


class Refus(Exception):
    pass


def dossier(nom):
    if not NOM.fullmatch(nom):
        raise Refus(f"nom invalide : {nom}")
    d = CONFIGS / nom
    if not (d / "shell.qml").exists() and not (d / RETIRE).exists():
        raise Refus(f"« {nom} » n'est pas dans {CONFIGS}")
    return d


def commande(*c):
    try:
        return json.loads(subprocess.run(c, capture_output=True, text=True, timeout=5).stdout)
    except (OSError, ValueError, subprocess.TimeoutExpired):
        return None


def lister(reglages, masques):
    """Configurations dont toutes les surfaces sont sur le bureau : jamais une barre ni un lanceur."""
    niveaux = {}
    for ecran in (commande("hyprctl", "-j", "layers") or {}).values():
        for niveau, surfaces in ecran.get("levels", {}).items():
            for s in surfaces:
                niveaux.setdefault(s.get("pid"), set()).add(int(niveau))
    noms = set(masques)
    for i in commande("qs", "list", "--all", "--json") or []:
        p = Path(i["config_path"])
        if p.name == "shell.qml" and p.parent.parent == CONFIGS and niveaux.get(i["pid"], {9}) <= {0, 1}:
            noms.add(p.parent.name)
    noms |= {p.parent.name for p in CONFIGS.glob(f"*/{RETIRE}")}
    # ceux déjà vus restent dans la liste, même arrêtés ou en train de démarrer
    memoire = Path(reglages) / "existants"
    vus = set(memoire.read_text(encoding="utf-8").split()) if memoire.exists() else set()
    noms |= vus
    r = []
    for n in sorted(noms):
        try:
            d = dossier(n)
        except Refus:
            continue
        r.append({"nom": n, "retire": not (d / "shell.qml").exists(), "retouche": (d / MODULE).is_dir(),
                  "fichier": str(d / "shell.qml"), "masque": n in masques})
    trouves = {w["nom"] for w in r}
    if trouves != vus:
        memoire.parent.mkdir(parents=True, exist_ok=True)
        memoire.write_text("".join(f"{n}\n" for n in sorted(trouves)), encoding="utf-8")
    return {"ok": True, "widgets": r}


def fichiers(d):
    return [f for f in d.rglob("*.qml") if MODULE not in f.parts]


def ecrire(f, texte):
    """Remplace le contenu d'un coup, en gardant les droits du fichier."""
    f = f.resolve()
    tmp = f.with_name(f".{f.name}.tokimy-tmp")
    tmp.write_text(texte, encoding="utf-8")
    shutil.copymode(f, tmp)
    os.replace(tmp, f)


def preparer(nom):
    d = dossier(nom)
    if not (d / "shell.qml").exists():
        raise Refus(f"« {nom} » est retiré : remettez-le d'abord")
    cibles = [(f, t) for f in fichiers(d) for t in [f.read_text(encoding="utf-8")] if FENETRE.search(t) and MARQUE not in t]
    deja = any(MARQUE in f.read_text(encoding="utf-8") for f in fichiers(d))
    if not cibles and not deja:
        raise Refus(f"« {nom} » n'a pas de fenêtre que Tokimy sache modifier")
    sauvegarde = None
    if cibles and not deja:
        sauvegarde = DONNEES / "sauvegardes" / f"{nom}-{time.strftime('%Y%m%d-%H%M%S')}"
        shutil.copytree(d, sauvegarde, symlinks=True)
    module = d / MODULE
    module.mkdir(exist_ok=True)
    change = bool(cibles)
    for src in (ICI.parent / "retouche").glob("*.qml"):
        dest = module / src.name
        if not dest.exists() or dest.read_bytes() != src.read_bytes():
            shutil.copyfile(src, dest)
            change = True
    for f, t in cibles:
        t = FENETRE.sub(rf"\1\n            TokimyRetouche.Retouche {{}} {MARQUE}", t)
        t = re.sub(r"^import ", f"import qs.{MODULE} as TokimyRetouche {MARQUE}\nimport ", t, count=1, flags=re.M)
        ecrire(f, t)
    return {"ok": True, "change": change, "sauvegarde": str(sauvegarde) if sauvegarde else None}


def origine(reglages, nom):
    d = dossier(nom)
    for f in list(fichiers(d)) + [d / RETIRE]:
        if f.exists():
            t = f.read_text(encoding="utf-8")
            if MARQUE in t:
                ecrire(f, "".join(l for l in t.splitlines(True) if not l.rstrip().endswith(MARQUE)))
    if (d / MODULE).is_dir():
        shutil.rmtree(d / MODULE)
    (Path(reglages) / "retouches" / f"{nom}.json").unlink(missing_ok=True)
    return {"ok": True}


def renommer(nom, de, vers):
    d = dossier(nom)
    if not (d / de).exists():
        return {"ok": True, "change": False}
    if (d / vers).exists():
        raise Refus(f"{d / vers} existe déjà")
    (d / de).rename(d / vers)
    return {"ok": True, "change": True}


def main():
    action, reglages, *reste = sys.argv[1:]
    if action == "lister":
        return lister(reglages, reste)
    nom = reste[0]
    if action == "preparer":
        (Path(reglages) / "retouches").mkdir(parents=True, exist_ok=True)
        return preparer(nom)
    if action == "origine":
        return origine(reglages, nom)
    if action == "retirer":
        return renommer(nom, "shell.qml", RETIRE)
    if action == "remettre":
        return renommer(nom, RETIRE, "shell.qml")
    raise Refus("action inconnue")


if __name__ == "__main__":
    try:
        print(json.dumps(main()))
    except (Refus, OSError, UnicodeDecodeError) as e:
        print(json.dumps({"ok": False, "erreur": str(e)}))
        sys.exit(1)
