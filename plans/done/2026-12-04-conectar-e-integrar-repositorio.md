# Conectar e integrar o repositório remoto

- **Status:** done
- **Dono:** orchestrator
- **Criado:** 2026-12-04
- **Concluído:** 2026-12-04

## Objetivo

Unificar o repositório de controle (`hg-royale`) e o protótipo Godot local com
o remoto `WildForge-Battle-Royale-`, preservando histórico e contexto.

## Contexto

- Remoto: <https://github.com/Felipe1131/WildForge-Battle-Royale->
- Repositório tornado público e confirmado vazio em 2026-12-04.
- Protótipo original: `C:\Users\Melissa\.gemini\antigravity\scratch\HardcoreRoyale3D`.
- Repositório de controle: `C:\Users\Melissa\hg-royale`.

## Passos executados

1. Repo tornado público; `ls-remote` confirmou repositório vazio.
2. Layout definido: projeto Godot em `game/`, docs na raiz.
3. Projeto copiado para `game/` sem `.godot/` (commit `38fe8a9`).
4. Validado no Godot 4.7.2 headless por 120 frames sem erro de script.
5. `game/README.md`, `AGENTS.md` e `docs/project.md` atualizados.
6. Push para `origin/main` concluído com PAT; upstream configurado.
7. Clone limpo testado.

## Critérios de aceite

- [x] `git remote -v` aponta para o remoto correto.
- [x] `game/` contém o projeto Godot e abre no editor.
- [x] Nenhum `.godot/`, build ou segredo commitado.
- [x] Push concluído em `main`.
- [x] Um `git clone` limpo reproduz o projeto.

## Resultado

`main` publicado em
<https://github.com/Felipe1131/WildForge-Battle-Royale-> com o projeto Godot em
`game/`. Histórico local preservado (o remoto estava vazio, sem conflito).
Credencial salva no Git Credential Manager para os próximos pushes; o PAT pode
ser revogado quando o usuário quiser.

## Observações

- Token usado apenas para autenticar; não está em nenhum arquivo do repositório.
- Se o PAT for revogado, refazer o login do GCM ou gerar outro.
- Assets binários grandes no futuro podem exigir Git LFS.
