#!/usr/bin/env python3
"""GIF animés de 7TV (emotes à fond transparent), sans compte.

septtv.py chercher [<texte>]   -> emotes animées trouvées (les tendances si le texte est vide)
septtv.py telecharger <id>      -> enregistre l'emote en WebP animé dans ~/.local/share/tokimy/gifs

Seul le texte cherché est envoyé à 7tv.io. Le WebP garde la transparence des bords,
contrairement au GIF.
"""
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

API = "https://7tv.io/v4/gql"
DOSSIER = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "tokimy" / "gifs"
ID = re.compile(r"[0-9A-HJKMNP-TV-Z]{26}")  # identifiants ULID de 7TV
MAX_OCTETS = 8 * 1024 * 1024
CHAMPS = "id defaultName images { url mime scale width height frameCount }"


def demander(requete, variables):
    corps = json.dumps({"query": requete, "variables": variables}).encode()
    req = urllib.request.Request(API, data=corps, headers={"Content-Type": "application/json", "User-Agent": "tokimy-widgets/0.1"})
    with urllib.request.urlopen(req, timeout=15) as r:
        d = json.load(r)
    if d.get("errors") or not d.get("data"):
        raise ValueError("réponse 7TV inattendue")
    return d["data"]["emotes"]


def image(e, echelle):
    """Le WebP de cette échelle, animé si possible."""
    l = [i for i in e.get("images", []) if i.get("mime") == "image/webp" and i.get("scale") == echelle]
    l.sort(key=lambda i: i.get("frameCount", 1) > 1, reverse=True)
    return l[0] if l else None


def chercher(texte):
    tri = "TOP_ALL_TIME" if texte else "TRENDING_WEEKLY"
    r = demander("query($q: String!) { emotes { search(query: $q, page: 1, perPage: 24, "
                 f"sort: {{ sortBy: {tri}, order: DESCENDING }}, filters: {{ animated: true }}) {{ items {{ {CHAMPS} }} }} }} }}",
                 {"q": texte[:100]})
    resultats = []
    for e in r["search"]["items"]:
        anime = image(e, 2)
        if ID.fullmatch(e.get("id", "")) and anime and anime["url"].startswith("https://cdn.7tv.app/"):
            resultats.append({"id": e["id"], "nom": e.get("defaultName", "")[:60], "anime": anime["url"],
                              "largeur": anime.get("width", 64), "hauteur": anime.get("height", 64)})
    return resultats


def telecharger(ident):
    if not ID.fullmatch(ident):
        return {"erreur": "id"}
    e = demander(f"query($id: Id!) {{ emotes {{ emote(id: $id) {{ {CHAMPS} }} }} }}", {"id": ident})["emote"]
    choix = image(e or {}, 4)
    if not choix or not choix["url"].startswith("https://cdn.7tv.app/"):
        return {"erreur": "image"}
    nom = re.sub(r"[^A-Za-z0-9_-]", "", e.get("defaultName", ""))[:40] or "emote"
    req = urllib.request.Request(choix["url"], headers={"User-Agent": "tokimy-widgets/0.1"})
    with urllib.request.urlopen(req, timeout=30) as r:
        donnees = r.read(MAX_OCTETS + 1)
    if len(donnees) > MAX_OCTETS or donnees[:4] != b"RIFF" or donnees[8:12] != b"WEBP":
        return {"erreur": "image"}
    DOSSIER.mkdir(parents=True, exist_ok=True)
    chemin = DOSSIER / f"{nom}-{ident}.webp"
    tmp = chemin.with_suffix(".tmp")
    tmp.write_bytes(donnees)
    os.replace(tmp, chemin)
    return {"chemin": str(chemin), "nom": nom}


def main():
    try:
        if len(sys.argv) in (2, 3) and sys.argv[1] == "chercher":
            print(json.dumps(chercher(sys.argv[2].strip() if len(sys.argv) == 3 else "")))
        elif len(sys.argv) == 3 and sys.argv[1] == "telecharger":
            print(json.dumps(telecharger(sys.argv[2])))
        else:
            print(__doc__, file=sys.stderr)
            sys.exit(2)
    except Exception:
        print(json.dumps({"erreur": "reseau"}))


if __name__ == "__main__":
    main()
