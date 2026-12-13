#!/bin/sh
# Draw the pictures in ../images again, and so check the examples. (The globe
# is not here: its frames come from a running app.)
# usage: render.sh [path to splash-shell]        (needs ImageMagick)
set -eu
cd "$(dirname "$0")"
shell=${1:-splash-shell}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo 'const API = 1; const FACE = "face.svg"; fn icon(c, ctx) {}' > "$tmp/nothing.rhai"
now=$(date +%s)
printf '{ "departures": [ { "line": "12", "at": %d }, { "line": "3", "at": %d }, { "line": "12", "at": %d } ] }' \
    $((now + 450)) $((now + 1050)) $((now + 1650)) > "$tmp/tram.json"

# icon NAME SCRIPT NORMAL [options]: the normal icon, then four frames
icon() {
    name=$1 script=$2 normal=$3
    shift 3
    cp "$normal" "$tmp/face.svg"
    "$shell" --preview "$tmp/nothing.rhai" "$tmp/normal.png"
    for t in 0 1 2 3; do
        "$shell" --preview "$script" "$tmp/$t.png" --time $t "$@"
    done
    convert "$tmp/normal.png" "$tmp"/[0-3].png +append +repage -resize 25% -strip "../images/$name.png"
}

# widget NAME SCRIPT SIZE [options], with the corners the shell gives it
widget() {
    name=$1 script=$2 size=$3
    shift 3
    "$shell" --preview "$script" "$tmp/w.png" --widget "$size" "$@"
    area=$(identify -format '%[fx:w-1],%[fx:h-1]' "$tmp/w.png")
    convert "$tmp/w.png" \( +clone -alpha off -fill black -colorize 100 -fill white \
        -draw "roundrectangle 0,0 $area 48,48" \) -alpha off -compose CopyOpacity -composite \
        -resize 50% -strip "../images/$name.png"
}

icon sun sun/live/main.rhai sun/com.example.Sun.svg
icon tram tram/live/main.rhai tram/com.example.Tram.svg --data "$tmp/tram.json"
icon clock scripts/clock/main.rhai scripts/clock/normal.svg
icon water scripts/water/main.rhai scripts/water/normal.svg
widget tram-widget tram/live/main.rhai medium --data "$tmp/tram.json"
widget system-widget scripts/system/main.rhai medium --system scripts/system/system.json
