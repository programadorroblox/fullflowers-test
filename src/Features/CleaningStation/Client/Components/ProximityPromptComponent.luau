local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comm = require(ReplicatedStorage.Packages.Comm)
local Component = require(ReplicatedStorage.Packages.Component)
local Janitor = require(ReplicatedStorage.Packages.Janitor)

local CleaningStationComm = Comm.ClientComm.new(ReplicatedStorage, false, "CleaningStationComm"):BuildObject()

local player = Players.LocalPlayer

local ProximityPromptComponent = Component.new({
	Tag = "CleaningStation",
})

function ProximityPromptComponent:Construct()
	self._janitor = Janitor.new()
end

function ProximityPromptComponent:Start()
	local prompt: ProximityPrompt = self:_createPrompt()

	prompt.Triggered:Connect(function()
		self:_onTriggered()
	end)
end

function ProximityPromptComponent:Stop() end

function ProximityPromptComponent:_createPrompt()
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Clean"
	prompt.ObjectText = "Cleaning Station"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 10
	prompt.Parent = self.Instance

	self._janitor:Add(prompt, "Destroy")

	return prompt
end

function ProximityPromptComponent:_onTriggered()
	local character = player.Character or player.CharacterAdded:Wait()
	if not character then
		return
	end

	local tool = character:FindFirstChildOfClass("Tool")
	if not tool then
		return
	end

	local isDirty = tool:GetAttribute("IsDirty")
	if not isDirty then
		warn("This tool is not dirty!")
		return
	end

	local success = CleaningStationComm:TryClean()
	if not success then
		warn("Failed to clean the tool!")
		return
	end

	warn("Tool cleaned successfully!")
end

return ProximityPromptComponent
