# Code structure audit

Audit of `src/` against the owner's code-optimization rules. No behaviour change is intended by any
step below; each step is a refactor that keeps every public module working.

## 1. Summary

- There is no single public entry point: other server code would have to require
  `MembershipService` directly, so the resolver's file name is the package's public contract.
- `MembershipService.hasGamePremium` mixes a decision (is a Game Pass configured?) with an effect
  (the `MarketplaceService` ownership call and its fail-closed handling) in one function.
- `PremiumButton.build` builds the GUI, wires the purchase prompt, and parents the GUI in one
  function, with the click handler as an inline closure.
- The shared folder name `"MembershipShared"` and the log prefix `"[Membership]"` are each written
  in several files (duplicated facts); low cost today, noted for later.
- There is no automated test coverage and no Luau toolchain in this environment, so every step must
  be provable by reading.

## 2. Current structure

```
src/
  server/                      (Script "Server" in ServerScriptService)
    init.server.luau           bootstrap: creates the sync RemoteEvent, publishes status
    MembershipService.luau     resolver: Roblox Premium, Game Premium, full status   [!] mixed step
  client/                      (LocalScript "Client" in StarterPlayerScripts)
    init.client.luau           bootstrap: forwards the sync event to the controller, renders UI
    MembershipController.luau  read-only store of the local player's status + Changed signal
    PremiumButton.luau         "Get Roblox Premium" call-to-action                    [!] mixed build
  shared/                      (Folder "MembershipShared" in ReplicatedStorage)
    Config.luau                Game Pass id and RemoteEvent name
    Types.luau                 MembershipStatus type
```

Dependency graph (arrows point from caller to callee):

```
server/init.server ──> server/MembershipService ──> shared/Config
        │                         └──────────────> shared/Types
        └──────────────> shared/Config
                                                    [!] no public API module; consumers
                                                        would bind to MembershipService

client/init.client ──> client/MembershipController ──> shared/Types
        ├──────────────> client/PremiumButton
        └──────────────> shared/Config
```

No cycles and no upward edges. Fan-in is highest on `shared/Config` (3). Test coverage: none.

## 3. Target structure

```
src/
  server/    server layer: resolves membership authoritatively and exposes it to server consumers
    init.server.luau           bootstrap only: owns the sync RemoteEvent and publishes via the API
    MembershipAPI.luau         the single public entry point for server consumers; delegates only
    MembershipService.luau     resolution logic, with the Game Pass ownership effect in its own step
  client/    client layer: observes synced status and renders UI, never asserts membership
    init.client.luau
    MembershipController.luau
    PremiumButton.luau         GUI construction separate from the purchase-prompt effect
  shared/    shared layer: types and configuration read by both sides
    Config.luau
    Types.luau
```

Target graph:

```
consumers / server/init.server ──> server/MembershipAPI ──> server/MembershipService ──> shared/*
```

## 4. Steps

1. **Safety net.** No test runner or Luau toolchain is available, so the net is careful reading of
   each diff plus keeping every existing module and its exported names unchanged. Risk: none.
2. **Add `src/server/MembershipAPI.luau`.** A new module that re-exports
   `MembershipService.isRobloxPremium`, `hasGamePremium`, and `resolve` with typed signatures and
   re-exports the `MembershipStatus` type. `init.server.luau` requires it instead of
   `MembershipService`. `MembershipService` stays in place, so any existing require keeps working.
   Risk: low. Proof: the API fields are the same function values as the service's, so every call
   runs the same code.
3. **Extract the Game Pass ownership lookup** (`src/server/MembershipService.luau`). Move the
   `pcall` around `UserOwnsGamePassAsync`, its `warn`, and the `== true` coercion into a local
   `ownsGamePass(userId, gamePassId)`; `hasGamePremium` keeps the configuration decision and calls
   it. Risk: low. Proof: same guard order, same arguments (`player.UserId`), same warning text,
   same return values on every path.
4. **Extract the purchase-prompt handler** (`src/client/PremiumButton.luau`). Move the inline
   `Activated` closure into a named local `promptPremiumPurchase()`, connected at the same point in
   `build`. Risk: low. Proof: the handler body is unchanged and is connected before the GUI is
   parented, exactly as before.
5. **Later (not in this task): one home for `"MembershipShared"` and `"[Membership]"`.** Needs a
   decision on where a folder name can live, since `Config` itself sits inside that folder.
6. **Later (not in this task): argument validation in `MembershipAPI`.** AGENTS.md asks server
   functions to validate their `Player` argument; adding it changes behaviour for bad input, so it
   ships as its own `fix`/`feat` commit, not inside a refactor.

## 5. Examples

Central API (step 2), before: a consumer binds to the resolver's file.

```luau
local MembershipService = require(ServerScriptService.Server.MembershipService)
local status = MembershipService.resolve(player)
```

After: a consumer binds to the one public module.

```luau
local MembershipAPI = require(ServerScriptService.Server.MembershipAPI)
local status: MembershipAPI.MembershipStatus = MembershipAPI.resolve(player)
```

Game Pass lookup (step 3), before:

```luau
function MembershipService.hasGamePremium(player: Player): boolean
	local gamePassId = Config.gamePremiumGamePassId
	if gamePassId <= 0 then
		return false
	end
	local ok, ownsOrErr = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamePassId)
	end)
	-- warn and fail closed ...
end
```

After:

```luau
local function ownsGamePass(userId: number, gamePassId: number): boolean
	local ok, ownsOrErr = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(userId, gamePassId)
	end)
	if not ok then
		warn(`[Membership] Game Premium check failed for {userId}: {ownsOrErr}`)
		return false
	end
	return ownsOrErr == true
end

function MembershipService.hasGamePremium(player: Player): boolean
	local gamePassId = Config.gamePremiumGamePassId
	if gamePassId <= 0 then
		return false
	end
	return ownsGamePass(player.UserId, gamePassId)
end
```

## 6. Not changing

- **`MembershipService` as a forwarder.** It is not documented as the public API, so it stays the
  implementation and `MembershipAPI` delegates to it rather than replacing it.
- **Argument validation and retries.** AGENTS.md asks for validated arguments and log-and-retry on
  `MarketplaceService` failure. Both change behaviour, so they are left for a separate change.
- **`"MembershipShared"` / `"[Membership]"` duplication.** Three and two occurrences; moving them
  needs a design decision (step 5), and the gain is small.
- **`MembershipService.resolve`.** Already a single step that composes the two checks.
- **Client bootstrap and `MembershipController`.** Each already holds one responsibility; the
  controller's module-level state is the intended read-only store.
- **`init.server.luau` RemoteEvent creation.** Four lines in the bootstrap that owns the event;
  extracting it adds a unit without a second reason to change.
- **Performance.** No measurement shows a problem; nothing is optimized.
- **File moves.** The layout already matches the server/client/shared layers; no move is needed.
