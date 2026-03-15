--[[
    DismantleVFX.lua
    Modulo de efeito visual do DISMANTLE (Sukuna - Jujutsu Kaisen).

    Dismantle eh a tecnica de corte invisivel do Sukuna que fatia
    tudo no caminho. Visualmente:
    - Multiplos cortes vermelhos aparecendo no ar
    - Trails de corte com brilho vermelho
    - Particulas de destruicao/debris
    - Marcas de corte no ambiente
    - Onda vermelha pulsante

    USO:
        local Dismantle = require(ReplicatedStorage.VFXModules.DismantleVFX)
        Dismantle.play(position)                        -- Efeito basico
        Dismantle.play(position, direction)              -- Com direcao
        Dismantle.play(position, direction, intensity)   -- Com intensidade
        Dismantle.playTargeted(origin, targetPos)        -- Corte direcionado
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local VFXUtils = require(script.Parent.VFXUtils)
local VFXConfig = require(script.Parent.VFXConfig)

local DismantleVFX = {}

local cfg = VFXConfig.Dismantle

------------------------------------------------------------------------
-- CORTE INDIVIDUAL - Uma linha vermelha que aparece e desaparece
------------------------------------------------------------------------
local function createSingleSlash(startPos, endPos, intensity, delayTime)
    task.delay(delayTime or 0, function()
        local midpoint = (startPos + endPos) / 2
        local distance = (endPos - startPos).Magnitude
        local lookCF = CFrame.lookAt(midpoint, endPos)

        -- Linha do corte (fina e longa)
        local slash = VFXUtils.createPart({
            Size = Vector3.new(cfg.SlashThickness * intensity, cfg.SlashThickness * 0.5 * intensity, 0.1),
            CFrame = lookCF,
            Color = cfg.SlashColor,
            Material = Enum.Material.Neon,
            Transparency = 0,
        })

        -- Anima: cresce na direcao do corte e depois desaparece
        local growTween = VFXUtils.quickTween(
            slash,
            cfg.SlashDuration * 0.4,
            {
                Size = Vector3.new(
                    cfg.SlashThickness * intensity,
                    cfg.SlashThickness * 0.5 * intensity,
                    distance
                ),
            },
            Enum.EasingStyle.Expo,
            Enum.EasingDirection.Out
        )

        -- Glow ao redor do corte
        local glow = VFXUtils.createPart({
            Size = Vector3.new(cfg.SlashThickness * 3 * intensity, cfg.SlashThickness * 2 * intensity, 0.1),
            CFrame = lookCF,
            Color = cfg.SlashGlowColor,
            Material = Enum.Material.Neon,
            Transparency = 0.6,
        })

        VFXUtils.quickTween(
            glow,
            cfg.SlashDuration * 0.4,
            {
                Size = Vector3.new(
                    cfg.SlashThickness * 3 * intensity,
                    cfg.SlashThickness * 2 * intensity,
                    distance
                ),
            },
            Enum.EasingStyle.Expo,
            Enum.EasingDirection.Out
        )

        -- Luz no ponto de corte
        VFXUtils.createPointLight(
            slash,
            cfg.SlashLightColor,
            cfg.SlashLightBrightness * intensity,
            cfg.SlashLightRange * intensity,
            cfg.SlashDuration + 0.1
        )

        -- Desaparece apos expandir
        task.delay(cfg.SlashDuration * 0.4, function()
            VFXUtils.tweenAndDestroy(
                slash,
                TweenInfo.new(cfg.SlashDuration * 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Transparency = 1 }
            )
            VFXUtils.tweenAndDestroy(
                glow,
                TweenInfo.new(cfg.SlashDuration * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Transparency = 1 }
            )
        end)

        -- Som do corte
        VFXUtils.playSound(slash, cfg.SlashSoundId, 0.8 * intensity, 1.2 + math.random() * 0.3)
    end)
end

------------------------------------------------------------------------
-- BURST DE CORTES - Multiplos cortes em uma area
------------------------------------------------------------------------
local function createSlashBurst(position, direction, intensity)
    direction = direction or Vector3.new(0, 0, -1)
    local perpendicular = direction:Cross(Vector3.new(0, 1, 0))
    if perpendicular.Magnitude < 0.01 then
        perpendicular = direction:Cross(Vector3.new(1, 0, 0))
    end
    perpendicular = perpendicular.Unit
    local upDir = direction:Cross(perpendicular).Unit

    for i = 1, cfg.SlashCount do
        -- Posicao aleatoria ao redor do centro
        local spread = cfg.SlashSpread * intensity
        local offsetX = (math.random() - 0.5) * spread
        local offsetY = (math.random() - 0.5) * spread
        local offsetZ = (math.random() - 0.5) * spread * 0.5

        local slashCenter = position + perpendicular * offsetX + upDir * offsetY + direction * offsetZ

        -- Direcao aleatoria do corte (angulo variado)
        local angle = math.random() * math.pi
        local slashDir = (perpendicular * math.cos(angle) + upDir * math.sin(angle)).Unit

        -- Comprimento do corte
        local length = VFXUtils.lerp(cfg.SlashLength.Min, cfg.SlashLength.Max, math.random())

        local startPos = slashCenter - slashDir * (length / 2)
        local endPos = slashCenter + slashDir * (length / 2)

        -- Delay escalonado para cada corte
        local delay = (i - 1) * 0.03
        createSingleSlash(startPos, endPos, intensity, delay)
    end
end

------------------------------------------------------------------------
-- PARTICULAS DE DESTRUICAO / DEBRIS
------------------------------------------------------------------------
local function createDestructionDebris(position, intensity)
    local emitterPart = VFXUtils.createBall(position, 0.1, Color3.new(0, 0, 0))
    emitterPart.Transparency = 1

    -- Particulas de fragmentos
    local debrisEmitter = VFXUtils.createQuickEmitter(emitterPart, {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, cfg.DebrisColor1),
            ColorSequenceKeypoint.new(1, cfg.DebrisColor2),
        }),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, cfg.DebrisSize.Max),
            NumberSequenceKeypoint.new(1, cfg.DebrisSize.Min),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.7, 0.3),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = cfg.DebrisLifetime,
        Rate = 0,
        Speed = NumberRange.new(5 * intensity, 12 * intensity),
        SpreadAngle = Vector2.new(360, 360),
        Acceleration = Vector3.new(0, -20, 0),
        RotSpeed = NumberRange.new(-360, 360),
    })

    -- Emite burst de particulas
    debrisEmitter:Emit(cfg.DebrisCount * intensity)

    Debris:AddItem(emitterPart, 2)
end

------------------------------------------------------------------------
-- PARTICULAS VERMELHAS FLUTUANTES
------------------------------------------------------------------------
local function createRedParticles(position, intensity)
    local emitterPart = VFXUtils.createBall(position, 0.1, Color3.new(0, 0, 0))
    emitterPart.Transparency = 1

    local redEmitter = VFXUtils.createQuickEmitter(emitterPart, {
        Color = ColorSequence.new(cfg.RedParticleColor),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.3, 0.4),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = cfg.RedParticleLifetime,
        Rate = cfg.RedParticleRate * intensity,
        Speed = cfg.RedParticleSpeed,
        SpreadAngle = Vector2.new(360, 360),
        LightEmission = 1,
        LightInfluence = 0,
    })

    -- Para apos um curto periodo
    task.delay(0.3, function()
        redEmitter.Enabled = false
    end)

    Debris:AddItem(emitterPart, 1.5)
end

------------------------------------------------------------------------
-- ONDA VERMELHA (WAVE)
------------------------------------------------------------------------
local function createRedWave(position, intensity)
    local wave = VFXUtils.createCylinder(
        CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
        Vector3.new(0.05, 0.3, 0.3),
        cfg.WaveColor
    )
    wave.Material = Enum.Material.Neon
    wave.Transparency = 0.4

    VFXUtils.tweenAndDestroy(
        wave,
        TweenInfo.new(cfg.WaveDuration, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        {
            Size = cfg.WaveMaxSize * intensity,
            Transparency = 1,
        }
    )
end

------------------------------------------------------------------------
-- MARCA DE CORTE NO CHAO / SUPERFICIES
------------------------------------------------------------------------
local function createCutMarks(position, intensity)
    for i = 1, 3 do
        local angle = math.random() * math.pi
        local length = 3 + math.random() * 5
        local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))

        local mark = VFXUtils.createPart({
            Size = Vector3.new(length * intensity, 0.05, 0.1 * intensity),
            CFrame = CFrame.new(position + Vector3.new(
                (math.random() - 0.5) * 4,
                -1,
                (math.random() - 0.5) * 4
            )) * CFrame.Angles(0, angle, 0),
            Color = cfg.CutMarkColor,
            Material = Enum.Material.Neon,
            Transparency = 0.2,
        })

        -- Marca aparece rapido e desaparece lentamente
        task.delay(0.5, function()
            VFXUtils.tweenAndDestroy(
                mark,
                TweenInfo.new(cfg.CutMarkDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Transparency = 1 }
            )
        end)

        Debris:AddItem(mark, cfg.CutMarkDuration + 1)
    end
end

------------------------------------------------------------------------
-- FLASH VERMELHO RAPIDO
------------------------------------------------------------------------
local function createRedFlash(position, intensity)
    local flash = VFXUtils.createBall(position, 0.2, cfg.SlashGlowColor)
    flash.Material = Enum.Material.Neon
    flash.Transparency = 0.3

    VFXUtils.tweenAndDestroy(
        flash,
        TweenInfo.new(0.15, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        {
            Size = Vector3.new(4, 4, 4) * intensity,
            Transparency = 1,
        }
    )

    VFXUtils.createPointLight(
        flash,
        cfg.SlashLightColor,
        cfg.SlashLightBrightness * 2 * intensity,
        cfg.SlashLightRange * intensity,
        0.2
    )
end

------------------------------------------------------------------------
-- EFEITOS DE CAMERA
------------------------------------------------------------------------
local function applyCameraEffects(intensity)
    VFXUtils.screenShake(
        cfg.ScreenShakeDuration,
        cfg.ScreenShakeMagnitude * intensity
    )
end

------------------------------------------------------------------------
-- SOM DE IMPACTO
------------------------------------------------------------------------
local function playImpactSound(position, intensity)
    local soundPart = VFXUtils.createPart({
        Size = Vector3.new(0.1, 0.1, 0.1),
        Position = position,
        Transparency = 1,
    })

    VFXUtils.playSound(soundPart, cfg.ImpactSoundId, 1.2 * intensity, 1.0)
    Debris:AddItem(soundPart, 3)
end

------------------------------------------------------------------------
-- FUNCAO PRINCIPAL - DISMANTLE (area)
------------------------------------------------------------------------
function DismantleVFX.play(position, direction, intensity)
    intensity = intensity or 1
    direction = direction or Vector3.new(0, 0, -1)

    -- 1. Flash vermelho inicial
    createRedFlash(position, intensity)

    -- 2. Burst de cortes
    createSlashBurst(position, direction, intensity)

    -- 3. Particulas de destruicao
    task.delay(0.05, function()
        createDestructionDebris(position, intensity)
    end)

    -- 4. Particulas vermelhas
    createRedParticles(position, intensity)

    -- 5. Onda vermelha
    task.delay(0.08, function()
        createRedWave(position, intensity)
    end)

    -- 6. Marcas de corte
    task.delay(0.1, function()
        createCutMarks(position, intensity)
    end)

    -- 7. Camera shake
    applyCameraEffects(intensity)

    -- 8. Som
    playImpactSound(position, intensity)
end

------------------------------------------------------------------------
-- DISMANTLE DIRECIONADO - Corte de um ponto a outro
------------------------------------------------------------------------
function DismantleVFX.playTargeted(origin, targetPos, intensity)
    intensity = intensity or 1
    local direction = (targetPos - origin).Unit
    local distance = (targetPos - origin).Magnitude

    -- Corte principal longo
    createSingleSlash(origin, targetPos, intensity * 1.5, 0)

    -- Cortes secundarios ao redor da linha principal
    local perpendicular = direction:Cross(Vector3.new(0, 1, 0))
    if perpendicular.Magnitude < 0.01 then
        perpendicular = direction:Cross(Vector3.new(1, 0, 0))
    end
    perpendicular = perpendicular.Unit

    for i = 1, 3 do
        local offset = perpendicular * ((math.random() - 0.5) * 4 * intensity)
        local upOffset = Vector3.new(0, (math.random() - 0.5) * 3, 0)

        local subStart = origin + offset + upOffset + direction * (math.random() * distance * 0.3)
        local subEnd = targetPos + offset * 0.5 + upOffset * 0.5 - direction * (math.random() * distance * 0.3)

        createSingleSlash(subStart, subEnd, intensity * 0.8, i * 0.04)
    end

    -- Efeitos no ponto de impacto (target)
    task.delay(0.08, function()
        createRedFlash(targetPos, intensity)
        createDestructionDebris(targetPos, intensity)
        createRedWave(targetPos, intensity)
    end)

    -- Camera
    applyCameraEffects(intensity)

    -- Som
    playImpactSound(targetPos, intensity)
end

------------------------------------------------------------------------
-- DISMANTLE MASSIVO - Cleave (versao mais forte com mais cortes)
------------------------------------------------------------------------
function DismantleVFX.playCleave(position, direction, intensity)
    intensity = intensity or 1.5

    -- Muitos mais cortes
    local originalSlashCount = cfg.SlashCount
    cfg.SlashCount = originalSlashCount * 3

    DismantleVFX.play(position, direction, intensity)

    cfg.SlashCount = originalSlashCount

    -- Onda extra
    task.delay(0.1, function()
        createRedWave(position, intensity * 1.3)
    end)

    -- Segundo burst de debris
    task.delay(0.15, function()
        createDestructionDebris(position, intensity * 1.2)
    end)
end

------------------------------------------------------------------------
-- PREVIEW / TESTE
------------------------------------------------------------------------
function DismantleVFX.preview(position)
    DismantleVFX.play(position, nil, 0.5)
end

return DismantleVFX
