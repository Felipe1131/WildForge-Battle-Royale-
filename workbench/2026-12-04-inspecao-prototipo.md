# Inspeção do protótipo — 2026-12-04

## Onde está

`C:\Users\Melissa\.gemini\antigravity\scratch\HardcoreRoyale3D`

## Stack

Godot 4.7.2, 3D, GL Compatibility, 1280×720. Cena principal
`scenes/main.tscn`.

## Cena

- Arena 40×40 (chão + 4 muros), 3 árvores (tronco + folhas), 6 coletáveis,
  1 arqueiro, player e HUD.
- Player em primeira pessoa com braço blocky e espada de madeira.
- Inventário de 27 slots, hotbar de 9 e crafting de Elixir Vital.
- Arqueiro atira flechas (`Area3D`), tem HP e respawn.
- Coletáveis: fungo e essência, com respawn; essência tem `OmniLight3D`.

## Verificação

- `godot --headless --path ... --quit-after 240` → sem erros de script.
- Ainda não há teste automatizado nem cena de battle royale.

## Pontos de atenção (validar)

- `toggle_inventory` em `player.gd` e `hud.gd` (possível duplo toggle/desync).
- HUD recria `StyleBoxFlat` e usa `find_child` a cada refresh.
- Materiais por `surface_material_override`; possível compartilhamento entre
  arqueiros.
- 3 `OmniLight3D` + sombra direcional em GL Compatibility.
- Sem loop de zona, loot distribuído ou múltiplos jogadores.
