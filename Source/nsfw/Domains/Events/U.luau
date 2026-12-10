--!strict

-- // Dependencies

const Internals = script.Parent.Parent.Internals

const Snitch = require(Internals.Snitch)
const Networking = require(Internals.Networking)

const Types = require(script.Parent.Parent.Parent.Types)

-- // Public API

const _UreliableEvents = Snitch.Setup<<Types.UnreliableEvents>>("UnreliableEvents")
const UnreliableEvents = setmetatable({
	WaitFor = _UreliableEvents.WaitFor,
	ListenTo = _UreliableEvents.ListenTo
}, {
	__index = function(self, Key: unknown)
		const func = function(...)
			table.insert(Networking.Queue.UnreliableEvents, { [Key] = { ... } })
		end
		rawset(self, Key, func)
		return func
	end,
})

-- // Listeners

Networking.ListenTo<<"UnreliableEvents">>("UnreliableEvents", function(EventLoad)
	if typeof(EventLoad) ~= "table" then return end
	
	for _, Events in EventLoad do
		if typeof(Events) ~= "table" then continue end
		
		for Key, Args in Events do
			if typeof(Args) ~= "table" then continue end
			
			Snitch.Notify("UnreliableEvents", Key, table.unpack(Args))
		end
	end
end)

return UnreliableEvents :: typeof(_UreliableEvents)