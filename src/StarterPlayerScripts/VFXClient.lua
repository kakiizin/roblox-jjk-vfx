--[[
    VFXClient.lua (LocalScript)
    Script do lado do cliente que escuta eventos do servidor
    e dispara os efeitos visuais (VFX) localmente.

    COMO USAR:
    1. Coloque este script em StarterPlayerScripts como LocalScript
    2. Os modulos de VFX devem estar em ReplicatedStorage.VFXModules
    3. O servidor dispara RemoteEvents e este script cria os efeitos

    ESTRUTURA ESPERADA:
    - ReplicatedStorage
        - VFXModules
            - BlackFlashVFX
            - DismantleVFX
            - VFXUtils
            - VFXConfig
        - RemoteEvents
            - BlackFlashEvent (RemoteEvent)
            - DismantleEvent (RemoteEvent)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

------------------------------------------------------------------------
-- CARREGAR MODULOS
------------------------------------------------------------------------
local VFXModules = ReplicatedStorage:WaitForChild("VFXModules")
local BlackFlashVFX = require(VFXModules:WaitForChild("BlackFlashVFX"))
local DismantleVFX = require(VFXModules:WaitForChild("DismantleVFX"))
local VFXUtils = require(VFXModules:WaitForChild("VFXUtils"))

------------------------------------------------------------------------
-- CRIAR PASTA DE EFEITOS NO WORKSPACE
------------------------------------------------------------------------
VFXUtils.getEffectsFolder()

------------------------------------------------------------------------
-- ESPERAR REMOTE EVENTS
------------------------------------------------------------------------
local remoteEventsFolder = ReplicatedStorage:WaitForChild("RemoteEvents", 10)

if not remoteEventsFolder then
    warn("[VFXClient] Pasta RemoteEvents nao encontrada em ReplicatedStorage. Criando...")
    remoteEventsFolder = Instance.new("Folder")
    remoteEventsFolder.Name = "RemoteEvents"
    remoteEventsFolder.Parent = ReplicatedStorage
end

------------------------------------------------------------------------
-- CONECTAR EVENTOS - BLACK FLASH
------------------------------------------------------------------------
local blackFlashEvent = remoteEventsFolder:WaitForChild("BlackFlashEvent", 5)
if blackFlashEvent then
    blackFlashEvent.OnClientEvent:Connect(function(data)
        local position = data.Position
        local direction = data.Direction
        local intensity = data.Intensity or 1
        local variant = data.Variant or "normal"

        if variant == "charged" then
            BlackFlashVFX.playCharged(position, direction)
        elseif variant == "preview" then
            BlackFlashVFX.preview(position)
        else
            BlackFlashVFX.play(position, direction, intensity)
        end
    end)
    print("[VFXClient] BlackFlashEvent conectado com sucesso!")
else
    warn("[VFXClient] BlackFlashEvent nao encontrado. Efeito pode ser chamado diretamente via modulo.")
end

------------------------------------------------------------------------
-- CONECTAR EVENTOS - DISMANTLE
------------------------------------------------------------------------
local dismantleEvent = remoteEventsFolder:WaitForChild("DismantleEvent", 5)
if dismantleEvent then
    dismantleEvent.OnClientEvent:Connect(function(data)
        local position = data.Position
        local direction = data.Direction
        local intensity = data.Intensity or 1
        local variant = data.Variant or "normal"

        if variant == "targeted" then
            DismantleVFX.playTargeted(data.Origin, data.Target, intensity)
        elseif variant == "cleave" then
            DismantleVFX.playCleave(position, direction, intensity)
        elseif variant == "preview" then
            DismantleVFX.preview(position)
        else
            DismantleVFX.play(position, direction, intensity)
        end
    end)
    print("[VFXClient] DismantleEvent conectado com sucesso!")
else
    warn("[VFXClient] DismantleEvent nao encontrado. Efeito pode ser chamado diretamente via modulo.")
end

------------------------------------------------------------------------
-- ATALHOS DE TESTE (apenas em Studio / modo teste)
------------------------------------------------------------------------
local UserInputService = game:GetService("UserInputService")

-- Tecla B = Black Flash na posicao do personagem
-- Tecla N = Dismantle na posicao do personagem
-- Tecla M = Dismantle Cleave na posicao do personagem

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end

    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local position = hrp.Position + hrp.CFrame.LookVector * 5
    local direction = hrp.CFrame.LookVector

    if input.KeyCode == Enum.KeyCode.B then
        print("[VFXClient] Teste: Black Flash!")
        BlackFlashVFX.play(position, direction, 1)
    elseif input.KeyCode == Enum.KeyCode.N then
        print("[VFXClient] Teste: Dismantle!")
        DismantleVFX.play(position, direction, 1)
    elseif input.KeyCode == Enum.KeyCode.M then
        print("[VFXClient] Teste: Dismantle Cleave!")
        DismantleVFX.playCleave(position, direction, 1.5)
    end
end)

print("[VFXClient] VFX Client carregado! Teclas de teste: B=BlackFlash, N=Dismantle, M=Cleave")
