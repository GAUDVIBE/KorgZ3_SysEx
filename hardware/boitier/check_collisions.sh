#!/bin/sh
# Rend l'intersection de chaque composant avec chaque pièce du boîtier, et des
# pièces entre elles. Une intersection non vide = une collision.
# Usage : sh hardware/boitier/check_collisions.sh
cd "$(dirname "$0")"
OS=${OPENSCAD:-openscad}
T=$(mktemp -d)
faute=0
pieces="fond facade capot plaque"
envs="carte din jack pots boutons c19 dip j5 j4 xlr mega oled"
paires="${PAIRES:-}"
if [ -z "$paires" ]; then
for e in $envs; do for p in $pieces; do paires="$paires $e/$p"; done; done
paires="$paires plaque/fond plaque/capot facade/fond capot/fond facade/capot"
fi
for pr in $paires; do
  out="$T/x.stl"; rm -f "$out"
  $OS -o "$out" -D 'piece="rien"' -D "paire=\"$pr\"" collisions.scad >"$T/log" 2>&1
  if grep -q "top level object is empty" "$T/log"; then echo "ok         $pr"
  elif [ -s "$out" ]; then
    v=$(python3 stl_volume.py "$out")
    if python3 -c "import sys; sys.exit(0 if float('$v') < 1 else 1)"; then echo "ok         $pr  (contact, $v mm3)"
    else echo "COLLISION  $pr  ($v mm3)"; faute=$((faute+1)); fi
  else echo "ERREUR     $pr"; cat "$T/log"; faute=$((faute+1)); fi
done
rm -rf "$T"
[ $faute -eq 0 ] && echo "check_collisions OK" || { echo "ECHEC : $faute collision(s)"; exit 1; }
