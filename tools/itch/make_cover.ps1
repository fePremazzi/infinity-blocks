# Gera docs/itch/cover.png (630x500) a partir de tools/itch/cover.lua (315x250 ampliado 2x, nítido).
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$aseprite = "C:\Program Files (x86)\Steam\steamapps\common\Aseprite\Aseprite.exe"
$small = Join-Path $env:TEMP "infinity-blocks-cover.png"
$p = Start-Process -Wait -PassThru -NoNewWindow $aseprite -ArgumentList @("-b", "--script-param", "root=$($root.Replace('\', '/'))", "--script-param", "out=$small", "--script", (Join-Path $root "tools/itch/cover.lua"))
if ($p.ExitCode -ne 0) { throw "cover.lua falhou" }
$p = Start-Process -Wait -PassThru -NoNewWindow $aseprite -ArgumentList @("-b", $small, "--scale", "2", "--save-as", (Join-Path $root "docs/itch/cover.png"))
if ($p.ExitCode -ne 0) { throw "ampliação falhou" }
Remove-Item $small
Write-Host "docs/itch/cover.png"
