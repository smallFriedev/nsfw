# Networking Solution For (all my) Woes

> *"To the pure, all things are pure, but to those who are corrupted, nothing is pure."*
>   — Titus 1:15

Write to a table on the server, read or listen to it on the client.

## To Use

Define types that can exist in `Types.luau`

```luau
export type Global = {
    SomeNumber: number,
	SomeString: string,
}

export type Public = {
    SomePublicFlag: boolean
}

export type Private = {
    SomePrivateNumber: number
}

export type Events = {
    SomethingHappened: (p0: number, p1: boolean) -> ()
}

export type UnreliableEvents = {
    MousePosition: (Vector3) -> ()
}
```

Server 2 All Clients

```luau
-- // Server

nsfw.Global.SomeNumber = 69
nsfw.Global.SomeString = "Hello from the Server."
```

```luau
-- // Client

const Number = nsfw.Global.WaitFor.SomeNumber()
print(Number)

nsfw.Global.ListenTo.SomeString(function(str)
    print(str)
end)

print(nsfw.Global.SomeNumber)
```

Server 2 Client(s)

```luau
-- // Server

nsfw.Public[Player].SomePublicFlag = true -- Syncs to all Clients owned by `Player`.
nsfw.Private[Player].SomePrivateNumber = 67 -- Syncs to only `Player`.
```

```luau
-- // Client

if nsfw.Public.me.WaitFor.SomePublicFlag() then -- `me` as in this Client.
    print(nsfw.Private.me.SomePrivateNumber)
end
```

RPC

```luau
-- // Server

nsfw.Events.SomethingHappened(999, false)

nsfw.Events.U.ListenTo.MousePosition(function(MousePosition)
    print(MousePosition)
end)
```

```luau
-- // Client

p0, p1 = nsfw.Events.WaitFor.SomethingHappened()

while task.wait() do
    const MousePosition = ...
    nsfw.Events.U.MousePosition(MousePosition)
end
```

## To Do

### Hopefully tomorrow me will fix that.
- Normal Events aren't received in the Server so 
- Specific player Events using keyword `Events.To({ Player }).Foo(...)`
- Pass the Player from Server `ListenTo`.
- Stop `Snitch` from Snitching to same boundary event listeners/waiting threads.
- `.Server` and `.Client` types for `nsfw`.
- Freeze table stored.

## Soon
- `iter` support.
- `WaitFor` timeout.
- `nil` sync.
- Plugin to place types in `Types.luau` for you.
