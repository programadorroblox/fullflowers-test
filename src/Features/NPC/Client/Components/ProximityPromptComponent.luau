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
	self._name = self.Instance.Parent.Name
end

function ProximityPromptComponent:Start()
	local prompt: ProximityPrompt = self:_createPrompt()

	self._janitor:Add(DialogueSignals.DialogueEnded:Connect(function()
		prompt.Enabled = true
	end), "Disconnect")

	self._janitor:Add(prompt.Triggered:Connect(function()
		prompt.Enabled = false
		NPCSignals.PromptTriggered:Fire(self._name)
	end), "Disconnect")
end

function ProximityPromptComponent:Stop() 
	self._janitor:Cleanup()
end

function ProximityPromptComponent:_createPrompt()
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Talk"
	prompt.ObjectText = self._name
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 10
	prompt.Parent = self.Instance

	self._janitor:Add(prompt, "Destroy")

	return prompt
end

return ProximityPromptComponent
