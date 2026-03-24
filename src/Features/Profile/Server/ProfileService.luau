local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileActionHandler = require(script.Parent.ProfileActionHandler)
local SignalToolkit = require(ReplicatedStorage.Core.Toolkits.SignalToolkit)
local Types = require(ReplicatedStorage.Core.Types)
local ProfileTemplate = require(ReplicatedStorage.Features.Profile.ProfileTemplate)
local ProfileStore = require(ServerScriptService.Packages.ProfileStore)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Replica = require(ReplicatedStorage.Packages.Replica)

local TOKEN = Replica.Token("Profile")
local DATASTORE_NAME = `PlayerData_{RunService:IsStudio() and "dev" or "prod"}`

local DataStore = ProfileStore.New(DATASTORE_NAME, ProfileTemplate)
local ProfileSignals = SignalToolkit.GetSignals("Profile")
local ProfileHandler = ProfileActionHandler.new()

local playerData = {}

local Private = {}
local Shared = {}

function Shared.OnStart()
	Players.PlayerAdded:Connect(Private.OnPlayerAdded)
	Players.PlayerRemoving:Connect(Private.OnPlayerRemoving)

	for _, player in Players:GetPlayers() do
		task.defer(Private.OnPlayerAdded, player)
	end

	game:BindToClose(Private.OnShutdown)
end

function Private.OnPlayerAdded(player: Player)
	local janitor = Janitor.new()

	local success, session = pcall(function()
		return DataStore:StartSessionAsync(tostring(player.UserId), {
			Cancel = function()
				return player.Parent ~= Players
			end
		})
	end)

	if not success or not session then
		janitor:Destroy()
		warn(`[ProfileService] Failed to load profile for player {player.Name} ({player.UserId})`)
		player:Kick("Something is wrong, try again :)")
		return
	end

	session:AddUserId(player.UserId)
	session:Reconcile()

	local replica = Replica.New({
		Token = TOKEN,
		Data = session.Data,
	})

	janitor:Add(replica, "Destroy")

	if replica.ReadyPlayers[player] then
		replica:Subscribe(player)
	else
		replica.NewReadyPlayer:Connect(function(readyPlayer: Player)
			if readyPlayer == player then
				replica:Subscribe(player)
			end
		end)
	end

	local sessionEndConnection = session.OnSessionEnd:Connect(function()
		playerData[player].Janitor:Destroy()
		playerData[player] = nil
	end)

	janitor:Add(sessionEndConnection, "Disconnect")

	playerData[player] = {
		Janitor = janitor,
		Session = session,
		Replica = replica,
	}

	ProfileSignals.Loaded:Fire(player)
end

function Private.OnPlayerRemoving(player: Player)
	local data = playerData[player]
	if not data then
		warn(`[ProfileService] No profile data found for player {player.Name} ({player.UserId})`)
		return
	end

	data.Replica:Set({ "LastLogout" }, os.time())

	data.Session:EndSession()
end

function Private.OnShutdown()
	for _, data in playerData do
		data.Session:EndSession()
	end
end

function Shared.UpdateProfile(player: Player, action: Types.TProfileAction)
	local data = playerData[player]
	if not data then
		warn(`[ProfileService] No profile data found for player {player.Name} ({player.UserId})`)
		return
	end

	ProfileHandler:Run(data.Replica, action)
	ProfileSignals.Updated:Fire(player, action.Name, action)
end

function Shared.GetProfile(player: Player): Types.TProfile?
	local data = playerData[player]
	if not data then
		return nil
	end

	return data.Replica.Data :: Types.TProfile
end

return Shared
