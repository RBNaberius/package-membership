--!strict
-- Read-only view of the local player's membership status. Updated only from the
-- server broadcast; exposes a Changed signal for UI. The client never asserts or
-- requests membership of its own accord.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage:WaitForChild("MembershipShared"):WaitForChild("Types"))

local MembershipController = {}

local current: Types.MembershipStatus? = nil
local changed = Instance.new("BindableEvent")

MembershipController.Changed = changed.Event

function MembershipController.set(status: Types.MembershipStatus)
	current = status
	changed:Fire(status)
end

function MembershipController.get(): Types.MembershipStatus?
	return current
end

-- Convenience read of the synced Roblox Premium flag. Defaults to false until
-- the first server broadcast arrives (fail closed).
function MembershipController.isRobloxPremium(): boolean
	return current ~= nil and current.robloxPremium
end

return MembershipController
