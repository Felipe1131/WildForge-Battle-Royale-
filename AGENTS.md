# AGENTS.md — protocolo do projeto

Este repositório é **harness-agnóstico**. Qualquer agente (OpenCode, Claude Code,
Codex, Cursor, Gemini CLI, etc.) deve começar por este arquivo. O contexto só
existe se estiver escrito aqui dentro.

## Projeto

- **Jogo:** battle royale 3D inspirado no Hunger Games do Minecraft antigo.
- **Engine:** Godot 4.7.2 (instalada em `C:\Users\Melissa\Downloads\Godot-4.7.2`).
- **Estado:** fase 1 do protótipo (FPS 3D), ainda fora deste repositório.
- **Visão, estado e decisões:** `docs/project.md`.
- **Código atual:** `C:\Users\Melissa\.gemini\antigravity\scratch\HardcoreRoyale3D`
  (a integrar em `game/` — ver plano ativo).
- **Remoto:** <https://github.com/Felipe1131/WildForge-Battle-Royale->.
- **Assets:** o usuário criará em breve (Forge2D); aguardar aviso antes de gerar
  ou substituir assets.

## Hierarquia

```text
Orchestrator (agents/orchestrator)
├── Gameplay  (agents/gameplay)
├── World     (agents/world)
├── UI        (agents/ui)
└── QA        (agents/qa)
```

- **Orchestrator** — mantém a visão, prioriza, integra, revisa e cuida de git,
  planos e continuidade entre harnesses. É o agente principal de qualquer harness.
- **Leads** — donos de uma área. Podem abrir subagentes temporários para tarefas
  específicas.
- **Subagentes de longo prazo** — têm função fixa e pasta própria em
  `agents/<lead>/subagents/<nome>/` com os mesmos 4 arquivos. Subagentes
  descartáveis não precisam de pasta; o lead registra o resultado no próprio
  `HISTORY.md`.
- Nenhum agente edita a pasta de outro sem deixar handoff. Em dúvida, o
  Orchestrator decide.

## Memória de cada agente

Cada pasta em `agents/` contém exatamente estes arquivos:

| Arquivo | Conteúdo | Quando atualizar |
| --- | --- | --- |
| `AGENT.md` | função, escopo, limites e relações (estável) | ao mudar a função |
| `HANDOFF.md` | estado atual, próximos passos, bloqueios | **sempre ao terminar uma sessão** |
| `HISTORY.md` | log cronológico do que foi feito | ao fim de cada tarefa (append) |
| `MEMORY.md` | fatos duráveis, decisões e aprendizados | só quando for duradouro |

Regras: `HANDOFF.md` é sobrescrito; `HISTORY.md` nunca é apagado (append-only);
`MEMORY.md` é curto e sem narrativa. Não duplique o que já está em
`docs/project.md`.

## Protocolo de sessão

**Ao começar:**

1. Leia `AGENTS.md`, `docs/project.md` e `plans/active/`.
2. Leia o `HANDOFF.md` e o `MEMORY.md` do seu agente.
3. Veja `git log --oneline -5` e `git status`.
4. Diga em 1–3 linhas o que vai fazer antes de editar.

**Ao terminar:**

1. Atualize `HANDOFF.md` (estado, próximos passos, bloqueios, arquivos).
2. Acrescente uma entrada no `HISTORY.md` com data, resumo e commit.
3. Atualize `MEMORY.md` apenas se aprendeu algo permanente.
4. Mova o plano de `plans/active/` para `plans/done/` se terminou.
5. Faça commit (ver regras abaixo).

**Handoff mínimo:** onde parei, o que funciona, decisões e porquês, próximos
passos numerados, bloqueios, arquivos/comandos úteis, commits relevantes.
O próximo harness deve conseguir continuar lendo apenas o repositório.

## Planos e artefatos

```text
workbench/     rascunhos, pesquisas, protótipos e artefatos em desenvolvimento
plans/active/  planos aprovados em execução
plans/done/    planos concluídos (com resultado)
```

Fluxo: `workbench` → `plans/active` → `plans/done`.
Nome do plano: `YYYY-MM-DD-slug.md`. Modelo: `plans/_template.md`.
Um plano ativo deve ter dono e critérios de aceite claros. Ao concluir,
preencha o resultado antes de mover para `done/`.

## Git

- Repositório local, branch principal `main`. Commits pequenos e temáticos.
- Use **Conventional Commits**: `tipo(escopo): resumo`.
- Tipos: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `art`, `balance`.
- Resumo no imperativo, minúsculo, até 72 caracteres. O corpo explica **por quê**.
- Exemplos:
  - `feat(gameplay): adiciona ciclo basico de queda e dano`
  - `docs(agents): registra handoff do agente world`
  - `chore(plans): move plano de loot para done`
  - `fix(ui): corrige sobreposicao do relogio com o HUD`
- Antes de commitar: `git status` e `git diff --staged`.
- Commite ao fim de cada tarefa coerente e **sempre antes de um handoff**.
- Não commite `.godot/`, builds, segredos ou binários grandes.
- Não reescreva histórico já compartilhado. Em experimentos arriscados, use
  branch `plan/<slug>` e merge em `main` ao concluir.

## Regras de ouro

1. Contexto que não está no repositório não existe.
2. Não invente requisito: registre como “decisão pendente” em `docs/project.md`.
3. Prefira registrar uma decisão a perguntar a mesma coisa de novo.
4. Mantenha os documentos curtos; memória grande é memória morta.
5. Deixe o próximo agente na melhor posição possível — inclusive se for você
   mesmo em outro harness.
