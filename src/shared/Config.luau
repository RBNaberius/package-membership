--!strict
-- Single source of truth for membership configuration, shared by server and
-- client. Keep platform-specific identifiers here rather than scattered through
-- the codebase.

export type Config = {
	-- Game Pass id whose ownership grants "Game Premium". 0 disables the check
	-- (so the library is safe to build before a real id is provisioned).
	gamePremiumGamePassId: number,
	-- Name of the RemoteEvent used to sync status from server to client.
	remoteName: string,
}

local Config: Config = {
	gamePremiumGamePassId = 0,
	remoteName = "MembershipSyncEvent",
}

return Config
