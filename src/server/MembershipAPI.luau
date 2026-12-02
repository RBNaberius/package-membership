--!strict
-- Central public API of the membership package. Server-side consumers (other
-- packages, scripts) require this module and nothing else. It only delegates to
-- MembershipService; every check stays server-authoritative and fails closed.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage:WaitForChild("MembershipShared"):WaitForChild("Types"))
local MembershipService = require(script.Parent:WaitForChild("MembershipService"))

export type MembershipStatus = Types.MembershipStatus

export type MembershipAPI = {
	-- True when the player has Roblox Premium, read from the platform.
	isRobloxPremium: (player: Player) -> boolean,
	-- True when the player owns the configured Game Premium Game Pass; false on
	-- any error or when no Game Pass is configured.
	hasGamePremium: (player: Player) -> boolean,
	-- The player's full server-authoritative membership status.
	resolve: (player: Player) -> MembershipStatus,
}

local MembershipAPI: MembershipAPI = {
	isRobloxPremium = MembershipService.isRobloxPremium,
	hasGamePremium = MembershipService.hasGamePremium,
	resolve = MembershipService.resolve,
}

return MembershipAPI
