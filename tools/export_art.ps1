# Exporta a arte: (1) roda os geradores de tools/aseprite/gen, (2) exporta cada art/**/*.aseprite
# para PNG em res://assets e (3) grava assets/art_manifest.json com o SHA-256 de cada fonte.
# O resultado é commitado: o CI não tem Aseprite, só confere o manifesto.
# Uso: powershell -File tools/export_art.ps1 [-Aseprite caminho\Aseprite.exe] [-NoGenerate]
param(
    [string]$Aseprite = $env:ASEPRITE,
    [switch]$NoGenerate
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
if (-not $Aseprite) { $Aseprite = "C:\Program Files (x86)\Steam\steamapps\common\Aseprite\Aseprite.exe" }
if (-not (Test-Path $Aseprite)) { throw "Aseprite não encontrado: defina -Aseprite ou ASEPRITE" }

# Gerador -> fonte (e parâmetros extras). Um arquivo retocado à mão sai daqui e passa a ser só
# editado no Aseprite. Saída sem extensão é uma pasta: o gerador grava vários arquivos nela.
$generators = @(
    @("tools/aseprite/gen/blocks.lua", "art/pieces/blocks.aseprite"),
    @("tools/aseprite/gen/frames.lua", "art/frames/frames.aseprite"),
    @("tools/aseprite/gen/micro.lua", "art/fonts/micro.aseprite"),
    @("tools/aseprite/gen/regions.lua", "art/regions"),
    @("tools/aseprite/gen/logo.lua", "art/logo/logo.aseprite", "kind=logo"),
    @("tools/aseprite/gen/logo.lua", "art/icons/icon.aseprite", "kind=icon"),
    @("tools/aseprite/gen/logo.lua", "art/icons/icon_16.aseprite", "kind=icon", "size=16"),
    @("tools/aseprite/gen/logo.lua", "art/icons/icon_32.aseprite", "kind=icon", "size=32"),
    @("tools/aseprite/gen/logo.lua", "art/icons/icon_48.aseprite", "kind=icon", "size=48")
)
# O ícone sai em 256x256 (desenhado em 64x64).
$scales = @{ "icons" = 4 }
# Pasta da fonte -> pasta exportada.
$targets = @{ "pieces" = "assets/sprites"; "frames" = "assets/sprites"; "ui" = "assets/sprites"; "fonts" = "assets/fonts"; "icons" = "assets/icons"; "logo" = "assets/sprites"; "regions" = "assets/regions" }

# Aseprite.exe é um programa de janela: o & do PowerShell não espera ele terminar.
function Invoke-Aseprite([string[]]$arguments) {
    $quoted = $arguments | ForEach-Object { if ($_ -match " ") { '"' + $_ + '"' } else { $_ } }
    $p = Start-Process -FilePath $Aseprite -ArgumentList $quoted -Wait -PassThru -NoNewWindow
    return $p.ExitCode
}

if (-not $NoGenerate) {
    foreach ($entry in $generators) {
        $gen = $entry[0]
        $out = Join-Path $root $entry[1]
        $dir = if ([IO.Path]::GetExtension($out)) { Split-Path $out } else { $out }
        New-Item -ItemType Directory -Force $dir | Out-Null
        $arguments = @("-b", "--script-param", "out=$out")
        foreach ($extra in ($entry | Select-Object -Skip 2)) { $arguments += @("--script-param", $extra) }
        $arguments += @("--script", (Join-Path $root $gen))
        if ((Invoke-Aseprite $arguments) -ne 0) { throw "falhou: $gen $($entry[1])" }
    }
}

$manifest = [ordered]@{}
Get-ChildItem art -Recurse -Filter *.aseprite | Where-Object { $_.FullName -notmatch "\\prototypes\\" } | Sort-Object FullName | ForEach-Object {
    $rel = (Resolve-Path -Relative $_.FullName).TrimStart(".", "\").Replace("\", "/")
    $folder = $rel.Split("/")[1]
    $dest = Join-Path $root ($targets[$folder] + "/" + $_.BaseName + ".png")
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    # Regiões: uma PNG por camada (<id>_far, <id>_mid, <id>_near) para o parallax.
    $arguments = if ($folder -eq "regions") {
        @("-b", "--split-layers", $_.FullName, "--save-as", ($targets[$folder] + "/" + $_.BaseName + "_{layer}.png"))
    } elseif ($_.BaseName -match "^icon_\d+$") {
        # tamanhos pequenos do .ico: no próprio tamanho
        @("-b", $_.FullName, "--save-as", $dest)
    } elseif ($scales.ContainsKey($folder)) {
        @("-b", $_.FullName, "--scale", "$($scales[$folder])", "--save-as", $dest)
    } else { @("-b", $_.FullName, "--save-as", $dest) }
    if ((Invoke-Aseprite $arguments) -ne 0) { throw "falhou: $rel" }
    $manifest[$rel] = (Get-FileHash -Algorithm SHA256 $_.FullName).Hash.ToLower()
    Write-Host "exportado $rel -> $dest"
}
# Ícone do .exe (16, 32, 48 e 256 px) a partir das PNGs do ícone.
& python -I (Join-Path $root "tools/make_ico.py")
if ($LASTEXITCODE -ne 0) { throw "falhou: make_ico.py" }
$json = ($manifest | ConvertTo-Json) -replace "`r`n", "`n"
[IO.File]::WriteAllText((Join-Path $root "assets/art_manifest.json"), $json + "`n", (New-Object Text.UTF8Encoding $false))
Write-Host "manifesto: $($manifest.Count) arquivos"
