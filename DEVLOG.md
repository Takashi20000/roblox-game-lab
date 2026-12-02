# DEVLOG

Registro incremental dos projetos implementados no laboratório.

## Projeto 3 — Persistência com DataStore

**Data:** 02/12/2026

### O que foi implementado

- `src/server/DataManager.luau`: `DataStoreService:GetDataStore("ObbySimulador_v1")`, dados no formato
  `{ Fase = 1, Moedas = 0, Upgrades = { VelocidadeExtra = false, SuperPulo = false } }` por `Player.UserId`.
- `pcall` envolvendo `GetDataStore`, `GetAsync` e `SetAsync`, com aviso único e claro no Output quando a API não está disponível.
- Fallback em cache por `UserId`: o jogo continua funcional na sessão mesmo sem DataStore.
- Integração no `ObbyServer`: carregamento em `PlayerAdded`, `leaderstats` inicializado com os dados salvos,
  escrita no cache a cada mudança de fase/moeda/compra, save em `PlayerRemoving`, autosave a cada 60 s e save final em `game:BindToClose()`.

### O que foi testado via MCP

| Teste | Resultado |
|---|---|
| Carregamento inicial | `Fase=1`, `Moedas=0`, `WalkSpeed=16`, `JumpPower=50` |
| Modificação de fase | Checkpoint 4 tocado → `Fase=4` |
| Modificação de moedas | Coleta de moeda → `Moedas=20`, peça escondida com `Disponivel=false` |
| Compra de upgrade | `VelocidadeExtra` → `Moedas=50`, `WalkSpeed=24` |
| Saída de jogador | `Player:Destroy()` → `PlayerRemoving` disparou, 0 jogadores restantes, sem erro |
| Autosave / BindToClose | Presentes no código; não disparados manualmente no Studio local |
| Output final | Somente aviso esperado do fallback, stubs "Hello world" e avisos de asset externo — nenhum erro não tratado do nosso código |

### Como o fallback local se comportou

No place local, `GetDataStore` lança *"You must publish this place to the web to access DataStore."*.
Na primeira versão isso ocorria fora do `pcall` e impedia o carregamento do módulo (os `RemoteEvents` nem eram criados).
A criação do store foi movida para dentro de um `pcall`: agora o módulo carrega, exibe um único aviso no Output e
mantém `Fase`, `Moedas` e `Upgrades` em memória durante a sessão. `salvar()` retorna `false` nesse modo, mas não interrompe o jogo.

> Nota: o MCP `execute_luau` roda em ScriptContext separado, então um `require` feito por diagnóstico cria outra
> instância do módulo (cache vazio). A validação foi feita pelos efeitos observáveis no jogo (leaderstats e atributos do humanoide).

### Melhorias futuras

- Trocar `SetAsync` por `UpdateAsync` para evitar sobrescrever progresso em requisições concorrentes.
- Session locking (marca de proprietário + expiração) para impedir dois servidores salvarem o mesmo jogador.
- Salvar em lote/throttle e tratar `HTTP 429` com retry exponencial.
- Versionar o esquema de dados e migrar registros antigos com segurança.
- Repetir o teste com o place publicado e `Enable Studio Access to API Services` ligado para validar o caminho real do DataStore.
