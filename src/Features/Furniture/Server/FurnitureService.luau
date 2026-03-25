local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileService = require(ServerScriptService.Features.Profile.ProfileService)
local Configs = require(ReplicatedStorage.Core.Configs)
local Comm = require(ReplicatedStorage.Packages.Comm)

local FurnitureComm = Comm.ServerComm.new(ReplicatedStorage, "FurnitureComm")

local Private = {}
local Shared = {}

function Shared.OnStart()
	FurnitureComm:BindFunction("TryGetEquippedItem", Private.TryGetEquippedItem)
	FurnitureComm:BindFunction("TrySellItem", Private.TrySellItem)
end

function Private.TryGetEquippedItem(player: Player)
	local result = {
		Status = "EMPTY",
		Value = 0,
	}

	local character = player.Character
	if not character then
		return result
	end

	local tool = character:FindFirstChildOfClass("Tool")
	if not tool then
		return result
	end

	local toolConfig = Configs.FurnitureConfig[tool.Name]
	if not toolConfig then
		return result
	end

	local isDirty = tool:GetAttribute("IsDirty")

	if isDirty then
		result.Status = "DIRTY"
	else
		result.Status = "OFFER"
		result.Value = toolConfig.SellPrice
	end

	return result
end

function Private.TrySellItem(player: Player)
	local character = player.Character
	if not character then
		return false
	end

	local result = Private.TryGetEquippedItem(player)
	if result.Status ~= "OFFER" then
		return false
	end

	local tool = character:FindFirstChildOfClass("Tool")
	if not tool then
		return false
	end

	local toolConfig = Configs.FurnitureConfig[tool.Name]
	if not toolConfig then
		return false
	end

    ProfileService.UpdateProfile(player, {
        Name = "CURRENCY_ADDED",
        Amount = result.Value,
    })

    tool:Destroy()

	return true
end

return Shared
