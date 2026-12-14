#!/bin/bash
# GMLua on the Mac: builds libGMLua.dylib (preset macos-release), builds the demo with Igor (VM) and runs the autotest.
# Run over SSH; someone must be logged in at the Mac (the runner opens a window). The runner is started with `open`
# (started straight from SSH it crashes: "Nil context detected"), so the autotest is switched on with -autotest.
#     bash tools/lua_run_mac.sh [repo]   (default ~/Github/GMLua)
set -u
REPO="${1:-$HOME/Github/GMLua}"
export PATH="$HOME/tools/bin:$PATH"
SRC="$REPO/source/GMLua_gml/extensions/GMLua/source"
PROJ="$REPO/source/GMLua_gml/GMLua.yyp"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-2024.14.4.268 2>/dev/null || ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
WORK="/tmp/gmlua_mac"; BIN="$WORK/bin"; OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$BIN" "$OUT"

(cd "$SRC" && cmake --preset macos-release > "$OUT/cmake_cfg.log" 2>&1 && cmake --build --preset macos-release > "$OUT/cmake_build.log" 2>&1) \
  || { echo "NATIVE BUILD FAILED"; grep -E "error" "$OUT"/cmake_*.log | head -30; exit 1; }
echo "native build ok: $(lipo -info "$SRC/../libGMLua.dylib" | sed 's/.*are: //')"

echo "building with $(basename "$RT") (mac) ..."
(cd "$(dirname "$PROJ")" && "$IGOR" -j=8 "--project=$PROJ" --config=Default "--rp=$RT" "--uf=$UF" "--cache=$WORK/cache" "--temp=$WORK/temp" \
    "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$OUT/igor.log" 2>&1)
# Igor then signs the .app, which fails over SSH (locked keychain), but the game data is built by then
[ -f "$BIN/assets/game.ios" ] || { echo "COMPILE FAILED (log: $OUT/igor.log)"; grep -E "Error|error" "$OUT/igor.log" | head -20; tail -15 "$OUT/igor.log"; exit 1; }
echo "build ok"
cp "$BIN/assets/game.ios" "$BIN/game.ios"
DYLIB=$(find "$BIN" -name libGMLua.dylib | head -1); echo "dylib in build: ${DYLIB:-MISSING}"

SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/autotest_*
open -n -a "$RT/mac/YoYo Runner.app" --args -game "$BIN/game.ios" -autotest
sleep 3
SECS=0
while pgrep -f "game $BIN/game.ios" > /dev/null && [ $SECS -lt 240 ]; do sleep 1; SECS=$((SECS + 1)); done
if pgrep -f "game $BIN/game.ios" > /dev/null; then pkill -f "game $BIN/game.ios"; echo "TIMED OUT"; fi
cp "$SAVE"/autotest_* "$OUT"/ 2>/dev/null
if [ -f "$OUT/autotest_log.txt" ]; then cat "$OUT/autotest_log.txt"; else echo "NO autotest_log.txt (save folder: $SAVE)"; ls "$SAVE" | head; fi
echo "output: $OUT"
