# Lua extension: builds the native library (CMake preset win-x64-release), builds the demo with Igor and runs the
# autotest (GMLUA_AUTOTEST=1). Must run in the logged-in desktop session (see lua_task.ps1).
# Usage: lua_run.ps1 [-Repo C:\gmx\lua\GMLua] [-SkipNative]
param([string]$Repo = 'C:\gmx\lua\GMLua', [switch]$SkipNative)
$ErrorActionPreference = 'Continue'
$env:PATH = "C:\SDKs\tools\cmake-4.5.1-windows-x86_64\bin;C:\SDKs\tools\ninja;$env:PATH"
$proj = "$Repo\source\GMLua_gml\GMLua.yyp"
$src = "$Repo\source\GMLua_gml\extensions\GMLua\source"
$work = 'C:\gmx\lua\work'
$out = "$work\out"
New-Item -ItemType Directory -Force $work, $out | Out-Null
Get-ChildItem $out -File | Remove-Item -Force

if (-not $SkipNative) {
    Push-Location $src
    cmake --preset win-x64-release *> "$out\cmake_cfg.log"
    cmake --build --preset win-x64-release *> "$out\cmake_build.log"
    $rc = $LASTEXITCODE
    Pop-Location
    if ($rc -ne 0) { 'NATIVE BUILD FAILED'; Get-Content "$out\cmake_cfg.log" -Tail 20; Get-Content "$out\cmake_build.log" | Select-String 'error|warning' | Select-Object -First 40; exit 1 }
    'native build ok'
    Get-Content "$out\cmake_build.log" | Select-String 'warning C' | Select-Object -First 20
    Get-ChildItem "$src\..\*.dll" | ForEach-Object { "  dll: $($_.Name) $($_.Length) $($_.LastWriteTime)" }
}

$rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
$rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
$igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
$runner = Join-Path $rt 'windows\x64\Runner.exe'
$uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
"runtime: $rt"
Remove-Item -Recurse -Force "$work\cache", "$work\temp", "$work\game.zip" -ErrorAction SilentlyContinue   # stale cache = stale GML
$bin = "$work\bin"
Remove-Item -Recurse -Force $bin -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $bin | Out-Null
Push-Location (Split-Path $proj)
& $igor -j=8 "--project=$proj" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$work\cache" "--temp=$work\temp" "--of=$bin\game.win" "--tf=$work\game.zip" -r=VM -- windows PackageZip *> "$out\igor.log"
Pop-Location
if (-not (Test-Path "$work\game.zip")) {
    'COMPILE FAILED'
    Select-String -Path "$out\igor.log" -Pattern 'error|Error' | ForEach-Object { $_.Line } | Select-Object -Unique -First 40
    Get-Content "$out\igor.log" -Tail 20
    exit 1
}
'build ok'
Expand-Archive "$work\game.zip" -DestinationPath $bin -Force
Get-ChildItem $bin -Filter *.dll | ForEach-Object { "  bin: $($_.Name) $($_.Length)" }
$save = Join-Path $env:LOCALAPPDATA 'GMLua'
Get-ChildItem $save -Filter 'autotest_*' -ErrorAction SilentlyContinue | Remove-Item -Force
$env:GMLUA_AUTOTEST = '1'
$p = Start-Process -FilePath $runner -ArgumentList "-game `"$bin\data.win`" -debugoutput `"$out\runner.log`"" -WorkingDirectory $bin -PassThru
if (-not $p.WaitForExit(180000)) { $p.Kill(); 'TIMEOUT' }
"exit code: $($p.ExitCode)"
Get-ChildItem $save -Filter 'autotest_*' -ErrorAction SilentlyContinue | Copy-Item -Destination $out
"save folder: $save"
if (Test-Path "$out\autotest_log.txt") { Get-Content "$out\autotest_log.txt" } else { 'NO autotest_log.txt' }
Select-String -Path "$out\runner.log" -Pattern 'ERROR|exception|Exception|FATAL' | ForEach-Object { $_.Line } | Select-Object -First 30
