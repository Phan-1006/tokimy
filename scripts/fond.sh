#!/usr/bin/env bash
# Écrit le chemin du fond d'écran à chaque changement.
# Sources : Caelestia, awww/swww, hyprpaper.
caelestia="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/wallpaper/path.txt"
dernier=""
trouver() {
    local p="" outil
    if [[ -r $caelestia ]]; then
        read -r p < "$caelestia"
        [[ -f $p ]] && { echo "$p"; return; }
    fi
    for outil in awww swww; do
        if command -v "$outil" >/dev/null; then
            p=$("$outil" query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -1)
            [[ -f $p ]] && { echo "$p"; return; }
        fi
    done
    if command -v hyprpaper >/dev/null; then
        p=$(hyprctl hyprpaper listactive 2>/dev/null | sed -n 's/^[^/]*\(\/.*\)$/\1/p' | head -1)
        [[ -f $p ]] && echo "$p"
    fi
}
while :; do
    p=$(trouver)
    if [[ -n $p && $p != "$dernier" ]]; then
        echo "$p"
        dernier=$p
    fi
    sleep 3
done
