# Fonte pixel e tipografia

Type: grilling
Status: resolved
Blocked by: 07, 10, 16

## Question

Qual fonte o Infinity Blocks usa em cada tamanho, e de onde ela vem? O protótipo de [Layout da tela de jogo](10-layout-da-tela-de-jogo.md) usou uma fonte 3×5 improvisada para rótulos e valores em escala 2. É preciso decidir:
- criar a fonte no Aseprite ou usar uma fonte pixel gratuita (CC0/OFL), seguindo a preferência por fontes gratuitas;
- os tamanhos necessários: rótulos do HUD, números grandes, menus, textos longos das Opções e dos créditos, e o texto de ação efêmero;
- cobertura de caracteres: acentos do PT-BR (á â ã à é ê í ó ô õ ú ç), símbolos (×, ∞, ←→ e ícones de botão);
- como a fonte entra no Godot (BMFont/`FontFile` em pixel, sem antialiasing) e a regra de escala inteira;
- se o logo usa letras próprias ou a mesma fonte.

## Answer

Decidido com o humano em 2026-12-04. Licenças conferidas nas páginas oficiais em 2026-12-04: monogram (https://datagoblin.itch.io/monogram) CC0; m5x7 CC0 no itch, crédito "appreciated"; Pixel Operator CC0; Silver CC BY 4.0, com licença paga acima de US$ 100 mil de orçamento. Nenhuma página confirma um a um os acentos do PT-BR nem × e ∞.

- **Duas fontes:**
  - **Micro** (nossa, feita no Aseprite): evolução da 3×5 do protótipo, só maiúsculas, números e símbolos, em célula 3×7 (2 linhas para acento). Usada nos rótulos e números do HUD e no texto de ação.
  - **monogram** (CC0): maiúsculas e minúsculas para menus, opções, descrições e créditos. Reserva: **Pixel Operator** (CC0).
- **Tamanhos** (escala inteira a 640×360):

| Uso | Fonte | Escala |
|---|---|---|
| Rótulos do HUD | Micro | ×1 |
| Números do HUD, texto de ação | Micro | ×2 |
| PERFECT CLEAR, "LEVEL N", contagem | Micro | ×3 |
| Menus, opções, créditos | monogram | ×1 |
| Títulos de tela | monogram | ×2 |

- **Símbolos:** ∞ e os ícones de botão (teclas, A/B/X/Y, LB/RB, ☰, ⧉) são **sprites** inseridos no texto (`[img]` num `RichTextLabel`), trocados conforme o `InputDevices`. ×, ←, → e ↑ são caracteres da Micro.
- **Teste de cobertura:** na importação, renderizar "ÁÂÃÀÉÊÍÓÔÕÚÇ áâãàéêíóôõúç ×" em cada fonte. Se faltar algo na monogram, desenhar o caractere (CC0 permite) ou trocar para a Pixel Operator. A forma de rodar o teste fica para o [Pipeline de assets](19-pipeline-de-assets.md).
- **Godot:** Micro como PNG em grade importado como *Image Font*. monogram como `FontFile` sem antialiasing, hinting ou subpixel, só no tamanho nativo ou múltiplos (verificar o nativo na importação). A escala inteira da interface vem do *stretch* do projeto.
- **Cor:** texto claro neutro da Endesga 32 com sombra escura de 1 px (baixo e direita). Rótulos do HUD em tom apagado, números em branco. Texto de ação por tipo: T-spin roxo, B2B dourado, Quadra ciano.
- **Idioma:** tudo traduzido, inclusive o HUD; layout dimensionado pelo texto mais longo.

| Item | PT-BR | EN |
|---|---|---|
| Rótulos do HUD | PONTOS · NÍVEL · LINHAS · TEMPO | SCORE · LEVEL · LINES · TIME |
| Texto de ação | DUPLA · TRIPLA · QUADRA | DOUBLE · TRIPLE · QUAD |
| Jargão, igual nos dois | T-SPIN · MINI · B2B · COMBO · PERFECT CLEAR | — |

- **Logo:** letras de "INFINITY BLOCKS" desenhadas à mão, sem fonte, com o ∞ de blocos.
