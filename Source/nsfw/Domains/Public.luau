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

const _Public = {} :: { [string]: { [unknown]: unknown } }
const PlayerProxies = {} :: { [string]: any }
const Public = setmetatable({}, {
	__index = function(_, Key: unknown)
		if Key == "me" then
			if RunService:IsServer() then
				error("Server `me` has nothing.")
			end
			
			const UserId = tostring(assert(Players.LocalPlayer).UserId)
			return PlayerProxies[UserId]
		end
		
		if typeof(Key) == "Instance" and Key:IsA("Player") then
			return PlayerProxies[tostring(Key.UserId)]
		end
		
		error(`Invalid key: {Key}`)
	end,
	__newindex = function() error("Ya can't write to Public.") end,
}) :: {
	[Player]: typeof(Snitch.Setup<<Types.Public>>(nil :: any)),
	me: typeof(Snitch.Setup<<Types.Public>>(nil :: any))
}

-- // Public Functions

const function NewPlayerProxy(UserId: string)
	const Proxy = Snitch.Setup<<Types.Public>>(`Public_{UserId}`)
	_Public[UserId] = _Public[UserId] or {}
	return setmetatable(Proxy, {
		__index = _Public[UserId],
		__newindex = function(_, Key: unknown, Value: unknown)
			if RunService:IsClient() then
				error(`I don't trust you (the Client) to write to Public[{Players.LocalPlayer}]!`)
			end
			
			_Public[UserId][Key] = Value
			
			if Networking.Queue.Public[UserId] == nil then Networking.Queue.Public[UserId] = {} end
			Networking.Queue.Public[UserId][Key] = Value
			
			if typeof(Value) == "table" then 
				DeepFreeze(Value) 
			end
			
			Snitch.Notify(`Public_{UserId}`, Key, Value)
		end,
	})
end

-- // Setup

for _, Player in Players:GetPlayers() do
	PlayerProxies[tostring(Player.UserId)] = NewPlayerProxy(tostring(Player.UserId))
end

Players.PlayerAdded:Connect(function(Player)
	PlayerProxies[tostring(Player.UserId)] = NewPlayerProxy(tostring(Player.UserId))
end)

Players.PlayerRemoving:Connect(function(Player)
	task.defer(function()
		_Public[tostring(Player.UserId)] = nil
		PlayerProxies[tostring(Player.UserId)] = nil
		Snitch._Internal[`Public_{Player.UserId}`] = nil
		Networking.Queue.Public[tostring(Player.UserId)] = nil
	end)
end)

-- // Data

if RunService:IsClient() then
	Networking.ListenTo<<"Public">>("Public", function(PublicLoad)
		for UserId, Data in PublicLoad do
			if not Players:GetPlayerByUserId(tonumber(UserId) :: any) then continue end
			if _Public[UserId] == nil then _Public[UserId] = {} end
			for Key, Value in Data do
				_Public[UserId][Key] = Value
				Snitch.Notify(`Public_{UserId}`, Key, Value)
			end
		end
	end)
else
	Players.PlayerAdded:Connect(function(Player)
		if next(_Public) then
			Networking._RemoteEvent:FireClient(Player, { Public = _Public })
		end
	end)
end

return Public
