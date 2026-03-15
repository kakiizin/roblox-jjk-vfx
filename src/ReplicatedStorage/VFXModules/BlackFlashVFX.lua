--[[
    BlackFlashVFX.lua
    Modulo de efeito visual do BLACK FLASH (Jujutsu Kaisen).

    O Black Flash eh um impacto critico que cria uma distorcao no espaco
    com energia cursed concentrada. Visualmente:
    - Flash negro/vermelho explosivo
    - Relampagos negros irradiando do ponto de impacto
    - Onda de choque expandindo
    - Particulas de energia escura
    - Screen shake + hit stop + zoom punch

    USO:
        local BlackFlash = require(ReplicatedStorage.VFXModules.BlackFlashVFX)
        BlackFlash.play(position)             -- Efeito completo na posicao
        BlackFlash.play(position, direction)   -- Com direcao do impacto
        BlackFlash.play(position, direction, intensity) -- Com intensidade customizada
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local VFXUtils = require(script.Parent.VFXUtils)
local VFXConfig = require(script.Parent.VFXConfig)

local BlackFlashVFX = {}

local cfg = VFXConfig.BlackFlash

------------------------------------------------------------------------
-- FLASH PRINCIPAL - Esfera negra que expande e desaparece
------------------------------------------------------------------------
local function createMainFlash(position, intensity)
    -- Esfera interna vermelha (brilho)
    local innerFlash = VFXUtils.createBall(position, 0.1, cfg.FlashInnerColor)
    innerFlash.Material = Enum.Material.Neon
    innerFlash.Transparency = 0.2

    VFXUtils.tweenAndDestroy(
        innerFlash,
        TweenInfo.new(cfg.FlashDuration * 0.6, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        {
            Size = cfg.FlashMaxSize * 0.4 * intensity,
            Transparency = 1,
        }
    )

    -- Esfera externa preta (o "black" do black flash)
    local outerFlash = VFXUtils.createBall(position, 0.2, cfg.FlashColor)
    outerFlash.Material = Enum.Material.Neon
    outerFlash.Transparency = 0

    VFXUtils.tweenAndDestroy(
        outerFlash,
        TweenInfo.new(cfg.FlashDuration, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        {
            Size = cfg.FlashMaxSize * intensity,
            Transparency = 1,
        }
    )

    -- Luz pontual no impacto
    VFXUtils.createPointLight(
        outerFlash,
        cfg.PointLightColor,
        cfg.PointLightBrightness * intensity,
        cfg.PointLightRange * intensity,
        cfg.FlashDuration + 0.1
    )
end

------------------------------------------------------------------------
-- RELAMPAGOS NEGROS - Linhas zigzag irradiando do centro
------------------------------------------------------------------------
local function createLightningBranch(origin, direction, intensity)
    local segmentCount = cfg.LightningSegments
    local segmentLength = (1.5 * intensity) / segmentCount
    local currentPos = origin
    local currentDir = direction.Unit

    local parts = {}

    for i = 1, segmentCount do
        -- Adiciona variacao aleatoria na direcao
        local jitter = VFXUtils.randomInSphere(0.8)
        local nextDir = (currentDir + jitter * 0.5).Unit
        local nextPos = currentPos + nextDir * segmentLength

        -- Cria segmento do relampago
        local midpoint = (currentPos + nextPos) / 2
        local distance = (nextPos - currentPos).Magnitude

        local segment = VFXUtils.createPart({
            Size = Vector3.new(cfg.LightningThickness * intensity, cfg.LightningThickness * intensity, distance),
            CFrame = CFrame.lookAt(midpoint, nextPos),
            Color = cfg.LightningColor,
            Material = Enum.Material.Neon,
            Transparency = 0,
        })

        table.insert(parts, segment)
        currentPos = nextPos
        currentDir = nextDir
    end

    -- Anima todos os segmentos desaparecendo
    for idx, part in ipairs(parts) do
        local delay = idx * 0.01
        task.delay(delay, function()
            VFXUtils.tweenAndDestroy(
                part,
                TweenInfo.new(cfg.LightningDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Transparency = 1, Size = part.Size * Vector3.new(0.3, 0.3, 1.2) }
            )
        end)
    end
end

local function createLightningBurst(position, intensity)
    for i = 1, cfg.LightningBranchCount do
        local angle = (i / cfg.LightningBranchCount) * math.pi * 2
        local upAngle = (math.random() - 0.5) * math.pi * 0.6

        local direction = Vector3.new(
            math.cos(angle) * math.cos(upAngle),
            math.sin(upAngle),
            math.sin(angle) * math.cos(upAngle)
        )

        task.delay(math.random() * 0.03, function()
            createLightningBranch(position, direction, intensity)
        end)
    end
end

------------------------------------------------------------------------
-- ONDA DE CHOQUE - Disco que expande rapidamente
------------------------------------------------------------------------
local function createShockwave(position, intensity)
    local shockwave = VFXUtils.createCylinder(
        CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
        Vector3.new(0.1, 0.5, 0.5),
        cfg.ShockwaveColor
    )
    shockwave.Material = Enum.Material.Neon
    shockwave.Transparency = 0.3

    VFXUtils.tweenAndDestroy(
        shockwave,
        TweenInfo.new(cfg.ShockwaveDuration, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        {
            Size = cfg.ShockwaveMaxSize * intensity,
            Transparency = 1,
        }
    )

    -- Segunda onda menor e atrasada
    task.delay(0.05, function()
        local shockwave2 = VFXUtils.createCylinder(
            CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
            Vector3.new(0.1, 0.3, 0.3),
            cfg.FlashInnerColor
        )
        shockwave2.Material = Enum.Material.Neon
        shockwave2.Transparency = 0.5

        VFXUtils.tweenAndDestroy(
            shockwave2,
            TweenInfo.new(cfg.ShockwaveDuration * 0.8, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
            {
                Size = cfg.ShockwaveMaxSize * intensity * 0.7,
                Transparency = 1,
            }
        )
    end)
end

------------------------------------------------------------------------
-- LINHAS RADIAIS (Speedlines) - Linhas saindo do ponto de impacto
------------------------------------------------------------------------
local function createSpeedlines(position, intensity)
    for i = 1, cfg.SpeedlineCount do
        local angle = (i / cfg.SpeedlineCount) * math.pi * 2
        local upOffset = (math.random() - 0.5) * 2
        local direction = Vector3.new(math.cos(angle), upOffset * 0.3, math.sin(angle))

        local startPos = position + direction * 0.5
        local line = VFXUtils.createPart({
            Size = Vector3.new(0.08 * intensity, 0.08 * intensity, 0.5),
            CFrame = CFrame.lookAt(startPos, startPos + direction),
            Color = cfg.SpeedlineColor,
            Material = Enum.Material.Neon,
            Transparency = 0,
        })

        VFXUtils.tweenAndDestroy(
            line,
            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {
                Size = Vector3.new(0.04, 0.04, cfg.SpeedlineLength * intensity),
                CFrame = CFrame.lookAt(startPos + direction * 3, startPos + direction * 6),
                Transparency = 1,
            }
        )
    end
end

------------------------------------------------------------------------
-- PARTICULAS DE ENERGIA NEGRA
------------------------------------------------------------------------
local function createDarkEnergyParticles(position, intensity)
    local emitterPart = VFXUtils.createBall(position, 0.1, Color3.new(0, 0, 0))
    emitterPart.Transparency = 1

    local emitter = VFXUtils.createQuickEmitter(emitterPart, {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, cfg.ParticleColor1),
            ColorSequenceKeypoint.new(1, cfg.ParticleColor2),
        }),
        Size = cfg.ParticleSize,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(0.5, 0.5),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = cfg.ParticleLifetime,
        Rate = cfg.ParticleRate * intensity,
        Speed = NumberRange.new(
            cfg.ParticleSpeed.Min * intensity,
            cfg.ParticleSpeed.Max * intensity
        ),
        SpreadAngle = Vector2.new(360, 360),
        LightEmission = 0.8,
        LightInfluence = 0,
    })

    -- Emite por um curto periodo e depois para
    task.delay(0.15, function()
        emitter.Enabled = false
    end)

    Debris:AddItem(emitterPart, 1)
end

------------------------------------------------------------------------
-- RING / ANEL DE IMPACTO
------------------------------------------------------------------------
local function createImpactRing(position, intensity)
    -- Anel horizontal
    local ring = VFXUtils.createPart({
        Size = Vector3.new(0.5, 0.5, 0.5),
        CFrame = CFrame.new(position),
        Color = cfg.FlashInnerColor,
        Material = Enum.Material.Neon,
        Transparency = 0.2,
        Shape = Enum.PartType.Ball,
    })

    -- Cria mesh de anel
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.Sphere
    mesh.Scale = Vector3.new(1, 0.1, 1)
    mesh.Parent = ring

    VFXUtils.tweenAndDestroy(
        ring,
        TweenInfo.new(0.25, Enum.EasingStyle.Expo, Enum.EasingDirection.Out),
        {
            Size = Vector3.new(12, 12, 12) * intensity,
            Transparency = 1,
        }
    )
end

------------------------------------------------------------------------
-- EFEITOS DE CAMERA (Client-side)
------------------------------------------------------------------------
local function applyCameraEffects(intensity)
    -- Hit stop (congela brevemente)
    VFXUtils.hitStop(cfg.HitStopDuration * intensity)

    -- Screen shake
    VFXUtils.screenShake(
        cfg.ScreenShakeDuration,
        cfg.ScreenShakeMagnitude * intensity
    )

    -- Zoom punch
    task.delay(cfg.HitStopDuration, function()
        VFXUtils.zoomPunch(
            cfg.ZoomPunchIntensity * intensity,
            cfg.ZoomPunchDuration
        )
    end)
end

------------------------------------------------------------------------
-- SOM
------------------------------------------------------------------------
local function playImpactSound(position, intensity)
    local soundPart = VFXUtils.createPart({
        Size = Vector3.new(0.1, 0.1, 0.1),
        Position = position,
        Transparency = 1,
    })

    VFXUtils.playSound(soundPart, cfg.ImpactSoundId, 1.5 * intensity, 0.9)
    Debris:AddItem(soundPart, 3)
end

------------------------------------------------------------------------
-- FUNCAO PRINCIPAL - BLACK FLASH
------------------------------------------------------------------------
function BlackFlashVFX.play(position, direction, intensity)
    intensity = intensity or 1
    direction = direction or Vector3.new(0, 1, 0)

    -- 1. Flash principal (esfera negra/vermelha)
    createMainFlash(position, intensity)

    -- 2. Relampagos negros
    createLightningBurst(position, intensity)

    -- 3. Onda de choque
    createShockwave(position, intensity)

    -- 4. Linhas radiais
    createSpeedlines(position, intensity)

    -- 5. Particulas de energia negra
    createDarkEnergyParticles(position, intensity)

    -- 6. Anel de impacto
    createImpactRing(position, intensity)

    -- 7. Efeitos de camera
    applyCameraEffects(intensity)

    -- 8. Som
    playImpactSound(position, intensity)
end

------------------------------------------------------------------------
-- VARIACAO: BLACK FLASH CARREGADO (mais intenso)
------------------------------------------------------------------------
function BlackFlashVFX.playCharged(position, direction)
    -- Versao mais poderosa com intensidade 1.8
    BlackFlashVFX.play(position, direction, 1.8)

    -- Adiciona segundo burst de relampagos atrasado
    task.delay(0.1, function()
        createLightningBurst(position, 1.2)
    end)

    -- Onda de choque extra
    task.delay(0.08, function()
        createShockwave(position, 1.3)
    end)
end

------------------------------------------------------------------------
-- PREVIEW / TESTE
------------------------------------------------------------------------
function BlackFlashVFX.preview(position)
    -- Versao com intensidade menor para teste
    BlackFlashVFX.play(position, nil, 0.6)
end

return BlackFlashVFX
