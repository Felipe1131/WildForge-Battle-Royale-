# Mineração, inventário, câmera e combate (estilo Minecraft)

- **Status:** done
- **Donos:** gameplay, world, ui, qa (coordenação: orchestrator)
- **Criado:** 2026-12-04
- **Concluído:** 2026-12-04
- **Branch:** `plan/minecraft-systems` (backup: `backup/pre-minecraft`)

## Objetivo

Adicionar ao protótipo atual, sem recriar o projeto:

1. Mineração de blocos com as mãos (dano progressivo, partículas, drop).
2. Árvores de tronco/folhas coletáveis, com folhas reagindo à remoção.
3. Inventário na tecla **E**, cursor liberado, hotbar e grade de craft **2x2**.
4. Receita **Mesa de Trabalho** (4 madeiras nos 4 quadrados).
5. Câmera em terceira pessoa com **F3**, com colisão.
6. **Dash** com Shift, recarga e colisão.
7. Combate com 3 golpes distintos, rastro, impacto, partículas, som e shake.
8. Personagem humanoide blocky com mãos/dedos e espada presa à mão.

## Decisões técnicas

- Mundo minerável em blocos de 1 m via `BlockWorld` com `MultiMesh` (poucas
  draw calls) e um `StaticBody3D` com formas 1x1x1 reutilizadas.
- Dano visual com overlay de rachaduras por shader em um único nó + escurecimento
  por instância; partículas de fragmentos ao quebrar.
- Itens entram direto no inventário; se não couber, o bloco não quebra.
- Craft: grade 2x2 com receitas moldadas (mesa) e sem forma (elixir).
- Câmera: primeira pessoa (padrão) e terceira com raycast de colisão.
- Shift deixa de ser correr e passa a ser dash (recarga 1,8 s).
- Corpo blocky procedural (sem assets externos) com dedos e espada na mão.

## Passos

1. Backup (`backup/pre-minecraft`) e branch de trabalho.
2. Inventário: itens novos, grade 2x2, receitas, ícones gerados.
3. HUD: E, cursor, craft 2x2, resultado, drag-and-drop.
4. Mundo de blocos, árvores, mineração e drops.
5. Corpo do jogador, câmera F3, dash.
6. Combate em combo, rastro, impacto, partículas e sons.
7. Testes headless + execução em janela, correções.
8. Merge em `main`, docs e push.

## Critérios de aceite

- [x] E abre/fecha o inventário; cursor e câmera voltam ao fechar.
- [x] Grade 2x2 fabrica a mesa com 4 madeiras e consome os materiais.
- [x] Mineração com as mãos tem duração, rachaduras, partículas e drop.
- [x] Troncos dropam madeira; folhas somem quando o tronco acaba.
- [x] F3 alterna primeira/terceira pessoa sem atravessar paredes.
- [x] Shift dá dash com recarga e sem atravessar obstáculos.
- [x] Combo de 3 golpes distintos, espada presa à mão.
- [x] Nenhum erro no console; testes automatizados passando.

## Resultado

Implementado e validado em `plan/minecraft-systems`.

- **Testes:** `game/tests/test_runner.tscn` com **85 verificações, 0 falhas**,
  sem erros nem warnings no console. Cobre input map, inventário, craft,
  divisão de pilha (clique esquerdo/direito), mineração, alcance, inventário
  cheio, troncos/folhas, proteção, câmera, dash e combo.
- **Capturas visuais:** `game/tests/visual_capture.tscn` gera 4 imagens reais
  (terceira pessoa, golpe, rachaduras, inventário) validadas em janela.
- **Arquivos novos:** `block_types.gd`, `block_world.gd`, `sfx.gd`,
  `swing_arc.gd`, `shaders/block_crack.gdshader`, `tests/`.
- **Arquivos alterados:** `player.gd`, `hud.gd`, `inventory.gd`,
  `player.tscn`, `hud.tscn`, `main.tscn`, `project.godot`,
  `archer_npc.gd`, `collectible.gd`.
- **Correções durante o ciclo:** clique direito não duplica mais itens;
  dash segue a direção em que o personagem olha; áudio desativado nos testes
  elimina vazamentos de `AudioStream`; remoção de shapes com `set_deferred`.
- **Pendências:** integração dos assets do Forge2D (aguardando usuário) e
  loop de battle royale (zona, múltiplos jogadores, loot distribuído).
