--[[
    VFXConfig.lua
    Configuracoes centrais para todos os efeitos visuais (VFX) de Jujutsu Kaisen.
    Ajuste os valores abaixo para personalizar os efeitos no seu jogo.
]]

local VFXConfig = {}

------------------------------------------------------------------------
-- CONFIGURACOES GERAIS
------------------------------------------------------------------------
VFXConfig.General = {
    EffectsFolder = "JJK_Effects",   -- Nome da pasta criada em workspace
    DebrisLifetime = 2,              -- Tempo (s) padrao para limpeza automatica
    MaxParticlesPerEffect = 200,     -- Limite de particulas por efeito
}

------------------------------------------------------------------------
-- BLACK FLASH - Configuracoes
------------------------------------------------------------------------
VFXConfig.BlackFlash = {
    -- Flash principal
    FlashDuration = 0.18,
    FlashMaxSize = Vector3.new(6, 6, 6),
    FlashColor = Color3.fromRGB(0, 0, 0),         -- Preto
    FlashInnerColor = Color3.fromRGB(255, 50, 50), -- Vermelho interno

    -- Relampago negro
    LightningColor = Color3.fromRGB(10, 10, 10),
    LightningBranchCount = 6,
    LightningSegments = 8,
    LightningDuration = 0.25,
    LightningThickness = 0.15,

    -- Particulas de energia negra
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

    -- Distorcao / onda de choque
    ShockwaveMaxSize = Vector3.new(20, 20, 0.3),
    ShockwaveDuration = 0.3,
    ShockwaveColor = Color3.fromRGB(20, 0, 0),

    -- Camera
    ScreenShakeDuration = 0.35,
    ScreenShakeMagnitude = 8,
    HitStopDuration = 0.06,
    ZoomPunchIntensity = 8,
    ZoomPunchDuration = 0.15,

    -- Linhas radiais (speedlines)
    SpeedlineCount = 12,
    SpeedlineLength = 6,
    SpeedlineColor = Color3.fromRGB(30, 0, 0),

    -- Luz
    PointLightColor = Color3.fromRGB(255, 30, 30),
    PointLightBrightness = 8,
    PointLightRange = 25,

    -- Som (IDs de sons do Roblox - substitua pelos seus)
    ImpactSoundId = "rbxassetid://9125402735",
    ChargeSoundId = "rbxassetid://9125402735",
}

------------------------------------------------------------------------
-- DISMANTLE - Configuracoes
------------------------------------------------------------------------
VFXConfig.Dismantle = {
    -- Cortes
    SlashCount = 5,
    SlashColor = Color3.fromRGB(200, 0, 0),
    SlashGlowColor = Color3.fromRGB(255, 50, 50),
    SlashThickness = 0.08,
    SlashLength = NumberRange.new(8, 15),
    SlashDuration = 0.2,
    SlashSpread = 12,

    -- Particulas de destruicao
    DebrisColor1 = Color3.fromRGB(80, 80, 80),
    DebrisColor2 = Color3.fromRGB(40, 40, 40),
    DebrisCount = 30,
    DebrisSize = NumberRange.new(0.2, 0.8),
    DebrisLifetime = NumberRange.new(0.5, 1.5),

    -- Marcas de corte (decals)
    CutMarkColor = Color3.fromRGB(150, 0, 0),
    CutMarkDuration = 3,

    -- Efeito de onda vermelha
    WaveColor = Color3.fromRGB(180, 0, 0),
    WaveDuration = 0.25,
    WaveMaxSize = Vector3.new(15, 0.2, 15),

    -- Particulas vermelhas flutuantes
    RedParticleRate = 80,
    RedParticleLifetime = NumberRange.new(0.3, 0.8),
    RedParticleSpeed = NumberRange.new(3, 8),
    RedParticleColor = Color3.fromRGB(255, 20, 20),

    -- Camera
    ScreenShakeDuration = 0.25,
    ScreenShakeMagnitude = 5,

    -- Luz
    SlashLightColor = Color3.fromRGB(255, 0, 0),
    SlashLightBrightness = 4,
    SlashLightRange = 15,

    -- Som
    SlashSoundId = "rbxassetid://9125402735",
    ImpactSoundId = "rbxassetid://9125402735",
}

return VFXConfig
