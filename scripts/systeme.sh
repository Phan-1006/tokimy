#!/usr/bin/env bash
# Une ligne toutes les 2 s :
# cpu_total cpu_inactif mem_total_ko mem_dispo_ko disque% temperature_m°C
# taille_/ utilise_/ temperature_max_m°C recu_octets envoye_octets allume_s
# (les six dernières pour le widget Système au style du HUD de Caelestia, calculées comme lui)
temp=/sys/class/thermal/thermal_zone0/temp
for h in /sys/class/hwmon/hwmon*; do
    [[ -r $h/name ]] || continue
    case "$(<"$h/name")" in coretemp|k10temp|zenpower) temp="$h/temp1_input"; break ;; esac
done
# La plus chaude des zones thermiques, sinon des capteurs hwmon (entre 10 et 120 °C)
temperature_max() {
    local f v max=0
    for f in /sys/class/thermal/thermal_zone*/temp; do
        { read -r v < "$f"; } 2>/dev/null || continue
        (( v > 10000 && v < 120000 && v > max )) && max=$v
    done
    if (( max == 0 )); then
        for f in /sys/class/hwmon/hwmon*/temp*_input; do
            { read -r v < "$f"; } 2>/dev/null || continue
            (( v > 10000 && v < 120000 && v > max )) && max=$v
        done
    fi
    echo "$max"
}
while :; do
    read -r _ u n s i w q sq st _ < /proc/stat
    read -r mt ma rx tx < <(awk '
        FILENAME == "/proc/meminfo" { if ($1 == "MemTotal:") t = $2; if ($1 == "MemAvailable:") a = $2; next }
        FNR > 2 { split($0, p, ":"); gsub(/ /, "", p[1]); if (p[1] != "lo") { split(p[2], c, " "); r += c[1]; e += c[9] } }
        END { printf "%d %d %.0f %.0f\n", t, a, r, e }' /proc/meminfo /proc/net/dev)
    { read -r; read -r disque _ _; read -r _ taille utilise; } < <(df -B1 --output=pcent,size,used "$HOME" / 2>/dev/null)
    t=$(cat "$temp" 2>/dev/null)
    read -r allume _ < /proc/uptime
    echo "$((u+n+s+i+w+q+sq+st)) $((i+w)) $mt $ma $(tr -dc 0-9 <<< "${disque:-0}") ${t:-0} ${taille:-0} ${utilise:-0} $(temperature_max) $rx $tx ${allume%.*}"
    sleep 2
done
