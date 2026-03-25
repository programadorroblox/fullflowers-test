local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Promise = require(ReplicatedStorage.Packages.Promise)

local TWEEN_INFO = TweenInfo.new(0.5)

local Private = {}
local Shared = {}

function Shared.AnimateTo(camera: Camera, targetCFrame: CFrame)
	return Promise.new(function(resolve, reject, onCancel)
		camera.CameraType = Enum.CameraType.Scriptable

		local tween = TweenService:Create(camera, TWEEN_INFO, {
			CFrame = targetCFrame,
		})

		tween.Completed:Once(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed then
				resolve()
			else
				reject("Tween was cancelled")
			end
		end)

		onCancel(function()
			tween:Cancel()
		end)

		tween:Play()
	end)
end

function Shared.Reset(camera: Camera, character: Model)
	return Promise.new(function(resolve)
		local head = character:FindFirstChild("Head")
		if not (head and head:IsA("BasePart")) then
			resolve()
			return
		end

		local headCFrame = head.CFrame
		local targetCFrame = headCFrame * CFrame.new(0, 2, 5)

		local tween = TweenService:Create(camera, TWEEN_INFO, {
			CFrame = targetCFrame,
		})

		tween.Completed:Once(function()
			camera.CameraType = Enum.CameraType.Custom
			resolve()
		end)

		tween:Play()
	end)
end

return Shared
