# Pipeline de assets

Type: grilling
Status: claimed
Blocked by: 05, 07, 09, 11

## Question

Como a arte e o áudio saem das ferramentas e entram no projeto Godot? A partir de [Verificar Aseprite e o MCP de pixel art](05-verificar-aseprite-mcp.md), [Ambientação e direção de arte](07-ambientacao-e-direcao-de-arte.md), [Arquitetura do jogo](09-arquitetura-do-jogo.md) e [Direção sonora e seleção de músicas e SFX](11-direcao-sonora-e-selecao-de-audio.md), é preciso decidir:
- a organização de `/art` (arquivos `.aseprite`) e `/audio-src`, e onde os exportados vivem em `res://assets/`;
- exportação: spritesheets com JSON, tags de animação, script Lua em batch (como o `gerar_mockups.lua` do protótipo) e se ela roda no CI ou é commitada;
- importação no Godot: filtro *nearest*, sem mipmaps, sem compressão com perdas, presets padrão;
- áudio: conversão para OGG com pontos de loop e WAV para SFX, normalização de volume, e onde fica o projeto jsfxr;
- como o `CREDITS.md` é verificado (por exemplo, um teste que falha se um asset de terceiros não tiver linha).
