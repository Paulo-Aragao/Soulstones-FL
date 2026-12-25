#!/bin/bash
# roda o teste visual; uso: rodar.sh pasta_das_fotos
G=/c/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe
mkdir -p "$1"; rm -f "$1"/*.png
timeout 112 $G --path . -- "--shots=$1" "${@:2}" 2>&1 | grep -vE "^Vulkan|^Godot|^$|leaked|never freed|still in use|^   at: (_free|final|~|clear|clean)" | sort | uniq -c | sort -rn | head -24
