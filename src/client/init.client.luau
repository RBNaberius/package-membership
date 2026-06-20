--!strict
-- Membership client bootstrap. Forwards the read-only status broadcast by the
-- server to the controller, and shows the Roblox Premium call-to-action whenever
-- the player is NOT Roblox Premium.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MembershipShared = ReplicatedStorage:WaitForChild("MembershipShared")
local Config = require(MembershipShared:WaitForChild("Config"))

local MembershipController = require(script:WaitForChild("MembershipController"))
local PremiumButton = require(script:WaitForChild("PremiumButton"))

local syncEvent = ReplicatedStorage:WaitForChild(Config.remoteName) :: RemoteEvent

-- Reflect the latest status in the UI: button visible only for non-premium players.
local function render()
	PremiumButton.setVisible(not MembershipController.isRobloxPremium())
end

MembershipController.Changed:Connect(render)

syncEvent.OnClientEvent:Connect(function(status)
	MembershipController.set(status)
end)
