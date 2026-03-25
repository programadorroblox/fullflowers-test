local DEFAULT_WALK_SPEED = 16

local Shared = {}

function Shared.Freeze(character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 0
	end

	return humanoid
end

function Shared.Unfreeze(character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = DEFAULT_WALK_SPEED
	end

	return humanoid
end

return Shared
