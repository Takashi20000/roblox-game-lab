--!strict
-- Servidor do Obby: leaderstats, checkpoints, moedas, loja, persistência e obstáculos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("ObbyConfig"))
local Builder = require(Shared:WaitForChild("ObbyBuilder"))
local DataManager = require(script.Parent.DataManager)

-- Garante que o curso exista mesmo em um clone fresco do repositório.
if not workspace:FindFirstChild("Obby") then
	Builder.build()
end

local root = workspace:WaitForChild("Obby") :: Folder
local moedasFolder = root:WaitForChild("Moedas") :: Folder

-- Eventos usados pela interface do cliente.
local atualizaFase = Instance.new("RemoteEvent")
atualizaFase.Name = "FaseAtualizada"
atualizaFase.Parent = ReplicatedStorage

local reinicia = Instance.new("RemoteEvent")
reinicia.Name = "ReiniciarFase"
reinicia.Parent = ReplicatedStorage

local lojaEvento = Instance.new("RemoteEvent")
lojaEvento.Name = "LojaEvento"
lojaEvento.Parent = ReplicatedStorage

-- Estado por jogador, indexado pelo userId.
local fases: { [number]: number } = {}
local upgrades: { [number]: { [string]: boolean } } = {}
local dadosJogador: { [number]: DataManager.Dados } = {}

-- Retorna o humanoide de um objeto que tocou uma peça.
local function humanoideDe(objeto: Instance): Humanoid?
	local pai = objeto.Parent
	if not pai then
		return nil
	end
	return pai:FindFirstChildOfClass("Humanoid")
end

-- Reaplica os upgrades comprados sempre que o personagem é criado.
local function aplicarUpgrades(jogador: Player, personagem: Model)
	local dono = upgrades[jogador.UserId]
	local humanoide = personagem:FindFirstChildOfClass("Humanoid")
	if not dono or not humanoide then
		return
	end
	for nome, possui in pairs(dono) do
		if possui then
			local item = Config.Loja[nome]
			if item then
				if item.WalkSpeed then
					humanoide.WalkSpeed = item.WalkSpeed
				end
				if item.JumpPower then
					humanoide.JumpPower = item.JumpPower
				end
			end
		end
	end
end

-- Reposiciona o personagem exatamente sobre o último checkpoint tocado.
local function irParaCheckpoint(jogador: Player)
	local fase = fases[jogador.UserId] or 1
	local cp = root:FindFirstChild("Checkpoint" .. fase) :: Part?
	local personagem = jogador.Character
	if not cp or not personagem then
		return
	end
	local hrp = personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	if hrp then
		hrp.CFrame = CFrame.new(cp.Position + Vector3.new(0, 3, 0))
	end
end

-- Atualiza leaderstats, memória e interface ao trocar de fase.
local function aplicarFase(jogador: Player, fase: number)
	fases[jogador.UserId] = fase
	local dados = dadosJogador[jogador.UserId]
	if dados then
		dados.Fase = fase
	end
	local stats = jogador:FindFirstChild("leaderstats") :: Folder?
	if stats then
		local valor = stats:FindFirstChild("Fase") :: IntValue?
		if valor then
			valor.Value = fase
		end
	end
	atualizaFase:FireClient(jogador, fase, Config.TotalFases)
end

Players.PlayerAdded:Connect(function(jogador)
	-- Carrega o progresso salvo antes de montar o leaderstats.
	local dados = DataManager.carregar(jogador.UserId)
	dadosJogador[jogador.UserId] = dados
	fases[jogador.UserId] = dados.Fase
	upgrades[jogador.UserId] = {
		VelocidadeExtra = dados.Upgrades.VelocidadeExtra == true,
		SuperPulo = dados.Upgrades.SuperPulo == true,
	}

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = jogador
	local fase = Instance.new("IntValue")
	fase.Name = "Fase"
	fase.Value = dados.Fase
	fase.Parent = stats
	local moedas = Instance.new("IntValue")
	moedas.Name = "Moedas"
	moedas.Value = dados.Moedas
	moedas.Parent = stats

	jogador.CharacterAdded:Connect(function(personagem)
		local humanoide = personagem:WaitForChild("Humanoid") :: Humanoid
		humanoide.Died:Connect(function()
			-- Toda morte renasce no último checkpoint, não no SpawnLocation.
			task.defer(irParaCheckpoint, jogador)
		end)
		-- Volta ao checkpoint e reaplica os poderes compridos na loja.
		task.defer(irParaCheckpoint, jogador)
		aplicarUpgrades(jogador, personagem)
	end)

	atualizaFase:FireClient(jogador, dados.Fase, Config.TotalFases)
end)

-- Salva ao sair e libera a memória do jogador.
Players.PlayerRemoving:Connect(function(jogador)
	local dados = dadosJogador[jogador.UserId]
	if dados then
		DataManager.salvar(jogador.UserId, dados)
	end
	fases[jogador.UserId] = nil
	upgrades[jogador.UserId] = nil
	dadosJogador[jogador.UserId] = nil
end)

-- Autosave a cada 60 segundos para não perder progresso em quedas.
task.spawn(function()
	while true do
		task.wait(60)
		for userId, dados in pairs(dadosJogador) do
			DataManager.salvar(userId, dados)
		end
	end
end)

-- Salvamento final quando o servidor é encerrado.
game:BindToClose(function()
	for userId, dados in pairs(dadosJogador) do
		DataManager.salvar(userId, dados)
	end
end)

-- Checkpoints avançam a fase quando o jogador pisa neles.
for i = 1, Config.TotalFases do
	local cp = root:WaitForChild("Checkpoint" .. i) :: Part
	cp.Touched:Connect(function(outro)
		local humanoide = humanoideDe(outro)
		if not humanoide then
			return
		end
		local jogador = Players:GetPlayerFromCharacter(humanoide.Parent :: Model?)
		if jogador and (fases[jogador.UserId] or 1) < i then
			aplicarFase(jogador, i)
		end
	end)
end

-- Lava elimina qualquer personagem que encoste.
for _, filho in ipairs(root:GetChildren()) do
	if filho:IsA("BasePart") and string.sub(filho.Name, 1, 4) == "Lava" then
		filho.Touched:Connect(function(outro)
			local humanoide = humanoideDe(outro)
			if humanoide then
				humanoide.Health = 0
			end
		end)
	end
end

-- Coleta de moedas: o servidor valida e controla o debounce de cada peça.
for _, moeda in ipairs(moedasFolder:GetChildren()) do
	if moeda:IsA("BasePart") then
		moeda.Touched:Connect(function(outro)
			if moeda:GetAttribute("Disponivel") == false then
				return
			end
			local humanoide = humanoideDe(outro)
			if not humanoide then
				return
			end
			local jogador = Players:GetPlayerFromCharacter(humanoide.Parent :: Model?)
			if not jogador then
				return
			end

			-- Esconde e desliga a colisão enquanto a moeda recarrega.
			moeda:SetAttribute("Disponivel", false)
			moeda.Transparency = 1
			moeda.CanCollide = false

			local stats = jogador:FindFirstChild("leaderstats") :: Folder?
			local carteira = stats and stats:FindFirstChild("Moedas") :: IntValue?
			if carteira then
				carteira.Value += Config.Moedas.Valor
			end
			local dados = dadosJogador[jogador.UserId]
			if dados then
				dados.Moedas += Config.Moedas.Valor
			end

			task.delay(Config.Moedas.TempoRespawn, function()
				moeda.Transparency = 0
				moeda.CanCollide = true
				moeda:SetAttribute("Disponivel", true)
			end)
		end)
	end
end

-- Plataforma móvel: dois tweens encadeados criam o vaivém suave.
local movel = root:WaitForChild("Plataforma4") :: Part
local infoTween = TweenInfo.new(Config.Movel.Duracao, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local paraFim = TweenService:Create(movel, infoTween, { Position = Config.Movel.Fim })
local paraInicio = TweenService:Create(movel, infoTween, { Position = Config.Movel.Inicio })
paraFim.Completed:Connect(function()
	paraInicio:Play()
end)
paraInicio.Completed:Connect(function()
	paraFim:Play()
end)
task.delay(1, function()
	paraFim:Play()
end)

-- Animação contínua: moedas giratórias e barra do penúltimo estágio.
local barra = root:WaitForChild("BarraGiratoria") :: Part
local centro = barra.Position
local angulo = 0
RunService.Heartbeat:Connect(function(dt)
	angulo += Config.Barra.Velocidade * dt
	barra.CFrame = CFrame.new(centro) * CFrame.Angles(0, angulo, 0)

	for _, moeda in ipairs(moedasFolder:GetChildren()) do
		if moeda:IsA("BasePart") and moeda:GetAttribute("Disponivel") ~= false then
			local base = moeda:GetAttribute("Base") :: Vector3?
			if base then
				moeda.CFrame = CFrame.new(base) * CFrame.Angles(0, angulo * 2, 0) * CFrame.Angles(math.pi / 2, 0, 0)
			end
		end
	end
end)

-- Loja segura: nada do cliente é confiável, tudo é validado aqui.
lojaEvento.OnServerEvent:Connect(function(jogador, itemNome: string)
	if type(itemNome) ~= "string" then
		return
	end
	local item = Config.Loja[itemNome]
	if not item then
		lojaEvento:FireClient(jogador, itemNome, false, "Item inexistente")
		return
	end

	local dono = upgrades[jogador.UserId]
	if not dono then
		return
	end
	if dono[itemNome] then
		lojaEvento:FireClient(jogador, itemNome, false, "Voce ja possui esse upgrade")
		return
	end

	local stats = jogador:FindFirstChild("leaderstats") :: Folder?
	local carteira = stats and stats:FindFirstChild("Moedas") :: IntValue?
	if not carteira then
		return
	end
	if carteira.Value < item.Custo then
		lojaEvento:FireClient(jogador, itemNome, false, "Moedas insuficientes")
		return
	end

	-- Só desconta depois de todas as validações.
	carteira.Value -= item.Custo
	dono[itemNome] = true
	local dados = dadosJogador[jogador.UserId]
	if dados then
		dados.Moedas = carteira.Value
		dados.Upgrades[itemNome] = true
	end

	local personagem = jogador.Character
	if personagem then
		local humanoide = personagem:FindFirstChildOfClass("Humanoid")
		if humanoide then
			if item.WalkSpeed then
				humanoide.WalkSpeed = item.WalkSpeed
			end
			if item.JumpPower then
				humanoide.JumpPower = item.JumpPower
			end
		end
	end
	lojaEvento:FireClient(jogador, itemNome, true, "Compra realizada!")
end)

-- Botão "reiniciar" do HUD mata o jogador para renascer na fase atual.
reinicia.OnServerEvent:Connect(function(jogador)
	local personagem = jogador.Character
	if not personagem then
		return
	end
	local humanoide = personagem:FindFirstChildOfClass("Humanoid")
	if humanoide then
		humanoide.Health = 0
	end
end)
