# Fase 1 — corrigir erros e aliviar o render

- **Status:** active
- **Donos:** gameplay, world, ui e qa (coordenação: orchestrator)
- **Criado:** 2026-12-04
- **Atualizado:** 2026-12-04

## Objetivo

Estabilizar o protótipo atual e reduzir o peso do render — menos draw calls,
menos peças soltas, luzes e sombras controladas — sem mudar o escopo do jogo.

## Contexto

- Godot 4.7.2, 3D, GL Compatibility, 1280×720.
- Cena atual: arena 40×40 com muros, 3 árvores blocosas, 6 coletáveis,
  1 arqueiro e HUD.
- Player em primeira pessoa, espada de madeira, inventário de 27 slots e crafting.
- Verificação headless: 240 frames sem erro de script (2026-12-04).
- Ainda **não existe** loop de battle royale (zona, múltiplos jogadores, loot amplo).

## Suspeitas a validar (não corrigir sem reproduzir)

- [ ] `toggle_inventory` tratado em `player.gd` e `hud.gd`: possível duplo
      toggle/desync dependendo da ordem de input.
- [ ] HUD recria `StyleBoxFlat` e usa `find_child` a cada refresh → alocação/GC.
- [ ] `surface_material_override` por nó e materiais duplicados → menos batching.
- [ ] 3 `OmniLight3D` nos coletáveis + sombra direcional → custo em GL Compatibility.
- [ ] Arqueiro compartilha material do tronco entre instâncias → flash global se
      houver vários NPCs.
- [ ] `_process`/`_physics_process` rodando em estados onde não precisam.
- [ ] `_update_hand_animation` usa `Time.get_ticks_msec()` (não usa delta).

## Passos

1. QA: rodar em janela, reproduzir bugs e criar checklist de smoke test.
2. Corrigir bugs confirmados, um commit por correção.
3. Perfilar com o profiler do Godot (draw calls, materiais, luzes, sombras).
4. Aplicar otimizações de baixo risco: cachear nós/estilos do HUD, reusar
   materiais, reduzir luzes/sombras e agrupar meshes estáticas.
5. Medir antes/depois (FPS, draw calls, tempo de frame) e registrar em
   `workbench/artifacts/`.
6. Atualizar este plano e os handoffs.

## Critérios de aceite

- [ ] Nenhum erro no console ao abrir e jogar por 5 minutos.
- [ ] Bugs reproduzíveis documentados e corrigidos.
- [ ] FPS estável no alvo provisório de 60 FPS em 1280×720.
- [ ] Redução mensurável de draw calls/luzes ou tempo de frame.
- [ ] Nenhuma regressão de gameplay.

## Riscos

- Otimizar antes de medir.
- O protótipo ainda vai receber assets; evitar micro-otimizações descartáveis.

## Resultado

Pendente.
