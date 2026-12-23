#!/usr/bin/env python3
"""Contributions GitHub d'un compte, sans jeton : la même page publique que le profil.

github.py contributions <utilisateur>   -> jours de l'année, total, série en cours, record (JSON)
github.py activite [<utilisateur>]       -> comme le HUD de Caelestia : 16 semaines, record, dépôts,
                                            étoiles, abonnés, activité récente

Seul le nom d'utilisateur est envoyé à github.com. Le dernier résultat est gardé en cache
pour rester affiché sans connexion.

« activite » prend le compte connecté à la commande gh (gh auth login), comme le HUD.
Sans gh, il se replie sur le compte public choisi dans Réglages : même calendrier, mais
sans le détail commits / PR / issues que seule l'API connectée donne.
"""
import datetime
import json
import os
import re
import subprocess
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


REQUETE = """
query {
  viewer {
    login
    followers { totalCount }
    repositories(first: 100, ownerAffiliations: OWNER) { totalCount nodes { stargazerCount } }
    recents: repositories(first: 5, ownerAffiliations: OWNER, orderBy: {field: PUSHED_AT, direction: DESC}) { nodes { ...depot } }
    recentsPublics: repositories(first: 5, privacy: PUBLIC, ownerAffiliations: OWNER, orderBy: {field: PUSHED_AT, direction: DESC}) { nodes { ...depot } }
    pullRequests(first: 10, orderBy: {field: UPDATED_AT, direction: DESC}) { nodes { title updatedAt repository { name isPrivate } } }
    issues(first: 10, orderBy: {field: UPDATED_AT, direction: DESC}) { nodes { title updatedAt repository { name isPrivate } } }
    contributionsCollection {
      totalCommitContributions totalPullRequestContributions totalIssueContributions
      contributionCalendar { totalContributions weeks { contributionDays { date contributionCount contributionLevel } } }
    }
  }
}
fragment depot on Repository {
  name isPrivate
  defaultBranchRef { target { ... on Commit { history(first: 2) { nodes { messageHeadline committedDate } } } } }
}
"""
NIVEAUX = {"FIRST_QUARTILE": 1, "SECOND_QUARTILE": 2, "THIRD_QUARTILE": 3, "FOURTH_QUARTILE": 4}


def par_gh():
    r = subprocess.run(["gh", "api", "graphql", "-f", f"query={REQUETE}"], capture_output=True, text=True, timeout=45, check=True)
    v = json.loads(r.stdout)["data"]["viewer"]
    cc = v["contributionsCollection"]
    semaines = [[{"d": j["date"], "n": j["contributionCount"], "niveau": NIVEAUX.get(j["contributionLevel"], 0)}
                 for j in s["contributionDays"]] for s in cc["contributionCalendar"]["weeks"]]
    serie, record = series([j for s in semaines for j in s])
    def activite(depots, prives):
        l = [{"depot": d["name"], "titre": c["messageHeadline"], "date": c["committedDate"]}
             for d in depots if prives or not d["isPrivate"]
             for c in (((d.get("defaultBranchRef") or {}).get("target") or {}).get("history") or {}).get("nodes", [])]
        l += [{"depot": x["repository"]["name"], "titre": x["title"], "date": x["updatedAt"]}
              for x in v["pullRequests"]["nodes"] + v["issues"]["nodes"] if prives or not x["repository"]["isPrivate"]]
        return sorted(l, key=lambda a: a["date"], reverse=True)[:5]

    return {"source": "gh", "login": v["login"], "repos": v["repositories"]["totalCount"],
            "etoiles": sum(n["stargazerCount"] for n in v["repositories"]["nodes"]),
            "abonnes": v["followers"]["totalCount"], "total": cc["contributionCalendar"]["totalContributions"],
            "commits": cc["totalCommitContributions"], "prs": cc["totalPullRequestContributions"],
            "issues": cc["totalIssueContributions"], "serie": serie, "record": record,
            "semaines": semaines[-16:],
            # les projets privés à part : montrés seulement si l'utilisateur le demande
            "activite": activite(v["recentsPublics"]["nodes"], False), "activite_privee": activite(v["recents"]["nodes"], True)}


def api(chemin):
    req = urllib.request.Request(f"https://api.github.com/{chemin}",
                                 headers={"User-Agent": "tokimy-widgets/0.1", "Accept": "application/vnd.github+json"})
    with urllib.request.urlopen(req, timeout=15) as r:
        return json.load(r)


def par_public(utilisateur):
    jours, total = analyser(page(utilisateur))
    serie, record = series(jours)
    semaines = []
    for j in jours:  # colonnes du dimanche au samedi, comme sur GitHub
        if not semaines or datetime.date.fromisoformat(j["d"]).isoweekday() == 7:
            semaines.append([])
        semaines[-1].append(j)
    profil = api(f"users/{utilisateur}")
    depots = api(f"users/{utilisateur}/repos?per_page=100&type=owner")
    activite = []
    for e in api(f"users/{utilisateur}/events/public?per_page=30"):
        p, depot = e.get("payload") or {}, e.get("repo", {}).get("name", "").split("/")[-1]
        if e.get("type") == "PushEvent":
            titres = [c.get("message", "").split("\n")[0] for c in p.get("commits") or []]
            titre = titres[-1] if titres else "push " + (p.get("ref") or "").replace("refs/heads/", "")
        elif e.get("type") in ("PullRequestEvent", "IssuesEvent"):
            titre = (p.get("pull_request") or p.get("issue") or {}).get("title", "")
        else:
            continue
        activite.append({"depot": depot, "titre": titre, "date": e.get("created_at", "")})
    return {"source": "public", "login": profil.get("login", utilisateur), "repos": profil.get("public_repos", 0),
            "etoiles": sum(d.get("stargazers_count", 0) for d in depots if isinstance(d, dict)),
            "abonnes": profil.get("followers", 0), "total": total, "commits": None, "prs": None, "issues": None,
            "serie": serie, "record": record, "semaines": semaines[-16:], "activite": activite[:5]}


def activite(utilisateur):
    CACHE.mkdir(parents=True, exist_ok=True)
    copie = CACHE / "hud2.json"
    (CACHE / "hud.json").unlink(missing_ok=True)  # ancien format, mêlait public et privé
    try:
        r = par_gh()
    except Exception:
        if not NOM.fullmatch(utilisateur or ""):
            return json.loads(copie.read_text()) | {"cache": True} if copie.exists() else {"erreur": "compte"}
        try:
            r = par_public(utilisateur)
        except Exception:
            return json.loads(copie.read_text()) | {"cache": True} if copie.exists() else {"erreur": "reseau"}
    r["maj"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    tmp = copie.with_suffix(".tmp")
    tmp.write_text(json.dumps(r))
    os.replace(tmp, copie)
    return r


def main():
    if len(sys.argv) == 3 and sys.argv[1] == "contributions":
        print(json.dumps(contributions(sys.argv[2].strip().lstrip("@"))))
    elif len(sys.argv) in (2, 3) and sys.argv[1] == "activite":
        print(json.dumps(activite(sys.argv[2].strip().lstrip("@") if len(sys.argv) == 3 else "")))
    else:
        print(__doc__, file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
