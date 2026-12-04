# HG Royale (codinome)

Battle royale inspirado no **Hunger Games do Minecraft antigo**: mapa blocoso,
loot pelo chão, zona que fecha e um único sobrevivente (ou time).

> **Estado:** pré-produção. Ainda não há código de jogo; a prioridade agora é
> manter contexto e decisões registrados para vários agentes/harnesses.

## Stack

- **Godot 4.7.2** — instalada em `C:\Users\Melissa\Downloads\Godot-4.7.2`
- **Git local** — branch principal `main`

## Estrutura

```text
AGENTS.md          protocolo canônico (leia primeiro)
CLAUDE.md          atalho para harnesses Claude
docs/              visão, decisões e contexto do projeto
agents/            memória de cada agente (AGENT, HANDOFF, HISTORY, MEMORY)
plans/active/      planos em execução
plans/done/        planos concluídos
workbench/         rascunhos e artefatos em desenvolvimento
game/              projeto Godot (ainda vazio)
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
