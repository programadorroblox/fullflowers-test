local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SignalToolkit = require(ReplicatedStorage.Core.Toolkits.SignalToolkit)
local Component = require(ReplicatedStorage.Packages.Component)
local Janitor = require(ReplicatedStorage.Packages.Janitor)

local NPCSignals = SignalToolkit.GetSignals("NPC")
local DialogueSignals = SignalToolkit.GetSignals("Dialogue")

local ProximityPromptComponent = Component.new({
	Tag = "NPCPrompt",
})

function ProximityPromptComponent:Construct()
	self._janitor = Janitor.new()
end

function ProximityPromptComponent:Start()
	local prompt: ProximityPrompt = self:_createPrompt()

	DialogueSignals.DialogueEnded:Connect(function()
		prompt.Enabled = true
	end)

	prompt.Triggered:Connect(function()
		prompt.Enabled = false
		NPCSignals.PromptTriggered:Fire(self.Instance.Parent.Name)
	end)
end

function ProximityPromptComponent:Stop() end

function ProximityPromptComponent:_createPrompt()
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Talk"
	prompt.ObjectText = "NPC"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 10
	prompt.Parent = self.Instance

	self._janitor:Add(prompt, "Destroy")

	return prompt
end

return ProximityPromptComponent
