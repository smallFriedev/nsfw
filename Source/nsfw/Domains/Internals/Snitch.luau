--!strict

-- // Dependencies

-- // Public Functions

const Snitch = {
	_Internal = {} :: { [string]: { [unknown]: { Threads: { [thread]: boolean? }, Listeners: { [(...unknown) -> ()]: boolean? } } } }
} -- I don't know what to name this lol.

function Snitch.Setup<DomainType>(Domain: string): DomainType & FinalDomainType<DomainType>
	const DomainProxy = {} :: any
	
	local D = Snitch._Internal[Domain]
	if not D then
		D = {}
		Snitch._Internal[Domain] = D
	end
	
	DomainProxy.WaitFor = setmetatable({}, {
		__index = function(_, Key: string)
			return function()
				if DomainProxy[Key] ~= nil then return DomainProxy[Key] end
				if D[Key] == nil then D[Key] = {} :: any end
				if D[Key].Threads == nil then D[Key].Threads = {} :: any end
				D[Key].Threads[coroutine.running()] = true
				return coroutine.yield()
			end
		end,
	})
	
	DomainProxy.ListenTo = setmetatable({}, {
		__index = function(_, Key: string)
			return function(func)
				if DomainProxy[Key] ~= nil then func(DomainProxy[Key]) end
				if D[Key] == nil then D[Key] = {} :: any end
				if D[Key].Listeners == nil then D[Key].Listeners = {} :: any end
				D[Key].Listeners[func] = true
				return function()
					D[Key].Listeners[func] = nil
				end
			end
		end,
	})
	
	return DomainProxy
end

function Snitch.Notify(Domain: string, Key: unknown, ...)
	const D = Snitch._Internal[Domain]
	if D == nil or D[Key] == nil then return end

	if D[Key].Threads ~= nil then
		const pThreads = D[Key].Threads
		D[Key].Threads = nil :: any
		for Thread in pThreads do
			task.spawn(Thread, ...)
		end
	end

	if D[Key].Listeners ~= nil then
		for Listener in D[Key].Listeners do
			Listener(...)
		end
	end
end

-- // Types

type function WaitForType(DomainType: type)
	if not DomainType:is("table") then
		return types.never
	end
	
	const Result = types.newtable()
	
	for KeyType, prop in DomainType:properties() do
		const ValueType = prop.read
		if ValueType then
			const WaitFn = if ValueType:is("function")
				then types.newfunction({ head = {} }, ValueType:parameters())
				else types.newfunction({ head = {} }, { head = { ValueType } })
			
			Result:setreadproperty(KeyType, WaitFn)
		end
	end

	return Result
end

type function ListenToType(DomainType: type)
	if not DomainType:is("table") then
		return types.never
	end
	
	const Result = types.newtable()
	const DisconnectType = types.newfunction({
		head = {},
	}, {
		head = {},
	})
	
	for KeyType, prop in DomainType:properties() do
		const ValueType = prop.read
		if ValueType then
			const funcType = if ValueType:is("function")
				then types.newfunction(ValueType:parameters(), { head = {} })
				else types.newfunction({ head = { ValueType } }, { head = {} })
			
			const ListenerFn = types.newfunction({
				head = { funcType },
			}, {
				head = { DisconnectType },
			})
			
			Result:setreadproperty(KeyType, ListenerFn)
		end
	end
	
	return Result
end

type FinalDomainType<DomainType> = {
	read WaitFor: WaitForType<DomainType>,
	read ListenTo: ListenToType<DomainType>,
}

return Snitch
