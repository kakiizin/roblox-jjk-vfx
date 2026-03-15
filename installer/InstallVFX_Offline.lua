-- ============================================================
-- INSTALADOR OFFLINE - JJK VFX (Black Flash & Dismantle)
-- Cole TUDO na Command Bar do Roblox Studio e pressione Enter
-- NAO precisa de internet / HttpService!
-- ============================================================
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SP = game:GetService("StarterPlayer")
local SPS = SP:WaitForChild("StarterPlayerScripts")
print("=== JJK VFX INSTALLER - Iniciando... ===")
local function createScript(parent, name, className, source)
    local existing = parent:FindFirstChild(name)
    if existing then existing:Destroy() end
    local s = Instance.new(className)
    s.Name = name
    s.Source = source
    s.Parent = parent
    print("[INSTALLER] Criado: " .. name .. " (" .. className .. ")")
    return s
end
-- 1. Criar pasta JJK_Effects
if not workspace:FindFirstChild("JJK_Effects") then
    local f = Instance.new("Folder") f.Name = "JJK_Effects" f.Parent = workspace
end
-- 2. Criar RemoteEvents
local reFolder = RS:FindFirstChild("RemoteEvents")
if not reFolder then
    reFolder = Instance.new("Folder") reFolder.Name = "RemoteEvents" reFolder.Parent = RS
end
if not reFolder:FindFirstChild("BlackFlashEvent") then
    local e = Instance.new("RemoteEvent") e.Name = "BlackFlashEvent" e.Parent = reFolder
end
if not reFolder:FindFirstChild("DismantleEvent") then
    local e = Instance.new("RemoteEvent") e.Name = "DismantleEvent" e.Parent = reFolder
end
-- 3. Criar VFXModules (ModuleScript principal com filhos)
local existingVM = RS:FindFirstChild("VFXModules")
if existingVM then existingVM:Destroy() end
local vfxModules = Instance.new("ModuleScript")
vfxModules.Name = "VFXModules"
vfxModules.Source = [==[
local VFXModules = {}
VFXModules.BlackFlash = require(script.BlackFlashVFX)
VFXModules.Dismantle = require(script.DismantleVFX)
VFXModules.Utils = require(script.VFXUtils)
VFXModules.Config = require(script.VFXConfig)
return VFXModules
]==]
vfxModules.Parent = RS
print("[INSTALLER] Criado: VFXModules (ModuleScript)")
-- 3a. VFXConfig
createScript(vfxModules, "VFXConfig", "ModuleScript", [==[
local VFXConfig = {}
VFXConfig.General = {
    EffectsFolder = "JJK_Effects",
    DebrisLifetime = 2,
    MaxParticlesPerEffect = 200,
}
VFXConfig.BlackFlash = {
    FlashDuration = 0.18,
    FlashMaxSize = Vector3.new(6, 6, 6),
    FlashColor = Color3.fromRGB(0, 0, 0),
    FlashInnerColor = Color3.fromRGB(255, 50, 50),
    LightningColor = Color3.fromRGB(10, 10, 10),
    LightningBranchCount = 6,
    LightningSegments = 8,
    LightningDuration = 0.25,
    LightningThickness = 0.15,
    ParticleColor1 = Color3.fromRGB(0, 0, 0),
    ParticleColor2 = Color3.fromRGB(80, 0, 0),
    ParticleRate = 120,
    ParticleLifetime = NumberRange.new(0.2, 0.5),
    ParticleSpeed = NumberRange.new(8, 15),
    ParticleSize = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(0.3, 0.8),
        NumberSequenceKeypoint.new(1, 0),
    }),
    ShockwaveMaxSize = Vector3.new(20, 20, 0.3),
    ShockwaveDuration = 0.3,
    ShockwaveColor = Color3.fromRGB(20, 0, 0),
    ScreenShakeDuration = 0.35,
    ScreenShakeMagnitude = 8,
    HitStopDuration = 0.06,
    ZoomPunchIntensity = 8,
    ZoomPunchDuration = 0.15,
    SpeedlineCount = 12,
    SpeedlineLength = 6,
    SpeedlineColor = Color3.fromRGB(30, 0, 0),
    PointLightColor = Color3.fromRGB(255, 30, 30),
    PointLightBrightness = 8,
    PointLightRange = 25,
    ImpactSoundId = "rbxassetid://9125402735",
    ChargeSoundId = "rbxassetid://9125402735",
}
VFXConfig.Dismantle = {
    SlashCount = 5,
    SlashColor = Color3.fromRGB(200, 0, 0),
    SlashGlowColor = Color3.fromRGB(255, 50, 50),
    SlashThickness = 0.08,
    SlashLength = NumberRange.new(8, 15),
    SlashDuration = 0.2,
    SlashSpread = 12,
    DebrisColor1 = Color3.fromRGB(80, 80, 80),
    DebrisColor2 = Color3.fromRGB(40, 40, 40),
    DebrisCount = 30,
    DebrisSize = NumberRange.new(0.2, 0.8),
    DebrisLifetime = NumberRange.new(0.5, 1.5),
    CutMarkColor = Color3.fromRGB(150, 0, 0),
    CutMarkDuration = 3,
    WaveColor = Color3.fromRGB(180, 0, 0),
    WaveDuration = 0.25,
    WaveMaxSize = Vector3.new(15, 0.2, 15),
    RedParticleRate = 80,
    RedParticleLifetime = NumberRange.new(0.3, 0.8),
    RedParticleSpeed = NumberRange.new(3, 8),
    RedParticleColor = Color3.fromRGB(255, 20, 20),
    ScreenShakeDuration = 0.25,
    ScreenShakeMagnitude = 5,
    SlashLightColor = Color3.fromRGB(255, 0, 0),
    SlashLightBrightness = 4,
    SlashLightRange = 15,
    SlashSoundId = "rbxassetid://9125402735",
    ImpactSoundId = "rbxassetid://9125402735",
}
return VFXConfig
]==])
-- 3b. VFXUtils
createScript(vfxModules, "VFXUtils", "ModuleScript", [==[
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local VFXUtils = {}
function VFXUtils.getEffectsFolder()
    local folder = workspace:FindFirstChild("JJK_Effects")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "JJK_Effects"
        folder.Parent = workspace
    end
    return folder
end
function VFXUtils.createPart(properties)
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    if properties then
        for key, value in pairs(properties) do
            part[key] = value
        end
    end
    part.Parent = VFXUtils.getEffectsFolder()
    return part
end
function VFXUtils.createBall(position, size, color)
    return VFXUtils.createPart({
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(size, size, size),
        Position = position,
        Color = color or Color3.new(1, 1, 1),
        Transparency = 0,
    })
end
function VFXUtils.createBlock(cframe, size, color)
    return VFXUtils.createPart({
        Size = size or Vector3.new(1, 1, 1),
        CFrame = cframe,
        Color = color or Color3.new(1, 1, 1),
        Transparency = 0,
    })
end
function VFXUtils.createCylinder(cframe, size, color)
    return VFXUtils.createPart({
        Shape = Enum.PartType.Cylinder,
        Size = size or Vector3.new(1, 1, 1),
        CFrame = cframe,
        Color = color or Color3.new(1, 1, 1),
        Transparency = 0,
    })
end
function VFXUtils.tweenAndDestroy(instance, tweenInfo, goals, extraDelay)
    extraDelay = extraDelay or 0
    local tween = TweenService:Create(instance, tweenInfo, goals)
    tween:Play()
    Debris:AddItem(instance, tweenInfo.Time + extraDelay)
    return tween
end
function VFXUtils.quickTween(instance, duration, goals, easingStyle, easingDirection)
    easingStyle = easingStyle or Enum.EasingStyle.Quad
    easingDirection = easingDirection or Enum.EasingDirection.Out
    local info = TweenInfo.new(duration, easingStyle, easingDirection)
    local tween = TweenService:Create(instance, info, goals)
    tween:Play()
    return tween
end
local shakeConnection = nil
function VFXUtils.screenShake(duration, magnitude, frequency)
    frequency = frequency or 25
    local camera = workspace.CurrentCamera
    if not camera then return end
    if shakeConnection then
        shakeConnection:Disconnect()
        shakeConnection = nil
    end
    local startTime = os.clock()
    shakeConnection = RunService.RenderStepped:Connect(function()
        local elapsed = os.clock() - startTime
        if elapsed >= duration then
            shakeConnection:Disconnect()
            shakeConnection = nil
            return
        end
        local decay = 1 - (elapsed / duration)
        local shake = magnitude * decay
        local offsetX = (math.random() - 0.5) * 2 * shake
        local offsetY = (math.random() - 0.5) * 2 * shake
        local offsetZ = (math.random() - 0.5) * shake * 0.5
        camera.CFrame = camera.CFrame * CFrame.new(offsetX, offsetY, offsetZ)
    end)
end
function VFXUtils.hitStop(duration)
    duration = duration or 0.05
    local player = Players.LocalPlayer
    if not player then return end
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        track:AdjustSpeed(0.01)
    end
    task.delay(duration, function()
        if animator and animator.Parent then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                track:AdjustSpeed(1)
            end
        end
    end)
end
function VFXUtils.zoomPunch(intensity, duration)
    intensity = intensity or 5
    duration = duration or 0.12
    local camera = workspace.CurrentCamera
    if not camera then return end
    local originalFOV = camera.FieldOfView
    VFXUtils.quickTween(camera, duration * 0.3, {
        FieldOfView = originalFOV - intensity
    }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    task.delay(duration * 0.3, function()
        VFXUtils.quickTween(camera, duration * 0.7, {
            FieldOfView = originalFOV
        })
    end)
end
function VFXUtils.playSound(parent, soundId, volume, playbackSpeed)
    volume = volume or 1
    playbackSpeed = playbackSpeed or 1
    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Volume = volume
    sound.PlaybackSpeed = playbackSpeed
    sound.Parent = parent or workspace
    sound:Play()
    Debris:AddItem(sound, sound.TimeLength / playbackSpeed + 1)
    return sound
end
function VFXUtils.createPointLight(parent, color, brightness, lightRange, duration)
    local light = Instance.new("PointLight")
    light.Color = color
    light.Brightness = brightness
    light.Range = lightRange
    light.Parent = parent
    if duration then
        task.delay(duration * 0.5, function()
            VFXUtils.quickTween(light, duration * 0.5, { Brightness = 0 })
        end)
        Debris:AddItem(light, duration)
    end
    return light
end
function VFXUtils.createQuickEmitter(parent, config)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Color = config.Color or ColorSequence.new(Color3.new(1, 1, 1))
    emitter.Size = config.Size or NumberSequence.new(1)
    emitter.Transparency = config.Transparency or NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Lifetime = config.Lifetime or NumberRange.new(0.5, 1)
    emitter.Rate = config.Rate or 50
    emitter.Speed = config.Speed or NumberRange.new(2, 5)
    emitter.SpreadAngle = config.SpreadAngle or Vector2.new(180, 180)
    emitter.Acceleration = config.Acceleration or Vector3.new(0, 0, 0)
    emitter.EmissionDirection = config.EmissionDirection or Enum.NormalId.Top
    emitter.RotSpeed = config.RotSpeed or NumberRange.new(-180, 180)
    emitter.Rotation = config.Rotation or NumberRange.new(0, 360)
    emitter.LightEmission = config.LightEmission or 0
    emitter.LightInfluence = config.LightInfluence or 1
    if config.Texture then emitter.Texture = config.Texture end
    emitter.Parent = parent
    return emitter
end
function VFXUtils.randomInSphere(radius)
    local theta = math.random() * math.pi * 2
    local phi = math.acos(2 * math.random() - 1)
    local r = radius * math.random() ^ (1/3)
    return Vector3.new(
        r * math.sin(phi) * math.cos(theta),
        r * math.sin(phi) * math.sin(theta),
        r * math.cos(phi)
    )
end
function VFXUtils.lerp(a, b, t)
    return a + (b - a) * t
end
function VFXUtils.cleanEffectsFolder()
    local folder = workspace:FindFirstChild("JJK_Effects")
    if folder then folder:ClearAllChildren() end
end
return VFXUtils
]==])
-- 3c. BlackFlashVFX
createScript(vfxModules, "BlackFlashVFX", "ModuleScript", [==[
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local VFXUtils = require(script.Parent.VFXUtils)
local VFXConfig = require(script.Parent.VFXConfig)
local BlackFlashVFX = {}
local cfg = VFXConfig.BlackFlash
local function createMainFlash(position, intensity)
    local innerFlash = VFXUtils.createBall(position, 0.1, cfg.FlashInnerColor)
    innerFlash.Material = Enum.Material.Neon
    innerFlash.Transparency = 0.2
    VFXUtils.tweenAndDestroy(innerFlash,
        TweenInfo.new(cfg.FlashDuration * 0.6, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        { Size = cfg.FlashMaxSize * 0.4 * intensity, Transparency = 1 })
    local outerFlash = VFXUtils.createBall(position, 0.2, cfg.FlashColor)
    outerFlash.Material = Enum.Material.Neon
    outerFlash.Transparency = 0
    VFXUtils.tweenAndDestroy(outerFlash,
        TweenInfo.new(cfg.FlashDuration, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        { Size = cfg.FlashMaxSize * intensity, Transparency = 1 })
    VFXUtils.createPointLight(outerFlash, cfg.PointLightColor, cfg.PointLightBrightness * intensity, cfg.PointLightRange * intensity, cfg.FlashDuration + 0.1)
end
local function createLightningBranch(origin, direction, intensity)
    local segmentCount = cfg.LightningSegments
    local segmentLength = (1.5 * intensity) / segmentCount
    local currentPos = origin
    local currentDir = direction.Unit
    local parts = {}
    for i = 1, segmentCount do
        local jitter = VFXUtils.randomInSphere(0.8)
        local nextDir = (currentDir + jitter * 0.5).Unit
        local nextPos = currentPos + nextDir * segmentLength
        local midpoint = (currentPos + nextPos) / 2
        local distance = (nextPos - currentPos).Magnitude
        local segment = VFXUtils.createPart({
            Size = Vector3.new(cfg.LightningThickness * intensity, cfg.LightningThickness * intensity, distance),
            CFrame = CFrame.lookAt(midpoint, nextPos),
            Color = cfg.LightningColor, Material = Enum.Material.Neon, Transparency = 0,
        })
        table.insert(parts, segment)
        currentPos = nextPos
        currentDir = nextDir
    end
    for idx, part in ipairs(parts) do
        task.delay(idx * 0.01, function()
            VFXUtils.tweenAndDestroy(part,
                TweenInfo.new(cfg.LightningDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Transparency = 1, Size = part.Size * Vector3.new(0.3, 0.3, 1.2) })
        end)
    end
end
local function createLightningBurst(position, intensity)
    for i = 1, cfg.LightningBranchCount do
        local angle = (i / cfg.LightningBranchCount) * math.pi * 2
        local upAngle = (math.random() - 0.5) * math.pi * 0.6
        local dir = Vector3.new(math.cos(angle)*math.cos(upAngle), math.sin(upAngle), math.sin(angle)*math.cos(upAngle))
        task.delay(math.random() * 0.03, function()
            createLightningBranch(position, dir, intensity)
        end)
    end
end
local function createShockwave(position, intensity)
    local sw = VFXUtils.createCylinder(CFrame.new(position)*CFrame.Angles(0,0,math.rad(90)), Vector3.new(0.1,0.5,0.5), cfg.ShockwaveColor)
    sw.Material = Enum.Material.Neon
    sw.Transparency = 0.3
    VFXUtils.tweenAndDestroy(sw, TweenInfo.new(cfg.ShockwaveDuration, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        { Size = cfg.ShockwaveMaxSize * intensity, Transparency = 1 })
    task.delay(0.05, function()
        local sw2 = VFXUtils.createCylinder(CFrame.new(position)*CFrame.Angles(0,0,math.rad(90)), Vector3.new(0.1,0.3,0.3), cfg.FlashInnerColor)
        sw2.Material = Enum.Material.Neon; sw2.Transparency = 0.5
        VFXUtils.tweenAndDestroy(sw2, TweenInfo.new(cfg.ShockwaveDuration*0.8, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
            { Size = cfg.ShockwaveMaxSize * intensity * 0.7, Transparency = 1 })
    end)
end
local function createSpeedlines(position, intensity)
    for i = 1, cfg.SpeedlineCount do
        local angle = (i / cfg.SpeedlineCount) * math.pi * 2
        local upOffset = (math.random() - 0.5) * 2
        local dir = Vector3.new(math.cos(angle), upOffset * 0.3, math.sin(angle))
        local startPos = position + dir * 0.5
        local line = VFXUtils.createPart({
            Size = Vector3.new(0.08*intensity, 0.08*intensity, 0.5),
            CFrame = CFrame.lookAt(startPos, startPos + dir),
            Color = cfg.SpeedlineColor, Material = Enum.Material.Neon, Transparency = 0,
        })
        VFXUtils.tweenAndDestroy(line, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Size = Vector3.new(0.04, 0.04, cfg.SpeedlineLength*intensity),
              CFrame = CFrame.lookAt(startPos + dir*3, startPos + dir*6), Transparency = 1 })
    end
end
local function createDarkEnergyParticles(position, intensity)
    local ep = VFXUtils.createBall(position, 0.1, Color3.new(0,0,0))
    ep.Transparency = 1
    local em = VFXUtils.createQuickEmitter(ep, {
        Color = ColorSequence.new({ColorSequenceKeypoint.new(0, cfg.ParticleColor1), ColorSequenceKeypoint.new(1, cfg.ParticleColor2)}),
        Size = cfg.ParticleSize,
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0.3), NumberSequenceKeypoint.new(0.5,0.5), NumberSequenceKeypoint.new(1,1)}),
        Lifetime = cfg.ParticleLifetime,
        Rate = cfg.ParticleRate * intensity,
        Speed = NumberRange.new(cfg.ParticleSpeed.Min*intensity, cfg.ParticleSpeed.Max*intensity),
        SpreadAngle = Vector2.new(360, 360),
        LightEmission = 0.8, LightInfluence = 0,
    })
    task.delay(0.15, function() em.Enabled = false end)
    Debris:AddItem(ep, 1)
end
local function createImpactRing(position, intensity)
    local ring = VFXUtils.createPart({
        Size = Vector3.new(0.5,0.5,0.5), CFrame = CFrame.new(position),
        Color = cfg.FlashInnerColor, Material = Enum.Material.Neon, Transparency = 0.2, Shape = Enum.PartType.Ball,
    })
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.Sphere; mesh.Scale = Vector3.new(1,0.1,1); mesh.Parent = ring
    VFXUtils.tweenAndDestroy(ring, TweenInfo.new(0.25, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        { Size = Vector3.new(12,12,12)*intensity, Transparency = 1 })
end
local function applyCameraEffects(intensity)
    VFXUtils.hitStop(cfg.HitStopDuration * intensity)
    VFXUtils.screenShake(cfg.ScreenShakeDuration, cfg.ScreenShakeMagnitude * intensity)
    task.delay(cfg.HitStopDuration, function()
        VFXUtils.zoomPunch(cfg.ZoomPunchIntensity * intensity, cfg.ZoomPunchDuration)
    end)
end
local function playImpactSound(position, intensity)
    local sp = VFXUtils.createPart({ Size = Vector3.new(0.1,0.1,0.1), Position = position, Transparency = 1 })
    VFXUtils.playSound(sp, cfg.ImpactSoundId, 1.5*intensity, 0.9)
    Debris:AddItem(sp, 3)
end
function BlackFlashVFX.play(position, direction, intensity)
    intensity = intensity or 1
    direction = direction or Vector3.new(0, 1, 0)
    createMainFlash(position, intensity)
    createLightningBurst(position, intensity)
    createShockwave(position, intensity)
    createSpeedlines(position, intensity)
    createDarkEnergyParticles(position, intensity)
    createImpactRing(position, intensity)
    applyCameraEffects(intensity)
    playImpactSound(position, intensity)
end
function BlackFlashVFX.playCharged(position, direction)
    BlackFlashVFX.play(position, direction, 1.8)
    task.delay(0.1, function() createLightningBurst(position, 1.2) end)
    task.delay(0.08, function() createShockwave(position, 1.3) end)
end
function BlackFlashVFX.preview(position)
    BlackFlashVFX.play(position, nil, 0.6)
end
return BlackFlashVFX
]==])
-- 3d. DismantleVFX
createScript(vfxModules, "DismantleVFX", "ModuleScript", [==[
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local VFXUtils = require(script.Parent.VFXUtils)
local VFXConfig = require(script.Parent.VFXConfig)
local DismantleVFX = {}
local cfg = VFXConfig.Dismantle
local function createSingleSlash(startPos, endPos, intensity, delayTime)
    task.delay(delayTime or 0, function()
        local midpoint = (startPos + endPos) / 2
        local distance = (endPos - startPos).Magnitude
        local lookCF = CFrame.lookAt(midpoint, endPos)
        local slash = VFXUtils.createPart({
            Size = Vector3.new(cfg.SlashThickness*intensity, cfg.SlashThickness*0.5*intensity, 0.1),
            CFrame = lookCF, Color = cfg.SlashColor, Material = Enum.Material.Neon, Transparency = 0,
        })
        VFXUtils.quickTween(slash, cfg.SlashDuration*0.4,
            { Size = Vector3.new(cfg.SlashThickness*intensity, cfg.SlashThickness*0.5*intensity, distance) },
            Enum.EasingStyle.Expo, Enum.EasingDirection.Out)
        local glow = VFXUtils.createPart({
            Size = Vector3.new(cfg.SlashThickness*3*intensity, cfg.SlashThickness*2*intensity, 0.1),
            CFrame = lookCF, Color = cfg.SlashGlowColor, Material = Enum.Material.Neon, Transparency = 0.6,
        })
        VFXUtils.quickTween(glow, cfg.SlashDuration*0.4,
            { Size = Vector3.new(cfg.SlashThickness*3*intensity, cfg.SlashThickness*2*intensity, distance) },
            Enum.EasingStyle.Expo, Enum.EasingDirection.Out)
        VFXUtils.createPointLight(slash, cfg.SlashLightColor, cfg.SlashLightBrightness*intensity, cfg.SlashLightRange*intensity, cfg.SlashDuration+0.1)
        task.delay(cfg.SlashDuration*0.4, function()
            VFXUtils.tweenAndDestroy(slash, TweenInfo.new(cfg.SlashDuration*0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
            VFXUtils.tweenAndDestroy(glow, TweenInfo.new(cfg.SlashDuration*0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
        end)
        VFXUtils.playSound(slash, cfg.SlashSoundId, 0.8*intensity, 1.2 + math.random()*0.3)
    end)
end
local function createSlashBurst(position, direction, intensity)
    direction = direction or Vector3.new(0, 0, -1)
    local perpendicular = direction:Cross(Vector3.new(0, 1, 0))
    if perpendicular.Magnitude < 0.01 then perpendicular = direction:Cross(Vector3.new(1, 0, 0)) end
    perpendicular = perpendicular.Unit
    local upDir = direction:Cross(perpendicular).Unit
    for i = 1, cfg.SlashCount do
        local spread = cfg.SlashSpread * intensity
        local oX = (math.random()-0.5)*spread
        local oY = (math.random()-0.5)*spread
        local oZ = (math.random()-0.5)*spread*0.5
        local center = position + perpendicular*oX + upDir*oY + direction*oZ
        local angle = math.random()*math.pi
        local slashDir = (perpendicular*math.cos(angle) + upDir*math.sin(angle)).Unit
        local length = VFXUtils.lerp(cfg.SlashLength.Min, cfg.SlashLength.Max, math.random())
        createSingleSlash(center - slashDir*(length/2), center + slashDir*(length/2), intensity, (i-1)*0.03)
    end
end
local function createDestructionDebris(position, intensity)
    local ep = VFXUtils.createBall(position, 0.1, Color3.new(0,0,0))
    ep.Transparency = 1
    local de = VFXUtils.createQuickEmitter(ep, {
        Color = ColorSequence.new({ColorSequenceKeypoint.new(0, cfg.DebrisColor1), ColorSequenceKeypoint.new(1, cfg.DebrisColor2)}),
        Size = NumberSequence.new({NumberSequenceKeypoint.new(0, cfg.DebrisSize.Max), NumberSequenceKeypoint.new(1, cfg.DebrisSize.Min)}),
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(0.7,0.3), NumberSequenceKeypoint.new(1,1)}),
        Lifetime = cfg.DebrisLifetime, Rate = 0,
        Speed = NumberRange.new(5*intensity, 12*intensity),
        SpreadAngle = Vector2.new(360,360),
        Acceleration = Vector3.new(0,-20,0),
        RotSpeed = NumberRange.new(-360,360),
    })
    de:Emit(cfg.DebrisCount * intensity)
    Debris:AddItem(ep, 2)
end
local function createRedParticles(position, intensity)
    local ep = VFXUtils.createBall(position, 0.1, Color3.new(0,0,0))
    ep.Transparency = 1
    local re = VFXUtils.createQuickEmitter(ep, {
        Color = ColorSequence.new(cfg.RedParticleColor),
        Size = NumberSequence.new({NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(0.3,0.4), NumberSequenceKeypoint.new(1,0)}),
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0.3), NumberSequenceKeypoint.new(1,1)}),
        Lifetime = cfg.RedParticleLifetime, Rate = cfg.RedParticleRate*intensity,
        Speed = cfg.RedParticleSpeed, SpreadAngle = Vector2.new(360,360),
        LightEmission = 1, LightInfluence = 0,
    })
    task.delay(0.3, function() re.Enabled = false end)
    Debris:AddItem(ep, 1.5)
end
local function createRedWave(position, intensity)
    local w = VFXUtils.createCylinder(CFrame.new(position)*CFrame.Angles(0,0,math.rad(90)), Vector3.new(0.05,0.3,0.3), cfg.WaveColor)
    w.Material = Enum.Material.Neon; w.Transparency = 0.4
    VFXUtils.tweenAndDestroy(w, TweenInfo.new(cfg.WaveDuration, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        { Size = cfg.WaveMaxSize*intensity, Transparency = 1 })
end
local function createCutMarks(position, intensity)
    for i = 1, 3 do
        local angle = math.random()*math.pi
        local length = 3 + math.random()*5
        local mark = VFXUtils.createPart({
            Size = Vector3.new(length*intensity, 0.05, 0.1*intensity),
            CFrame = CFrame.new(position + Vector3.new((math.random()-0.5)*4, -1, (math.random()-0.5)*4)) * CFrame.Angles(0, angle, 0),
            Color = cfg.CutMarkColor, Material = Enum.Material.Neon, Transparency = 0.2,
        })
        task.delay(0.5, function()
            VFXUtils.tweenAndDestroy(mark, TweenInfo.new(cfg.CutMarkDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
        end)
        Debris:AddItem(mark, cfg.CutMarkDuration + 1)
    end
end
local function createRedFlash(position, intensity)
    local flash = VFXUtils.createBall(position, 0.2, cfg.SlashGlowColor)
    flash.Material = Enum.Material.Neon; flash.Transparency = 0.3
    VFXUtils.tweenAndDestroy(flash, TweenInfo.new(0.15, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        { Size = Vector3.new(4,4,4)*intensity, Transparency = 1 })
    VFXUtils.createPointLight(flash, cfg.SlashLightColor, cfg.SlashLightBrightness*2*intensity, cfg.SlashLightRange*intensity, 0.2)
end
local function applyCameraEffects(intensity)
    VFXUtils.screenShake(cfg.ScreenShakeDuration, cfg.ScreenShakeMagnitude*intensity)
end
local function playImpactSound(position, intensity)
    local sp = VFXUtils.createPart({ Size = Vector3.new(0.1,0.1,0.1), Position = position, Transparency = 1 })
    VFXUtils.playSound(sp, cfg.ImpactSoundId, 1.2*intensity, 1.0)
    Debris:AddItem(sp, 3)
end
function DismantleVFX.play(position, direction, intensity)
    intensity = intensity or 1
    direction = direction or Vector3.new(0, 0, -1)
    createRedFlash(position, intensity)
    createSlashBurst(position, direction, intensity)
    task.delay(0.05, function() createDestructionDebris(position, intensity) end)
    createRedParticles(position, intensity)
    task.delay(0.08, function() createRedWave(position, intensity) end)
    task.delay(0.1, function() createCutMarks(position, intensity) end)
    applyCameraEffects(intensity)
    playImpactSound(position, intensity)
end
function DismantleVFX.playTargeted(origin, targetPos, intensity)
    intensity = intensity or 1
    local direction = (targetPos - origin).Unit
    local distance = (targetPos - origin).Magnitude
    createSingleSlash(origin, targetPos, intensity*1.5, 0)
    local perp = direction:Cross(Vector3.new(0,1,0))
    if perp.Magnitude < 0.01 then perp = direction:Cross(Vector3.new(1,0,0)) end
    perp = perp.Unit
    for i = 1, 3 do
        local offset = perp * ((math.random()-0.5)*4*intensity)
        local upOff = Vector3.new(0, (math.random()-0.5)*3, 0)
        local ss = origin + offset + upOff + direction*(math.random()*distance*0.3)
        local se = targetPos + offset*0.5 + upOff*0.5 - direction*(math.random()*distance*0.3)
        createSingleSlash(ss, se, intensity*0.8, i*0.04)
    end
    task.delay(0.08, function()
        createRedFlash(targetPos, intensity)
        createDestructionDebris(targetPos, intensity)
        createRedWave(targetPos, intensity)
    end)
    applyCameraEffects(intensity)
    playImpactSound(targetPos, intensity)
end
function DismantleVFX.playCleave(position, direction, intensity)
    intensity = intensity or 1.5
    local origCount = cfg.SlashCount
    cfg.SlashCount = origCount * 3
    DismantleVFX.play(position, direction, intensity)
    cfg.SlashCount = origCount
    task.delay(0.1, function() createRedWave(position, intensity*1.3) end)
    task.delay(0.15, function() createDestructionDebris(position, intensity*1.2) end)
end
function DismantleVFX.preview(position)
    DismantleVFX.play(position, nil, 0.5)
end
return DismantleVFX
]==])
-- 4. VFXClient (LocalScript)
createScript(SPS, "VFXClient", "LocalScript", [==[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local VFXModules = ReplicatedStorage:WaitForChild("VFXModules")
local BlackFlashVFX = require(VFXModules:WaitForChild("BlackFlashVFX"))
local DismantleVFX = require(VFXModules:WaitForChild("DismantleVFX"))
local VFXUtils = require(VFXModules:WaitForChild("VFXUtils"))
VFXUtils.getEffectsFolder()
local reFolder = ReplicatedStorage:WaitForChild("RemoteEvents", 10)
if reFolder then
    local bfe = reFolder:WaitForChild("BlackFlashEvent", 5)
    if bfe then
        bfe.OnClientEvent:Connect(function(data)
            local pos = data.Position
            local dir = data.Direction
            local int = data.Intensity or 1
            local var = data.Variant or "normal"
            if var == "charged" then BlackFlashVFX.playCharged(pos, dir)
            elseif var == "preview" then BlackFlashVFX.preview(pos)
            else BlackFlashVFX.play(pos, dir, int) end
        end)
    end
    local de = reFolder:WaitForChild("DismantleEvent", 5)
    if de then
        de.OnClientEvent:Connect(function(data)
            local pos = data.Position
            local dir = data.Direction
            local int = data.Intensity or 1
            local var = data.Variant or "normal"
            if var == "targeted" then DismantleVFX.playTargeted(data.Origin, data.Target, int)
            elseif var == "cleave" then DismantleVFX.playCleave(pos, dir, int)
            elseif var == "preview" then DismantleVFX.preview(pos)
            else DismantleVFX.play(pos, dir, int) end
        end)
    end
end
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    local ch = player.Character
    if not ch then return end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = hrp.Position + hrp.CFrame.LookVector * 5
    local dir = hrp.CFrame.LookVector
    if input.KeyCode == Enum.KeyCode.B then
        BlackFlashVFX.play(pos, dir, 1)
    elseif input.KeyCode == Enum.KeyCode.N then
        DismantleVFX.play(pos, dir, 1)
    elseif input.KeyCode == Enum.KeyCode.M then
        DismantleVFX.playCleave(pos, dir, 1.5)
    end
end)
print("[VFXClient] Carregado! B=BlackFlash, N=Dismantle, M=Cleave")
]==])
-- 5. VFXServer (ModuleScript)
createScript(SSS, "VFXServer", "ModuleScript", [==[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VFXServer = {}
local reFolder = ReplicatedStorage:FindFirstChild("RemoteEvents")
if not reFolder then
    reFolder = Instance.new("Folder"); reFolder.Name = "RemoteEvents"; reFolder.Parent = ReplicatedStorage
end
local function getOrCreate(name)
    local e = reFolder:FindFirstChild(name)
    if not e then e = Instance.new("RemoteEvent"); e.Name = name; e.Parent = reFolder end
    return e
end
local BFE = getOrCreate("BlackFlashEvent")
local DE = getOrCreate("DismantleEvent")
function VFXServer.fireBlackFlash(pos, dir, int, var)
    BFE:FireAllClients({ Position=pos, Direction=dir or Vector3.new(0,1,0), Intensity=int or 1, Variant=var or "normal" })
end
function VFXServer.fireBlackFlashCharged(pos, dir) VFXServer.fireBlackFlash(pos, dir, 1, "charged") end
function VFXServer.fireDismantle(pos, dir, int, var)
    DE:FireAllClients({ Position=pos, Direction=dir or Vector3.new(0,0,-1), Intensity=int or 1, Variant=var or "normal" })
end
function VFXServer.fireDismantleTargeted(origin, target, int)
    DE:FireAllClients({ Position=origin, Origin=origin, Target=target, Intensity=int or 1, Variant="targeted" })
end
function VFXServer.fireDismantleCleave(pos, dir, int) VFXServer.fireDismantle(pos, dir, int or 1.5, "cleave") end
function VFXServer.fireBlackFlashForPlayer(plr, pos, dir, int, var)
    BFE:FireClient(plr, { Position=pos, Direction=dir or Vector3.new(0,1,0), Intensity=int or 1, Variant=var or "normal" })
end
function VFXServer.fireDismantleForPlayer(plr, pos, dir, int, var)
    DE:FireClient(plr, { Position=pos, Direction=dir or Vector3.new(0,0,-1), Intensity=int or 1, Variant=var or "normal" })
end
print("[VFXServer] Carregado!")
return VFXServer
]==])
-- 6. ExampleUsage (Script)
createScript(SSS, "ExampleUsage", "Script", [==[
local SSS = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local VFXServer = require(SSS:WaitForChild("VFXServer"))
local reFolder = RS:WaitForChild("RemoteEvents")
local attackEvent = reFolder:FindFirstChild("AttackEvent")
if not attackEvent then
    attackEvent = Instance.new("RemoteEvent"); attackEvent.Name = "AttackEvent"; attackEvent.Parent = reFolder
end
attackEvent.OnServerEvent:Connect(function(player, attackType)
    local ch = player.Character
    if not ch then return end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = hrp.Position + hrp.CFrame.LookVector * 5
    local dir = hrp.CFrame.LookVector
    if attackType == "BlackFlash" then VFXServer.fireBlackFlash(pos, dir, 1)
    elseif attackType == "BlackFlashCharged" then VFXServer.fireBlackFlashCharged(pos, dir)
    elseif attackType == "Dismantle" then VFXServer.fireDismantle(pos, dir, 1)
    elseif attackType == "DismantleCleave" then VFXServer.fireDismantleCleave(pos, dir, 1.5)
    elseif attackType == "DismantleTargeted" then
        local tp = hrp.Position + hrp.CFrame.LookVector * 20
        VFXServer.fireDismantleTargeted(pos, tp, 1)
    end
end)
print("[ExampleUsage] Carregado!")
]==])
print("=== INSTALACAO COMPLETA! ===")
print("Entre no modo Play e teste:")
print("  B = Black Flash")
print("  N = Dismantle")
print("  M = Dismantle Cleave")
print("============================")
