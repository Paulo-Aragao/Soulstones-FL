#!/bin/bash
# simula em 8 processos e soma; uso: sim.sh partidas_por_processo [vida] [turno_da_furia]
G=/c/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe; T=$(mktemp -d)
for k in 1 2 3 4 5 6 7 8; do timeout 110 $G --headless --path . -s tools/testes.gd -- "$@" > $T/$k 2>&1 & done; wait
cat $T/* | grep -E "FALHOU|ERROR|testes de|partidas|at:" | sort | uniq -c | head -20
cat $T/* | awk '/^  [a-z]+ [0-9]+%/{s[$1]+=$2;n[$1]++} /^nivel/{k=$1" "$2" x "$5;s[k]+=$NF;n[k]++} END{for(k in s)printf "%s %.0f%% | ",k,s[k]/n[k];print ""}'
