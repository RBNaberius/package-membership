--!strict
-- Authoritative resolver for player membership status.
--
-- Roblox Premium is read directly from the platform; Game Premium is verified
-- via MarketplaceService Game Pass ownership. Every check runs on the server and
-- FAILS CLOSED: on any error or uncertainty the player is treated as NOT a
-- member. The client is never trusted to report its own status.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("MembershipShared")
local Config = require(Shared:WaitForChild("Config"))
local Types = require(Shared:WaitForChild("Types"))

local MembershipService = {}

-- Roblox Premium: read authoritatively from the platform.
function MembershipService.isRobloxPremium(player: Player): boolean
	return player.MembershipType == Enum.MembershipType.Premium
end

-- Game Premium: verified via Game Pass ownership. Wraps the async call and
-- fails closed if MarketplaceService errors.
function MembershipService.hasGamePremium(player: Player): boolean
	local gamePassId = Config.gamePremiumGamePassId
	if gamePassId <= 0 then
		return false
	end

	local ok, ownsOrErr = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamePassId)
	end)

	if not ok then
		warn(`[Membership] Game Premium check failed for {player.UserId}: {ownsOrErr}`)
		return false
	end

	return ownsOrErr == true
end

-- Resolve the full, server-authoritative status for a player.
function MembershipService.resolve(player: Player): Types.MembershipStatus
	return {
		userId = player.UserId,
		robloxPremium = MembershipService.isRobloxPremium(player),
		gamePremium = MembershipService.hasGamePremium(player),
	}
end

return MembershipService
