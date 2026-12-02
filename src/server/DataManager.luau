--!strict
-- Persistência: DataStoreService com fallback em memória caso a API esteja bloqueada.
local DataStoreService = game:GetService("DataStoreService")

export type Dados = {
	Fase: number,
	Moedas: number,
	Upgrades: { [string]: boolean },
}

local DataManager = {}
local Store: DataStore? = nil

-- Cache local: existe sempre, mesmo quando o Studio não permite DataStores.
local cache: { [number]: Dados } = {}
local modoMemoria = false
local avisou = false

-- Avisa uma única vez para não poluir o Output a cada autosave.
local function avisar(mensagem: string)
	if avisou then
		return
	end
	avisou = true
	warn("[DataManager] " .. mensagem .. " Progresso mantido em memória nesta sessão.")
end

-- GetDataStore também pode falhar: place local ou API do Studio desativada.
local okStore, resultadoStore = pcall(function()
	return DataStoreService:GetDataStore("ObbySimulador_v1")
end)
if okStore then
	Store = resultadoStore
else
	modoMemoria = true
	avisar("GetDataStore falhou (" .. tostring(resultadoStore) .. "). Publique o place e ative 'Enable Studio Access to API Services'.")
end

-- Estrutura padrão exigida pelo Projeto 3.
local function novo(): Dados
	return {
		Fase = 1,
		Moedas = 0,
		Upgrades = { VelocidadeExtra = false, SuperPulo = false },
	}
end

-- Sanitiza tudo que vem do DataStore antes de entrar no jogo.
local function normalizar(raw: any): Dados
	local dados = novo()
	if type(raw) ~= "table" then
		return dados
	end
	if type(raw.Fase) == "number" then
		dados.Fase = math.clamp(math.floor(raw.Fase), 1, 8)
	end
	if type(raw.Moedas) == "number" then
		dados.Moedas = math.max(0, math.floor(raw.Moedas))
	end
	if type(raw.Upgrades) == "table" then
		dados.Upgrades.VelocidadeExtra = raw.Upgrades.VelocidadeExtra == true
		dados.Upgrades.SuperPulo = raw.Upgrades.SuperPulo == true
	end
	return dados
end

-- Carrega do DataStore ou do cache; nunca lança erro para o jogo.
function DataManager.carregar(userId: number): Dados
	local existente = cache[userId]
	if existente then
		return existente
	end

	local dados = novo()
	if not modoMemoria and Store then
		local ok, resultado = pcall(function()
			return Store:GetAsync(tostring(userId))
		end)
		if ok then
			dados = normalizar(resultado)
		else
			modoMemoria = true
			avisar("GetAsync falhou (ative 'Enable Studio Access to API Services'): " .. tostring(resultado) .. ".")
		end
	end

	cache[userId] = dados
	return dados
end

function DataManager.obter(userId: number): Dados?
	return cache[userId]
end

-- Salva uma cópia dos dados; em modo memória apenas atualiza o cache.
function DataManager.salvar(userId: number, dados: Dados): boolean
	cache[userId] = dados
	if modoMemoria or not Store then
		return false
	end

	local copia: Dados = {
		Fase = dados.Fase,
		Moedas = dados.Moedas,
		Upgrades = {
			VelocidadeExtra = dados.Upgrades.VelocidadeExtra == true,
			SuperPulo = dados.Upgrades.SuperPulo == true,
		},
	}
	local ok, err = pcall(function()
		Store:SetAsync(tostring(userId), copia)
	end)
	if not ok then
		modoMemoria = true
		avisar("SetAsync falhou (ative 'Enable Studio Access to API Services'): " .. tostring(err) .. ".")
	end
	return ok
end

function DataManager.estaEmMemoria(): boolean
	return modoMemoria
end

return DataManager
