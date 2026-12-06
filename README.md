# Networking Solution For (all my) Woes

> *"To the pure, all things are pure, but to those who are corrupted and do not believe, nothing is pure."*
> 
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
```

Server 2 All Client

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
nsfw.Public[Player].SomePublicFlag= true -- Syncs to all Clients owned by `Player`.
nsfw.Private[Player].SomePrivateNumber = 67 -- Syncs to only `Player`.
```

```luau
-- // Client
if nsfw.Public.me.WaitFor.SomePublicFlag() then -- `me` an in this Client.
    print(nsfw.Private.me.SomePrivateNumber)
end
```

## To Do
- `iter` support.
- `WaitFor` timeout.
- Events (w Unreliable option).
- `nil` sync.
- Plugin to place types in `Types.luau` for you.
