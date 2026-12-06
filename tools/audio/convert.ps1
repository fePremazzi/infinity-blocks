# Converte o áudio de terceiros de audio-src para res://assets/audio (ticket 19):
#   música: OGG Vorbis q6, 44,1 kHz estéreo, -16 LUFS  -> assets/audio/music/thirdparty/mus_<slot>.ogg
#   SFX:    WAV 16 bits, 44,1 kHz, mono, pico -1 dBTP  -> assets/audio/sfx/thirdparty/sfx_<id>.wav
# O loop da música é ligado pelo AudioDirector ao carregar. O resultado é commitado (o CI não tem ffmpeg).
# Os sons sintetizados (sfx_<id>.wav fora de thirdparty) saem de tools/audio/sfxr.py, não daqui.
# Uso: powershell -File tools/audio/convert.ps1 [-Ffmpeg caminho\ffmpeg.exe]
param([string]$Ffmpeg = "ffmpeg")
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $root

# Slot -> arquivo original. Escolha provisória do ticket 11; a final é de ouvido.
$music = [ordered]@{
    "nursery" = "audio-src/music/nursery/oga/spacelifeNo14.ogg"
    "fractal" = "audio-src/music/fractal/oga/GalacticTemple.ogg"
    "horizon" = "audio-src/music/horizon/oga/space_graveyard_4.mp3"
    "drift"   = "audio-src/music/drift/oga/ObservingTheStar.ogg"
}
# Id do som -> arquivo original da Kenney (preenchido quando os packs chegarem).
$sfx = [ordered]@{
}

function Convert-One([string[]]$arguments) {
    & $Ffmpeg -hide_banner -loglevel error -y @arguments
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg falhou: $($arguments -join ' ')" }
}

New-Item -ItemType Directory -Force "assets/audio/music/thirdparty", "assets/audio/sfx/thirdparty" | Out-Null
foreach ($slot in $music.Keys) {
    $src = $music[$slot]
    if (-not (Test-Path $src)) { Write-Host "falta $src (slot $slot)"; continue }
    Convert-One @("-i", $src, "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "44100", "-ac", "2", "-c:a", "libvorbis", "-q:a", "6", "assets/audio/music/thirdparty/mus_$slot.ogg")
    Write-Host "música $slot <- $src"
}
foreach ($id in $sfx.Keys) {
    $src = $sfx[$id]
    if (-not (Test-Path $src)) { Write-Host "falta $src (som $id)"; continue }
    Convert-One @("-i", $src, "-af", "loudnorm=I=-16:TP=-1", "-ar", "44100", "-ac", "1", "-c:a", "pcm_s16le", "assets/audio/sfx/thirdparty/sfx_$id.wav")
    Write-Host "som $id <- $src"
}
