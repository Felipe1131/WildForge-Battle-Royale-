# Handoff — World

Atualizado: 2026-12-04 · inspeção do protótipo

## Estado atual

- Arena 40×40 com chão, 4 muros de pedra, 3 árvores blocosas (tronco + folhas)
  e 6 coletáveis posicionados à mão.
- Tudo em GL Compatibility, 1280×720.
- Ainda não há mapa de battle royale, biomas, geração procedural ou zonas.

## Próximos passos

1. Perfilar a cena (draw calls, materiais, luzes e sombras).
2. Propor otimizações de baixo risco: reuso de materiais, agrupamento das
   árvores (MultiMesh/merge) e controle de luzes.
3. Aguardar os assets do usuário para substituir os placeholders.

## Bloqueios / riscos

- Assets ainda serão criados (Forge2D).
- Alvo de performance provisório: 60 FPS em 1280×720.

## Arquivos e comandos relevantes

- `game/scenes/main.tscn`
- `plans/active/2026-12-04-fase-1-correcoes-e-render.md`
- `workbench/2026-12-04-inspecao-prototipo.md`

## Commits

- nenhum ainda
