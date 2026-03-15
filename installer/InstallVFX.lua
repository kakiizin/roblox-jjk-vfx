--[[
    ============================================================
    INSTALADOR AUTOMATICO - JJK VFX (Black Flash & Dismantle)
    ============================================================

    COMO USAR:
    1. Abra o Roblox Studio
    2. Abra a Command Bar (View > Command Bar)
    3. Cole TODO este script na Command Bar
    4. Pressione Enter
    5. Pronto! Todos os modulos serao criados automaticamente.

    O que este script faz:
    - Cria a pasta VFXModules em ReplicatedStorage
    - Cria todos os ModuleScripts (VFXConfig, VFXUtils, BlackFlashVFX, DismantleVFX, init)
    - Cria o VFXClient (LocalScript) em StarterPlayerScripts
    - Cria o VFXServer (ModuleScript) em ServerScriptService
    - Cria o ExampleUsage (Script) em ServerScriptService
    - Cria a pasta RemoteEvents em ReplicatedStorage

    Apos instalar, entre no modo Play e teste:
    B = Black Flash | N = Dismantle | M = Dismantle Cleave
    ============================================================
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterPlayerScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")

print("========================================")
print("  JJK VFX INSTALLER - Iniciando...")
print("========================================")

-- URLs do GitHub (raw content)
local BASE_URL = "https://raw.githubusercontent.com/kakiizin/roblox-jjk-vfx/devin/1773550341-jjk-vfx/src/"

local FILES = {
    {
        url = BASE_URL .. "ReplicatedStorage/VFXModules/VFXConfig.lua",
        parent = "ReplicatedStorage",
        folder = "VFXModules",
        name = "VFXConfig",
        scriptType = "ModuleScript",
    },
    {
        url = BASE_URL .. "ReplicatedStorage/VFXModules/VFXUtils.lua",
        parent = "ReplicatedStorage",
        folder = "VFXModules",
        name = "VFXUtils",
        scriptType = "ModuleScript",
    },
    {
        url = BASE_URL .. "ReplicatedStorage/VFXModules/BlackFlashVFX.lua",
        parent = "ReplicatedStorage",
        folder = "VFXModules",
        name = "BlackFlashVFX",
        scriptType = "ModuleScript",
    },
    {
        url = BASE_URL .. "ReplicatedStorage/VFXModules/DismantleVFX.lua",
        parent = "ReplicatedStorage",
        folder = "VFXModules",
        name = "DismantleVFX",
        scriptType = "ModuleScript",
    },
    {
        url = BASE_URL .. "ReplicatedStorage/VFXModules/init.lua",
        parent = "ReplicatedStorage",
        folder = "VFXModules",
        name = "VFXModules",
        scriptType = "ModuleScript",
        isInit = true,
    },
    {
        url = BASE_URL .. "StarterPlayerScripts/VFXClient.lua",
        parent = "StarterPlayerScripts",
        folder = nil,
        name = "VFXClient",
        scriptType = "LocalScript",
    },
    {
        url = BASE_URL .. "ServerScriptService/VFXServer.lua",
        parent = "ServerScriptService",
        folder = nil,
        name = "VFXServer",
        scriptType = "ModuleScript",
    },
    {
        url = BASE_URL .. "ServerScriptService/ExampleUsage.lua",
        parent = "ServerScriptService",
        folder = nil,
        name = "ExampleUsage",
        scriptType = "Script",
    },
}

-- Funcao para obter o parent correto
local function getParent(parentName)
    if parentName == "ReplicatedStorage" then
        return ReplicatedStorage
    elseif parentName == "ServerScriptService" then
        return ServerScriptService
    elseif parentName == "StarterPlayerScripts" then
        return StarterPlayerScripts
    end
    return nil
end

-- Funcao para criar ou obter pasta
local function getOrCreateFolder(parent, folderName)
    local folder = parent:FindFirstChild(folderName)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = folderName
        folder.Parent = parent
    end
    return folder
end

-- Funcao para baixar e criar script
local function downloadAndCreate(fileInfo)
    local success, source = pcall(function()
        return HttpService:GetAsync(fileInfo.url)
    end)

    if not success then
        warn("[INSTALLER] Erro ao baixar: " .. fileInfo.name .. " - " .. tostring(source))
        return false
    end

    local parent = getParent(fileInfo.parent)
    if not parent then
        warn("[INSTALLER] Parent nao encontrado: " .. fileInfo.parent)
        return false
    end

    -- Se tem folder, cria/obtém a pasta
    local targetParent = parent
    if fileInfo.folder then
        targetParent = getOrCreateFolder(parent, fileInfo.folder)
    end

    -- Para init.lua, o script substitui a pasta pelo ModuleScript
    if fileInfo.isInit then
        -- Remove folder existente e cria ModuleScript no lugar
        local existingFolder = parent:FindFirstChild(fileInfo.folder)
        if existingFolder then
            -- Move filhos para fora temporariamente
            local children = {}
            for _, child in ipairs(existingFolder:GetChildren()) do
                table.insert(children, child)
                child.Parent = parent
            end

            existingFolder:Destroy()

            -- Cria ModuleScript com o nome da pasta
            local moduleScript = Instance.new("ModuleScript")
            moduleScript.Name = fileInfo.folder
            moduleScript.Source = source
            moduleScript.Parent = parent

            -- Move filhos de volta para dentro do ModuleScript
            for _, child in ipairs(children) do
                child.Parent = moduleScript
            end

            print("[INSTALLER] Criado: " .. fileInfo.folder .. " (init ModuleScript com filhos)")
            return true
        end
    end

    -- Remove script existente com mesmo nome
    local existing = targetParent:FindFirstChild(fileInfo.name)
    if existing then
        existing:Destroy()
    end

    -- Cria o script
    local newScript = Instance.new(fileInfo.scriptType)
    newScript.Name = fileInfo.name
    newScript.Source = source
    newScript.Parent = targetParent

    print("[INSTALLER] Criado: " .. fileInfo.name .. " (" .. fileInfo.scriptType .. ")")
    return true
end

-- ============================================================
-- EXECUCAO PRINCIPAL
-- ============================================================

-- 1. Habilitar HttpService (necessario para baixar do GitHub)
local httpEnabled = HttpService.HttpEnabled
if not httpEnabled then
    pcall(function()
        HttpService.HttpEnabled = true
    end)
    print("[INSTALLER] HttpService habilitado!")
end

-- 2. Criar pasta RemoteEvents
local remoteEventsFolder = ReplicatedStorage:FindFirstChild("RemoteEvents")
if not remoteEventsFolder then
    remoteEventsFolder = Instance.new("Folder")
    remoteEventsFolder.Name = "RemoteEvents"
    remoteEventsFolder.Parent = ReplicatedStorage

    local blackFlashEvent = Instance.new("RemoteEvent")
    blackFlashEvent.Name = "BlackFlashEvent"
    blackFlashEvent.Parent = remoteEventsFolder

    local dismantleEvent = Instance.new("RemoteEvent")
    dismantleEvent.Name = "DismantleEvent"
    dismantleEvent.Parent = remoteEventsFolder

    print("[INSTALLER] RemoteEvents criados!")
end

-- 3. Criar pasta de efeitos no workspace
local effectsFolder = workspace:FindFirstChild("JJK_Effects")
if not effectsFolder then
    effectsFolder = Instance.new("Folder")
    effectsFolder.Name = "JJK_Effects"
    effectsFolder.Parent = workspace
    print("[INSTALLER] Pasta JJK_Effects criada no workspace!")
end

-- 4. Baixar e instalar todos os arquivos (exceto init primeiro)
local initFile = nil
local successCount = 0
local totalFiles = #FILES

for _, fileInfo in ipairs(FILES) do
    if fileInfo.isInit then
        initFile = fileInfo
    else
        local ok = downloadAndCreate(fileInfo)
        if ok then
            successCount = successCount + 1
        end
    end
end

-- 5. Instalar init.lua por ultimo (precisa que os filhos ja existam)
if initFile then
    local ok = downloadAndCreate(initFile)
    if ok then
        successCount = successCount + 1
    end
end

-- 6. Resultado
print("========================================")
if successCount == totalFiles then
    print("  INSTALACAO COMPLETA! (" .. successCount .. "/" .. totalFiles .. " arquivos)")
    print("")
    print("  Teclas de teste (modo Play):")
    print("    B = Black Flash")
    print("    N = Dismantle")
    print("    M = Dismantle Cleave")
    print("")
    print("  Divirta-se! :)")
else
    print("  INSTALACAO PARCIAL: " .. successCount .. "/" .. totalFiles .. " arquivos")
    print("  Verifique os erros acima.")
    print("  Certifique-se de que HttpService esta habilitado:")
    print("  Game Settings > Security > Allow HTTP Requests = ON")
end
print("========================================")
