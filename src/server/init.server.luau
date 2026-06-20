--!strict
-- Membership server bootstrap. Owns the sync RemoteEvent and pushes each
-- player's authoritative status to their client. Re-resolves on join and
-- whenever the platform reports a membership change.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MembershipService = require(script:WaitForChild("MembershipService"))
local Config = require(ReplicatedStorage:WaitForChild("MembershipShared"):WaitForChild("Config"))

local syncEvent = Instance.new("RemoteEvent")
syncEvent.Name = Config.remoteName
syncEvent.Parent = ReplicatedStorage

local function publish(player: Player)
	syncEvent:FireClient(player, MembershipService.resolve(player))
end

Players.PlayerAdded:Connect(publish)
Players.PlayerMembershipChanged:Connect(publish)

for _, player in Players:GetPlayers() do
	task.spawn(publish, player)
end
