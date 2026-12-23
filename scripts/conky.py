#!/usr/bin/env python3
"""Cherche les configurations conky de l'utilisateur, plus les exemples de Tokimy. Écrit une liste JSON."""
import json
import os
import re
import shutil
from pathlib import Path

MAISON = Path.home()
CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or MAISON / ".config")
EXEMPLES = Path(__file__).resolve().parent.parent / "exemples" / "conky"
SIGNE = re.compile(r"^\s*conky\.text\s*=|^TEXT\s*$", re.M)


def est_conky(f):
    try:
        return f.is_file() and f.stat().st_size < 512 * 1024 and SIGNE.search(f.read_text(encoding="utf-8", errors="replace"))
    except OSError:
        return False


trouves = []
for f in [MAISON / ".conkyrc", *sorted(MAISON.glob(".conkyrc*"))]:
    trouves.append(f)
for base in (CONFIG / "conky", MAISON / ".conky", EXEMPLES):
    for motif in ("*", "*/*", "*/*/*"):
        trouves += sorted(base.glob(motif))
vus, liste = set(), []
for f in trouves:
    if f not in vus and len(liste) < 60 and est_conky(f):
        liste.append({"nom": f.stem if EXEMPLES not in f.parents else f"{f.stem} (exemple)", "fichier": str(f)})
    vus.add(f)
print(json.dumps({"ok": True, "installe": shutil.which("conky") is not None, "fichiers": liste}))
