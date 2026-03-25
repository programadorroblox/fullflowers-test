local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)

local CleaningStationComm = Comm.ServerComm.new(ReplicatedStorage, "CleaningStationComm")

local Private = {}
local Shared = {}

function Shared.OnStart()
    CleaningStationComm:BindFunction("TryClean", Private.TryClean)
end

function Private.TryClean(player: Player)
    local character = player.Character
    if not character then
        return false
    end

    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then
        return false
    end

    local isDirty = tool:GetAttribute("IsDirty")
    if not isDirty then
        return false
    end

    tool:SetAttribute("IsDirty", false)
    return true
end

return Shared