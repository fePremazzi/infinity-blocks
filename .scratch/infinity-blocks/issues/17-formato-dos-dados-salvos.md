# Formato dos dados salvos

Type: grilling
Status: claimed
Blocked by: 09, 13, 16

## Question

Como os dados locais do Infinity Blocks são guardados em `user://`? A partir de [Arquitetura do jogo](09-arquitetura-do-jogo.md) (autoloads `Settings` e `SaveStore`, Replays de recorde), [Controles padrão](13-controles-padrao.md) (binds remapeados) e [Fluxo de telas e menus](16-fluxo-de-telas-e-menus.md) (top 10 por modo, estatísticas, opções, flag de primeiro boot), é preciso decidir:
- os arquivos e o formato de cada um (por exemplo `ConfigFile` para opções e JSON ou binário para recordes e Replays);
- o esquema de cada registro de recorde e das estatísticas;
- como os Replays de recorde são guardados e ligados ao recorde;
- versionamento e migração do esquema, e o que acontece com Replays de uma versão de regras antiga;
- proteção contra corrupção (escrita atômica, backup) e se há alguma proteção contra edição manual.
