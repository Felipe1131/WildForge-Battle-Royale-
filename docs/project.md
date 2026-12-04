# Projeto — visão e estado

## Identidade

- **Nome de trabalho:** HG Royale
- **Remoto:** <https://github.com/Felipe1131/WildForge-Battle-Royale->
- **Projeto Godot:** `game/` (neste repositório)
- **Pasta de controle:** `C:\Users\Melissa\hg-royale`

## Pitch

Battle royale 3D inspirado no Hunger Games do Minecraft antigo: arena blocosa,
loot no chão, zona que fecha e um vencedor.

## Estado atual (2026-12-04)

- **Fase 1 do protótipo**, jogável em primeira pessoa.
- Código integrado em `game/` (commit `38fe8a9`); Godot headless roda 120
  frames sem erro de script.
- Godot 4.7.2, 3D, renderer GL Compatibility, 1280×720.
- Arena 40×40 com muros de pedra, 3 árvores blocosas e 6 coletáveis.
- Player: movimentação, pulo, corrida, câmera em primeira pessoa, espada de
  madeira, 27 slots, hotbar, crafting e morte/reinício.
- Inimigo: 1 arqueiro com arco, flechas, HP e respawn.
- Itens: Espada de Madeira, Elixir Vital, Fungo Curativo e Essência Azul.
- HUD: vida, hotbar, inventário, crafting, prompts e tela de morte.
- Ainda **não existe** loop de battle royale (zona, vários jogadores, mapa
  grande, loot distribuído).

## Objetivos da fase 1

1. Corrigir erros do protótipo.
2. Aliviar o render: menos peso, menos draw calls/peças soltas, luzes e sombras
   controladas.
3. Preparar a entrada dos assets.
4. Finalizar os assets no **Forge2D** (ferramenta indicada pelo usuário;
   confirmar fluxo).
5. Manter o personagem no estilo **Roblox blocky**, com espada de madeira.

## Direção de arte

- Personagem blocky, proporções simples estilo Roblox.
- Espada de madeira como arma inicial.
- Estética de blocos inspirada em Minecraft, sem copiar assets.
- O usuário vai criar os assets em breve e avisar antes da integração.

## Decisões tomadas

| Data | Decisão | Motivo |
| --- | --- | --- |
| 2026-12-04 | Godot 4.7.2 | engine instalada e projeto existente |
| 2026-12-04 | 3D em primeira pessoa no protótipo | base já criada |
| 2026-12-04 | Estrutura de agentes/planos | continuidade entre harnesses |
| 2026-12-04 | Estilo Roblox blocky + espada de madeira | direção do usuário |

## Decisões pendentes

- O que exatamente é o **Forge2D** e qual o formato de exportação.
- Personagem completo em terceira pessoa ou manter primeira pessoa.
- Escopo do battle royale: bots, multiplayer, número de jogadores, tamanho do mapa.
- Duração alvo da partida e ritmo da zona.
- Alvo de performance (provisório: 60 FPS em 1280×720).

## Fora de escopo (por agora)

- Loja, contas, monetização e matchmaking online.
- Arte final antes de validar o loop.
- Otimizações prematuras antes de medir.
