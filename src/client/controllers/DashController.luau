--!strict
-- Dash input: Config.Dash.Key, gamepad Config.Dash.PadKey, or the HUD button. The server owns the cooldown and
-- the move; this only mirrors the cooldown for the HUD. The effect is FeedbackController's "dash" event.
local ContextActionService = game:GetService("ContextActionService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local ClientState = require(script.Parent.Parent.ClientState)

local DashController = {}

local lastAt = -math.huge -- server time (workspace:GetServerTimeNow) of our last accepted dash
local inFlight = false

function DashController.cooldown(): number
	return if ClientState.session.passes.fastDash == true then Config.Dash.PassCooldown else Config.Dash.Cooldown
end

function DashController.remaining(): number
	return math.max(0, lastAt + DashController.cooldown() - workspace:GetServerTimeNow())
end

function DashController.dash()
	if inFlight or DashController.remaining() > 0 or not ClientState.arena.alive then
		return
	end
	inFlight = true
	task.spawn(function()
		local ok, result = ClientState.request(Remotes.Requests.Dash)
		inFlight = false
		if ok and type(result) == "table" and type(result.at) == "number" then
			lastAt = result.at
		end
	end)
end

function DashController.start()
	ContextActionService:BindAction("Dash", function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin then
			DashController.dash()
		end
		return Enum.ContextActionResult.Pass
	end, false, (Enum.KeyCode :: any)[Config.Dash.Key], (Enum.KeyCode :: any)[Config.Dash.PadKey])
end

return DashController
