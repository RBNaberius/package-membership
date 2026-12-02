# API

Every server-side consumer (other packages, game scripts) talks to the package through one module,
`MembershipAPI`. It lives in `src/server/MembershipAPI.luau`, which Rojo places at
`ServerScriptService.Server.MembershipAPI`.

```luau
local ServerScriptService = game:GetService("ServerScriptService")
local MembershipAPI = require(ServerScriptService.Server:WaitForChild("MembershipAPI"))

local status: MembershipAPI.MembershipStatus = MembershipAPI.resolve(player)
```

`MembershipAPI` only delegates to `MembershipService`, which holds the resolution logic. Require
`MembershipAPI`, not `MembershipService`, so the implementation can change without breaking you.

## Functions

| Function | Returns | Behaviour |
|---|---|---|
| `isRobloxPremium(player: Player)` | `boolean` | `true` when `player.MembershipType` is `Enum.MembershipType.Premium`. |
| `hasGamePremium(player: Player)` | `boolean` | `true` when the player owns the Game Pass in `Config.gamePremiumGamePassId`. Returns `false` when the id is `0` or less, or when `MarketplaceService` errors (fail closed, with a warning). Yields for the `MarketplaceService` call. |
| `resolve(player: Player)` | `MembershipStatus` | The full status: `{ userId, robloxPremium, gamePremium }`. Yields like `hasGamePremium`. |

## Types

`MembershipAPI.MembershipStatus` is the same type as `Types.MembershipStatus` in the shared folder:

```luau
export type MembershipStatus = {
	userId: number,
	robloxPremium: boolean,
	gamePremium: boolean,
}
```

## Client side

Clients never call `MembershipAPI`. The server pushes each player's status over the
`MembershipSyncEvent` RemoteEvent (name set by `Config.remoteName`) when the player joins and when
`Players.PlayerMembershipChanged` fires. The client stores it read-only in `MembershipController`.
