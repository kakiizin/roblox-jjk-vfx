--[[
    init.lua
    Modulo principal que exporta todos os sub-modulos de VFX.

    USO:
        local VFX = require(ReplicatedStorage.VFXModules)
        VFX.BlackFlash.play(position)
        VFX.Dismantle.play(position)
]]

local VFXModules = {}

VFXModules.BlackFlash = require(script.BlackFlashVFX)
VFXModules.Dismantle = require(script.DismantleVFX)
VFXModules.Utils = require(script.VFXUtils)
VFXModules.Config = require(script.VFXConfig)

return VFXModules
