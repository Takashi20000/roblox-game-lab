--!strict
-- HUD discreto no topo: mostra a fase atual e permite reiniciar.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local jogador = Players.LocalPlayer
local atualizaFase = ReplicatedStorage:WaitForChild("FaseAtualizada") :: RemoteEvent
local reinicia = ReplicatedStorage:WaitForChild("ReiniciarFase") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "ObbyHud"
gui.ResetOnSpawn = false
gui.Parent = jogador:WaitForChild("PlayerGui")

-- Painel translúcido ancorado no topo da tela.
local painel = Instance.new("Frame")
painel.Size = UDim2.new(0, 260, 0, 44)
painel.Position = UDim2.new(0.5, -130, 0, 12)
painel.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
painel.BackgroundTransparency = 0.35
painel.BorderSizePixel = 0
painel.Parent = gui

-- Texto da fase, atualizado em tempo real pelo servidor.
local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -96, 1, 0)
titulo.Position = UDim2.new(0, 12, 0, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "Fase 1 / 8"
titulo.TextColor3 = Color3.fromRGB(240, 245, 255)
titulo.TextSize = 20
titulo.Font = Enum.Font.GothamSemibold
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = painel

-- Botão pequeno para o jogador preso voltar ao checkpoint.
local botao = Instance.new("TextButton")
botao.Size = UDim2.new(0, 78, 0, 28)
botao.Position = UDim2.new(1, -86, 0.5, -14)
botao.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
botao.BackgroundTransparency = 0.25
botao.Text = "Reiniciar"
botao.TextColor3 = Color3.fromRGB(220, 230, 245)
botao.TextSize = 13
botao.Font = Enum.Font.Gotham
botao.Parent = painel

botao.MouseButton1Click:Connect(function()
	reinicia:FireServer()
end)

-- Sincroniza o texto sempre que o servidor informar nova fase.
atualizaFase.OnClientEvent:Connect(function(fase: number, total: number)
	titulo.Text = "Fase " .. fase .. " / " .. total
end)
