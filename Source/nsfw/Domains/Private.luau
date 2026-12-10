--!strict

-- // Services

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

-- // Dependencies

const Internals = script.Parent.Internals
const Utils = Internals.Utils

const Snitch = require(Internals.Snitch)
const Networking = require(Internals.Networking)

const DeepFreeze = require(Utils.DeepFreeze)

const Types = require(script.Parent.Parent.Types)

-- // Public API

const _Private = {} :: { [string]: { [unknown]: unknown } }
const PlayerProxies = {} :: { [string]: any }
const Private = setmetatable({}, {
	__index = function(_, Key: unknown)
		if Key == "me" then
			if RunService:IsServer() then
				error("Server `me` has nothing.")
			end
			
			const UserId = tostring(assert(Players.LocalPlayer).UserId)
			return PlayerProxies[UserId]
		end
		
		if typeof(Key) == "Instance" and Key:IsA("Player") then
			if RunService:IsClient() and Key ~= Players.LocalPlayer then
				error("Ya can't read the Private data of other Clients.")
			end
			return PlayerProxies[tostring(Key.UserId)]
		end
		
		error(`Invalid key: {Key}`)
	end,
	__newindex = function() error("Ya can't write to Private.") end,
}) :: {
	[Player]: typeof(Snitch.Setup<<Types.Private>>(nil :: any)),
	me: typeof(Snitch.Setup<<Types.Private>>(nil :: any))
}

-- // Public Functions

const function NewPlayerProxy(UserId: string)
	const Proxy = Snitch.Setup<<Types.Private>>(`Private_{UserId}`)
	_Private[UserId] = _Private[UserId] or {}
	return setmetatable(Proxy, {
		__index = _Private[UserId],
		__newindex = function(_, Key: unknown, Value: unknown)
			if RunService:IsClient() then
				error(`I don't trust you (the Client) to write to Private[{Players.LocalPlayer}]!`)
			end
			
			_Private[UserId][Key] = Value
			
			if Networking.Queue.Private[UserId] == nil then Networking.Queue.Private[UserId] = {} end
			Networking.Queue.Private[UserId][Key] = Value
			
			if typeof(Value) ~= "table" then return end
			DeepFreeze(Value)
			
			Snitch.Notify(`Private_{UserId}`, Key, Value)
		end,
	})
end

-- // Data

if RunService:IsClient() then
	const UserId = tostring(assert(Players.LocalPlayer).UserId)
	PlayerProxies[UserId] = NewPlayerProxy(UserId)
	
	Networking.ListenTo<<"Private">>("Private", function(PlayerLoad)
		for Key, Value in PlayerLoad do
			_Private[UserId][Key] = Value
			Snitch.Notify(`Private_{UserId}`, Key, Value)
		end
	end)
else
	for _, Player in Players:GetPlayers() do
		PlayerProxies[tostring(Player.UserId)] = NewPlayerProxy(tostring(Player.UserId))
	end
	
	Players.PlayerAdded:Connect(function(Player)
		PlayerProxies[tostring(Player.UserId)] = NewPlayerProxy(tostring(Player.UserId))
	end)
	
	Players.PlayerRemoving:Connect(function(Player)
		task.defer(function()
			_Private[tostring(Player.UserId)] = nil
			PlayerProxies[tostring(Player.UserId)] = nil
			Snitch._Internal[`Private_{Player.UserId}`] = nil
			Networking.Queue.Private[tostring(Player.UserId)] = nil
		end)
	end)
end

return Private