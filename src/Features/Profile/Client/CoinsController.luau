local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Replica = require(ReplicatedStorage.Packages.Replica)

local player = Players.LocalPlayer
local hudGui = player.PlayerGui:WaitForChild("HUDGui")

local Private = {}
local Shared = {}

function Shared.OnStart()
	Replica.OnNew("Profile", Private.OnProfile)
end

function Private.OnProfile(replicaInstance)
	replicaInstance:OnSet({ "Coins" }, Private.UpdateCoins)

	Private.UpdateCoins(replicaInstance.Data.Coins)
end

function Private.UpdateCoins(value: number)
	hudGui.Coins.Amount.Text = tostring(value)
end

return Shared
