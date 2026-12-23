#!/usr/bin/env python3
"""Le HUD de bureau de Caelestia (widgets dans modules/background), s'il est installé.

caelestia.py detecter   -> Caelestia présent, widgets du HUD trouvés, horloge à profondeur, HUD masqué ou non,
                           GIF de la météo et sa vitesse, GIF de la musique, mascottes au-dessus du lecteur,
                           dégradés de contraste, taille de l'horloge à profondeur

Rien n'est modifié ici. Pour masquer le HUD pendant que Tokimy est ouvert, la commande tokimy
passe par le mode « économie de ressources » de Caelestia (fichier d'état resource-saving),
jamais par sa configuration.
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

CONFIGS = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
ETAT = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "caelestia"
CAELESTIA = CONFIGS / "quickshell" / "caelestia"
FOND = CAELESTIA / "modules" / "background"
# Dans l'ordre d'affichage : à gauche, au centre, à droite
WIDGETS = ["DesktopWeather", "DesktopTodo", "DesktopLyrics", "DesktopNowPlaying", "DepthClock",
           "DesktopClock", "DesktopAgenda", "DesktopSystem", "GithubActivity"]


def lire_json(p):
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def tourne():
    try:
        r = subprocess.run(["qs", "list", "--all", "--json"], capture_output=True, text=True, timeout=5)
        return any(Path(i.get("config_path", "")) == CAELESTIA / "shell.qml" for i in json.loads(r.stdout or "[]"))
    except (OSError, ValueError, subprocess.TimeoutExpired):
        return False


def chemin(config, cle, defaut):
    """Un fichier de paths dans shell.json, avec la valeur par défaut de Caelestia."""
    p = config.get("paths", {}).get(cle) or defaut
    p = CAELESTIA / p[6:] if p.startswith("root:/") else Path(os.path.expanduser(p))
    return str(p) if p.is_file() else ""


def gif(config):
    """Le GIF animé que le HUD met à côté de la météo (celui de l'écran de session)."""
    return chemin(config, "sessionGif", "root:/assets/kurukuru.gif")


def mascottes():
    """Les animations qui dansent au-dessus du lecteur, si Background.qml en déclare (liste « mascots »)."""
    try:
        bloc = re.search(r"mascots\s*:\s*\[(.*?)\]", (FOND / "Background.qml").read_text(encoding="utf-8"), re.S)
    except OSError:
        return []
    fichiers = [(FOND / f).resolve() for f in re.findall(r'"([^"]+\.(?:gif|webp))"', bloc.group(1))] if bloc else []
    return [str(f) for f in fichiers if f.is_file() and CAELESTIA.resolve() in f.parents][:8]


def degrades():
    """Les bandes sombres le long des bords que Background.qml peut dessiner pour lire le HUD."""
    try:
        texte = (FOND / "Background.qml").read_text(encoding="utf-8")
    except OSError:
        return []
    motif = r"anchors\.(left|right):\s*parent\.\1\s+width:\s*(\d+)\s+gradient:.{0,300}?m3background,\s*([\d.]+)\)"
    return [{"cote": "gauche" if c == "left" else "droite", "largeur": int(l), "opacite": float(o)}
            for c, l, o in re.findall(motif, texte, re.S)][:2]


TAILLES = {"mini": 0.13, "compact": 0.19, "standard": 0.28, "large": 0.36, "huge": 0.44}


def detecter():
    if not (CAELESTIA / "shell.qml").exists():
        return {"present": False, "widgets": []}
    config = lire_json(CONFIGS / "caelestia" / "shell.json")
    fond = config.get("background", {})
    vitesse = config.get("general", {}).get("sessionGifSpeed", 0.7)
    profondeur = fond.get("depthClock", {}).get("enabled") is True
    widgets = [w for w in WIDGETS if (FOND / f"{w}.qml").exists()]
    # Une seule des deux horloges est affichée à la fois
    widgets = [w for w in widgets if w != ("DesktopClock" if profondeur else "DepthClock")]
    try:
        economie = (ETAT / "resource-saving").read_text().strip() == "true"
    except OSError:
        economie = False
    return {"present": True, "tourne": tourne(), "widgets": widgets, "profondeur": profondeur,
            "economie": economie, "fond": fond.get("enabled", True) is not False,
            "gif": gif(config), "gif_vitesse": vitesse if isinstance(vitesse, (int, float)) else 0.7,
            "gif_musique": chemin(config, "mediaGif", "root:/assets/bongocat.gif"), "mascottes": mascottes(),
            "degrades": degrades(),
            "horloge": {"echelle": TAILLES.get(fond.get("depthClock", {}).get("size"), 0.28),
                        "profondeur": fond.get("depthClock", {}).get("depthEffect", True) is not False}}


def main():
    if len(sys.argv) == 2 and sys.argv[1] == "detecter":
        print(json.dumps(detecter()))
    else:
        print(__doc__, file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
