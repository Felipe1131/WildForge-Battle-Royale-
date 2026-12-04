# Conectar e integrar o repositório remoto

- **Status:** active (integração feita; push aguardando login)
- **Dono:** orchestrator
- **Criado:** 2026-12-04
- **Atualizado:** 2026-12-04

## Objetivo

Unificar o repositório de controle (`hg-royale`) e o protótipo Godot local com
o remoto `WildForge-Battle-Royale-`, preservando histórico e contexto.

## Contexto

- Remoto: <https://github.com/Felipe1131/WildForge-Battle-Royale->
- Em 2026-12-04 o repositório foi tornado **público** e confirmado vazio
  (0 KB, sem refs).
- Protótipo local: `C:\Users\Melissa\.gemini\antigravity\scratch\HardcoreRoyale3D`
  (Godot 4.7.2, 3D).
- Repositório de controle: `C:\Users\Melissa\hg-royale`.
- Projeto copiado para `game/` sem `.godot/` no commit `38fe8a9`; Godot headless
  rodou 120 frames sem erro.

## Passos

1. ~~Obter acesso~~ — repo tornado público em 2026-12-04.
2. ~~`git fetch` e inspecionar o remoto~~ — vazio, sem commits.
3. ~~Layout final: projeto Godot em `game/`, docs na raiz~~.
4. ~~Reconciliar históricos~~ — não necessário: remoto vazio.
5. ~~Copiar o projeto para `game/` sem `.godot/`~~ — feito (`38fe8a9`).
6. **Commitar e fazer push** — commit local feito; push precisa de credencial.
7. ~~Atualizar `AGENTS.md` e `docs/project.md` com o layout final~~.
8. Testar um `git clone` limpo depois do push.

## Critérios de aceite

- [x] `git remote -v` aponta para o remoto correto.
- [x] `game/` contém o projeto Godot e abre no editor.
- [x] Nenhum `.godot/`, build ou segredo commitado.
- [ ] Push concluído em `main`.
- [ ] Um `git clone` limpo reproduz o projeto.

## Riscos

- Credencial do GitHub expira ou é revogada; nesse caso repetir o login do GCM.
- Assets binários grandes no futuro; avaliar Git LFS se necessário.

## Resultado

Pendente: falta apenas o `git push -u origin main`.
