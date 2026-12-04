# HG Royale (codinome)

Battle royale 3D inspirado no **Hunger Games do Minecraft antigo**: arena
blocosa, loot no chão, zona que fecha e um único sobrevivente (ou time).

> **Estado:** fase 1 do protótipo, jogável em primeira pessoa. O projeto Godot
> existe fora deste repositório e será integrado em `game/` quando o acesso ao
> remoto for resolvido. Veja `plans/active/`.

## Stack

- **Godot 4.7.2** — instalada em `C:\Users\Melissa\Downloads\Godot-4.7.2`
- **Git local** — branch principal `main`
- **Remoto:** <https://github.com/Felipe1131/WildForge-Battle-Royale->

## Estrutura

```text
AGENTS.md          protocolo canônico (leia primeiro)
CLAUDE.md          atalho para harnesses Claude
docs/              visão, estado e decisões do projeto
agents/            memória de cada agente (AGENT, HANDOFF, HISTORY, MEMORY)
plans/active/      planos em execução
plans/done/        planos concluídos
workbench/         rascunhos, inspeções e artefatos em desenvolvimento
game/              projeto Godot (a integrar)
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
