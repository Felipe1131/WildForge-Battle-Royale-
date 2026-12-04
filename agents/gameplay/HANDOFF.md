# Handoff — Gameplay

Atualizado: 2026-12-04 · inspeção do protótipo

## Estado atual

- Protótipo 3D em primeira pessoa com:
  - movimentação, pulo, corrida e câmera;
  - espada de madeira com ataque e cooldown;
  - inventário de 27 slots, hotbar de 9 e crafting de Elixir Vital;
  - coleta de fungo/essência e consumo de elixir;
  - morte, tela de derrota e reinício.
- Inimigo: 1 arqueiro estacionário com flechas, HP e respawn.
- Ainda **não existe** loop de battle royale: zona, múltiplos jogadores, loot
  distribuído ou condições de vitória.

## Próximos passos

1. Validar com QA as suspeitas de bug (duplo `toggle_inventory`, materiais
   compartilhados do arqueiro).
2. Propor o menor vertical slice de BR (zona + loot + 2–4 bots) sem quebrar o
   protótipo atual.
3. Abrir plano específico quando o escopo for aprovado.

## Bloqueios / riscos

- Assets ainda serão criados pelo usuário.
- Escopo de BR (bots x multiplayer) não decidido.

## Arquivos e comandos relevantes

- `game/scripts/player.gd`, `game/scripts/inventory.gd`, `game/scripts/archer_npc.gd`,
  `game/scripts/arrow.gd`, `game/scripts/collectible.gd`
- `game/scenes/main.tscn`, `game/scenes/player.tscn`, `game/scenes/archer_npc.tscn`
- `plans/active/2026-12-04-fase-1-correcoes-e-render.md`

## Commits

- nenhum ainda
