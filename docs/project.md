# Projeto — visão e decisões

## Pitch

Battle royale de arena inspirado no **Hunger Games do Minecraft antigo**:
jogadores caem num mapa blocoso, exploram estruturas, pegam loot no chão e em
baús, e a zona segura fecha até restar um vencedor (ou um time).

## Pilares (proposta inicial)

- **Partidas legíveis e curtas** — o espectador entende quem está vivo e onde.
- **Mundo blocoso** — estética inspirada em Minecraft, sem copiar assets.
- **Loot simples e decisivo** — poucas raridades, escolhas claras.
- **Tensão crescente** — a zona força encontros e evita partidas paradas.

## Restrições

- Engine: **Godot 4.7.2**.
- Documentação harness-agnóstica; contexto sempre no repositório.
- Primeiro protótipo pode usar formas/blocos simples, sem arte final.

## Decisões tomadas

| Data | Decisão | Motivo |
| --- | --- | --- |
| 2026-12-04 | Usar Godot 4.7.2 | engine escolhida e instalada |
| 2026-12-04 | Estrutura de agentes, planos e memória | continuidade entre harnesses |

## Decisões pendentes

- **2D ou 3D?** Proposta: 3D blocoso low-poly, mais próximo da referência;
  validar custo de produção.
- **Single-player com bots ou multiplayer?** Proposta inicial: bots primeiro,
  multiplayer depois.
- **Duração alvo da partida** (ex.: 10–15 min?).
- **Número de jogadores** (ex.: 24–48?).
- **Mapa:** gerado proceduralmente ou feito à mão?
- **Escopo do vertical slice** (arena, 2–8 bots, loot, zona, vitória).

## Fora de escopo (por agora)

- Loja, contas, monetização e matchmaking online.
- Física ultra-realista.
- Arte final antes de validar o loop.
