--!strict
-- Shared membership types, read by both the server and the client.
-- The client receives a MembershipStatus over the sync RemoteEvent and treats
-- it as strictly read-only.

export type MembershipStatus = {
	userId: number,
	robloxPremium: boolean,
	gamePremium: boolean,
}

return {}
