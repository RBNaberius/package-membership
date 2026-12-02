---
name: project-src-index
description: Index of src/ — the files under `src/`.
---

# Project Src Index

**Scope:** `src/`
**Parent:** [root-index](root-index.md)

## src/client/

| File | Purpose |
|---|---|
| [`src/client/MembershipController.luau`](../../src/client/MembershipController.luau) | Read-only client store of the local player's synced membership status with a Changed signal. |
| [`src/client/PremiumButton.luau`](../../src/client/PremiumButton.luau) | Lazily built top-right 'Get Roblox Premium' button that opens Roblox's native Premium purchase prompt. |
| [`src/client/init.client.luau`](../../src/client/init.client.luau) | Client bootstrap: forwards the server's MembershipSyncEvent status to MembershipController and shows the Premium button for non-premium players. |

## src/server/

| File | Purpose |
|---|---|
| [`src/server/MembershipAPI.luau`](../../src/server/MembershipAPI.luau) | Central public API for server consumers; delegates isRobloxPremium, hasGamePremium and resolve to MembershipService and re-exports the MembershipStatus type. |
| [`src/server/MembershipService.luau`](../../src/server/MembershipService.luau) | Server-authoritative, fail-closed resolver for Roblox Premium, Game Premium (Game Pass ownership) and the full membership status. |
| [`src/server/init.server.luau`](../../src/server/init.server.luau) | Server bootstrap: creates the MembershipSyncEvent RemoteEvent and publishes each player's status (via MembershipAPI) on join and on membership change. |

## src/shared/

| File | Purpose |
|---|---|
| [`src/shared/Config.luau`](../../src/shared/Config.luau) | Shared configuration: the Game Premium Game Pass id and the sync RemoteEvent name. |
| [`src/shared/Types.luau`](../../src/shared/Types.luau) | Shared MembershipStatus type used by server and client. |
