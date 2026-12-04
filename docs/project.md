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

- **Fase 1 do protótipo**, jogável em primeira pessoa, com mundo minerável.
- Código integrado em `game/`; Godot headless sobe limpo e a suíte de
  integração passa **85 verificações, 0 falhas**.
- Godot 4.7.2, 3D, renderer GL Compatibility, 1280×720.
- Arena 40×40 com muros de pedra e mundo de blocos (`BlockWorld`) com chão,
  pedra e árvores de tronco/folhas geradas por `MultiMesh`.
- Player: movimentação, pulo, dash (Shift, recarga 1,8 s), câmera em primeira
  e terceira pessoa (F3), mineração com as mãos, espada com combo de 3 golpes,
  27 slots, hotbar, inventário e morte/reinício.
- Mineração: mira por raycast, botão esquerdo segurado, rachaduras
  progressivas, partículas, alcance limitado, drop direto no inventário,
  proteção sob estruturas e duração não instantânea.
- Árvores: tronco dropa madeira; folhas somem em sequência após o tronco cair.
- Inventário (E): abre/fecha, libera o cursor, grade 2×2 de craft no topo,
  clique esquerdo move a pilha e clique direito pega metade / coloca 1 item.
- Receitas: **Mesa de Trabalho** (4 madeiras nos 4 quadrados) e **Elixir
  Vital** (1 fungo + 1 essência, sem forma). Sistema pronto para novas receitas.
- Inimigo: 1 arqueiro com arco, flechas, HP e respawn.
- Itens: Espada de Madeira, Elixir Vital, Fungo Curativo, Essência Azul,
  Madeira, Terra, Pedra e Mesa de Trabalho.
- HUD: vida, hotbar, inventário/craft, prompts e tela de morte.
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
| 2026-12-04 | Mundo minerável com `MultiMesh` + um corpo de colisão | menos draw calls e colisão simples |
| 2026-12-04 | Drop de mineração direto no inventário | evita itens físicos e perda por bug |
| 2026-12-04 | Craft 2×2 com receitas moldadas e sem forma | mesa usa forma; elixir não |
| 2026-12-04 | Câmera 1ª pessoa padrão; 3ª com raycast | evita atravessar paredes |
| 2026-12-04 | Dash sempre para frente, recarga 1,8 s | leitura simples do controle |
| 2026-12-04 | Combo de 3 golpes com fila de input | combate com ritmo e resposta |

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
