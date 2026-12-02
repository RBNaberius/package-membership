--!strict
-- Top-right call-to-action shown only to players who do NOT have Roblox Premium.
-- Clicking it opens Roblox's native Premium purchase prompt. This is a UI
-- affordance only; membership state stays server-authoritative and the client
-- never grants or asserts membership itself.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer

local PremiumButton = {}

local button: TextButton? = nil

-- Open Roblox's native Premium purchase prompt; logs instead of erroring.
local function promptPremiumPurchase()
	local ok, err = pcall(function()
		MarketplaceService:PromptPremiumPurchase(localPlayer)
	end)
	if not ok then
		warn(`[Membership] Failed to prompt Premium purchase: {err}`)
	end
end

local function build(): TextButton
	local gui = Instance.new("ScreenGui")
	gui.Name = "RobloxPremiumGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local btn = Instance.new("TextButton")
	btn.Name = "PremiumButton"
	-- Pin to the top-right corner.
	btn.AnchorPoint = Vector2.new(1, 0)
	btn.Position = UDim2.new(1, -12, 0, 12)
	btn.Size = UDim2.fromOffset(180, 40)
	btn.BackgroundColor3 = Color3.fromRGB(0, 162, 255)
	btn.AutoButtonColor = true
	btn.Font = Enum.Font.GothamMedium
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 16
	btn.Text = "Get Roblox Premium"
	btn.Visible = false
	btn.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	btn.Activated:Connect(promptPremiumPurchase)

	gui.Parent = localPlayer:WaitForChild("PlayerGui")
	return btn
end

-- Show the button only when the player is NOT Roblox Premium. The GUI is built
-- lazily on first use.
function PremiumButton.setVisible(visible: boolean)
	if button == nil then
		button = build()
	end
	(button :: TextButton).Visible = visible
end

return PremiumButton
