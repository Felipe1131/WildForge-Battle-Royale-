# Identidade visual e pipeline de assets (Roblox blocky)

- **Status:** active (aguardando assets do usuário)
- **Donos:** world e ui (coordenação: orchestrator)
- **Criado:** 2026-12-04
- **Atualizado:** 2026-12-04

## Objetivo

Definir e integrar o visual do personagem e dos assets: estilo **Roblox blocky**,
com **espada de madeira**, e finalizar os assets no **Forge2D**.

## Contexto

- O usuário vai criar os assets em breve e avisar antes da integração.
- Pasta `assets/` criada no projeto em 2026-12-04, com `characters/`,
  `weapons/`, `environment/`, `props/`, `textures/`, `materials/`, `audio/`,
  `ui/` e `raw/` (incluindo `raw/forge2d/`). Convenções em `assets/README.md`.
- O protótipo atual já tem um braço blocky em primeira pessoa e uma espada de
  madeira feita de caixas.
- O NPC arqueiro também é blocky.
- **Forge2D** é a ferramenta indicada pelo usuário; confirmar o fluxo exato
  (exportação, escala, materiais e importação no Godot).

## Escopo

**Inclui:**

- Proporções e grade do personagem (cabeça, torso, braços e pernas em blocos).
- Espada de madeira como item inicial.
- Escala, pivôs, colisão e encaixe da câmera/arma.
- Pipeline de importação dos assets do Forge2D para o Godot.
- Substituição gradual dos placeholders sem quebrar o gameplay.

**Não inclui:**

- Criar os assets agora (o usuário fará).
- Refazer a direção de arte além do estilo blocky.

## Passos

1. Confirmar com o usuário o escopo do Forge2D e o formato de exportação.
2. Definir folha de proporções/pivôs e um personagem de teste blocky.
3. Integrar o personagem e a espada mantendo a primeira pessoa (ou avaliar
   terceira pessoa).
4. Ajustar materiais, sombras e escala para o render continuar leve.
5. Validar com o checklist de QA.

## Critérios de aceite

- [ ] Personagem blocky no estilo Roblox, com espada de madeira visível.
- [ ] Escala consistente com a arena e o NPC.
- [ ] Assets importados do Forge2D sem material quebrado.
- [ ] Sem aumento relevante no custo de render.

## Bloqueios

- Aguardando o usuário criar os assets e avisar.
- Confirmar o que é “Forge2D” no fluxo dele.

## Resultado

Pendente.
