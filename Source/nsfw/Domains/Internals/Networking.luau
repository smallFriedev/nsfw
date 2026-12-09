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

type breType = ((ClassName: "RemoteEvent") -> RemoteEvent) & 
               ((ClassName: "UnreliableRemoteEvent") -> UnreliableRemoteEvent)
local BaseRemoteEvent = (function(ClassName: "RemoteEvent" | "UnreliableRemoteEvent")	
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
end :: any) :: breType

-- // Setup

Networking._RemoteEvent = BaseRemoteEvent("RemoteEvent")
Networking._UnreliableRemoteEvent = BaseRemoteEvent("UnreliableRemoteEvent")

-- // Public Functions

function Networking.ListenTo<DomainName>(Domain: DomainName & keyof<Payload & UnreliablePayload>, func: (DomainLoad: index<Payload & UnreliablePayload, DomainName>) -> ())
	if Listeners[Domain] == nil then Listeners[Domain] = {} end
	Listeners[Domain][func :: any] = true
end

-- // Data

const SchedulerSignal = RunService.Heartbeat:Connect(function()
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
				Networking._RemoteEvent:FireClient(Players:GetPlayerByUserId(tonumber(UserId) :: any), { Private = PlayerLoad })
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

if RunService:IsServer() then
	Networking._UnreliableRemoteEvent.OnServerEvent:Connect(function(Player, UnreliablePayload: UnreliablePayload)
		if UnreliablePayload.UnreliableEvents ~= nil and Listeners["UnreliableEvents"] ~= nil then
			for func in Listeners["UnreliableEvents"] do
				func(UnreliablePayload.UnreliableEvents)
			end
		end
	end)
else
	Networking._RemoteEvent.OnClientEvent:Connect(function(Payload: Payload)
		if typeof(Payload) ~= "table" then return end
		
		if Payload.Global ~= nil and Listeners["Global"] ~= nil then
			for func in Listeners["Global"] do
				func(Payload.Global)
			end
		end
		if Payload.Public ~= nil and Listeners["Public"] ~= nil then
			for func in Listeners["Public"] do
				func(Payload.Public)
			end
		end
		if Payload.Private ~= nil and Listeners["Private"] ~= nil then
			for func in Listeners["Private"] do
				func(Payload.Private)
			end
		end
		if Payload.Events ~= nil and Listeners["Events"] ~= nil then
			for func in Listeners["Events"] do
				func(Payload.Events)
			end
		end
	end)
	Networking._UnreliableRemoteEvent.OnClientEvent:Connect(function(UnreliablePayload: UnreliablePayload)
		if UnreliablePayload.UnreliableEvents ~= nil and Listeners["UnreliableEvents"] ~= nil then
			for func in Listeners["UnreliableEvents"] do
				func(UnreliablePayload.UnreliableEvents)
			end
		end
	end)
end

-- // Types

export type GlobalLoad = { [unknown]: unknown }
export type PublicLoad = { [string]: { [unknown]: unknown } }
export type PrivateLoad = { [string]: { [unknown]: unknown } }
export type PlayerLoad = { [unknown]: unknown }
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
