# RBNaberius Membership — Agent Guide

This file covers this repository only. It describes this package and nothing outside it.

## What this package is

This repository is the RBNaberius Membership library. Its one responsibility is to resolve and expose a player's membership status: whether the player has Roblox Premium and whether the player has Game Premium.

## Layout

| Path | What lives there |
|---|---|
| `src/server/` | Server-authoritative logic, including the central API module |
| `src/client/` | Read-only client: observes replicated state and drives the UI |
| `src/shared/` | Server/client contract: types, constants, configuration, remote names |
| `wiki/information/` | Human documentation for this package |
| `wiki/logs/` | Release notes, one folder per version |
| `.agents/index/` | Every index of this repository, starting at `root-index.md` |
| `.agents/memory/` | Task records and decisions for this repository |

Start at [`.agents/index/root-index.md`](.agents/index/root-index.md) to find any file in this
repository. Installation is in [`wiki/information/installation.md`](wiki/information/installation.md).

## Central API

`MembershipAPI` ([`src/server/MembershipAPI.luau`](src/server/MembershipAPI.luau)) is the single public entry point of this package. Server-side
consumers require it and nothing else; extend it rather than reaching into the modules behind it.
Its methods are documented in [`wiki/information/api.md`](wiki/information/api.md).

## Coding Standards

When instructed to create, modify, or refactor code, agents MUST follow these principles:

* **Strict Luau Typing:** All Luau files (`.luau`) MUST begin with `--!strict`. You must explicitly declare types for variables, function parameters, return values, and exported module tables.
* **Structural Placement:** Before writing any code, verify its correct location based on the Client-Server separation model:
  * `src/server/` for backend logic: resolving membership status, verifying Game Premium entitlements, persisting any game-granted state, and exposing the core membership API to other server modules.
  * `src/client/` for reading replicated membership status and updating UI (e.g., premium badges, perk gating).
  * `src/shared/` for shared Constants, Types, Configs (e.g., Game Pass / product IDs and premium tiers), and RemoteEvents.
* **Authoritative Status Resolution & State Sync:** Membership is resolved on the server only.
  * **Roblox Premium** MUST be read authoritatively on the server from the player's membership (`Enum.MembershipType.Premium`); never trust a client-supplied claim. React to `Players.PlayerMembershipChanged` where a live signal is required.
  * **Game Premium** MUST be verified server-side via `MarketplaceService` (e.g., `UserOwnsGamePassAsync`) and/or a persisted entitlement. Persist any game-granted premium state through the **Custom In-House Session-Locked DataStore Wrapper**; it provides session locking, auto-save, and `BindToClose` safety with strict typing. Do NOT reintroduce third-party persistence libraries.
  * Synchronize status to the client exclusively via **Standard Roblox RemoteEvents** (the `MembershipSyncEvent`). The client must treat all received status as strictly read-only.
* **Internal API Validation:** As a core library, this module does not process client inputs directly. However, its server-side functions (e.g., `isRobloxPremium`, `hasGamePremium`) MUST rigorously validate all arguments passed by other server modules (valid `Player`/`userId`, well-formed IDs) before performing a lookup or mutation.
* **Fail Closed:** Treat `MarketplaceService` and DataStore failures defensively. On an errored or unknown result, resolve membership as **NOT granted** and log/retry — never grant premium on uncertainty.
* **Read-Only Client:** The client side of this library exists solely to observe status changes (received over the `MembershipSyncEvent` RemoteEvent) and update the GUI. It must not contain logic that asserts, requests, or grants membership.
* **Modularity:** Avoid monolithic scripts. Break complex logic into smaller, single-responsibility `ModuleScript` files.
* **Non-Blocking Critical Paths:** Do not yield (e.g., `task.wait()`) inside critical resolution logic unless explicitly wrapping a Roblox asynchronous call (`MarketplaceService`/DataStore).
