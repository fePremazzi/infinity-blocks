# Converte o áudio de terceiros de audio-src para res://assets/audio (ticket 19):
#   música: OGG Vorbis q6, 44,1 kHz estéreo, -16 LUFS  -> assets/audio/music/thirdparty/mus_<slot>.ogg
#   SFX:    WAV 16 bits, 44,1 kHz, mono, pico -1 dBFS  -> assets/audio/sfx/thirdparty/sfx_<id>.wav
# O loop da música é ligado pelo AudioDirector ao carregar. O resultado é commitado (o CI não tem ffmpeg).
# Os sons sintetizados (sfx_<id>.wav fora de thirdparty) saem de tools/audio/sfxr.py, não daqui.
# Uso: powershell -File tools/audio/convert.ps1 [-Ffmpeg caminho\ffmpeg.exe]
param([string]$Ffmpeg = "ffmpeg")
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $root

# Slot -> arquivo original. Escolha provisória do ticket 11; a final é de ouvido.
$music = [ordered]@{
    "menu"      = "audio-src/music/oragus/Infinite_Space_LOOP.wav"
    "nursery"   = "audio-src/music/oragus/Deep_Space_Travel_LOOP.wav"
    "rings"     = "audio-src/music/oragus/Mission_in_Space_LOOP.wav"
    "fractal"   = "audio-src/music/fractal/oga/GalacticTemple.ogg"
    "supernova" = "audio-src/music/abstraction/Week 6 - Never Miss FIRE.ogg"
    "horizon"   = "audio-src/music/horizon/oga/space_graveyard_4.mp3"
    "drift"     = "audio-src/music/drift/oga/ObservingTheStar.ogg"
}
# Id do som -> arquivo original da Kenney.
$ui = "audio-src/sfx/kenney/interface-sounds/Audio"
$hit = "audio-src/sfx/kenney/impact-sounds/Audio"
$jingle = "audio-src/sfx/kenney/music-jingles/Audio/8-Bit jingles"
$sfx = [ordered]@{
    "move"             = "$ui/tick_001.ogg"
    "rotate"           = "$ui/click_003.ogg"
    "hold"             = "$ui/switch_002.ogg"
    "lock"             = "$hit/impactPlate_light_000.ogg"
    "hard_drop"        = "$hit/impactPlate_heavy_000.ogg"
    "menu_move"        = "$ui/select_001.ogg"
    "menu_confirm"     = "$ui/confirmation_002.ogg"
    "menu_back"        = "$ui/back_001.ogg"
    "menu_error"       = "$ui/error_004.ogg"
    "jingle_game_over" = "$jingle/jingles_NES06.ogg"
    "jingle_victory"   = "$jingle/jingles_NES00.ogg"
    "jingle_record"    = "$jingle/jingles_NES13.ogg"
}

function Convert-One([string[]]$arguments) {
    & $Ffmpeg -hide_banner -loglevel error -y @arguments
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg falhou: $($arguments -join ' ')" }
}

# Pico em dBFS (o volumedetect escreve no stderr, que no PowerShell 5.1 vira erro com "Stop").
function Get-Peak([string]$src) {
    $ErrorActionPreference = "Continue"
    $log = & $Ffmpeg -hide_banner -i $src -af volumedetect -f null - 2>&1 | Out-String
    if ($log -notmatch "max_volume: (-?[0-9.]+)") { throw "sem pico: $src" }
    return [double]::Parse($Matches[1], [cultureinfo]::InvariantCulture)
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
    # Som curto demais para o loudnorm: normaliza pelo pico (-1 dBFS), como os sintetizados.
    $peak = Get-Peak $src
    $gain = [string]::Format([cultureinfo]::InvariantCulture, "{0:0.0}dB", -1.0 - $peak)
    Convert-One @("-i", $src, "-af", "volume=$gain", "-ar", "44100", "-ac", "1", "-c:a", "pcm_s16le", "assets/audio/sfx/thirdparty/sfx_$id.wav")
    Write-Host "som $id <- $src"
}
