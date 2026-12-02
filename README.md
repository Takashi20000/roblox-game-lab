# roblox-game-lab

Laboratório de desenvolvimento Roblox com **Rojo**, scripts em **Luau (`--!strict`)** e ferramentas auxiliares em Python (`tools/`).

## Mecânicas implementadas

- **Obby de 8 fases**: plataformas sequenciais com layout definido em `src/shared/ObbyConfig.luau`.
- **Checkpoints numerados**: cada plataforma tem um checkpoint que avança a fase ao ser tocado.
- **Placar `leaderstats`**: valores inteiros `Fase` e `Moedas` sincronizados com o servidor.
- **Renascimento no último checkpoint**: ao entrar, morrer ou clicar em "Reiniciar", o personagem volta exatamente ao último checkpoint tocado.
- **Lava letal**: blocos vermelhos entre as fases 2→3 e 6→7 eliminam o jogador ao contato.
- **Plataforma móvel**: vaivém suave na fase 4 usando `TweenService` com `EasingStyle.Sine`.
- **Barra giratória**: obstáculo na penúltima fase (7), rotacionado via `RunService.Heartbeat`.
- **Moedas 3D**: 16 moedas douradas giratórias (2 por plataforma), coleta validada no servidor com debounce de 5 s.
- **Loja cliente-servidor**: `VelocidadeExtra` (50 moedas → WalkSpeed 24) e `SuperPulo` (80 moedas → JumpPower 65), com validação de item, posse e saldo antes de descontar.
- **HUDs**: painel de fase no topo (`Fase X / 8` + botão reiniciar) e painel da loja com saldo e status das compras.
- **Persistência**: progresso salvo com `DataStoreService` (`ObbySimulador_v1`), com autosave a cada 60 s, save ao sair e no fechamento do servidor.

## Estrutura

```
src/shared/ObbyConfig.luau     → ReplicatedStorage.Shared (números do curso, moedas e loja)
src/shared/ObbyBuilder.luau    → ReplicatedStorage.Shared (monta as peças 3D e as moedas)
src/server/ObbyServer.luau     → ServerScriptService.Server (regras, eventos e integração)
src/server/DataManager.luau    → ServerScriptService.Server (DataStore + fallback em memória)
src/client/ObbyHud.luau        → StarterPlayerScripts.Client (fase e reinício)
src/client/LojaHud.luau        → StarterPlayerScripts.Client (loja e saldo)
tools/                         → scripts auxiliares em Python
```

## Como rodar

```bash
rojo serve
```

Depois clique em **Connect** no plugin do Rojo no Roblox Studio e dê Play. O servidor reconstrói o curso
automaticamente se a pasta `Workspace.Obby` não existir, então um clone fresco do repositório já funciona.

Para gerar o place sem o Studio:

```bash
rojo build -o "roblox-game-lab.rbxlx"
```

### Persistência no Studio

Em um place local sem publicação, o DataStore é bloqueado. O `DataManager` detecta isso, avisa no Output e
mantém o progresso em memória pela sessão. Para salvar de verdade:

1. Publique o place (File → Publish to Roblox).
2. Em Studio, ative **Game Settings → Options → Enable Studio Access to API Services**.

## O que foi aprendido

- Como separar configuração, construção de cena, lógica de servidor, persistência e interface em módulos Rojo.
- Uso de `--!strict` e anotações de tipo (`::`) para evitar erros silenciosos em Luau.
- Eventos `Touched` com filtro por `Humanoid` e `Players:GetPlayerFromCharacter`.
- Comunicação servidor↔cliente com `RemoteEvent` e validação server-side de compras.
- Animações com `TweenService:Create()` encadeadas pelo evento `Completed` e rotação contínua com `Heartbeat`.
- Persistência defensiva: `pcall` em `GetDataStore`/`GetAsync`/`SetAsync`, sanitização de dados e fallback em cache.
- Validação no Studio via MCP: playtest, leitura do Output e testes funcionais de checkpoint, moeda, loja e persistência.

> Os arquivos `.rbxl`/`.rbxlx` estão no `.gitignore` para não versionar binários pesados.
> O histórico detalhado dos projetos está em `DEVLOG.md`.
