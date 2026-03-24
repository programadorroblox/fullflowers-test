local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Replica = require(ReplicatedStorage.Packages.Replica)

local Private = {}
local Shared = {}

function Shared.OnStart()
	Replica.RequestData()
end

return Shared
