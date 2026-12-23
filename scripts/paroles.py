#!/usr/bin/env python3
"""Paroles synchronisées du morceau en cours.

paroles.py <artiste> <titre> <album> <durée en s> <adresse du morceau>
-> {"ok", "source": "fichier|lrclib|", "lignes": [[millisecondes, "texte"], ...]}

Cherche dans l'ordre :
1. un fichier .lrc de l'utilisateur : « Artiste - Titre.lrc » dans ~/.local/share/tokimy/paroles,
   ou à côté du morceau s'il est sur l'ordinateur ;
2. LRCLIB (gratuit, sans compte), avec une copie gardée en cache.
"""
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

PERSO = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "tokimy" / "paroles"
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "tokimy" / "paroles"
API = "https://lrclib.net/api/"
TEMPS = re.compile(r"\[(\d+):(\d+(?:[.:]\d+)?)\]")
# ajouts des titres de vidéos : « (Official Video) », « [Lyrics] »…
BRUIT = re.compile(r"\s*[(\[][^)\]]*\b(official|officiel|lyrics?|paroles|video|vidéo|clip|audio|visualizer|hd|4k|mv|m/v|remaster(?:ed)?)\b[^)\]]*[)\]]", re.I)


def lire_lrc(texte):
    decalage = re.search(r"^\[offset:\s*([+-]?\d+)\]", texte, re.M | re.I)
    decalage = int(decalage[1]) if decalage else 0
    lignes = []
    for l in texte.splitlines()[:2000]:
        temps = TEMPS.findall(l)
        mots = re.sub(r"<\d+:\d+(?:\.\d+)?>", "", TEMPS.sub("", l)).strip()
        mots = "".join(c for c in mots if c.isprintable())[:300]
        for m, s in temps:
            lignes.append([max(0, int((int(m) * 60 + float(s.replace(":", "."))) * 1000) - decalage), mots])
    return sorted(lignes, key=lambda x: x[0])


def fichier_perso(artiste, titre, adresse):
    voulu = f"{artiste} - {titre}".casefold().replace("/", "-")
    if PERSO.is_dir():
        for f in PERSO.iterdir():
            if f.suffix.lower() == ".lrc" and f.stem.casefold() in (voulu, titre.casefold().replace("/", "-")):
                return f
    if adresse.startswith("file://"):
        f = Path(urllib.parse.unquote(urllib.parse.urlparse(adresse).path)).with_suffix(".lrc")
        if f.is_file():
            return f
    return None


def demander(chemin, **q):
    req = urllib.request.Request(API + chemin + "?" + urllib.parse.urlencode(q), headers={"User-Agent": "tokimy-widgets"})
    # LRCLIB laisse parfois une demande sans réponse alors que la suivante passe tout de suite
    for attente in (5, 5, 12):
        try:
            with urllib.request.urlopen(req, timeout=attente) as r:
                return json.loads(r.read(4 * 1024 * 1024))
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return None
            if e.code < 500:
                raise
            erreur = e
        except OSError as e:
            erreur = e
    raise erreur


def essais(artiste, titre):
    """Le morceau tel quel, puis nettoyé comme un titre de vidéo « Artiste - Titre (Official Video) »."""
    yield artiste, titre
    propre = BRUIT.sub("", titre).strip()
    a = re.sub(r"( - Topic|VEVO)$", "", artiste).strip()
    if " - " in propre:
        gauche, droite = propre.split(" - ", 1)
        yield gauche.strip(), droite.strip()
    if (a, propre) != (artiste, titre):
        yield a, propre


def lrclib(artiste, titre, album, duree):
    if artiste and album and duree:
        r = demander("get", artist_name=artiste, track_name=titre, album_name=album, duration=round(duree))
        if r and r.get("syncedLyrics"):
            return r["syncedLyrics"]
    for a, t in essais(artiste, titre):
        if not a or not t:
            continue
        l = [r for r in demander("search", artist_name=a, track_name=t) or [] if r.get("syncedLyrics")]
        if duree:  # une autre version du morceau serait décalée
            l = sorted((r for r in l if abs((r.get("duration") or 0) - duree) <= 8), key=lambda r: abs(r["duration"] - duree))
        if l:
            return l[0]["syncedLyrics"]
    return ""


def main():
    artiste, titre, album, duree, adresse = (sys.argv[1:] + [""] * 5)[:5]
    duree = float(duree or 0)
    f = fichier_perso(artiste, titre, adresse)
    if f:
        return {"ok": True, "source": "fichier", "lignes": lire_lrc(f.read_bytes()[:512 * 1024].decode("utf-8-sig", "replace"))}
    copie = CACHE / (hashlib.sha256(f"{artiste}\0{titre}\0{round(duree)}".encode()).hexdigest()[:24] + ".json")
    if copie.exists():
        lignes = json.loads(copie.read_text(encoding="utf-8"))
        # « rien trouvé » n'est gardé qu'un jour
        if lignes or time.time() - copie.stat().st_mtime < 86400:
            return {"ok": True, "source": "lrclib", "lignes": lignes}
    lignes = lire_lrc(lrclib(artiste, titre, album, duree))
    CACHE.mkdir(parents=True, exist_ok=True)
    tmp = copie.with_suffix(f".{os.getpid()}.tmp")
    tmp.write_text(json.dumps(lignes), encoding="utf-8")
    os.replace(tmp, copie)
    return {"ok": True, "source": "lrclib", "lignes": lignes}


if __name__ == "__main__":
    try:
        print(json.dumps(main()))
    except Exception as e:
        print(json.dumps({"ok": False, "erreur": str(e), "lignes": []}))
