--!strict

-- // Dependencies

const Internals = script.Parent.Internals

const Snitch = require(Internals.Snitch)
const Networking = require(Internals.Networking)

const Types = require(script.Parent.Parent.Types)

const U = require(script.U)

-- // Public API

const _Events = Snitch.Setup<<Types.Events>>("Events")
const Events = setmetatable({
	WaitFor = _Events.WaitFor,
	ListenTo = _Events.ListenTo,
	U = U
}, {
	__index = function(self, Key)
		const func = function(...)
			Snitch.Notify("Events", Key, ...)
			table.insert(Networking.Queue.Events, { [Key] = { ... } })
		end
		rawset(self, Key, func)
		return func
	end,
})

-- // Listener

Networking.ListenTo<<"Events">>("Events", function(EventLoad)
	for _, Event in EventLoad do
		for Key, Args in Event do
			Snitch.Notify("Events", Key, table.unpack(Args))
		end
	end
end)

return Events :: typeof(_Events) & { U: typeof(U) }
