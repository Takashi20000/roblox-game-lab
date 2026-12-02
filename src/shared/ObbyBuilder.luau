--!strict
-- Constrói o curso 3D no Workspace a partir da configuração compartilhada.
local Config = require(script.Parent.ObbyConfig)

local Builder = {}

-- Fábrica curta de peças: mantém todas as plataformas com o mesmo padrão.
local function parte(nome: string, pos: Vector3, tam: Vector3, cor: Color3): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Position = pos
	p.Size = tam
	p.Color = cor
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	return p
end

function Builder.build(): Folder
	-- Apaga o curso anterior para nunca duplicar peças ao reconstruir.
	local antigo = workspace:FindFirstChild("Obby")
	if antigo then
		antigo:Destroy()
	end

	local root = Instance.new("Folder")
	root.Name = "Obby"
	root.Parent = workspace

	-- Oito plataformas sequenciais, cada uma com seu checkpoint numerado.
	for i, pos in ipairs(Config.Plataformas) do
		local tamanho = if i == Config.Barra.Fase
			then Vector3.new(18, 1, 18)
			else Config.TamanhoPlataforma

		local plataforma = parte("Plataforma" .. i, pos, tamanho, Color3.fromRGB(90, 160, 255))
		plataforma.Parent = root

		-- Checkpoint translúcido guarda o número da fase como atributo.
		local cp = parte("Checkpoint" .. i, pos + Vector3.new(0, 2, 0), Vector3.new(6, 0.4, 6), Color3.fromRGB(70, 255, 150))
		cp.Transparency = 0.4
		cp.Material = Enum.Material.Neon
		cp:SetAttribute("Fase", i)
		cp.Parent = root
	end

	-- Blocos de lava: contato letal entre as plataformas.
	for i, info in ipairs(Config.Lava) do
		local bloco = parte("Lava" .. i, info.Centro, info.Tamanho, Color3.fromRGB(255, 60, 40))
		bloco.Material = Enum.Material.Neon
		bloco.Parent = root
	end

	-- Barra giratória no penúltimo estágio.
	local centroBarra = Config.Plataformas[Config.Barra.Fase] + Vector3.new(0, Config.Barra.Altura, 0)
	local barra = parte("BarraGiratoria", centroBarra, Vector3.new(2, 1, Config.Barra.Comprimento), Color3.fromRGB(255, 200, 70))
	barra.Material = Enum.Material.Neon
	barra.Parent = root

	-- Moedas douradas: duas por plataforma, com posição base salva para girar.
	local moedas = Instance.new("Folder")
	moedas.Name = "Moedas"
	moedas.Parent = root

	for i, pos in ipairs(Config.Plataformas) do
		for j, offset in ipairs(Config.Moedas.Offsets) do
			local base = pos + offset
			local moeda = Instance.new("Part")
			moeda.Name = "Moeda_" .. i .. "_" .. j
			moeda.Shape = Enum.PartType.Cylinder
			moeda.Size = Vector3.new(2, 0.35, 2)
			moeda.Color = Color3.fromRGB(255, 200, 40)
			moeda.Material = Enum.Material.Neon
			moeda.Anchored = true
			moeda.CanCollide = true
			moeda.CFrame = CFrame.new(base) * CFrame.Angles(math.pi / 2, 0, 0)
			moeda:SetAttribute("Base", base)
			moeda:SetAttribute("Disponivel", true)
			moeda.Parent = moedas
		end
	end

	return root
end

return Builder
