--[[
    ExampleUsage.lua (Script - Servidor)
    Exemplo de como usar o sistema de VFX em um jogo.

    Este script demonstra:
    - Como disparar Black Flash quando um jogador ataca
    - Como disparar Dismantle em uma direcao
    - Como usar variantes (charged, cleave, targeted)

    NOTA: Este eh um exemplo. Adapte para o seu sistema de combate!
]]

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Carrega o modulo do servidor
local VFXServer = require(ServerScriptService:WaitForChild("VFXServer"))

------------------------------------------------------------------------
-- EXEMPLO 1: Black Flash ao clicar (RemoteEvent do cliente)
------------------------------------------------------------------------

-- Cria RemoteEvent para o jogador solicitar ataque
local attackEvent = Instance.new("RemoteEvent")
attackEvent.Name = "AttackEvent"
attackEvent.Parent = ReplicatedStorage:WaitForChild("RemoteEvents")

attackEvent.OnServerEvent:Connect(function(player, attackType)
    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local position = hrp.Position + hrp.CFrame.LookVector * 5
    local direction = hrp.CFrame.LookVector

    if attackType == "BlackFlash" then
        -- Black Flash normal
        VFXServer.fireBlackFlash(position, direction, 1)

    elseif attackType == "BlackFlashCharged" then
        -- Black Flash carregado (mais intenso)
        VFXServer.fireBlackFlashCharged(position, direction)

    elseif attackType == "Dismantle" then
        -- Dismantle na area
        VFXServer.fireDismantle(position, direction, 1)

    elseif attackType == "DismantleCleave" then
        -- Dismantle Cleave (massivo)
        VFXServer.fireDismantleCleave(position, direction, 1.5)

    elseif attackType == "DismantleTargeted" then
        -- Dismantle direcionado (precisa de target)
        -- Neste exemplo, usa a posicao 20 studs a frente
        local targetPos = hrp.Position + hrp.CFrame.LookVector * 20
        VFXServer.fireDismantleTargeted(position, targetPos, 1)
    end
end)

------------------------------------------------------------------------
-- EXEMPLO 2: VFX automatico quando jogador entra
------------------------------------------------------------------------
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        -- Espera o personagem carregar
        local hrp = character:WaitForChild("HumanoidRootPart", 5)
        if not hrp then return end

        -- Preview do efeito quando o jogador spawna (opcional)
        task.delay(2, function()
            if hrp and hrp.Parent then
                local pos = hrp.Position + Vector3.new(0, 3, 0)
                VFXServer.fireBlackFlash(pos, Vector3.new(0, 1, 0), 0.5, "preview")
            end
        end)
    end)
end)

print("[ExampleUsage] Script de exemplo carregado!")
print("[ExampleUsage] Use o AttackEvent com os tipos: BlackFlash, BlackFlashCharged, Dismantle, DismantleCleave, DismantleTargeted")
