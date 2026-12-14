#!/bin/bash
# Builds libGMLua.so (x64) next to GMLua.yy, then prints the newest system library versions it needs.
# Run it on Ubuntu 22.04 (or in a 22.04 chroot: PRE=jammy), so the library also loads on older systems.
set -e
cd "$(dirname "$0")/../source/GMLua_gml/extensions/GMLua/source"
rm -rf out
$PRE cmake --preset linux-clang-x64-release > /tmp/gmlua_cfg.log 2>&1 </dev/null || { tail -20 /tmp/gmlua_cfg.log; exit 1; }
$PRE cmake --build --preset linux-clang-x64-release -j2 > /tmp/gmlua_build.log 2>&1 </dev/null || { grep -A3 -i error /tmp/gmlua_build.log | head -40; exit 1; }
grep -i 'warning:' /tmp/gmlua_build.log | head || true
ls -la ../libGMLua.so
objdump -T ../libGMLua.so | grep -oE 'GLIBC_[0-9.]+|GLIBCXX_[0-9.]+' | sort -Vu | awk -F_ '{m[$1]=$2} END{for(k in m) print k, m[k]}'
objdump -p ../libGMLua.so | grep NEEDED
nm -D --defined-only ../libGMLua.so | grep -c lua_
