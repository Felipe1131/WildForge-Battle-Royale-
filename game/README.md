# Jogo (Godot 4.7.2)

Protótipo 3D em primeira pessoa do battle royale. Este é o projeto Godot real.

- **Abrir:** no Godot, **Import → selecionar `game/project.godot`**.
- **Rodar:** `Godot_v4.7.2-stable_win64.exe --path game`
- **Cena principal:** `scenes/main.tscn`
- **`.godot/`** é cache local e não vai para o git (ver `.gitignore`).

## Controles

| Ação | Tecla |
| --- | --- |
| Mover | `W` `A` `S` `D` |
| Correr | `Shift` |
| Pular | `Espaço` |
| Atacar | Clique esquerdo |
| Usar item | Clique direito |
| Coletar / interagir | `F` |
| Inventário | `Tab` |
| Hotbar | `1`–`9` |
| Reiniciar (na morte) | `R` |

## Estrutura

```text
project.godot      configuração e input map
scenes/            main, player, hud, arqueiro, flecha, coletável
scripts/           gameplay em GDScript
assets/            modelos, texturas, áudio e UI (ver assets/README.md)
icon.svg           ícone do projeto
```

## Estado

Fase 1 do protótipo: arena 40×40, espada de madeira, inventário de 27 slots,
crafting de Elixir Vital, um arqueiro e coletáveis. Ainda sem loop de battle
royale (zona, bots, loot distribuído). Ver `docs/project.md` e
`plans/active/`.
