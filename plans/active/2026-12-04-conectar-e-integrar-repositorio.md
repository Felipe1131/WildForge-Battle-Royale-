# Conectar e integrar o repositório remoto

- **Status:** active (bloqueado por acesso)
- **Dono:** orchestrator
- **Criado:** 2026-12-04
- **Atualizado:** 2026-12-04

## Objetivo

Unificar o repositório de controle (`hg-royale`) e o protótipo Godot local com
o remoto `WildForge-Battle-Royale-`, preservando histórico e contexto.

## Contexto

- Remoto: <https://github.com/Felipe1131/WildForge-Battle-Royale->
- Em 2026-12-04 o GitHub retornou **404/Not Found** e o clone HTTPS pediu
  credenciais: o repositório está privado ou inacessível nesta máquina.
- Protótipo local: `C:\Users\Melissa\.gemini\antigravity\scratch\HardcoreRoyale3D`
  (Godot 4.7.2, 3D).
- Repositório de controle: `C:\Users\Melissa\hg-royale` (commit inicial de docs,
  histórico não relacionado ao remoto).

## Passos

1. Obter acesso: tornar o repositório público temporariamente, configurar
   credencial (GCM/gh) ou fornecer um ZIP do projeto.
2. `git fetch origin` e inspecionar a árvore remota.
3. Definir o layout final: projeto Godot em `game/`; docs e planos na raiz.
4. Reconciliar históricos (`git rebase origin/main` ou merge com
   `--allow-unrelated-histories`).
5. Copiar o projeto Godot para `game/`, excluindo `.godot/`; manter o original
   intacto até validar.
6. Commitar e fazer push; testar um clone limpo.
7. Atualizar `AGENTS.md` e `docs/project.md` com o layout final.

## Critérios de aceite

- [ ] `git remote -v` aponta para o remoto correto.
- [ ] Histórico remoto + docs locais no mesmo `main`, sem perder commits.
- [ ] `game/` contém o projeto Godot e abre no editor.
- [ ] Um `git clone` limpo reproduz o projeto.
- [ ] Nenhum `.godot/`, build ou segredo commitado.

## Riscos

- Históricos não relacionados.
- O remoto pode já conter uma versão diferente do protótipo.
- Assets binários grandes; avaliar Git LFS se necessário.

## Resultado

Pendente.
