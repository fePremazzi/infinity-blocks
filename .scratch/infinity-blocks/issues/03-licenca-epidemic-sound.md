# Licença do Epidemic Sound para jogo distribuído e capacidades do MCP

Type: research
Status: resolved
Blocked by: —
Research branch: `research/licenca-epidemic-sound` (arquivo `research/licenca-epidemic-sound.md`)

## Question

A licença do Epidemic Sound permite **embutir música e SFX dentro de um jogo distribuído** como executável Windows, gratuito ou pago, no itch.io? Se permitir, quais são as condições: tipo de plano, vigência depois de cancelar a assinatura, créditos e restrição de redistribuir o arquivo de áudio extraível. Se não permitir, quais são as alternativas.

Também levante o que o MCP `epidemic-sound` oferece de fato:
- filtros de busca de músicas (gênero, mood, BPM) e de SFX
- formatos e qualidade de download
- se dá para baixar stems ou fazer edições (`EditRecording`) para criar loops perfeitos
- limites de download

## Answer

Os achados estão em [`research/licenca-epidemic-sound.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/licenca-epidemic-sound/research/licenca-epidemic-sound.md), no branch `research/licenca-epidemic-sound`. As cláusulas estão citadas com URL.

- **Veredito:** os planos que dá para assinar online (Creator, Pro, Pro Plus e Business) **não permitem** música nem SFX dentro de um jogo distribuído.
  - A licença cobre só "video and podcast productions".
  - Ela proíbe disponibilizar o áudio de forma *standalone*, "including … in any digital templates or other applications".
  - O FAQ de SFX diz literalmente "do not cover use inside a game or app".
- **Planos que cobrem jogos:** todos exigem contrato negociado.
  - **Business Plus:** a partir de US$100/mês no plano anual, até 3 jogos. O contrato não é publicado.
  - **Enterprise:** contrato customizado, com mínimo de 12 meses.
  - **Partner API Scale/Enterprise.**
- **Depois de cancelar a assinatura:** o que já foi publicado continua licenciado, mas não se pode criar **novas versões**. Para um jogo, cada patch provavelmente conta como nova versão.
- **Créditos:** "Artista / Título / courtesy of Epidemic Sound".
- **Edições:** cortes, loops, fades e stems são permitidos.
- **MCP:**
  - **Busca:** música com filtros de BPM, mood, gênero, tonalidade e instrumento; SFX com filtros de duração e tags; e busca por similares.
  - **Download:** MP3 ou WAV (sem OGG), com stems BASS, DRUMS ou INSTRUMENTS.
  - **`EditRecording`:** com `loopable: true`, gera loops perfeitos de até 5 min.
  - **Limites:** o MCP não concede licença própria e não mostra cota explícita, só rate limit.
- **Alternativas para o áudio dentro do jogo:**
  - Kenney (CC0)
  - Sonniss GDC bundle (royalty-free para jogos)
  - chiptune e sfxr próprios
- **Uso que continua liberado:** o Epidemic Sound padrão segue válido para trailers e devlogs, porque são vídeo.
