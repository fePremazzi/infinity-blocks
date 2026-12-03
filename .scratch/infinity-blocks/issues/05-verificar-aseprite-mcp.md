# Verificar Aseprite e o MCP de pixel art

Type: task
Status: resolved
Blocked by: —

## Question

O Aseprite e o MCP `aseprite` funcionam nesta máquina a ponto de criar, desenhar e exportar um sprite? Nesta sessão o servidor `plugin:pixel-plugin:aseprite` falhou ao conectar, mas o servidor `aseprite` está disponível.

O trabalho é este:
1. Confirmar onde o Aseprite está instalado e qual é a versão.
2. Criar um canvas de teste de 16×16.
3. Desenhar um bloco.
4. Exportar em PNG.

Se algo falhar, entregar ao humano um checklist exato para resolver (por exemplo `/pixel-plugin:pixel-setup`). A resposta registra o caminho do Aseprite, qual servidor MCP usar e quaisquer limitações encontradas.

## Answer

Funciona. Feito em 2026-12-03.

- **Aseprite:** versão **1.3.18.6-x64**, instalada pela Steam em `C:\Program Files (x86)\Steam\steamapps\common\Aseprite\Aseprite.exe`.
- **MCP:** o servidor que funciona é o **`aseprite`** (ferramentas `mcp__aseprite__*`), configurado em `C:\Users\felli\.config\pixel-mcp\config.json`. Ele usa os sprites temporários em `%LOCALAPPDATA%\Temp\pixel-mcp` e tem timeout de 30 s. O servidor do `pixel-plugin` não é necessário.
- **Teste:** criei um canvas RGB de 16×16, desenhei um bloco com contorno, luz e sombra (`draw_rectangle` e `draw_pixels`) e exportei em PNG. Assets: [05-teste-bloco.png](../assets/05-teste-bloco.png) e [05-teste-bloco.aseprite](../assets/05-teste-bloco.aseprite).
- **Limitação encontrada:** `save_as` falha com caminho no estilo Windows (`C:\...`), por causa de um erro de escape no JSON. O mesmo caminho com **barras normais** (`C:/src/...`) funciona. `export_sprite` aceita os dois estilos.
- **Canvas novo:** `create_canvas` sempre cria o arquivo na pasta temporária. É preciso fazer `save_as` para dentro do repositório.
