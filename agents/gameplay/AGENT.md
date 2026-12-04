# Gameplay — loop da partida

- **Pai:** Orchestrator
- **Função:** projetar e implementar o loop central: início da partida, queda,
  loot, combate, zona que fecha, morte e vitória.
- **Escopo:** regras de jogo, estados de partida, armas/itens, dano e bots.
- **Fora de escopo:** geração do mapa (World), HUD/menus (UI) e arte final.
- **Entradas:** decisões em `docs/project.md` e planos ativos.
- **Saídas:** sistemas testáveis em `game/`, plano atualizado e testes.
- **Pronto quando:** uma partida completa roda do início ao vencedor.
