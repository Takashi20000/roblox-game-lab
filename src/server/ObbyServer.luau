--!strict
-- Servidor do Obby: leaderstats, checkpoints, morte e obstáculos.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("ObbyConfig"))
local Builder = require(Shared:WaitForChild("ObbyBuilder"))

-- Garante que o curso exista mesmo em um clone fresco do repositório.
if not workspace:FindFirstChild("Obby") then
	Builder.build()
end

local root = workspace:WaitForChild("Obby") :: Folder

-- Eventos usados pela interface do cliente.
local atualizaFase = Instance.new("RemoteEvent")
atualizaFase.Name = "FaseAtualizada"
atualizaFase.Parent = ReplicatedStorage

local reinicia = Instance.new("RemoteEvent")
reinicia.Name = "ReiniciarFase"
reinicia.Parent = ReplicatedStorage

-- Fase atual de cada jogador, indexada pelo userId.
local fases: { [number]: number } = {}

-- Retorna o humanoide de um objeto que tocou uma peça.
local function humanoideDe(objeto: Instance): Humanoid?
	local pai = objeto.Parent
	if not pai then
		return nil
	end
	return pai:FindFirstChildOfClass("Humanoid")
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

-- Atualiza leaderstats e avisa a interface ao trocar de fase.
local function aplicarFase(jogador: Player, fase: number)
	fases[jogador.UserId] = fase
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
	fases[jogador.UserId] = 1

	-- leaderstats padrão exigido pelo placar do Roblox.
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = jogador
	local fase = Instance.new("IntValue")
	fase.Name = "Fase"
	fase.Value = 1
	fase.Parent = stats

	jogador.CharacterAdded:Connect(function(personagem)
		local humanoide = personagem:WaitForChild("Humanoid") :: Humanoid
		humanoide.Died:Connect(function()
			-- Toda morte renasce no último checkpoint, não no SpawnLocation.
			task.defer(irParaCheckpoint, jogador)
		end)
		-- Entrar no jogo também começa no checkpoint atual.
		task.defer(irParaCheckpoint, jogador)
	end)

	atualizaFase:FireClient(jogador, 1, Config.TotalFases)
end)

Players.PlayerRemoving:Connect(function(jogador)
	fases[jogador.UserId] = nil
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

-- Barra giratória: rotação contínua em torno do próprio centro.
local barra = root:WaitForChild("BarraGiratoria") :: Part
local centro = barra.Position
local angulo = 0
RunService.Heartbeat:Connect(function(dt)
	angulo += Config.Barra.Velocidade * dt
	barra.CFrame = CFrame.new(centro) * CFrame.Angles(0, angulo, 0)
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
