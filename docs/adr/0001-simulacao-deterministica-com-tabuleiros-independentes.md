# Simulação determinística com Tabuleiros independentes

O Infinity Blocks é solo hoje, mas precisa estar pronto para um versus 1v1 online. Por isso a Simulação é um `RefCounted` puro, avançado em ticks fixos de 60/s, com estado só em inteiros, PRNG próprio (xoshiro128**) e entrada vinda de um bitmask de Comandos por tick. Uma partida, portanto, é reproduzível a partir de Seed, versão das regras, configuração e log de Comandos.

Para o online escolhemos o modelo de **Tabuleiros independentes**: cada cliente simula só o próprio Tabuleiro e troca apenas eventos de ataque de Lixo. Descartamos lockstep e rollback, porque o gênero não precisa sincronizar os dois Tabuleiros frame a frame. O determinismo ainda permite que um servidor re-simule a partida para validá-la.

## Consequences

- O `RandomNumberGenerator` do Godot não é usado na Simulação, porque o próprio Godot não garante a sequência entre versões e ela já mudou. Também não se usam `float` nem `Dictionary` no estado.
- DAS e ARR rodam dentro da Simulação e não na camada de entrada, para que replay e verificação reproduzam o movimento exato.
- As Peças e o Lixo usam fluxos separados do PRNG. Assim, receber Lixo nunca altera a sequência de Peças.
