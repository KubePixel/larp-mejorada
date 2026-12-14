# Plays bin\larp-mejorada.exe the way the package plays bin\larp.exe: a copy of the package's own
# bin\launch.ps1 with the exe and the log name changed, so its options, cache, settings and saves are
# the same. The official bin\larp.exe and bin\launch.ps1 are not touched.
#
# This file goes in the package's Larp folder (beside options.ini), the exe in its bin folder.
#   -Precompile  builds the pipelines and quits. Run it once before the first play.
#   -SeriesS     the game sees an Xbox Series S, as with series-s.cmd: for cards with little video
#                memory (under 12 GB). Without it, a Series X, as with series-x.cmd.
# The log is logs\play-mejorada.log.
param([switch]$Precompile, [switch]$SeriesS, [string]$Exe = 'larp-mejorada.exe')
$ErrorActionPreference = 'Stop'
$bin = Join-Path $PSScriptRoot 'bin'
if (-not (Test-Path "$bin\launch.ps1")) { throw "no bin\launch.ps1 beside this file: it goes in the package's Larp folder" }
if (-not (Test-Path "$bin\$Exe")) { throw "no bin\$Exe" }
$name = [IO.Path]::GetFileNameWithoutExtension($Exe) -replace '^larp-', ''
if (Get-Process larp* -ErrorAction SilentlyContinue) { throw 'The game is already running.' }

$src = Get-Content "$bin\launch.ps1" -Raw
$exeLine = "(Join-Path `$bin 'larp.exe')"
$logLine = "Join-Path `$logs 'play.log'"
# The first line after the package's own switches and before user.env / user.ps1, so yours still win.
$after = "`$logs = Join-Path `$here 'logs'"
foreach ($part in $exeLine, $logLine, $after) {
    if (-not $src.Contains($part)) { throw "bin\launch.ps1 is not the v1.3.1 one (no: $part)" }
}
# Eight recording threads: three of them take a long render phase ahead of the title's order, which
# the title's own five cannot use. Table history off: what this build was played with.
$more = @('Remove-Item env:LARP_SUBRENDER_WORKERS -ErrorAction SilentlyContinue', "`$env:LARP_TABLE_HISTORY = '0'")
if ($Precompile) { $more += "`$env:LARP_PRELOAD = '1'" }
$copy = $src.Replace($exeLine, "(Join-Path `$bin '$Exe')").Replace($logLine, "Join-Path `$logs 'play-$name.log'")
$copy = $copy.Replace($after, (($more + $after) -join "`n"))
Set-Content "$bin\launch-$name.ps1" $copy -Encoding utf8
& "$bin\launch-$name.ps1" -SeriesS:$SeriesS
exit $LASTEXITCODE
