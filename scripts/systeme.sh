#!/usr/bin/env bash
# Une ligne toutes les 2 s : cpu_total cpu_inactif mem_total_ko mem_dispo_ko disque% temperature_m°C
temp=/sys/class/thermal/thermal_zone0/temp
for h in /sys/class/hwmon/hwmon*; do
    [[ -r $h/name ]] || continue
    case "$(<"$h/name")" in coretemp|k10temp|zenpower) temp="$h/temp1_input"; break ;; esac
done
while :; do
    read -r _ u n s i w q sq st _ < /proc/stat
    mem=$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{print t, a}' /proc/meminfo)
    disque=$(df --output=pcent "$HOME" | tail -1 | tr -dc 0-9)
    t=$(cat "$temp" 2>/dev/null)
    echo "$((u+n+s+i+w+q+sq+st)) $((i+w)) $mem ${disque:-0} ${t:-0}"
    sleep 2
done
