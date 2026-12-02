--!strict
-- HUD da loja: saldo, botões de compra e retorno do servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local jogador = Players.LocalPlayer
local evento = ReplicatedStorage:WaitForChild("LojaEvento") :: RemoteEvent
local stats = jogador:WaitForChild("leaderstats") :: Folder
local carteira = stats:WaitForChild("Moedas") :: IntValue

local gui = Instance.new("ScreenGui")
gui.Name = "LojaHud"
gui.ResetOnSpawn = false
gui.Parent = jogador:WaitForChild("PlayerGui")

-- Painel discreto logo abaixo do HUD de fase.
local painel = Instance.new("Frame")
painel.Size = UDim2.new(0, 260, 0, 124)
painel.Position = UDim2.new(0.5, -130, 0, 62)
painel.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
painel.BackgroundTransparency = 0.35
painel.BorderSizePixel = 0
painel.Parent = gui

local saldo = Instance.new("TextLabel")
saldo.Size = UDim2.new(1, -20, 0, 24)
saldo.Position = UDim2.new(0, 10, 0, 6)
saldo.BackgroundTransparency = 1
saldo.Text = "Moedas: " .. carteira.Value
saldo.TextColor3 = Color3.fromRGB(255, 205, 70)
saldo.TextSize = 16
saldo.Font = Enum.Font.GothamSemibold
saldo.TextXAlignment = Enum.TextXAlignment.Left
saldo.Parent = painel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.new(0, 10, 0, 30)
status.BackgroundTransparency = 1
status.Text = ""
status.TextColor3 = Color3.fromRGB(200, 220, 245)
status.TextSize = 12
status.Font = Enum.Font.Gotham
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = painel

-- Botões enviam apenas o nome do item; valores vêm da config do servidor.
local function botao(nome: string, texto: string, y: number): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -20, 0, 28)
	b.Position = UDim2.new(0, 10, 0, y)
	b.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
	b.BackgroundTransparency = 0.25
	b.Text = texto
	b.TextColor3 = Color3.fromRGB(235, 240, 250)
	b.TextSize = 13
	b.Font = Enum.Font.Gotham
	b.Parent = painel
	b.MouseButton1Click:Connect(function()
		evento:FireServer(nome)
	end)
	return b
end

local botaoVelocidade = botao("VelocidadeExtra", "Velocidade extra - 50 moedas", 54)
local botaoPulo = botao("SuperPulo", "Super pulo - 80 moedas", 88)

-- Saldo em tempo real pelo leaderstats.
carteira:GetPropertyChangedSignal("Value"):Connect(function()
	saldo.Text = "Moedas: " .. carteira.Value
end)

-- Confirmação (ou erro) vem sempre do servidor.
evento.OnClientEvent:Connect(function(item: string, ok: boolean, mensagem: string)
	status.Text = mensagem
	if ok then
		if item == "VelocidadeExtra" then
			botaoVelocidade.Visible = false
		elseif item == "SuperPulo" then
			botaoPulo.Visible = false
		end
	end
end)
