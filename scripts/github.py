#!/usr/bin/env python3
"""Contributions GitHub d'un compte, sans jeton : la même page publique que le profil.

github.py contributions <utilisateur>   -> jours de l'année, total, série en cours, record (JSON)

Seul le nom d'utilisateur est envoyé à github.com. Le dernier résultat est gardé en cache
pour rester affiché sans connexion.
"""
import datetime
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

CACHE = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "tokimy" / "github"
NOM = re.compile(r"[A-Za-z0-9](?:[A-Za-z0-9]|-(?=[A-Za-z0-9])){0,38}")
CASE = re.compile(r"<td\b[^>]*\bContributionCalendar-day\b[^>]*>")
ATTR = re.compile(r'\b(data-date|data-level|id)="([^"]*)"')
BULLE = re.compile(r'<tool-tip\b[^>]*\bfor="([^"]+)"[^>]*>([^<]*)</tool-tip>')
TOTAL = re.compile(r"([\d][\d,.\s]*)\s+contributions?\s+in\s+the\s+last\s+year", re.I)


def page(utilisateur):
    req = urllib.request.Request(f"https://github.com/users/{utilisateur}/contributions",
                                 headers={"User-Agent": "tokimy-widgets/0.1"})
    with urllib.request.urlopen(req, timeout=15) as r:
        return r.read(2 * 1024 * 1024).decode("utf-8", "replace")


def analyser(html):
    nombres = {}
    for cible, texte in BULLE.findall(html):
        m = re.match(r"\s*([\d,]+)", texte)
        nombres[cible] = int(m.group(1).replace(",", "")) if m else 0
    jours = []
    for balise in CASE.findall(html):
        a = dict(ATTR.findall(balise))
        if "data-date" not in a:
            continue
        jours.append({"d": a["data-date"], "n": nombres.get(a.get("id"), 0),
                      "niveau": max(0, min(4, int(a.get("data-level") or 0)))})
    if not jours:
        raise ValueError("calendrier introuvable")
    jours.sort(key=lambda j: j["d"])
    m = TOTAL.search(re.sub(r"\s+", " ", html))
    total = int(re.sub(r"[^\d]", "", m.group(1))) if m else sum(j["n"] for j in jours)
    return jours, total


def series(jours):
    """Série en cours (aujourd'hui peut encore être vide) et plus longue série de l'année."""
    actifs = {j["d"] for j in jours if j["n"] > 0}
    record = courant = 0
    for j in jours:
        courant = courant + 1 if j["d"] in actifs else 0
        record = max(record, courant)
    jour = datetime.date.today()
    if jour.isoformat() not in actifs:
        jour -= datetime.timedelta(days=1)
    serie = 0
    while jour.isoformat() in actifs:
        serie += 1
        jour -= datetime.timedelta(days=1)
    return serie, record


def contributions(utilisateur):
    if not NOM.fullmatch(utilisateur):
        return {"erreur": "nom"}
    CACHE.mkdir(parents=True, exist_ok=True)
    copie = CACHE / f"{utilisateur.lower()}.json"
    try:
        jours, total = analyser(page(utilisateur))
    except Exception as e:
        if copie.exists():
            return json.loads(copie.read_text()) | {"cache": True}
        return {"erreur": "introuvable" if getattr(e, "code", None) == 404 else "reseau"}
    serie, record = series(jours)
    aujourdhui = next((j["n"] for j in jours if j["d"] == datetime.date.today().isoformat()), 0)
    resultat = {"utilisateur": utilisateur, "total": total, "serie": serie, "record": record,
                "aujourdhui": aujourdhui, "jours": jours[-371:], "cache": False}
    copie.write_text(json.dumps(resultat))
    return resultat


def main():
    if len(sys.argv) == 3 and sys.argv[1] == "contributions":
        print(json.dumps(contributions(sys.argv[2].strip().lstrip("@"))))
    else:
        print(__doc__, file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
