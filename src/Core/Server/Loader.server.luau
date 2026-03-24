local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage.Packages.Loader)

local Services = ServerScriptService.Features

Loader.SpawnAll(Loader.LoadDescendants(Services, Loader.MatchesName("Service$")), "OnStart")
