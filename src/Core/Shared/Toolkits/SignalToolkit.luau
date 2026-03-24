local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Private = {}
local Shared = {}

function Private.GetFromClient(featureName: string)
	local player = Players.LocalPlayer
	if not player then
		warn("[GetSignals] - LocalPlayer not found!")
	end

	local playerScripts = player:WaitForChild("PlayerScripts")

	return playerScripts:WaitForChild("Features"):WaitForChild(featureName):WaitForChild("Signals")
end

function Private.GetFromServer(featureName: string)
	return ServerScriptService.Features:WaitForChild(featureName):WaitForChild("Signals")
end

function Shared.GetSignals(featureName: string)
	local signalModule: ModuleScript = nil

	if RunService:IsClient() then
		signalModule = Private.GetFromClient(featureName)
	else
		signalModule = Private.GetFromServer(featureName)
	end

	if not signalModule or not signalModule:IsA("ModuleScript") then
		warn(`[GetSignals] - The {featureName} signals not found`)
	end

	return require(signalModule)
end

return Shared
