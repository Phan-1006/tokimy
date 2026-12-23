#!/usr/bin/env python3
"""Prochains épisodes d'anime, avec AniList (gratuit, sans compte ni clé).

anime.py chercher <nom>     -> {"ok", "animes": [{"id", "titre", "detail"}]}
anime.py sorties [id...]    -> {"ok", "copie", "episodes": [{"id", "titre", "episode", "date", "fini", "image"}]}
Sans identifiant : les sorties les plus attendues des deux prochains jours.
"""
import json
import os
import sys
import time
import urllib.request
from pathlib import Path

CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "tokimy" / "anime.json"
MAX_SUIVIS, MAX_EPISODES = 30, 6
MEDIA = "id status isAdult popularity title { romaji } coverImage { medium }"


def demander(requete, **variables):
    req = urllib.request.Request("https://graphql.anilist.co", json.dumps({"query": requete, "variables": variables}).encode(),
                                 {"Content-Type": "application/json", "Accept": "application/json", "User-Agent": "tokimy-widgets"})
    with urllib.request.urlopen(req, timeout=12) as r:
        return json.loads(r.read(2 * 1024 * 1024))["data"]


def titre(m):
    return "".join(c for c in str((m.get("title") or {}).get("romaji") or "?") if c.isprintable())[:120]


def episode(m, numero, date):
    image = str((m.get("coverImage") or {}).get("medium") or "")
    return {"id": m["id"], "titre": titre(m), "episode": numero, "date": date, "fini": m.get("status") == "FINISHED",
            "image": image if image.startswith("https://s4.anilist.co/") else ""}


def chercher(nom):
    d = demander("""query ($n: String) { Page(perPage: 6) { media(search: $n, type: ANIME, isAdult: false) {
        id title { romaji } format seasonYear nextAiringEpisode { episode } } } }""", n=nom)
    return [{"id": m["id"], "titre": titre(m), "annee": m.get("seasonYear") or 0, "encours": bool(m.get("nextAiringEpisode"))}
            for m in d["Page"]["media"]]


def sorties(ids):
    if ids:
        d = demander("query ($i: [Int]) { Page(perPage: 50) { media(id_in: $i, type: ANIME) { %s nextAiringEpisode { episode airingAt } } } }" % MEDIA, i=ids)
        # sans date connue : l'anime est terminé ou pas encore programmé
        l = [episode(m, (m["nextAiringEpisode"] or {}).get("episode", 0), (m["nextAiringEpisode"] or {}).get("airingAt", 0)) for m in d["Page"]["media"]]
        return sorted(l, key=lambda e: (e["date"] == 0, e["date"], e["titre"]))
    champs = "(perPage: 50, page: %d) { airingSchedules(airingAt_greater: $a, airingAt_lesser: $b, sort: TIME) { episode airingAt media { " + MEDIA + " } } }"
    a = int(time.time())
    d = demander("query ($a: Int, $b: Int) { p1: Page" + champs % 1 + " p2: Page" + champs % 2 + " }", a=a, b=a + 2 * 86400)
    l = [s for p in ("p1", "p2") for s in d[p]["airingSchedules"] if s.get("media") and not s["media"]["isAdult"]]
    l.sort(key=lambda s: -(s["media"]["popularity"] or 0))
    return sorted((episode(s["media"], s["episode"], s["airingAt"]) for s in l[:MAX_EPISODES]), key=lambda e: e["date"])


def main():
    if sys.argv[1] == "chercher":
        return {"ok": True, "animes": chercher(sys.argv[2][:100])}
    ids = sorted({int(i) for i in sys.argv[2:]})[:MAX_SUIVIS]
    try:
        l = sorties(ids)
    except Exception:
        # hors ligne : la dernière liste, si c'est bien celle des mêmes animes
        garde = json.loads(CACHE.read_text(encoding="utf-8"))
        if garde["ids"] != ids:
            raise
        return {"ok": True, "copie": True, "episodes": garde["episodes"]}
    CACHE.parent.mkdir(parents=True, exist_ok=True)
    tmp = CACHE.with_name(f"anime.{os.getpid()}.tmp")
    tmp.write_text(json.dumps({"ids": ids, "episodes": l}), encoding="utf-8")
    os.replace(tmp, CACHE)
    return {"ok": True, "copie": False, "episodes": l}


if __name__ == "__main__":
    try:
        print(json.dumps(main()))
    except Exception as e:
        print(json.dumps({"ok": False, "erreur": str(e)}))
