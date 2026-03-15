--[[
    VFXUtils.lua
    Utilitarios compartilhados para os modulos de VFX.
    Contem funcoes de camera, limpeza, criacao de parts, etc.
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local VFXUtils = {}

------------------------------------------------------------------------
-- PASTA DE EFEITOS
------------------------------------------------------------------------
function VFXUtils.getEffectsFolder()
    local folder = workspace:FindFirstChild("JJK_Effects")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "JJK_Effects"
        folder.Parent = workspace
    end
    return folder
end

------------------------------------------------------------------------
-- CRIACAO DE PARTS
------------------------------------------------------------------------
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

------------------------------------------------------------------------
-- TWEENS
------------------------------------------------------------------------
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

------------------------------------------------------------------------
-- CAMERA - SCREEN SHAKE
------------------------------------------------------------------------
local shakeConnection = nil
local currentShakeOffset = CFrame.new()

function VFXUtils.screenShake(duration, magnitude, frequency)
    frequency = frequency or 25
    local camera = workspace.CurrentCamera
    if not camera then return end

    -- Desconecta shake anterior se existir
    if shakeConnection then
        shakeConnection:Disconnect()
        shakeConnection = nil
    end

    local startTime = os.clock()

    shakeConnection = RunService.RenderStepped:Connect(function()
        local elapsed = os.clock() - startTime
        if elapsed >= duration then
            currentShakeOffset = CFrame.new()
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

------------------------------------------------------------------------
-- CAMERA - HIT STOP (congelamento de frame)
------------------------------------------------------------------------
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

    -- Congela animacoes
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

------------------------------------------------------------------------
-- CAMERA - ZOOM PUNCH
------------------------------------------------------------------------
function VFXUtils.zoomPunch(intensity, duration)
    intensity = intensity or 5
    duration = duration or 0.12
    local camera = workspace.CurrentCamera
    if not camera then return end

    local originalFOV = camera.FieldOfView

    -- Zoom rapido pra dentro
    VFXUtils.quickTween(camera, duration * 0.3, {
        FieldOfView = originalFOV - intensity
    }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    task.delay(duration * 0.3, function()
        -- Retorno mais lento
        VFXUtils.quickTween(camera, duration * 0.7, {
            FieldOfView = originalFOV
        })
    end)
end

------------------------------------------------------------------------
-- SOM
------------------------------------------------------------------------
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

------------------------------------------------------------------------
-- LUZ PONTUAL
------------------------------------------------------------------------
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

------------------------------------------------------------------------
-- PARTICLE EMITTER RAPIDO
------------------------------------------------------------------------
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

    if config.Texture then
        emitter.Texture = config.Texture
    end

    emitter.Parent = parent
    return emitter
end

------------------------------------------------------------------------
-- ATTACHMENT
------------------------------------------------------------------------
function VFXUtils.createAttachment(parent, position)
    local attachment = Instance.new("Attachment")
    if position then
        attachment.Position = position
    end
    attachment.Parent = parent
    return attachment
end

------------------------------------------------------------------------
-- BEAM
------------------------------------------------------------------------
function VFXUtils.createBeam(attachment0, attachment1, config)
    local beam = Instance.new("Beam")
    beam.Attachment0 = attachment0
    beam.Attachment1 = attachment1
    beam.FaceCamera = true
    beam.Width0 = config.Width0 or 1
    beam.Width1 = config.Width1 or 1
    beam.LightEmission = config.LightEmission or 1
    beam.LightInfluence = config.LightInfluence or 0

    if config.Color then
        beam.Color = config.Color
    end

    if config.Transparency then
        beam.Transparency = config.Transparency
    end

    if config.Texture then
        beam.Texture = config.Texture
    end

    beam.TextureSpeed = config.TextureSpeed or 0
    beam.TextureLength = config.TextureLength or 1
    beam.Segments = config.Segments or 10

    beam.Parent = attachment0.Parent
    return beam
end

------------------------------------------------------------------------
-- LIMPEZA
------------------------------------------------------------------------
function VFXUtils.cleanupAfter(instance, delay)
    Debris:AddItem(instance, delay)
end

function VFXUtils.cleanEffectsFolder()
    local folder = workspace:FindFirstChild("JJK_Effects")
    if folder then
        folder:ClearAllChildren()
    end
end

------------------------------------------------------------------------
-- UTILIDADES MATEMATICAS
------------------------------------------------------------------------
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

function VFXUtils.randomDirection2D()
    local angle = math.random() * math.pi * 2
    return Vector3.new(math.cos(angle), 0, math.sin(angle))
end

function VFXUtils.lerp(a, b, t)
    return a + (b - a) * t
end

return VFXUtils
