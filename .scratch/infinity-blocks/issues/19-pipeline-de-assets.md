# Pipeline de assets

Type: grilling
Status: resolved
Blocked by: 05, 07, 09, 11

## Question

Como a arte e o áudio saem das ferramentas e entram no projeto Godot? A partir de [Verificar Aseprite e o MCP de pixel art](05-verificar-aseprite-mcp.md), [Ambientação e direção de arte](07-ambientacao-e-direcao-de-arte.md), [Arquitetura do jogo](09-arquitetura-do-jogo.md) e [Direção sonora e seleção de músicas e SFX](11-direcao-sonora-e-selecao-de-audio.md), é preciso decidir:
- a organização de `/art` (arquivos `.aseprite`) e `/audio-src`, e onde os exportados vivem em `res://assets/`;
- exportação: spritesheets com JSON, tags de animação, script Lua em batch (como o `gerar_mockups.lua` do protótipo) e se ela roda no CI ou é commitada;
- importação no Godot: filtro *nearest*, sem mipmaps, sem compressão com perdas, presets padrão;
- áudio: conversão para OGG com pontos de loop e WAV para SFX, normalização de volume, e onde fica o projeto jsfxr;
- como o `CREDITS.md` é verificado (por exemplo, um teste que falha se um asset de terceiros não tiver linha).

## Answer

Decidido com o humano em 2026-12-04.

- **Raiz:** `project.godot` na raiz do repositório; `/art`, `/audio-src` e `/tools` têm `.gdignore`.
- **Pastas:**
```
/art/{pieces,ui,frames,regions/<id>,fonts,logo,icons,prototypes}/*.aseprite
/art/palette/infinity-blocks.gpl        ← Endesga 32 com os ajustes do T e do J
/audio-src/music/<slot>/                ← original + licença + PDF da página (+ projeto LMMS)
/audio-src/sfx/{kenney,jsfxr}/          ← jsfxr: parâmetros .json + .wav gerado
/tools/{aseprite,audio,godot}/          ← scripts de exportação e conversão
res://assets/{sprites,regions,fonts,icons,audio/music,audio/sfx}/
```
  Nomes em `snake_case` com prefixo de tipo (`sfx_clear_quad.wav`, `mus_region_supernova.ogg`). Ids das Regiões em inglês no código: `nursery`, `rings`, `fractal`, `supernova`, `horizon`, `drift`; nomes visíveis traduzidos.
- **Exportação do Aseprite:** `tools/aseprite/export_all.lua` em batch, chamado por `tools/export_art.ps1`; gera PNG + JSON por arquivo a partir das tags. **O resultado é commitado** (o CI não tem Aseprite). O script grava `assets/art_manifest.json` com o SHA-256 de cada `.aseprite`; um teste no CI falha se um fonte mudou sem reexportar.
- **SpriteFrames:** `tools/godot/build_spriteframes.gd` (rodado com `godot --headless`) converte cada JSON em `SpriteFrames` `.tres`, também commitado. Sem o plugin Aseprite Wizard (exigiria Aseprite no CI).
- **Projeto Godot:** filtro de textura padrão Nearest, sem mipmaps, compressão Lossless; `stretch mode = viewport`, `aspect = keep`, `scale mode = integer`; snap 2D de transformações e vértices ao pixel.
- **Áudio:** `tools/audio/convert.ps1` com ffmpeg.
  - Música: OGG Vorbis q6, 44,1 kHz estéreo, −16 LUFS; início do loop em `audio-src/music/loops.json`, aplicado no `.import` (`loop`, `loop_offset`).
  - SFX: WAV 16-bit, 44,1 kHz, mono, pico −1 dBTP.
  - Parâmetros do jsfxr salvos em JSON para regerar e reafinar.
- **Créditos verificados:** assets de terceiros só em subpastas `thirdparty/`; um teste gdUnit4 falha se um arquivo de `thirdparty/` não está na coluna de caminho do `CREDITS.md`. Licença e PDF da página de cada asset ficam em `/audio-src` (ou `/art` para fontes).
- **Cobertura das fontes:** teste gdUnit4 com `has_char` para "ÁÂÃÀÉÊÍÓÔÕÚÇáâãàéêíóôõúç×←→↑"; na Micro, só maiúsculas e símbolos.
- **Arquivos grandes:** Git LFS só para áudio de `/audio-src` (`*.wav`, `*.flac`, `*.aiff`); o resto no git normal. O CI faz checkout sem LFS.
