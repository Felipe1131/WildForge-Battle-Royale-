# Handoff — Orchestrator

Atualizado: 2026-12-04 · mineração, inventário, câmera e combate concluídos

## Estado atual

- Protótipo Godot 4.7.2 em `game/`, headless sobe limpo.
- **Sistemas estilo Minecraft integrados:** mundo de blocos minerável, árvores
  de tronco/folhas, inventário com E e craft 2×2, câmera F3 (1ª/3ª pessoa),
  dash com Shift e combate em combo de 3 golpes.
- **Testes:** `game/tests/test_runner.tscn` → **85 verificações, 0 falhas**,
  sem erros nem warnings. Rodar:
  `Godot_v4.7.2-stable_win64_console.exe --headless --path game --fixed-fps 60 --quit-after 1800 res://tests/test_runner.tscn`
- **Capturas visuais:** `game/tests/visual_capture.tscn` gera 4 PNGs em
  `game/tests/out/` (ignorado pelo git) validados em janela.
- Plano concluído em
  `plans/done/2026-12-04-mineracao-inventario-camera-combate.md`.
- Backup anterior preservado em `backup/pre-minecraft`.

## Próximos passos

1. Integrar os assets do Forge2D quando o usuário entregar (não substituir
   nada antes do aviso).
2. Iniciar o loop de battle royale: zona que fecha, loot distribuído e
   múltiplos jogadores/bots.
3. Usar `BlockWorld` como base para construção/colocação de blocos.
4. Continuar QA de performance (MultiMesh já reduz draw calls).

## Bloqueios / riscos

- Fluxo e assets do Forge2D ainda não definidos pelo usuário.
- `main` local pode estar à frente de `origin/main` após o merge; conferir
  `git status -sb` e dar push.
- PAT salvo no GCM; se revogado, refazer login.

## Arquivos e comandos relevantes

- `docs/project.md` — estado, decisões e pendências.
- `game/scripts/block_world.gd` — mundo, árvores, mineração, drops, proteção.
- `game/scripts/player.gd` — mineração, dash, câmera, combo, animações.
- `game/scripts/hud.gd` / `inventory.gd` — inventário, craft 2×2, clique esq/dir.
- `game/scripts/sfx.gd`, `swing_arc.gd`, `shaders/block_crack.gdshader`.
- `game/tests/test_runner.gd`, `game/tests/visual_capture.gd`.
- Godot: `Godot_v4.7.2-stable_win64_console.exe --headless --path game --quit-after 120`

## Controles

WASD mover · Espaço pular · Shift dash · LMB minerar/atacar · RMB usar item ·
E inventário · F3 câmera · F coletar · 1–9 / scroll hotbar.

## Commits

- `d202da7` — bootstrap da estrutura
- `69917e1` — planos da fase 1 e integração remota
- `e19dd02` — estrutura de assets
- `38fe8a9` — integra o protótipo Godot em `game/`
- `f4193e0` — docs refletem o layout em `game/`
- `3e6cea9` — conclui integração e publica `main`
- commit desta entrega — sistemas Minecraft + testes (ver `git log`)
