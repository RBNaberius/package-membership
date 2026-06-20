# RBNaberius Membership Library - AI Agents

This repository contains the core membership library for RBNaberius. Its sole responsibility is to determine and expose a player's **membership status** — specifically whether the player has **Roblox Premium** and whether the player has **Game Premium**. All AI agents working on this project must strictly adhere to the rules defined in this document and the architectural guidelines in [SKILLS.md](SKILLS.md).

## Commit Message Conventions (STRICT)

Commits MUST follow the Conventional Commits specification. Commit messages must be plain and contain no links; do not reference pull requests or issues with #.

**Structure**
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]

**Types**
* `fix:` — Patches a bug (PATCH).
* `feat:` — Introduces a new feature (MINOR).
* `BREAKING CHANGE:` — Introduces a breaking API change (MAJOR).
* Other supported types: `build:`, `chore:`, `ci:`, `docs:`, `style:`, `refactor:`, `perf:`, `test:`

**Examples**
* `feat(api)!: expose hasGamePremium on the membership service`
* `fix: cache Roblox Premium lookups per session`
* `chore(rojo): initial project structure`

## Git & Branching Workflow

* **Branch Isolation (CRITICAL):** NEVER work directly in the master branch. If the current branch is master, checkout a new branch immediately before making modifications.
* **Task Scoping:** When you start work from a user prompt, check whether it relates to the current branch. If the task is unrelated, create a new branch specific to it. If the work stays within the current scope — for example, adding a new function or fixing an error in existing work — do not create a new branch; continue on the current one.
* **Branch Naming (STRICT):** Must strictly follow the `{type}/{primary-noun}` or `{type}/{primary-noun}-{secondary-noun}` format. Do not use verbs or Jira IDs.
  * Allowed Types: `feat/`, `fix/`, `docs/`, `style/`, `refactor/`, `perf/`, `test/`, `build/`, `ci/`, `chore/`, `revert/`
* **Commit Frequency & Verification:** Commit each change or group related commits. Do not wait for the entire session to finish. Always check the diff before creating a commit.
* **Pull Requests (PR):** PRs must be opened sequentially in the correct order. Always ask the user for permission before creating a PR.
* **Branch Check Before Working:** Before starting any work, always check the current branch. You must never work directly in the master or main branch.

## Coding Standards & Code Generation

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
