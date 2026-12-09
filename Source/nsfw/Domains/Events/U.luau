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
			Snitch.Notify("UnreliableEvents", Key, ...)
			table.insert(Networking.Queue.UnreliableEvents, { [Key] = { ... } })
		end
		rawset(self, Key, func)
		return func
	end,
})

-- // Listeners

Networking.ListenTo<<"UnreliableEvents">>("UnreliableEvents", function(EventLoad)
	for _, Event in EventLoad do
		for Key, Args in Event do
			Snitch.Notify("UnreliableEvents", Key, table.unpack(Args))
		end
	end
end)

return UnreliableEvents :: typeof(_UreliableEvents)
