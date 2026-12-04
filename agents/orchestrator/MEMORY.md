# Memória — Orchestrator

- O projeto é harness-agnóstico: `AGENTS.md` é a fonte de verdade.
- Godot 4.7.2 fica em `C:\Users\Melissa\Downloads\Godot-4.7.2`.
- O projeto Godot agora vive em `game/` (original em
  `C:\Users\Melissa\.gemini\antigravity\scratch\HardcoreRoyale3D`).
- Remoto: `https://github.com/Felipe1131/WildForge-Battle-Royale-` (público; `main` publicado).
- Push autenticado via PAT salvo no Git Credential Manager; o token não está no repo.
- `credential.username = Felipe1131` configurado no repo para o GCM achar a senha.
- Referência: Hunger Games do Minecraft antigo (arena blocosa, loot, zona).
- Direção de arte: personagem Roblox blocky com espada de madeira.
- O usuário criará assets em breve (Forge2D) e avisará.
- Preferência do usuário: documentação simples, sem burocracia.
- Git local com Conventional Commits; identidade local `Melissa <melissa@local>`.
- Mundo minerável usa `MultiMesh` por tipo + um `StaticBody3D`; drops vão direto
  ao inventário e o bloco não quebra se o item não couber.
- Craft 2×2: receitas moldadas (mesa) e sem forma (elixir); clique direito
  divide pilhas (pega metade / coloca 1 item).
- Testes desativam áudio (`Sfx.enabled = false`) para não vazar `AudioStream`.
