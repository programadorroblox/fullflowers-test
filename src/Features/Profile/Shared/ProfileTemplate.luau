local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Core.Types)

local DEFAULT_PROFILE_TEMPLATE: Types.TProfile = {
	Coins = 0,
}

return DEFAULT_PROFILE_TEMPLATE
