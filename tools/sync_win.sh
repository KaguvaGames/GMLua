#!/bin/bash
# Copies the repo (without build outputs) to the Windows PC (C:\gmx\lua\GMLua) and runs the build + autotest there.
# Usage: tools/sync_win.sh [-SkipNative]
set -e
cd "$(dirname "$0")/../.."
tar cf /tmp/luavm_sync.tar --exclude=out --exclude='*.dylib' --exclude='*.so' GMLua
scp -q /tmp/luavm_sync.tar windowspc:C:/gmx/lua/luavm.tar
ssh windowspc 'cd C:\gmx\lua && tar xf luavm.tar' 2>/dev/null
ssh windowspc "powershell -NoProfile -ExecutionPolicy Bypass -File C:\gmx\lua\GMLua\tools\lua_task.ps1 $1" 2>/dev/null \
  | grep -v '^\*\*\*\*\|^Windows PowerShell\|^Start time\|^Username\|^RunAs\|^Configuration\|^Machine\|^Host Application\|^Process ID\|^PS\|^BuildVersion\|^CLRVersion\|^WSManStack\|^SerializationVersion\|^Transcript\|^End time'
