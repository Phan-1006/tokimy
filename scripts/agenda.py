#!/usr/bin/env python3
"""Prochains événements de vos agendas, sans compte à connecter.

agenda.py lire <jours> <source>...   -> événements des <jours> prochains jours (JSON)
agenda.py detecter                    -> sources trouvées sur l'ordinateur (khal)

Une source est :
- une adresse iCal (https://… ou webcal://…), par exemple « l'adresse secrète au format iCal »
  de Google Agenda, un lien Nextcloud, Proton ou Outlook ;
- un fichier .ics, ou un dossier de fichiers .ics ;
- « khal » : les agendas déclarés dans la configuration de khal.

Chaque agenda en ligne est gardé en cache : sans connexion, le dernier état reste affiché.
Il faut python-icalendar et python-dateutil.
"""
import datetime
import hashlib
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

CACHE = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "tokimy" / "agenda"
KHAL = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")) / "khal" / "config"
MAX_EVENEMENTS = 40
MAX_OCTETS = 8 * 1024 * 1024


def telecharger(url):
    """Contenu d'une adresse iCal, ou du cache si le réseau ne répond pas. Renvoie (texte, depuis_cache)."""
    url = re.sub(r"^webcals?://", "https://", url.strip())
    if not url.startswith(("https://", "http://")):
        raise ValueError("adresse non prise en charge")
    CACHE.mkdir(parents=True, exist_ok=True)
    copie = CACHE / (hashlib.sha256(url.encode()).hexdigest()[:24] + ".ics")
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "tokimy-widgets/0.1", "Accept": "text/calendar"})
        with urllib.request.urlopen(req, timeout=15) as r:
            donnees = r.read(MAX_OCTETS + 1)
        if len(donnees) > MAX_OCTETS:
            raise ValueError("agenda trop volumineux")
        if b"BEGIN:VCALENDAR" not in donnees[:4096]:
            raise ValueError("ce n'est pas un agenda iCal")
        copie.write_bytes(donnees)
        os.chmod(copie, 0o600)
        return donnees, False
    except Exception:
        if copie.exists():
            return copie.read_bytes(), True
        raise


def fichiers_khal():
    """Dossiers déclarés dans la configuration de khal (« path = … »)."""
    if not KHAL.exists():
        return []
    chemins = re.findall(r"^\s*path\s*=\s*(.+?)\s*$", KHAL.read_text(errors="replace"), re.M)
    return [Path(os.path.expandvars(os.path.expanduser(c.strip("\"'")))) for c in chemins]


def fichiers_ics(chemin):
    chemin = Path(os.path.expanduser(chemin))
    if chemin.is_dir():
        return sorted(chemin.rglob("*.ics"))
    return [chemin] if chemin.is_file() else []


def en_local(v, journee):
    """date ou datetime iCal -> datetime local avec fuseau."""
    if journee:
        return datetime.datetime.combine(v, datetime.time()).astimezone()
    if v.tzinfo is None:  # heure « flottante » : heure locale
        return v.astimezone()
    return v.astimezone()


def occurrences(ev, debut, fin):
    """Dates de début (locales) d'un événement entre debut et fin, répétitions comprises."""
    from dateutil.rrule import rruleset, rrulestr

    dt = ev.get("dtstart").dt
    journee = not isinstance(dt, datetime.datetime)
    if ev.get("dtend") is not None:
        duree = ev.get("dtend").dt - dt
    elif ev.get("duration") is not None:
        duree = ev.get("duration").dt
    else:
        duree = datetime.timedelta(days=1) if journee else datetime.timedelta(0)
    if journee:
        dt = datetime.datetime.combine(dt, datetime.time())
    regle = ev.get("rrule")
    if regle is None:
        departs = [dt]
    else:
        jeu = rruleset()
        jeu.rrule(rrulestr(regle.to_ical().decode(), dtstart=dt, ignoretz=journee))
        for cle, ajout in (("exdate", jeu.exdate), ("rdate", jeu.rdate)):
            valeurs = ev.get(cle)
            for groupe in (valeurs if isinstance(valeurs, list) else [valeurs] if valeurs else []):
                for d in groupe.dts:
                    x = d.dt
                    if journee and isinstance(x, datetime.datetime):
                        x = x.replace(tzinfo=None)
                    if not isinstance(x, datetime.datetime):
                        x = datetime.datetime.combine(x, datetime.time())
                    if not journee and x.tzinfo is None and dt.tzinfo is not None:
                        x = x.replace(tzinfo=dt.tzinfo)
                    ajout(x)
        # bornes dans le même genre de date que la règle (avec ou sans fuseau)
        b0 = debut - duree - datetime.timedelta(days=1)
        b1 = fin + datetime.timedelta(days=1)
        if dt.tzinfo is None:
            b0, b1 = b0.replace(tzinfo=None), b1.replace(tzinfo=None)
        departs = jeu.between(b0, b1, inc=True)
    for d in departs:
        local = en_local(d.date() if journee else d, journee)
        yield local, local + duree, journee


def lire_calendrier(donnees, nom, debut, fin):
    from icalendar import Calendar

    cal = Calendar.from_ical(donnees)
    nom_cal = str(cal.get("x-wr-calname") or nom)
    evenements = [c for c in cal.walk("VEVENT") if c.get("dtstart") is not None]
    # Occurrences modifiées (RECURRENCE-ID) : elles remplacent celle de la série
    remplacees = {}
    for ev in evenements:
        if ev.get("recurrence-id") is not None:
            rid = ev.get("recurrence-id").dt
            journee = not isinstance(rid, datetime.datetime)
            remplacees.setdefault(str(ev.get("uid")), set()).add(en_local(rid, journee).replace(second=0, microsecond=0))
    sortie = []
    for ev in evenements:
        if str(ev.get("status") or "").upper() == "CANCELLED":
            continue
        uid = str(ev.get("uid") or "")
        maitre = ev.get("recurrence-id") is None
        for d0, d1, journee in occurrences(ev, debut, fin):
            if maitre and ev.get("rrule") is not None and d0.replace(second=0, microsecond=0) in remplacees.get(uid, ()):
                continue
            if d1 <= debut or d0 >= fin or (d1 == d0 and d0 < debut):
                continue
            sortie.append({
                "titre": str(ev.get("summary") or "(sans titre)")[:200],
                "lieu": str(ev.get("location") or "")[:200],
                "debut": d0.isoformat(timespec="minutes"),
                "fin": d1.isoformat(timespec="minutes"),
                "journee": journee,
                "agenda": nom_cal[:80],
            })
    return sortie


def lire(jours, sources):
    try:
        import icalendar  # noqa: F401
        import dateutil  # noqa: F401
    except ImportError:
        return {"erreur": "dependances", "evenements": []}
    maintenant = datetime.datetime.now().astimezone()
    debut = maintenant.replace(hour=0, minute=0, second=0, microsecond=0)
    fin = debut + datetime.timedelta(days=jours)
    evenements, erreurs, cache = [], [], False
    for source in sources:
        try:
            if source == "khal":
                lots = [(f.read_bytes(), d.name) for d in fichiers_khal() for f in fichiers_ics(d)]
            elif re.match(r"^(https?|webcals?)://", source):
                donnees, depuis_cache = telecharger(source)
                cache = cache or depuis_cache
                lots = [(donnees, "Agenda")]
            else:
                lots = [(f.read_bytes(), f.parent.name) for f in fichiers_ics(source)]
                if not lots:
                    raise FileNotFoundError("aucun fichier .ics")
            for donnees, nom in lots:
                evenements += lire_calendrier(donnees, nom, debut, fin)
        except Exception as e:  # une source en panne ne cache pas les autres
            erreurs.append({"source": masquer(source), "raison": type(e).__name__})
    # ce qui est fini depuis plus tôt aujourd'hui disparaît, sauf les événements d'une journée
    evenements = [e for e in evenements if e["journee"] or datetime.datetime.fromisoformat(e["fin"]) > maintenant]
    evenements.sort(key=lambda e: (e["debut"][:10], not e["journee"], e["debut"], e["titre"]))
    vus, uniques = set(), []
    for e in evenements:  # le même événement dans deux agendas : une seule fois
        cle = (e["titre"], e["debut"], e["fin"])
        if cle not in vus:
            vus.add(cle)
            uniques.append(e)
    return {"evenements": uniques[:MAX_EVENEMENTS], "erreurs": erreurs, "cache": cache, "sources": len(sources)}


def masquer(source):
    """Une adresse iCal secrète ne s'affiche jamais en entier."""
    m = re.match(r"^(?:https?|webcals?)://([^/]+)", source)
    return f"{m.group(1)}/…" if m else source


def detecter():
    return {"khal": any(fichiers_ics(d) or Path(d).is_dir() for d in fichiers_khal())}


def main():
    try:
        if len(sys.argv) >= 3 and sys.argv[1] == "lire":
            print(json.dumps(lire(max(1, min(31, int(sys.argv[2]))), sys.argv[3:]), ensure_ascii=False))
        elif len(sys.argv) == 2 and sys.argv[1] == "detecter":
            print(json.dumps(detecter()))
        elif len(sys.argv) == 3 and sys.argv[1] == "masquer":
            print(json.dumps(masquer(sys.argv[2])))
        else:
            print(__doc__, file=sys.stderr)
            sys.exit(2)
    except Exception as e:
        print(json.dumps({"erreur": type(e).__name__, "evenements": []}))


if __name__ == "__main__":
    main()
