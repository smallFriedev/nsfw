--!strict

-- // Services

const RunService = game:GetService("RunService")
const Players = game:GetService("Players")

-- // Dependencies

const Internals = script.Parent.Internals
const Utils = Internals.Utils

const Snitch = require(Internals.Snitch)
const Networking = require(Internals.Networking)

const DeepFreeze = require(Utils.DeepFreeze)

const Types = require(script.Parent.Parent.Types)

-- // Public API

const _Global = {}
const Global = setmetatable(Snitch.Setup<<Types.Global>>("Global"), {
	__index = _Global,
	__newindex = function(_, Key: unknown, Value: unknown)
		if RunService:IsClient() then 
			error("I don't trust you (the Client) to write to Global!")
		end
		
		_Global[Key] = Value
		
		Networking.Queue.Global[Key] = Value
		
		if typeof(Value) ~= "table" then return end
		DeepFreeze(Value)
		
		Snitch.Notify("Global", Key, Value)
	end,
})

-- // Data

if RunService:IsClient() then
	Networking.ListenTo<<"Global">>("Global", function(GlobalLoad)
		for Key, Value in GlobalLoad do
			_Global[Key] = Value
			Snitch.Notify("Global", Key, Value)
		end
	end)
else
	Players.PlayerAdded:Connect(function(Player)
		if next(_Global) then
			Networking._RemoteEvent:FireClient(Player, { Global = _Global })
		end
	end)
end

return Global