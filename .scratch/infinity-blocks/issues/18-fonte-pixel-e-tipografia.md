# Fonte pixel e tipografia

Type: grilling
Status: claimed
Blocked by: 07, 10, 16

## Question

Qual fonte o Infinity Blocks usa em cada tamanho, e de onde ela vem? O protótipo de [Layout da tela de jogo](10-layout-da-tela-de-jogo.md) usou uma fonte 3×5 improvisada para rótulos e valores em escala 2. É preciso decidir:
- criar a fonte no Aseprite ou usar uma fonte pixel gratuita (CC0/OFL), seguindo a preferência por fontes gratuitas;
- os tamanhos necessários: rótulos do HUD, números grandes, menus, textos longos das Opções e dos créditos, e o texto de ação efêmero;
- cobertura de caracteres: acentos do PT-BR (á â ã à é ê í ó ô õ ú ç), símbolos (×, ∞, ←→ e ícones de botão);
- como a fonte entra no Godot (BMFont/`FontFile` em pixel, sem antialiasing) e a regra de escala inteira;
- se o logo usa letras próprias ou a mesma fonte.
