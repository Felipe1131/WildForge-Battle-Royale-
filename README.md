# HG Royale (codinome)

Battle royale 3D inspirado no **Hunger Games do Minecraft antigo**: arena
blocosa, loot no chão, zona que fecha e um único sobrevivente (ou time).

> **Estado:** fase 1 do protótipo, com mundo minerável, inventário/craft 2×2,
> câmera em 1ª/3ª pessoa, dash e combate em combo. O projeto Godot está em
> `game/`. Veja `plans/active/` e `plans/done/`.

## Stack

- **Godot 4.7.2** — instalada em `C:\Users\Melissa\Downloads\Godot-4.7.2`
- **Git local** — branch principal `main`
- **Remoto:** <https://github.com/Felipe1131/WildForge-Battle-Royale->

## Controles

WASD mover · Espaço pular · Shift dash · LMB minerar/atacar · RMB usar item ·
E inventário · F3 câmera · F coletar · 1–9 / scroll hotbar.

## Testes

```bash
# Suíte de integração real (85 verificações)
Godot_v4.7.2-stable_win64_console.exe --headless --path game \
  --fixed-fps 60 --quit-after 1800 res://tests/test_runner.tscn

# Capturas visuais em janela (game/tests/out/)
Godot_v4.7.2-stable_win64_console.exe --path game \
  --fixed-fps 60 --quit-after 1500 res://tests/visual_capture.tscn
```

## Estrutura

```text
AGENTS.md          protocolo canônico (leia primeiro)
CLAUDE.md          atalho para harnesses Claude
docs/              visão, estado e decisões do projeto
agents/            memória de cada agente (AGENT, HANDOFF, HISTORY, MEMORY)
plans/active/      planos em execução
plans/done/        planos concluídos
workbench/         rascunhos, inspeções e artefatos em desenvolvimento
game/              projeto Godot (abrir game/project.godot)
```

## Por onde começar

1. Leia `AGENTS.md`.
2. Leia `docs/project.md`.
3. Veja `plans/active/`.
4. Rode `git log --oneline -10`.

## Comandos úteis

```bash
git status
git log --oneline --graph -10
git diff --staged
```
