# Handoff — UI

Atualizado: 2026-12-04 · inspeção do protótipo

## Estado atual

- HUD em `CanvasLayer` construído por código: vida, hotbar de 9 slots,
  inventário de 27 slots, crafting, prompts, mensagens e tela de morte.
- Suspeitas registradas para validação:
  - `toggle_inventory` tratado em `player.gd` e `hud.gd` (possível duplo toggle).
  - `_refresh_all_slots` recria `StyleBoxFlat` e usa `find_child` a cada refresh.

## Próximos passos

1. Validar os bugs em janela junto do QA.
2. Cachear nós e estilos; atualizar só os slots alterados.
3. Medir o custo do HUD antes/depois.
4. Adaptar o HUD quando os assets do usuário chegarem.

## Bloqueios / riscos

- Estilo visual final depende dos assets/Forge2D.

## Arquivos e comandos relevantes

- `game/scripts/hud.gd`, `game/scenes/hud.tscn`
- `plans/active/2026-12-04-fase-1-correcoes-e-render.md`

## Commits

- nenhum ainda
