#!/usr/bin/env bash
# Plays through the window without a browser: page, picture, world, saving and closing.
# window.sh WORLD.html: what comes out has to be this file, made by the program from the same sentence.
set -euo pipefail

here=http://127.0.0.1:8917
ask() { curl -fsS --max-time 300 -H "Origin: $here" -d "$2" "$here$1"; }

rm -rf saved
./veduta --no-window --port 8917 --folder saved &
program=$!
trap 'kill $program 2>/dev/null || true' EXIT
for _ in $(seq 60); do if curl -fs -o page.txt "$here/"; then break; fi; sleep 0.5; done
cmp page.txt page.html
kill -0 $program
echo "The page is there."

for from in http://evil.example null; do
    code=$(curl -s -o answer.txt -w '%{http_code}' -H "Origin: $from" -d '{}' "$here/save")
    test "$code" = 403
done
echo "Other pages get no answer."

ask /draw '{"sentence":"a cottage in a snowy forest, oil painting","seed":7}' > answer.txt
turn=$(jq .turn answer.txt | tr -d '\r')
steps=$(jq .steps answer.txt | tr -d '\r')
for _ in $(seq "$steps"); do ask /step "{\"turn\":$turn}" > answer.txt; done
test "$(jq .done answer.txt | tr -d '\r')" = true
ask /save "{\"turn\":$turn}" > answer.txt
cmp saved/*.html "$1"
echo "The saved world is the same as from the command line."

# The page keeps one connection open. When that ends, so does the program.
curl -sN --max-time 2 "$here/here" > answer.txt || true
for _ in $(seq 20); do if ! kill -0 $program 2>/dev/null; then echo "The program ended with its window."; rm -rf saved page.txt answer.txt; exit 0; fi; sleep 1; done
echo "The program is still there."
exit 1
