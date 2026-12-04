# Handoff — QA

Atualizado: 2026-12-04 · primeira verificação

## Estado atual

- Godot headless carregou o projeto e rodou 240 frames **sem erros de script**.
- Ainda não há checklist de smoke test, teste automatizado ou build de teste.
- Suspeitas de bug registradas pelo Gameplay/UI para reprodução.

## Próximos passos

1. Rodar o projeto em janela e criar o checklist de smoke test.
2. Reproduzir as suspeitas (duplo `toggle_inventory`, materiais compartilhados).
3. Medir FPS, draw calls e tempo de frame antes/depois das otimizações.
4. Registrar bugs e evidências em `workbench/`.

## Bloqueios / riscos

- Assets ainda serão criados; o alvo de performance pode mudar.

## Arquivos e comandos relevantes

- `workbench/2026-12-04-inspecao-prototipo.md`
- `plans/active/2026-12-04-fase-1-correcoes-e-render.md`
- Godot: `--headless --path <projeto> --quit-after 240`

## Commits

- nenhum ainda
