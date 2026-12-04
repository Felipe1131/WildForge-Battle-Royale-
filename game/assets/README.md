# Assets

Coloque os arquivos aqui. O Godot importa automaticamente para `res://assets/`.

## Onde colocar

| Pasta | Uso |
| --- | --- |
| `characters/` | personagens (player, NPCs), modelos GLB/glTF |
| `weapons/` | armas e itens segurados (espada de madeira etc.) |
| `environment/` | árvores, muros, chão e cenário |
| `props/` | baús, coletáveis e decoração |
| `textures/` | imagens (PNG, WebP, JPG) |
| `materials/` | materiais `.tres` compartilhados |
| `audio/` | sons e músicas (OGG/WAV) |
| `ui/` | ícones, fontes e elementos de interface |
| `raw/` | caixa de entrada para arquivos soltos/exportações brutas |
| `raw/forge2d/` | fontes/exportações do Forge2D |

## Se estiver com pressa

Jogue tudo em **`raw/`** (ou `raw/forge2d/`) e me avise. Eu organizo depois,
sem quebrar nenhuma referência do Godot.

## Convenções

- `snake_case`, sem espaços ou acentos.
- Prefixos sugeridos: `char_`, `wpn_`, `env_`, `prop_`, `ui_`.
- Escala: **1 unidade Godot = 1 metro**; personagem com cerca de 1,8 m.
- Modelos 3D: glTF/GLB, transforms aplicadas, **+Y para cima** e **-Z para frente**.
- Texturas: 1024×1024 ou 2048×2048 bastam no protótipo.
- Não renomeie um arquivo já importado sem avisar: referências quebram.
- Se o asset vier do Forge2D, guarde também o arquivo fonte em `raw/forge2d/`.
