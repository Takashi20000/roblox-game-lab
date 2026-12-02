# roblox-game-lab

Laboratório de desenvolvimento Roblox com **Rojo**, scripts em **Luau (`--!strict`)** e ferramentas auxiliares em Python (`tools/`).

## Mecânicas implementadas

- **Obby de 8 fases**: plataformas sequenciais com layout definido em `src/shared/ObbyConfig.luau`.
- **Checkpoints numerados**: cada plataforma tem um checkpoint que avança a fase ao ser tocado.
- **Placar `leaderstats`**: valor inteiro `Fase` sincronizado com o servidor.
- **Renascimento no último checkpoint**: ao entrar no jogo, morrer ou clicar em "Reiniciar", o personagem volta exatamente ao último checkpoint tocado.
- **Lava letal**: blocos vermelhos entre as fases 2→3 e 6→7 eliminam o jogador ao contato.
- **Plataforma móvel**: vaivém suave na fase 4 usando `TweenService` com `EasingStyle.Sine`.
- **Barra giratória**: obstáculo na penúltima fase (7), rotacionado via `RunService.Heartbeat`.
- **HUD discreto**: painel no topo com `Fase X / 8` em tempo real e botão "Reiniciar" para fases presas.

## Estrutura

```
src/shared/ObbyConfig.luau    → ReplicatedStorage.Shared (números do curso)
src/shared/ObbyBuilder.luau   → ReplicatedStorage.Shared (monta as peças 3D)
src/server/ObbyServer.luau    → ServerScriptService.Server (regras e eventos)
src/client/ObbyHud.luau       → StarterPlayerScripts.Client (interface)
tools/                        → scripts auxiliares em Python
```

## Como rodar

```bash
rojo serve
```

Depois clique em **Connect** no plugin do Rojo no Roblox Studio e dê Play. O servidor reconstrói o curso automaticamente se a pasta `Workspace.Obby` não existir, então um clone fresco do repositório já funciona.

Para gerar o place sem o Studio:

```bash
rojo build -o "roblox-game-lab.rbxlx"
```

## O que foi aprendido

- Como separar configuração, construção de cena, lógica de servidor e interface em módulos Rojo.
- Uso de `--!strict` e anotações de tipo (`::`) para evitar erros silenciosos em Luau.
- Eventos `Touched` com filtro por `Humanoid` e `Players:GetPlayerFromCharacter`.
- Comunicação servidor↔cliente com `RemoteEvent` (`FaseAtualizada` / `ReiniciarFase`).
- Animações com `TweenService:Create()` encadeadas pelo evento `Completed` e rotação contínua com `Heartbeat`.
- Validação no Studio via MCP: playtest, leitura do Output e testes funcionais de checkpoint, lava e botão de reinício.

> Nota: os arquivos `.rbxl`/`.rbxlx` estão no `.gitignore` para não versionar binários pesados.
