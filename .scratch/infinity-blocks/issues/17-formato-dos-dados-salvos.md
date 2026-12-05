# Formato dos dados salvos

Type: grilling
Status: resolved
Blocked by: 09, 13, 16

## Question

Como os dados locais do Infinity Blocks são guardados em `user://`? A partir de [Arquitetura do jogo](09-arquitetura-do-jogo.md) (autoloads `Settings` e `SaveStore`, Replays de recorde), [Controles padrão](13-controles-padrao.md) (binds remapeados) e [Fluxo de telas e menus](16-fluxo-de-telas-e-menus.md) (top 10 por modo, estatísticas, opções, flag de primeiro boot), é preciso decidir:
- os arquivos e o formato de cada um (por exemplo `ConfigFile` para opções e JSON ou binário para recordes e Replays);
- o esquema de cada registro de recorde e das estatísticas;
- como os Replays de recorde são guardados e ligados ao recorde;
- versionamento e migração do esquema, e o que acontece com Replays de uma versão de regras antiga;
- proteção contra corrupção (escrita atômica, backup) e se há alguma proteção contra edição manual.

## Answer

Decidido com o humano em 2026-12-04.

- **Pasta:** `use_custom_user_dir` ligado, então `user://` = `%APPDATA%\Infinity Blocks`.
- **Arquivos:**

| Arquivo | Formato | Conteúdo |
|---|---|---|
| `settings.cfg` | `ConfigFile` | Geral, Vídeo, Áudio, Acessibilidade, idioma, flag de primeiro boot; binds de teclado e de controle em seções próprias |
| `records.json` | JSON | top 10 de Maratona, Sprint e Ultra, mais as Estatísticas |
| `replays/<id>.ibr` | binário próprio | um Replay por recorde no top 10 |

  O `SaveStore` converte de volta para int os números lidos do JSON (o parser do Godot lê float; os valores ficam muito abaixo de 2⁵³).
- **Registro de recorde:** `id` (hex aleatório), `mode`, `score`, `level`, `start_level`, `lines`, `time_ms`, `pieces`, `quads`, `tspins`, `max_combo`, `date` (ISO 8601 UTC), `rules_version`, `game_version`, `replay`. O PPS é calculado, não guardado.

| Modo | Ordem | 1º desempate | 2º desempate |
|---|---|---|---|
| Maratona | maior pontuação | menor tempo | data mais antiga |
| Sprint | menor tempo | menos Peças | data mais antiga |
| Ultra | maior pontuação | mais linhas | data mais antiga |

- **Estatísticas:** totais da vida inteira: Partidas por modo, linhas, Peças, tempo jogado, Quadras, T-spins por tipo, perfect clears, maior combo e maior sequência de B2B. Atualizadas no fim de toda Partida, inclusive no Infinito e quando o jogador sai no meio.
- **Replay `.ibr`** (binário, little-endian):
  - cabeçalho: assinatura `IBRP`, versão do formato, `rules_version`, `game_version`, Seed, `match_config` serializado;
  - total de ticks e `state_hash` final, para verificar a reprodução;
  - Comandos gravados só nas mudanças: delta de ticks (varint) + bitmask novo (u16);
  - CRC32 no fim.
  - O Replay é apagado quando o recorde sai do top 10.
- **Versões:** `settings.cfg` e `records.json` têm `schema_version`, com migrações em sequência no carregamento. Cada `rules_version` publicada fica congelada no repositório (por exemplo `sim/rules/v1.tres`) para manter Replays antigos reproduzíveis. Recordes de regras antigas continuam no ranking.
- **Corrupção:** escrita atômica (`.tmp` e renomear) com `.bak` da versão anterior. Se falhar ao carregar: tenta o `.bak`; se falhar também, renomeia o quebrado para `.corrupt-<data>` (nunca apaga) e usa os padrões. Salva as configurações ao sair das Opções; recordes, estatísticas e Replay no fim de cada Partida.
- **Edição manual:** sem proteção na v1. Um ranking online futuro validaria reproduzindo o Replay no servidor.

**Atualização (2026-12-05, montagem do GDD):** o `.ibr` v1 não guarda Lixo recebido, porque o solo não tem Lixo. O versus cria o formato v2 com uma seção de Lixo recebido (tick em que chegou + ataque).
