--!strict
-- Membership client bootstrap. Forwards the read-only status broadcast by the
-- server to the controller.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("MembershipShared"):WaitForChild("Config"))
local MembershipController = require(script:WaitForChild("MembershipController"))

local syncEvent = ReplicatedStorage:WaitForChild(Config.remoteName) :: RemoteEvent

syncEvent.OnClientEvent:Connect(function(status)
	MembershipController.set(status)
end)
