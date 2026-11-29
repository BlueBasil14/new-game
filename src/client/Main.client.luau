--!strict
-- Client boot. Order matters: state first, then world rendering, then UI on top.
-- Modules index ReplicatedStorage.Shared children directly; make sure initial replication is done.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local client = script.Parent
local controllers = client:WaitForChild("controllers")

local ClientState = require(client:WaitForChild("ClientState"))
local UiKit = require(client:WaitForChild("ui"):WaitForChild("UiKit"))
local CameraController = require(controllers:WaitForChild("CameraController"))
local InputController = require(controllers:WaitForChild("InputController"))
local ArenaClient = require(controllers:WaitForChild("ArenaClient"))
local TurfRenderer = require(controllers:WaitForChild("TurfRenderer"))
local FeedbackController = require(controllers:WaitForChild("FeedbackController"))
local HudController = require(controllers:WaitForChild("HudController"))
local PanelController = require(controllers:WaitForChild("PanelController"))
local TutorialController = require(controllers:WaitForChild("TutorialController"))
local MusicController = require(controllers:WaitForChild("MusicController"))
local PassController = require(controllers:WaitForChild("PassController"))

local PANEL_SOUNDS: { [string]: string } = {
	click = "uiClick",
	buy = "purchase",
	error = "uiError",
	reward = "rewardClaim",
}

local function boot(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if not ok then
		warn(`[Client] {name} failed to start: {err}`)
	end
end

UiKit.onClickSound = function()
	FeedbackController.play("uiClick")
end
UiKit.onHoverSound = function()
	FeedbackController.play("uiHover")
end
PanelController.onSound = function(name: string)
	if name == "click" then
		return -- every UiKit.button already plays uiClick via UiKit.onClickSound
	end
	FeedbackController.play(PANEL_SOUNDS[name] or name)
end
FeedbackController.onToast = function(text: string, kind: string)
	local color: Color3? = if kind == "good"
		then UiKit.theme.Success
		elseif kind == "bad" then UiKit.theme.Danger
		else nil
	UiKit.toast(text, color)
end

local lastLowDetail: boolean? = nil
ClientState.profileChanged:Connect(function(profile)
	if profile == nil then
		return
	end
	local low = profile.settings.lowDetail
	if low ~= lastLowDetail then
		lastLowDetail = low
		TurfRenderer.setLowDetail(low)
	end
end)

boot("ClientState", ClientState.start)
boot("Camera", CameraController.start)
boot("Input", InputController.start)
boot("Dash", function() require(controllers:WaitForChild("DashController")).start() end)
boot("Arena", ArenaClient.start)
boot("Feedback", FeedbackController.start)
boot("Hud", HudController.start)
boot("Panels", PanelController.start)
boot("Pass", PassController.start)
PanelController.onOpenPass = PassController.open
boot("Tutorial", TutorialController.start)
boot("Music", MusicController.start)
boot("SkyChest", function() require(controllers:WaitForChild("SkyChestController")).start() end)

-- Studio-only test hook: automated playtests cannot click UI reliably under the device emulator.
-- script.Debug:Fire("open", "Shop") / ("close") / ("cut") / ("capture", "7.5") / ("waveTime", "4")
if game:GetService("RunService"):IsStudio() then
	local debugEvent = Instance.new("BindableEvent")
	debugEvent.Name = "Debug"
	debugEvent.Event:Connect(function(action: string, arg: string?)
		if action == "open" and arg == "Pass" then
			PassController.open()
		elseif action == "open" and arg then
			PanelController.open(arg)
		elseif action == "shopTab" and arg then
			PanelController.openShopTab(arg) -- e.g. ("shopTab", "passes")
		elseif action == "close" then
			PanelController.close()
		elseif action == "death" then
			PanelController.holdDeath = arg ~= "release"
			ClientState.death:Fire({ coins = 240, cells = 180, lifeSeconds = 95, kills = 1, canSecondChance = false, killerName = "TestBot" })
		elseif action == "cut" then
			-- Replays the local "I cut someone" feedback (hit-stop, punch, cubes); nothing reaches the server.
			local myId = ClientState.arena.myId
			for id in ClientState.arena.runners do
				if myId and id ~= myId then
					ClientState.arenaEvent:Fire({ kind = "cut", killer = myId, victim = id, victimCells = 0, victimWasKing = false })
					break
				end
			end
		elseif action == "capture" and arg then
			-- Replays the local capture feedback for a fake claim of <arg> percent of the map at the player's position.
			local myId = ClientState.arena.myId
			local grid = ArenaClient.getGrid()
			local char = game:GetService("Players").LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if myId and grid and root and root:IsA("BasePart") then
				local cells = math.max(1, math.floor((tonumber(arg) or 1) / 100 * ClientState.arena.totalCells + 0.5))
				local cx, cy = grid:worldToCell(root.Position.X, root.Position.Z)
				ClientState.arenaEvent:Fire({ kind = "claim", id = myId, cells = cells, neutral = cells, stolen = 0, cx = cx, cy = cy })
			end
		elseif action == "rec" then
			CameraController.setRecMode(arg or "game") -- ("rec", "map") / ("rec", "sky") / ("rec")
		elseif action == "waveTime" and arg then
			-- Slows the claim wave so a screenshot can catch it.
			local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")) :: any
			Config.ClaimFx.WaveTime = tonumber(arg) or Config.ClaimFx.WaveTime
		end
	end)
	debugEvent.Parent = script

	-- Recording cameras for marketing clips: the key cycles game -> map (whole arena from above) -> sky (steep follow) -> game.
	local recKey = (Enum.KeyCode :: any)[require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")).RecCamera.Key]
	local recOrder = { game = "map", map = "sky", sky = "game" }
	game:GetService("ContextActionService"):BindAction("TurfLoopRecCamera", function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin then
			CameraController.setRecMode(recOrder[CameraController.getRecMode()] or "game")
		end
		return Enum.ContextActionResult.Sink
	end, false, recKey)
end
