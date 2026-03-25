local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Configs = require(ReplicatedStorage.Core.Configs)
local CameraToolkit = require(ReplicatedStorage.Core.Toolkits.CameraToolkit)
local CharacterToolkit = require(ReplicatedStorage.Core.Toolkits.CharacterToolkit)
local SignalToolkit = require(ReplicatedStorage.Core.Toolkits.SignalToolkit)
local Comm = require(ReplicatedStorage.Packages.Comm)
local Janitor = require(ReplicatedStorage.Packages.Janitor)

local FurnitureComm = Comm.ClientComm.new(ReplicatedStorage, false, "FurnitureComm"):BuildObject()
local NPCSignals = SignalToolkit.GetSignals("NPC")
local DialogueSignals = SignalToolkit.GetSignals("Dialogue")
local NPCsFolder = workspace:WaitForChild("NPCs")

local camera = workspace.CurrentCamera
local player = Players.LocalPlayer
local janitor = Janitor.new()

local dialogGui = player.PlayerGui:WaitForChild("DialogueGui")
local wrapper = dialogGui.Wrapper
local content = wrapper.Content
local actions = wrapper.Actions
local cancelButton = actions.CancelButton
local sellButton = actions.SellButton

local Private = {}
local Shared = {}

function Shared.OnStart()
	NPCSignals.PromptTriggered:Connect(Private.OnPromptTriggered)

	sellButton.Activated:Connect(Private.OnSellButtonActivated)
	cancelButton.Activated:Connect(Private.OnCancelButtonActivated)
end

function Private.OnPromptTriggered(npcName: string)
	local npc = NPCsFolder:FindFirstChild(npcName)
	if not npc then
		return
	end

	local objects = Private.GetNPCObjects(npc)
	if not objects then
		return
	end

	local character = player.Character or player.CharacterAdded:Wait()
	CharacterToolkit.Freeze(character)

	character:PivotTo(objects.PlayerSpawn.CFrame)

	CameraToolkit.AnimateTo(camera, objects.CameraHolder.CFrame)
		:andThen(function()
			Private.StartDialogue(npcName)
		end)
		:catch(function(err)
			warn("Camera animation failed:", err)
		end)
end

function Private.OnSellButtonActivated()
	local success = FurnitureComm:TrySellItem()
	Private.EndingDialogue(success)
end

function Private.OnCancelButtonActivated()
	Private.CloseDialogue()
end

function Private.GetNPCObjects(npc: Model)
	local playerSpawn = npc:FindFirstChild("PLAYER_SPAWN")
	local cameraHolder = npc:FindFirstChild("CAMERA_HOLDER")

	if not playerSpawn or not cameraHolder then
		warn("NPC is missing required objects: " .. npc.Name)
		return nil
	end

	return {
		PlayerSpawn = playerSpawn,
		CameraHolder = cameraHolder,
	}
end

function Private.GetDialogueLine(status: string)
	local dialogLines = Configs.DialogConfig[status]
	if not dialogLines then
		warn("No dialogue configuration found for item status: " .. status)
		return
	end

	local line = dialogLines[math.random(1, #dialogLines)]
	if not line then
		warn("No dialogue lines available for item status: " .. status)
		return
	end

	return line
end

function Private.StartDialogue(npcName: string)
	local result = FurnitureComm:TryGetEquippedItem()
	local line = Private.GetDialogueLine(result.Status)

	if result.Status == "OFFER" then
		line = string.format(line, result.Value)
	end

	Private.ShowDialogue(npcName, line, result.Status)
end

function Private.ShowDialogue(npcName: string, line: string, status: string)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

	janitor:Add(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
	end)

	if status == "OFFER" then
		sellButton.Visible = true

		janitor:Add(function()
			sellButton.Visible = false
		end)
	end

	content.Info.Speech.Text = line
	cancelButton.Visible = true
	wrapper.Visible = true

	janitor:Add(function()
		wrapper.Visible = false
	end)
end

function Private.EndingDialogue(success: boolean)
	local status = success and "SOLD" or "FAIL"

	sellButton.Visible = false
	cancelButton.Visible = false

	local line = Private.GetDialogueLine(status)
	content.Info.Speech.Text = line

	task.wait(2)
	Private.CloseDialogue()
end

function Private.CloseDialogue()
	local character = player.Character or player.CharacterAdded:Wait()

	CameraToolkit.Reset(camera, character):andThen(function()
		CharacterToolkit.Unfreeze(character)
		janitor:Cleanup()
		DialogueSignals.DialogueEnded:Fire()
	end)
end

return Shared
