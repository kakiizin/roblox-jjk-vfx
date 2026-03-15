--[[
    VFXServer.lua (Script - Servidor)
    Script do lado do servidor que gerencia os RemoteEvents
    e coordena os efeitos visuais entre todos os clientes.

    COMO USAR:
    1. Coloque este script em ServerScriptService como Script
    2. Ele cria automaticamente os RemoteEvents necessarios
    3. Use as funcoes exportadas para disparar VFX de qualquer script do servidor

    EXEMPLO DE USO EM OUTRO SCRIPT DO SERVIDOR:
        local VFXServer = require(ServerScriptService.VFXServer)
        VFXServer.fireBlackFlash(position, direction, intensity)
        VFXServer.fireDismantle(position, direction, intensity)
        VFXServer.fireDismantleTargeted(origin, target, intensity)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local VFXServer = {}

------------------------------------------------------------------------
-- CRIAR PASTA DE REMOTE EVENTS
------------------------------------------------------------------------
local remoteEventsFolder = ReplicatedStorage:FindFirstChild("RemoteEvents")
if not remoteEventsFolder then
    remoteEventsFolder = Instance.new("Folder")
    remoteEventsFolder.Name = "RemoteEvents"
    remoteEventsFolder.Parent = ReplicatedStorage
end

------------------------------------------------------------------------
-- CRIAR REMOTE EVENTS
------------------------------------------------------------------------
local function createRemoteEvent(name)
    local event = remoteEventsFolder:FindFirstChild(name)
    if not event then
        event = Instance.new("RemoteEvent")
        event.Name = name
        event.Parent = remoteEventsFolder
    end
    return event
end

local BlackFlashEvent = createRemoteEvent("BlackFlashEvent")
local DismantleEvent = createRemoteEvent("DismantleEvent")

------------------------------------------------------------------------
-- FUNCOES PARA DISPARAR VFX PARA TODOS OS CLIENTES
------------------------------------------------------------------------

-- Dispara Black Flash para todos os clientes
function VFXServer.fireBlackFlash(position, direction, intensity, variant)
    BlackFlashEvent:FireAllClients({
        Position = position,
        Direction = direction or Vector3.new(0, 1, 0),
        Intensity = intensity or 1,
        Variant = variant or "normal",
    })
end

-- Dispara Black Flash Carregado para todos os clientes
function VFXServer.fireBlackFlashCharged(position, direction)
    VFXServer.fireBlackFlash(position, direction, 1, "charged")
end

-- Dispara Dismantle para todos os clientes
function VFXServer.fireDismantle(position, direction, intensity, variant)
    DismantleEvent:FireAllClients({
        Position = position,
        Direction = direction or Vector3.new(0, 0, -1),
        Intensity = intensity or 1,
        Variant = variant or "normal",
    })
end

-- Dispara Dismantle Direcionado (de um ponto a outro)
function VFXServer.fireDismantleTargeted(origin, target, intensity)
    DismantleEvent:FireAllClients({
        Position = origin,
        Origin = origin,
        Target = target,
        Intensity = intensity or 1,
        Variant = "targeted",
    })
end

-- Dispara Dismantle Cleave (versao massiva)
function VFXServer.fireDismantleCleave(position, direction, intensity)
    VFXServer.fireDismantle(position, direction, intensity or 1.5, "cleave")
end

------------------------------------------------------------------------
-- FUNCOES PARA DISPARAR VFX PARA UM JOGADOR ESPECIFICO
------------------------------------------------------------------------

function VFXServer.fireBlackFlashForPlayer(player, position, direction, intensity, variant)
    BlackFlashEvent:FireClient(player, {
        Position = position,
        Direction = direction or Vector3.new(0, 1, 0),
        Intensity = intensity or 1,
        Variant = variant or "normal",
    })
end

function VFXServer.fireDismantleForPlayer(player, position, direction, intensity, variant)
    DismantleEvent:FireClient(player, {
        Position = position,
        Direction = direction or Vector3.new(0, 0, -1),
        Intensity = intensity or 1,
        Variant = variant or "normal",
    })
end

------------------------------------------------------------------------
-- LOG
------------------------------------------------------------------------
print("[VFXServer] Sistema de VFX do servidor carregado!")
print("[VFXServer] RemoteEvents criados: BlackFlashEvent, DismantleEvent")

return VFXServer
