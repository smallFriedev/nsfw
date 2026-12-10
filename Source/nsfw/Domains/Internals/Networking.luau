--!strict

-- // Services

const RunService = game:GetService("RunService")
const Players = game:GetService("Players")

-- // Constants

const Networking = { 
	Queue = {
		Global = {} :: GlobalLoad,
		Public = {} :: PublicLoad,
		Private = {} :: PrivateLoad,
		Events = {} :: EventLoad,
		UnreliableEvents = {} :: UnreliableEventLoad
	}
}

const Listeners = {} :: { [string]: { [(DomainLoad: DomainLoad) -> ()]: boolean } }
const Events = script.Parent.Parent.Parent.Events

-- // Private Functions

type brent = ((ClassName: "RemoteEvent") -> RemoteEvent) & 
           ((ClassName: "UnreliableRemoteEvent") -> UnreliableRemoteEvent)
const BaseRemoteEvent = (function(ClassName: "RemoteEvent" | "UnreliableRemoteEvent")
	if RunService:IsServer() then
		const C = Events:FindFirstChild(ClassName)
		if C then return C end
		
		const C = Instance.new(ClassName)
		C.Parent = Events
		return C
	end
	
	local C = Events:WaitForChild(ClassName)
	if C and C:IsA(ClassName) then
		return C
	end
	
	return error("Invalid remote class")
end :: any) :: brent

const function Respond<LoadType>(Load: LoadType, Domain: keyof<LoadType>)
	const Value = (Load :: { [any]: any })[Domain]
	if Value ~= nil and Listeners[Domain] ~= nil then
		for func in Listeners[Domain] do
			func(Value)
		end
	end
end

-- // Setup

Networking._RemoteEvent = BaseRemoteEvent("RemoteEvent")
Networking._UnreliableRemoteEvent = BaseRemoteEvent("UnreliableRemoteEvent")

-- // Public Functions

function Networking.ListenTo<DomainName>(Domain: DomainName & keyof<Payload & UnreliablePayload>, func: (DomainLoad: index<Payload & UnreliablePayload, DomainName>) -> ())
	if Listeners[Domain] == nil then Listeners[Domain] = {} end
	Listeners[Domain][func :: any] = true
end

-- // Sending

const Scheduler = RunService.Heartbeat:Connect(function()
	const Payload = {} :: Payload
	const UnreliablePayload = {} :: UnreliablePayload
	
	if RunService:IsServer() then
		if next(Networking.Queue.Global) then Payload.Global = Networking.Queue.Global end
		if next(Networking.Queue.Public) then Payload.Public = Networking.Queue.Public end
		
		if next(Networking.Queue.Events) then Payload.Events = Networking.Queue.Events end
		if next(Networking.Queue.UnreliableEvents) then UnreliablePayload.UnreliableEvents = Networking.Queue.UnreliableEvents end
		
		if next(Payload :: any) then Networking._RemoteEvent:FireAllClients(Payload) end
		if next(UnreliablePayload :: any) then Networking._UnreliableRemoteEvent:FireAllClients(UnreliablePayload) end
		
		if next(Networking.Queue.Private) then
			for UserId, PlayerLoad in Networking.Queue.Private do
				const UserId = Players:GetPlayerByUserId(tonumber(UserId) :: any)
				if not UserId then continue end
				Networking._RemoteEvent:FireClient(UserId, { Private = PlayerLoad })
			end
		end
	else
		if next(Networking.Queue.Events) then Payload.Events = Networking.Queue.Events end
		if next(Networking.Queue.UnreliableEvents) then UnreliablePayload.UnreliableEvents = Networking.Queue.UnreliableEvents end
		
		if next(Payload :: any) then Networking._RemoteEvent:FireServer(Payload) end
		if next(UnreliablePayload :: any) then Networking._UnreliableRemoteEvent:FireServer(UnreliablePayload) end
	end
	
	table.clear(Networking.Queue.Global)
	table.clear(Networking.Queue.Public)
	table.clear(Networking.Queue.Private)
	table.clear(Networking.Queue.Events)
	table.clear(Networking.Queue.UnreliableEvents)
end)

-- // Receiving

if RunService:IsServer() then
	Networking._RemoteEvent.OnServerEvent:Connect(function(Player: Player, Payload: Payload)
		if typeof(Payload) ~= "table" then return end
		
		Respond<<Payload>>(Payload :: Payload, "Events")
	end)
	Networking._UnreliableRemoteEvent.OnServerEvent:Connect(function(Player, UnreliablePayload: UnreliablePayload)
		if typeof(UnreliablePayload) ~= "table" then return end
		
		Respond<<UnreliablePayload>>(UnreliablePayload :: UnreliablePayload, "UnreliableEvents")
	end)
else
	Networking._RemoteEvent.OnClientEvent:Connect(function(Payload: Payload)
		if typeof(Payload) ~= "table" then return end
		
		Respond<<Payload>>(Payload :: Payload, "Global")
		Respond<<Payload>>(Payload :: Payload, "Public")
		Respond<<Payload>>(Payload :: Payload, "Private")
		Respond<<Payload>>(Payload :: Payload, "Events")
	end)
	Networking._UnreliableRemoteEvent.OnClientEvent:Connect(function(UnreliablePayload: UnreliablePayload)
		if typeof(UnreliablePayload) ~= "table" then return end
		
		Respond<<UnreliablePayload>>(UnreliablePayload :: UnreliablePayload, "UnreliableEvents")
	end)
end

-- // Types

export type GlobalLoad = { [unknown]: unknown }

-- `string` here is `tostring(UserId)`.
-- RemoteEvents convert non-string keys into strings.
-- I thought of just using the player name as it but might as well-
-- have parity with how data is stored in DataStores.
export type PublicLoad = { [string]: { [unknown]: unknown } }
export type PrivateLoad = { [string]: PlayerLoad }

-- This is what the listener receives.
-- For `PublicLoad`, everything is sent, `[string]` there only exists-
-- to tell that Client that this data belongs to this player.
-- For `PrivateLoad` that key is used to know who to send the data.
export type PlayerLoad = { [unknown]: unknown }

-- Writing here is done by appending events with events being the inner-
-- table keyed by the key and args packed into a table.
-- So `table.insert(Networking.Queue.Events, { [EventName] = {...} })` -> `{ { [EventName]: {...} } }`.
export type EventLoad = { { [unknown]: { unknown } } }
export type UnreliableEventLoad = { { [unknown]: { unknown } } }

type Payload = { 
	Global: GlobalLoad,
	Public: PublicLoad,
	Private: PlayerLoad,
	Events: EventLoad,
}

type UnreliablePayload = {
	UnreliableEvents: UnreliableEventLoad
}

type DomainLoad = GlobalLoad | PublicLoad | PlayerLoad | EventLoad | UnreliableEventLoad

return Networking
