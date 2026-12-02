#!/bin/bash
# Builds the per-area offline maps the app downloads once (one file per grid cell).
# Grid: 0.3 deg lon x 0.2 deg lat cells (about 20 x 22 km) over Great Britain and Northern Ireland.
# Each file covers its cell plus a margin (0.075 deg lon, 0.05 deg lat, about 5 km), so a home
# anywhere in the cell has at least 5 km of map round it. Zoom 15, or 14 when a cell would be
# over MAX_MB. Cells with no land (tiny archives) are skipped.
# App side: cell id = "<floor((lon+9)/0.3)>_<floor((lat-49.8)/0.2)>", file "<id>.pmtiles".
# Usage: build_area_maps.sh OUT_DIR [SOURCE_URL]   (resumable: existing files are kept)
# Data: OpenStreetMap contributors (ODbL), via the Protomaps daily build.
set -u
OUT=${1:?out dir}; SRC=${2:-https://build.protomaps.com/20261201.pmtiles}
MAX_MB=${MAX_MB:-45}; MIN_KB=${MIN_KB:-300}
mkdir -p "$OUT"; IDX="$OUT/index.tsv"; touch "$IDX"
size_mb(){ pmtiles extract "$SRC" /dev/null --bbox="$1" --maxzoom="$2" --dry-run 2>&1 \
  | grep -o 'archive size of [0-9.]* [kKMG]*B' | awk '{v=$4;u=$5; if(u=="kB"||u=="KB")v/=1024; if(u=="GB")v*=1024; if(u=="B")v/=1048576; print v}'; }
for i in $(seq ${I0:-0} ${I1:-35}); do for j in $(seq 0 55); do
  id="${i}_${j}"; f="$OUT/$id.pmtiles"
  # ONLY="id id ...": rebuild just these cells (a repair run).
  [ -n "${ONLY:-}" ] && ! printf ' %s ' "$ONLY" | grep -q " $id " && continue
  [ -s "$f" ] && continue; grep -q "^$id	" "$IDX" && continue
  bbox=$(python3 -c "w=-9+$i*0.3;s=49.8+$j*0.2;print(f'{w-0.075:.3f},{s-0.05:.3f},{w+0.375:.3f},{s+0.25:.3f}')")
  mb=$(size_mb "$bbox" 15); [ -z "$mb" ] && { echo "$id	error" >> "$IDX"; continue; }
  if awk "BEGIN{exit !($mb*1024 < $MIN_KB)}"; then echo "$id	skip	$mb" >> "$IDX"; continue; fi
  z=15; awk "BEGIN{exit !($mb > $MAX_MB)}" && z=14
  pmtiles extract "$SRC" "$f.part" --bbox="$bbox" --maxzoom=$z >/dev/null 2>&1 && mv "$f.part" "$f" \
    && echo "$id	ok	$z	$(du -m "$f" | cut -f1)	$bbox" >> "$IDX" || echo "$id	error" >> "$IDX"
  # In CI: upload each file as soon as it is built, then free the disk.
  if [ -n "${TAG:-}" ] && [ -s "$f" ]; then gh release upload "$TAG" "$f" --clobber && : > "$f"; fi
done; done
