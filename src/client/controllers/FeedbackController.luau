--!strict
-- Non-UI game feel from GDD G6: trail danger, claim/cut/death/king/spawn feedback and SFX.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Catalog = require(Shared.Catalog)
local ArcadeIcons = require(Shared.ArcadeIcons)
local SoundIds = require(Shared.SoundIds)
local Types = require(Shared.Types)
local ClientState = require(script.Parent.Parent.ClientState)
local UiKit = require(script.Parent.Parent.ui.UiKit)
local ArenaClient = require(script.Parent.ArenaClient)
local CameraController = require(script.Parent.CameraController)
local TurfRenderer = require(script.Parent.TurfRenderer)

local FeedbackController = {}

-- UI layers set this to show announcements (text, kind "info" | "good" | "bad").
FeedbackController.onToast = nil :: ((text: string, kind: string) -> ())?

local DANGER_INTERVAL = 0.2 -- 5 Hz
local HEARTBEAT_INTERVAL = 0.8
local VIGNETTE_WIDTH = 0.18
local VIGNETTE_MIN = 0.25
local VIGNETTE_MAX = 0.65
local VIGNETTE_HZ = 1.5
local POPUP_TIME = 0.9
local POPUP_RISE = 6
local POPUP_HEIGHT = 3
local REWARD_MATCH_WINDOW = 1.5
local PUNCH_FOV = 8 -- G6: FOV 70 -> 62 -> 70
local DESAT_HOLD = 0.3
local DESAT_RECOVER = 0.2
local POP_CELLS = 20
local POP_MAX = 12
local POP_GAP = 0.05
local CONFETTI_COUNT = 60
local BEAM_HEIGHT = 40
local BEAM_WIDTH = 1.5
local BEAM_RESOLVE = 0.5
local SHIELD_SIZE = 7
local SOUND_POOL = 4
local MUSIC_VOLUME = 0.15
local FIRST_POPUP_SCALE = 2.5
local OTHER_BURST_SCALE = 0.4
local OTHER_BURST_RANGE = 150 -- studs from the camera focus
local OTHER_BURST_SLOTS = 8
local SPEED_LINE_RATE = 30
local SPEED_LINE_LIFE = 0.35
local SPEED_LINE_SPEED = 14
local SPEED_LINE_SIZE = 1.2
local SPEED_LINE_STRETCH = -2.5 -- ParticleEmitter.Squash; negative = long along the direction of travel (seen in Studio)
local CUBE_COUNT = 24
local CUBE_SIZE = 0.8
local CUBE_FLIGHT = 0.4
local CUBE_SEARCH = 12 -- cells around the victim
local CUBE_TRIES = 96
local CROWN_DROP = 8 -- studs the crown falls
local CROWN_DROP_TIME = 0.35
local CROWN_SPIKES = 5
local CROWN_RADIUS = 0.55
local CROWN_RETRY = 0.5
local BAND_ROT = CFrame.Angles(0, 0, math.rad(90)) -- cylinder axis is X; stand it upright

local CONFETTI_MIN_CELLS = Config.Income.CaptureBonus[1].MinCells
local CFX = Config.CaptureFx
local lastKingToast = -math.huge
-- Particle art from the Arcade Commons set (no default Roblox sparkle texture).
local BURST_TEXTURES = { ArcadeIcons.economy_star, ArcadeIcons.economy_energy, ArcadeIcons.gameplay_capture_loop, ArcadeIcons.economy_coin }
local FLOOR = Config.Arena.FloorY
local DANGER_COLOR = Color3.fromHex(Config.Colors.Danger)
local COIN_COLOR = Color3.fromHex(Config.Colors.Yellow)
local GEM_COLOR = Color3.fromHex(Config.Colors.Gem)
local STROKE_COLOR = Color3.fromHex(Config.Colors.UiDark)

type Preset = {
	count: number,
	speed: NumberRange,
	lifetime: NumberRange,
	size: NumberSequence,
	transparency: NumberSequence,
	spread: Vector2,
	accel: Vector3,
	drag: number,
	light: number,
	rot: NumberRange,
	shape: Enum.ParticleEmitterShape,
}

-- Capture-effect cosmetics keyed by Catalog effect id; shapes differ by motion, not texture.
local PRESETS: { [string]: Preset } = {
	sparkle = {
		count = 30,
		speed = NumberRange.new(4, 10),
		lifetime = NumberRange.new(0.4, 0.8),
		size = NumberSequence.new(0.6, 0),
		transparency = NumberSequence.new(0, 0.6),
		spread = Vector2.new(180, 180),
		accel = Vector3.new(0, 2, 0),
		drag = 3,
		light = 1,
		rot = NumberRange.new(-180, 180),
		shape = Enum.ParticleEmitterShape.Sphere,
	},
	fireworks = {
		count = 50,
		speed = NumberRange.new(25, 35),
		lifetime = NumberRange.new(0.8, 1.2),
		size = NumberSequence.new(0.5, 0.1),
		transparency = NumberSequence.new(0, 1),
		spread = Vector2.new(60, 60),
		accel = Vector3.new(0, -30, 0),
		drag = 2,
		light = 1,
		rot = NumberRange.new(0, 0),
		shape = Enum.ParticleEmitterShape.Box,
	},
	bubbles = {
		count = 20,
		speed = NumberRange.new(2, 5),
		lifetime = NumberRange.new(1.5, 2.5),
		size = NumberSequence.new(0.8, 1.6),
		transparency = NumberSequence.new(0.3, 1),
		spread = Vector2.new(180, 180),
		accel = Vector3.new(0, 6, 0),
		drag = 1,
		light = 0.2,
		rot = NumberRange.new(0, 0),
		shape = Enum.ParticleEmitterShape.Sphere,
	},
	lightning = {
		count = 40,
		speed = NumberRange.new(40, 60),
		lifetime = NumberRange.new(0.15, 0.3),
		size = NumberSequence.new(0.4, 0),
		transparency = NumberSequence.new(0, 0.2),
		spread = Vector2.new(180, 180),
		accel = Vector3.zero,
		drag = 0,
		light = 1,
		rot = NumberRange.new(0, 0),
		shape = Enum.ParticleEmitterShape.Box,
	},
	hearts = {
		count = 24,
		speed = NumberRange.new(6, 10),
		lifetime = NumberRange.new(1, 1.6),
		size = NumberSequence.new(1.2, 0.4),
		transparency = NumberSequence.new(0, 1),
		spread = Vector2.new(35, 35),
		accel = Vector3.new(0, 4, 0),
		drag = 2,
		light = 0.5,
		rot = NumberRange.new(-30, 30),
		shape = Enum.ParticleEmitterShape.Box,
	},
}

local CONFETTI_COLORS = { 1, 3, 7, 11 } -- indices into Config.Colors.Players

local started = false
local effectsFolder: Folder? = nil
local vignetteEdges: { Frame } = {}
local colorCorrection: ColorCorrectionEffect? = nil
local beam: BasePart? = nil
local rng = Random.new()
local musicSound: Sound? = nil
local firstClaimShown = false
local questReady: { [string]: boolean } = {}
local questSeeded = false
local otherBursts: { { anchor: BasePart, pe: ParticleEmitter } } = {}
local otherBurstNext = 0
type Cube = { part: BasePart, from: Vector3, t0: number }
local cubePool: { BasePart } = {}
local flyingCubes: { Cube } = {}
type Crown = { model: Model, base: BasePart, head: BasePart, kingId: number, t0: number, landed: boolean }
local crown: Crown? = nil
local crownTryAt = 0

local soundPools: { [string]: { Sound } } = {}
local soundNext: { [string]: number } = {}

local dangerAcc = 0
local dangerOn = false
local dangerId: number? = nil
local nextBeat = 0
local lastTrailLen = 0
local lastCutAt = -math.huge
local lastDesatAt = -math.huge

local kingTarget: PVInstance? = nil
local kingResolveAt = 0
type Shield = { part: BasePart, ends: number }
local shields: { [number]: Shield } = {}

local function settings(): { music: boolean, sfx: boolean, shake: boolean, lowDetail: boolean }?
	local profile = ClientState.profile
	return if profile then profile.settings else nil
end

function FeedbackController.play(name: string, pitch: number?)
	local id = SoundIds[name]
	if not id or id == 0 then
		return
	end
	local s = settings()
	if s and not s.sfx then
		return
	end
	local pool = soundPools[name]
	if not pool then
		pool = {}
		soundPools[name] = pool
	end
	local k = (soundNext[name] or 0) % SOUND_POOL + 1
	soundNext[name] = k
	local list = pool :: { Sound }
	local snd = list[k]
	if not snd then
		local created = Instance.new("Sound")
		created.Name = name
		created.SoundId = "rbxassetid://" .. id
		created.Parent = SoundService
		list[k] = created
		snd = created
	end
	snd.PlaybackSpeed = pitch or 1
	snd.TimePosition = 0
	snd:Play()
end

local function runnerInstance(id: number): PVInstance?
	local info = ClientState.arena.runners[id]
	if not info then
		return nil
	end
	if info.isBot then
		local bots = workspace:FindFirstChild("Bots")
		local rig = bots and bots:FindFirstChild(tostring(id))
		if rig and rig:IsA("PVInstance") then
			return rig
		end
		return nil
	end
	local player = Players:GetPlayerByUserId(info.userId)
	local char = player and player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function cellWorld(cx: number, cy: number, height: number): Vector3?
	local g = ArenaClient.getGrid()
	if not g then
		return nil
	end
	local wx, wz = g:cellToWorld(cx, cy)
	return Vector3.new(wx, FLOOR + height, wz)
end

local function tempAnchor(pos: Vector3, lifetime: number): BasePart
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.CFrame = CFrame.new(pos)
	p.Parent = effectsFolder
	Debris:AddItem(p, lifetime)
	return p
end

local function popup(pos: Vector3, text: string, color: Color3, scale: number?)
	local anchor = tempAnchor(pos, POPUP_TIME + 0.1)
	local bb = Instance.new("BillboardGui")
	local k = scale or 1
	bb.Size = UDim2.fromOffset(160 * k, 56 * k)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Adornee = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeColor3 = STROKE_COLOR
	label.TextStrokeTransparency = 0
	label.Parent = bb
	bb.Parent = anchor
	TweenService:Create(anchor, TweenInfo.new(POPUP_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = anchor.CFrame + Vector3.new(0, POPUP_RISE, 0),
	}):Play()
	TweenService:Create(label, TweenInfo.new(POPUP_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
end

local function configureEmitter(pe: ParticleEmitter, preset: Preset, color: ColorSequence)
	pe.Enabled = false
	pe.Rate = 0
	pe.Texture = BURST_TEXTURES[1]
	pe.Color = color
	pe.Speed = preset.speed
	pe.Lifetime = preset.lifetime
	pe.Size = preset.size
	pe.Transparency = preset.transparency
	pe.SpreadAngle = preset.spread
	pe.Acceleration = preset.accel
	pe.Drag = preset.drag
	pe.LightEmission = preset.light
	pe.Rotation = preset.rot
	pe.RotSpeed = preset.rot
	pe.Shape = preset.shape
	pe.EmissionDirection = Enum.NormalId.Top
end

local function lowDetail(): boolean
	local s = settings()
	return s ~= nil and s.lowDetail
end

local function burst(pos: Vector3, effectId: string, scale: number?)
	local preset = PRESETS[effectId] or PRESETS.sparkle
	local item = Catalog.byId(effectId)
	local a = if item then Color3.fromHex(item.colorA) else COIN_COLOR
	local b = if item and item.colorB then Color3.fromHex(item.colorB) else a
	local anchor = tempAnchor(pos, preset.lifetime.Max + 0.5)
	local pe = Instance.new("ParticleEmitter")
	configureEmitter(pe, preset, ColorSequence.new(a, b))
	pe.Parent = anchor
	local n = if lowDetail() then preset.count // 2 else preset.count
	pe:Emit(math.max(1, math.floor(n * (scale or 1))))
end

-- Other runners' capture effect: a fixed ring of reusable emitters, reduced count, no Instance churn.
local function burstOther(pos: Vector3, effectId: string)
	local folder = effectsFolder
	if not folder then
		return
	end
	local preset = PRESETS[effectId] or PRESETS.sparkle
	local item = Catalog.byId(effectId)
	local a = if item then Color3.fromHex(item.colorA) else COIN_COLOR
	local b = if item and item.colorB then Color3.fromHex(item.colorB) else a
	otherBurstNext = otherBurstNext % OTHER_BURST_SLOTS + 1
	local slot = otherBursts[otherBurstNext]
	if not slot then
		local anchor = Instance.new("Part")
		anchor.Name = "OtherBurst"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanTouch = false
		anchor.CanQuery = false
		anchor.CastShadow = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(1, 1, 1)
		local pe = Instance.new("ParticleEmitter")
		pe.Parent = anchor
		anchor.Parent = folder
		slot = { anchor = anchor, pe = pe }
		otherBursts[otherBurstNext] = slot
	end
	local s = slot :: { anchor: BasePart, pe: ParticleEmitter }
	s.anchor.CFrame = CFrame.new(pos)
	configureEmitter(s.pe, preset, ColorSequence.new(a, b))
	s.pe:Emit(math.max(1, math.floor(preset.count * OTHER_BURST_SCALE)))
end

local confettiPreset: Preset = {
	count = CONFETTI_COUNT,
	speed = NumberRange.new(20, 30),
	lifetime = NumberRange.new(1.2, 1.8),
	size = NumberSequence.new(0.5, 0.4),
	transparency = NumberSequence.new(0, 0.8),
	spread = Vector2.new(50, 50),
	accel = Vector3.new(0, -25, 0),
	drag = 1.5,
	light = 0,
	rot = NumberRange.new(-360, 360),
	shape = Enum.ParticleEmitterShape.Box,
}

local function confetti(pos: Vector3)
	local anchor = tempAnchor(pos, confettiPreset.lifetime.Max + 0.5)
	local per = (if lowDetail() then CONFETTI_COUNT // 2 else CONFETTI_COUNT) // #CONFETTI_COLORS
	for _, idx in CONFETTI_COLORS do
		local pe = Instance.new("ParticleEmitter")
		configureEmitter(pe, confettiPreset, ColorSequence.new(Color3.fromHex(Config.Colors.Players[idx])))
		pe.Parent = anchor
		pe:Emit(per)
	end
end

local function myRootPosition(): Vector3?
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

local function desaturate()
	local cc = colorCorrection
	local now = os.clock()
	if not cc or now - lastDesatAt < DESAT_HOLD + DESAT_RECOVER then
		return
	end
	lastDesatAt = now
	cc.Saturation = -1
	cc.Enabled = true
	task.delay(DESAT_HOLD, function()
		local tween = TweenService:Create(cc, TweenInfo.new(DESAT_RECOVER), { Saturation = 0 })
		tween.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and cc.Saturation > -0.01 then
				cc.Enabled = false
			end
		end)
		tween:Play()
	end)
end

-- G6 leaving turf: thin streaks thrown backwards off the local character while it has a trail.
local speedLines: ParticleEmitter? = nil

local function setSpeedLines(on: boolean, id: number?)
	local pe = speedLines
	if not on then
		if pe then
			pe.Enabled = false
		end
		return
	end
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	if not pe or pe.Parent ~= root then
		if pe then
			pe:Destroy()
		end
		local new = Instance.new("ParticleEmitter")
		new.Name = "SpeedLines"
		new.Rate = SPEED_LINE_RATE
		new.Lifetime = NumberRange.new(SPEED_LINE_LIFE)
		new.Speed = NumberRange.new(SPEED_LINE_SPEED)
		new.EmissionDirection = Enum.NormalId.Back
		new.Orientation = Enum.ParticleOrientation.VelocityParallel
		new.Shape = Enum.ParticleEmitterShape.Box
		new.Squash = NumberSequence.new(SPEED_LINE_STRETCH)
		new.Size = NumberSequence.new(SPEED_LINE_SIZE)
		new.Transparency = NumberSequence.new(0.3, 1)
		new.Parent = root
		speedLines = new
		pe = new
	end
	-- Runner colour, not white: the neutral floor is near white.
	if id then
		pe.Color = ColorSequence.new(TurfRenderer.colorOf(id))
	end
	pe.Enabled = true
end

-- G6 cutting: freeze the camera and the local character's animations for Config.CutFx.HitStop.
local function hitStop()
	local seconds = Config.CutFx.HitStop
	CameraController.hold(seconds)
	local char = Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then
		return
	end
	for _, track in animator:GetPlayingAnimationTracks() do
		local speed = track.Speed
		if speed ~= 0 then
			track:AdjustSpeed(0)
			task.delay(seconds, function()
				track:AdjustSpeed(speed)
			end)
		end
	end
end

local function setDanger(on: boolean, id: number?)
	if on == dangerOn and id == dangerId then
		return
	end
	if dangerId then
		TurfRenderer.setTrailDanger(dangerId, false)
	end
	dangerOn = on and id ~= nil
	dangerId = if dangerOn then id else nil
	if dangerOn then
		TurfRenderer.setTrailDanger(id :: number, true)
		nextBeat = 0
	end
	for _, f in vignetteEdges do
		f.Visible = dangerOn
	end
end

local function checkDanger()
	local arena = ClientState.arena
	local myId = arena.myId
	local g = ArenaClient.getGrid()
	local trail = if myId then ArenaClient.trails[myId] else nil
	local n = if trail then #trail else 0
	if n > 0 and lastTrailLen == 0 and arena.alive then
		FeedbackController.play("trailStart")
	end
	lastTrailLen = n
	setSpeedLines(n > 0 and arena.alive and not lowDetail(), myId)
	if not (g and myId and trail and arena.alive and n > 0) then
		setDanger(false, nil)
		return
	end
	local size = g.size
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	for _, i in trail do
		local x, y = i % size, i // size
		minX, maxX = math.min(minX, x), math.max(maxX, x)
		minY, maxY = math.min(minY, y), math.max(maxY, y)
	end
	local r = Config.Arena.TrailDangerRadius
	local r2 = r * r
	local now = os.clock()
	local found = false
	for id in arena.runners do
		if id ~= myId and ArenaClient.alive[id] and (ArenaClient.shieldEnds[id] or 0) <= now then
			local inst = runnerInstance(id)
			if inst then
				local pos = inst:GetPivot().Position
				local px, py = g:worldToCell(pos.X, pos.Z)
				if px >= minX - r and px <= maxX + r and py >= minY - r and py <= maxY + r then
					for _, i in trail do
						local dx, dy = i % size - px, i // size - py
						if dx * dx + dy * dy <= r2 then
							found = true
							break
						end
					end
				end
			end
		end
		if found then
			break
		end
	end
	setDanger(found, myId)
end

-- Capture payoff (GAP capture feel): all client side, driven by the server's "claim" ArenaEvent.
local comboCount = 0
local lastCaptureAt = -math.huge
local flashFrame: Frame? = nil
local flashTween: Tween? = nil
local bannerGroup: CanvasGroup? = nil
local bannerTitle: TextLabel? = nil
local bannerCombo: TextLabel? = nil
local bannerScale: UIScale? = nil
local bannerToken = 0
type RingPoint = { part: BasePart, emitters: { ParticleEmitter } }
local ringPoints: { RingPoint } = {}

local function percentText(p: number): string
	return string.format(if p >= 1 then "%.1f%%" else "%.2f%%", p)
end

local function ringPoint(i: number): RingPoint?
	local existing = ringPoints[i]
	if existing then
		return existing
	end
	local folder = effectsFolder
	if not folder then
		return nil
	end
	local part = Instance.new("Part")
	part.Name = "CaptureBurst"
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	local list: { ParticleEmitter } = {}
	for _, texture in BURST_TEXTURES do
		local pe = Instance.new("ParticleEmitter")
		pe.Enabled = false
		pe.Rate = 0
		pe.Texture = texture
		pe.Speed = NumberRange.new(8, 18)
		pe.Lifetime = NumberRange.new(0.6, 1)
		pe.Size = NumberSequence.new(CFX.BurstSize, 0)
		pe.Transparency = NumberSequence.new(0, 1)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Acceleration = Vector3.new(0, 6, 0)
		pe.Drag = 2
		pe.LightEmission = CFX.BurstLight
		pe.Rotation = NumberRange.new(-180, 180)
		pe.RotSpeed = NumberRange.new(-120, 120)
		pe.Parent = part
		table.insert(list, pe)
	end
	part.Parent = folder
	local created: RingPoint = { part = part, emitters = list }
	ringPoints[i] = created
	return created
end

-- Burst on a ring of radius sqrt(cells/pi) cells around the centroid (stand-in for the new border).
local function captureBurst(pos: Vector3, cells: number, id: number, t: number, big: boolean)
	local low = lowDetail()
	local total = CFX.BurstMin + (CFX.BurstMax - CFX.BurstMin) * t
	if big then
		total *= CFX.BigBurstMult
	end
	if low then
		total *= CFX.LowDetailBurst
	end
	local points = if low then 2 else CFX.BurstPoints
	local radius = math.min(math.sqrt(cells / math.pi) * Config.Arena.CellSize, CFX.RingMaxRadius)
	local each = math.max(1, math.floor(total / points / #BURST_TEXTURES + 0.5))
	local spin = rng:NextNumber(0, math.pi * 2)
	for i = 1, points do
		local point = ringPoint(i)
		if point then
			local a = spin + (i - 1) / points * math.pi * 2
			point.part.CFrame = CFrame.new(pos + Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius))
			for _, pe in point.emitters do
				pe:Emit(each) -- default white Color: the icons keep their own colours (tinting them by turf colour read as mud)
			end
		end
	end
end

local function capturePopup(pos: Vector3, percent: number, color: Color3, big: boolean)
	local anchor = tempAnchor(pos, CFX.PopupTime + 0.2)
	local k = if big then CFX.BigPopupScale else 1
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(CFX.PopupSize * k, CFX.PopupSize * 0.36 * k)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Adornee = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = "+" .. percentText(percent)
	label.TextColor3 = color
	label.TextStrokeColor3 = STROKE_COLOR
	label.TextStrokeTransparency = 0
	label.Parent = bb
	local scale = Instance.new("UIScale")
	scale.Scale = 0.3
	scale.Parent = label
	bb.Parent = anchor
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	TweenService:Create(anchor, TweenInfo.new(CFX.PopupTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = anchor.CFrame + Vector3.new(0, POPUP_RISE, 0),
	}):Play()
	TweenService:Create(label, TweenInfo.new(CFX.PopupTime * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, CFX.PopupTime * 0.5), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
end

local function flashScreen(color: Color3)
	local f = flashFrame
	if not f then
		return
	end
	f.BackgroundColor3 = color -- a white flash is invisible on the pale floor
	if flashTween then
		flashTween:Cancel()
	end
	f.BackgroundTransparency = 1
	local up = TweenService:Create(f, TweenInfo.new(CFX.FlashTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 - CFX.FlashAlpha })
	flashTween = up
	up.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed then
			local down = TweenService:Create(f, TweenInfo.new(CFX.FlashFade), { BackgroundTransparency = 1 })
			flashTween = down
			down:Play()
		end
	end)
	up:Play()
end

local function showBanner(percent: number, combo: number)
	local group, title, comboLabel, scale = bannerGroup, bannerTitle, bannerCombo, bannerScale
	if not (group and title and comboLabel and scale) then
		return
	end
	bannerToken += 1
	local token = bannerToken
	title.Text = "BIG CAPTURE! +" .. percentText(percent)
	comboLabel.Visible = combo >= 2
	comboLabel.Text = "COMBO x" .. combo
	group.GroupTransparency = 0
	group.Visible = true
	scale.Scale = 0.4
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(CFX.BannerTime, function()
		if token == bannerToken then
			TweenService:Create(group, TweenInfo.new(0.4), { GroupTransparency = 1 }):Play()
			task.wait(0.4)
			if token == bannerToken then
				group.Visible = false -- GroupTransparency alone left the labels showing in Studio
			end
		end
	end)
end

local function onClaim(ev: { id: number, cells: number, neutral: number, stolen: number, cx: number, cy: number })
	local cells = ev.cells
	local now = os.clock()
	comboCount = if now - lastCaptureAt <= CFX.ComboWindow then comboCount + 1 else 1
	lastCaptureAt = now
	local percent = cells / math.max(1, ClientState.arena.totalCells) * 100
	local big = percent >= CFX.BigPercent
	local t = math.clamp(percent / CFX.FullPercent, 0, 1)
	local low = lowDetail()
	-- One pitch ladder: the combo sets the first note, each pop inside the capture climbs from there.
	local steps = math.clamp(math.ceil(cells / POP_CELLS), 1, POP_MAX)
	for k = 0, steps - 1 do
		local pitch = math.min(1 + CFX.PitchStep * (comboCount - 1 + k), CFX.PitchMax)
		task.delay(k * POP_GAP, FeedbackController.play, "claimPop", pitch)
	end
	if ev.stolen > 0 then
		FeedbackController.play("stealCrunch")
	end
	CameraController.punch(CFX.FovMin + (CFX.FovMax - CFX.FovMin) * t)
	if not low then
		CameraController.shake(CFX.ShakeMin + (CFX.ShakeMax - CFX.ShakeMin) * t, CFX.ShakeTime)
	end
	if big then
		if not low then
			flashScreen(TurfRenderer.colorOf(ev.id))
		end
		showBanner(percent, comboCount)
	end
	local pos = cellWorld(ev.cx, ev.cy, 1)
	if not pos then
		return
	end
	local color = TurfRenderer.colorOf(ev.id)
	captureBurst(pos, cells, ev.id, t, big)
	capturePopup(pos + Vector3.new(0, CFX.PopupHeight - 1, 0), percent, color, big)
	-- G7.3: the very first capture of a new player always gets confetti and an oversized popup.
	local profile = ClientState.profile
	local first = not firstClaimShown and profile ~= nil and not profile.tutorialDone
	if first then
		firstClaimShown = true
		popup(pos + Vector3.new(0, POPUP_HEIGHT, 0), "+" .. cells, COIN_COLOR, FIRST_POPUP_SCALE)
	end
	if big or first then
		FeedbackController.play("bigClaim", math.min(1 + CFX.PitchStep * (comboCount - 1), CFX.PitchMax))
	end
	if cells >= CONFETTI_MIN_CELLS or first then
		confetti(pos)
	end
	local info = ClientState.arena.runners[ev.id]
	burst(pos, if info then info.effect else "sparkle")
end

-- Capture effect of another runner's claim: reduced, skipped in low detail and when far from the camera focus.
local function onOtherClaim(ev: { id: number, cells: number, neutral: number, stolen: number, cx: number, cy: number })
	if lowDetail() then
		return
	end
	local pos = cellWorld(ev.cx, ev.cy, 1)
	local focus = CameraController.getFocus()
	if not pos or not focus then
		return
	end
	local d = pos - focus
	if Vector3.new(d.X, 0, d.Z).Magnitude > OTHER_BURST_RANGE then
		return
	end
	local info = ClientState.arena.runners[ev.id]
	burstOther(pos, if info then info.effect else "sparkle")
end

-- Turf shatter: small cubes in the victim's colour fly from their former turf to the killer.
local function cubeFor(index: number): BasePart?
	local p = cubePool[index]
	if p then
		return p
	end
	local folder = effectsFolder
	if not folder then
		return nil
	end
	local created = Instance.new("Part")
	created.Name = "ShatterCube"
	created.Anchored = true
	created.CanCollide = false
	created.CanTouch = false
	created.CanQuery = false
	created.CastShadow = false
	created.Size = Vector3.new(CUBE_SIZE, CUBE_SIZE, CUBE_SIZE)
	created.Material = Enum.Material.SmoothPlastic
	cubePool[index] = created
	return created
end

local function shatterTurf(victim: number)
	if lowDetail() or #flyingCubes > 0 then
		return
	end
	local g = ArenaClient.getGrid()
	local folder = effectsFolder
	local root = myRootPosition()
	if not (g and folder and root) then
		return
	end
	local inst = runnerInstance(victim)
	local origin = if inst then inst:GetPivot().Position else root
	local ox, oy = g:worldToCell(origin.X, origin.Z)
	local color = TurfRenderer.colorOf(victim)
	local now = os.clock()
	local made = 0
	for _ = 1, CUBE_TRIES do
		if made >= CUBE_COUNT then
			break
		end
		local x = ox + rng:NextInteger(-CUBE_SEARCH, CUBE_SEARCH)
		local y = oy + rng:NextInteger(-CUBE_SEARCH, CUBE_SEARCH)
		if g:inBounds(x, y) and g:get(x, y) == victim then
			local part = cubeFor(made + 1)
			if part then
				made += 1
				local wx, wz = g:cellToWorld(x, y)
				local from = Vector3.new(wx, FLOOR + 1, wz)
				part.Color = color
				part.CFrame = CFrame.new(from)
				part.Parent = folder
				table.insert(flyingCubes, { part = part, from = from, t0 = now })
			end
		end
	end
end

local function runnerName(id: number): string
	local info = ClientState.arena.runners[id]
	return if info then info.name else "?"
end

local function onSpawn(info: Types.RunnerInfo)
	local id = info.id
	if id == ClientState.arena.myId then
		FeedbackController.play("respawnWhoosh")
	end
	local old = shields[id]
	if old then
		old.part:Destroy()
		shields[id] = nil
	end
	if info.isBot then
		return
	end
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(SHIELD_SIZE, SHIELD_SIZE, SHIELD_SIZE)
	p.Material = Enum.Material.ForceField
	p.Color = GEM_COLOR
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	shields[id] = { part = p, ends = ArenaClient.shieldEnds[id] or os.clock() }
end

local function removeCrown()
	local c = crown
	crown = nil
	if c then
		c.model:Destroy()
	end
end

local ragdollPop: (id: number) -> () -- defined below, next to headOf
local onDash: (ev: any) -> () -- defined below, next to headOf

local function onEvent(ev: Types.ArenaEvent)
	local arena = ClientState.arena
	local myId = arena.myId
	if ev.kind == "claim" then
		if ev.id == myId then
			onClaim(ev)
		else
			onOtherClaim(ev)
		end
	elseif ev.kind == "cut" then
		ragdollPop(ev.victim)
		if ev.killer == myId then
			lastCutAt = os.clock()
			CameraController.punch(PUNCH_FOV)
			hitStop()
			FeedbackController.play("snip")
			shatterTurf(ev.victim)
		end
		if ev.victim == myId then
			FeedbackController.play("deathPop")
			desaturate()
		end
	elseif ev.kind == "king" then
		kingTarget = nil
		kingResolveAt = 0
		removeCrown()
		-- Bots trade the crown often near the threshold: announce other runners' crowns at most once per gap.
		local now = os.clock()
		if ev.id ~= 0 and (ev.id == myId or now - lastKingToast >= Config.Arena.KingToastGap) then
			lastKingToast = now
			FeedbackController.play("crownFanfare")
			local toast = FeedbackController.onToast
			-- Someone else's crown is not worth covering an open panel's title bar.
			if toast and (ev.id == myId or not UiKit.isPanelOpen()) then
				toast(if ev.id == myId then "You are the King!" else runnerName(ev.id) .. " is the King!", "good")
			end
		end
	elseif ev.kind == "fullMap" then
		-- Announced by the server's Toast remote (ArenaService.onFullMap); a second toast here duplicated it.
	elseif ev.kind == "spawn" then
		onSpawn(ev.runner)
	elseif ev.kind == "dash" then
		onDash(ev)
	elseif ev.kind == "despawn" then
		local sh = shields[ev.id]
		if sh then
			sh.part:Destroy()
			shields[ev.id] = nil
		end
	end
end

local function onReward(payload: { coins: number?, gems: number?, reason: string, cx: number?, cy: number? })
	local coins, gems = payload.coins, payload.gems
	local text: string, color: Color3
	if coins and coins > 0 then
		text, color = "+" .. math.floor(coins), COIN_COLOR
	elseif gems and gems > 0 then
		text, color = "+" .. math.floor(gems) .. " gems", GEM_COLOR
	else
		return
	end
	local pos: Vector3? = nil
	local cx, cy = payload.cx, payload.cy
	if cx and cy then
		pos = cellWorld(cx, cy, POPUP_HEIGHT)
	elseif os.clock() - lastCutAt < REWARD_MATCH_WINDOW then
		local root = myRootPosition()
		pos = if root then root + Vector3.new(0, POPUP_HEIGHT, 0) else nil
	end
	if pos then
		popup(pos, text, color)
	end
end

-- Head part of a runner: the character's Head for players, the Head of the rig under workspace.Bots for bots.
local function headOf(id: number): BasePart?
	local info = ClientState.arena.runners[id]
	if not info then
		return nil
	end
	local owner: Instance? = nil
	if info.isBot then
		local bots = workspace:FindFirstChild("Bots")
		owner = bots and bots:FindFirstChild(tostring(id))
	else
		local player = Players:GetPlayerByUserId(info.userId)
		owner = player and player.Character
	end
	local head = owner and owner:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head
	end
	return nil
end

-- Dash: neon afterimages of the runner along the path, a glowing floor streak and a shockwave ring at both
-- ends, all in the runner's colour. Plus FOV punch and whoosh for our own dash. Client only, nothing collides.
local DASH_GHOSTS = 5
local DASH_FADE = 0.6
local DASH_RING = 18 -- studs, final ring diameter

local function fxPart(cf: CFrame, size: Vector3, color: Color3, transparency: number, life: number): BasePart
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = transparency
	p.Size = size
	p.CFrame = cf
	p.Parent = effectsFolder
	Debris:AddItem(p, life + 0.1)
	return p
end

local function dashRing(pos: Vector3, color: Color3)
	local ring = fxPart(CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(0.2, 2, 2), color, 0.1, DASH_FADE)
	ring.Shape = Enum.PartType.Cylinder
	TweenService:Create(ring, TweenInfo.new(DASH_FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.2, DASH_RING, DASH_RING),
		Transparency = 1,
	}):Play()
end

function onDash(ev: any)
	local from, to = cellWorld(ev.x0, ev.y0, 0.15), cellWorld(ev.x1, ev.y1, 0.15)
	if not from or not to then
		return
	end
	local delta = to - from
	if delta.Magnitude < 0.5 then
		return
	end
	local dir = delta.Unit
	local color = TurfRenderer.colorOf(ev.id)
	local fade = TweenInfo.new(DASH_FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local low = lowDetail()

	-- floor streak: a flat neon bar from start to end that thins and fades
	local mid = (from + to) / 2
	local streak = fxPart(CFrame.lookAt(mid, mid + dir), Vector3.new(2.5, 0.2, delta.Magnitude), color, 0.15, DASH_FADE)
	TweenService:Create(streak, fade, { Size = Vector3.new(0.2, 0.2, delta.Magnitude), Transparency = 1 }):Play()
	dashRing(from, color)
	if not low then
		dashRing(to, color)
	end

	-- afterimages: neon copies of the runner's body parts, oldest (start) most faded
	local head = headOf(ev.id)
	local model = head and head.Parent
	local root = model and model:FindFirstChild("HumanoidRootPart")
	if model and root and root:IsA("BasePart") then
		local rootY = root.Position.Y
		local ghosts = if low then 2 else DASH_GHOSTS
		local parts: { BasePart } = {}
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d ~= root and d.Transparency < 1 then
				table.insert(parts, d)
			end
		end
		for g = 0, ghosts - 1 do
			local t = g / ghosts
			local pt = from:Lerp(to, t)
			local base = CFrame.lookAt(Vector3.new(pt.X, rootY, pt.Z), Vector3.new(pt.X + dir.X, rootY, pt.Z + dir.Z))
			local start = 0.55 - 0.45 * t -- later ghosts are brighter
			for _, src in parts do
				local cf = base * root.CFrame:ToObjectSpace(src.CFrame)
				-- Clone keeps the mesh shape; a non-archivable part falls back to a neon block.
				local ok, copy = pcall(src.Clone, src)
				local p: BasePart
				if ok and copy then
					p = copy :: BasePart
					p:ClearAllChildren()
					p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
					p.Material = Enum.Material.Neon
					p.Color = color
					p.Transparency = start
					p.CFrame = cf
					if p:IsA("MeshPart") then
						p.TextureID = ""
					end
					p.Parent = effectsFolder
					Debris:AddItem(p, DASH_FADE + 0.1)
				else
					p = fxPart(cf, src.Size, color, start, DASH_FADE)
				end
				TweenService:Create(p, fade, { Transparency = 1 }):Play()
			end
		end
	end

	if ev.id == ClientState.arena.myId then
		CameraController.punch(PUNCH_FOV)
		CameraController.shake(0.3, 0.2)
		FeedbackController.play("respawnWhoosh", 1.3)
	end
end

-- G6 eliminated (GAP-19): a local copy of the victim pops apart and fades. Cosmetic and client only;
-- the pieces never collide, so they cannot push a live character.
function ragdollPop(id: number)
	if lowDetail() then
		return
	end
	local head = headOf(id)
	local owner = head and head.Parent
	if not owner or not owner:IsA("Model") then
		return
	end
	local was = owner.Archivable
	owner.Archivable = true
	local copy = owner:Clone()
	owner.Archivable = was
	if not copy then
		return
	end
	-- The server may already have sunk the real character under the floor; it keeps X and Z.
	local at = owner:GetPivot()
	if at.Position.Y < Config.Arena.FloorY then
		local y = Config.Arena.FloorY + copy:GetExtentsSize().Y / 2
		copy:PivotTo(at.Rotation + Vector3.new(at.Position.X, y, at.Position.Z))
	end
	local seconds, speed = Config.CutFx.PopTime, Config.CutFx.PopSpeed
	for _, d in copy:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.CastShadow = false
			d.AssemblyLinearVelocity = Vector3.new(math.random() - 0.5, 1, math.random() - 0.5) * speed
			d.AssemblyAngularVelocity = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * speed
			TweenService:Create(d, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		elseif d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("Humanoid") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Sound") then
			d:Destroy()
		end
	end
	copy.Parent = effectsFolder
	Debris:AddItem(copy, seconds)
end

local function crownPart(model: Model, size: Vector3, shape: Enum.PartType): Part
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.Anchored = true -- until the drop-in lands
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Massless = true
	p.Material = Enum.Material.Metal
	p.Color = COIN_COLOR
	p.Parent = model
	return p
end

local function weld(a: BasePart, b: BasePart)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = a
end

-- Crown for the King: gold band plus CROWN_SPIKES ball spikes (6 Parts), dropped onto the head.
local function attachCrown(kingId: number, head: BasePart)
	local model = Instance.new("Model")
	model.Name = "KingCrown"
	model:SetAttribute("Placeholder", "M3")
	local band = crownPart(model, Vector3.new(0.4, CROWN_RADIUS * 2.2, CROWN_RADIUS * 2.2), Enum.PartType.Cylinder)
	model.PrimaryPart = band
	band.CFrame = BAND_ROT
	for i = 1, CROWN_SPIKES do
		local a = (i - 1) / CROWN_SPIKES * math.pi * 2
		local spike = crownPart(model, Vector3.new(0.35, 0.35, 0.35), Enum.PartType.Ball)
		spike.CFrame = CFrame.new(math.cos(a) * CROWN_RADIUS, 0.3, math.sin(a) * CROWN_RADIUS)
		weld(band, spike)
	end
	local rest = head.CFrame * CFrame.new(0, head.Size.Y * 0.5 + 0.3, 0)
	model:PivotTo(rest * CFrame.new(0, CROWN_DROP, 0) * BAND_ROT)
	model.Parent = head
	crown = { model = model, base = band, head = head, kingId = kingId, t0 = os.clock(), landed = false }
end

local function stepCrown(now: number, kingId: number)
	local c = crown
	if c and (c.kingId ~= kingId or not c.model:IsDescendantOf(workspace)) then
		removeCrown()
		c = nil
	end
	if not c then
		if kingId ~= 0 and now >= crownTryAt then
			crownTryAt = now + CROWN_RETRY
			local head = headOf(kingId)
			if head then
				attachCrown(kingId, head)
			end
		end
		return
	end
	local rest = c.head.CFrame * CFrame.new(0, c.head.Size.Y * 0.5 + 0.3, 0)
	if c.landed then
		return
	end
	local a = math.clamp((now - c.t0) / CROWN_DROP_TIME, 0, 1)
	local eased = a * a -- accelerate like a fall
	c.model:PivotTo(rest * CFrame.new(0, CROWN_DROP * (1 - eased), 0) * BAND_ROT)
	if a >= 1 then
		-- Landed: release the anchors and weld the band to the head.
		c.landed = true
		for _, d in c.model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = false
			end
		end
		weld(c.head, c.base)
	end
end

local function stepCubes(now: number)
	local n = #flyingCubes
	if n == 0 then
		return
	end
	local root = myRootPosition()
	for i = n, 1, -1 do
		local cube = flyingCubes[i]
		local a = (now - cube.t0) / CUBE_FLIGHT
		if a >= 1 or not root then
			cube.part.Parent = nil
			table.remove(flyingCubes, i)
		else
			cube.part.CFrame = CFrame.new(cube.from:Lerp(root, a * a))
		end
	end
end

local function startMusic()
	local id = SoundIds.arenaMusic
	if not id or id == 0 then
		return
	end
	local s = settings()
	local want = s ~= nil and s.music
	local snd = musicSound
	if want then
		if not snd then
			local created = Instance.new("Sound")
			created.Name = "ArenaMusic"
			created.SoundId = "rbxassetid://" .. id
			created.Looped = true
			created.Volume = MUSIC_VOLUME
			created.Parent = SoundService
			musicSound = created
			snd = created
		end
		if not (snd :: Sound).Playing then
			(snd :: Sound):Play()
		end
	elseif snd and snd.Playing then
		snd:Stop()
	end
end

-- Plays questComplete when a quest newly becomes claimable (the first profile only seeds the state).
local function checkQuests()
	local profile = ClientState.profile
	if not profile then
		return
	end
	local newly = false
	for _, entry in profile.quests.list do
		local def = ClientState.quest(entry.id)
		local ready = def ~= nil and not entry.claimed and entry.progress >= def.target
		if ready and not questReady[entry.id] and questSeeded then
			newly = true
		end
		questReady[entry.id] = ready
	end
	questSeeded = true
	if newly then
		FeedbackController.play("questComplete")
	end
end

local function step(dt: number)
	local now = os.clock()
	dangerAcc += dt
	if dangerAcc >= DANGER_INTERVAL then
		dangerAcc = 0
		checkDanger()
	end

	if dangerOn then
		local t = 0.5 + 0.5 * math.sin(now * VIGNETTE_HZ * 2 * math.pi)
		local transparency = VIGNETTE_MIN + (VIGNETTE_MAX - VIGNETTE_MIN) * t
		for _, f in vignetteEdges do
			f.BackgroundTransparency = transparency
		end
		if now >= nextBeat then
			nextBeat = now + HEARTBEAT_INTERVAL
			FeedbackController.play("heartbeat")
		end
	end

	stepCubes(now)

	stepCrown(now, ClientState.arena.kingId)

	local b = beam
	if b then
		local kingId = ClientState.arena.kingId
		if kingId ~= 0 and now >= kingResolveAt then
			kingResolveAt = now + BEAM_RESOLVE
			kingTarget = runnerInstance(kingId)
		end
		local target = if kingId ~= 0 then kingTarget else nil
		if target and target.Parent then
			b.CFrame = CFrame.new(target:GetPivot().Position + Vector3.new(0, BEAM_HEIGHT * 0.5 + 3, 0))
			if b.Parent ~= effectsFolder then
				b.Parent = effectsFolder
			end
		elseif b.Parent then
			b.Parent = nil
		end
	end

	for id, sh in shields do
		local inst = if now < sh.ends then runnerInstance(id) else nil
		if now >= sh.ends then
			sh.part:Destroy()
			shields[id] = nil
		elseif inst then
			sh.part.CFrame = inst:GetPivot()
			if sh.part.Parent ~= effectsFolder then
				sh.part.Parent = effectsFolder
			end
		end
	end
end

local function buildVignette()
	local gui = Instance.new("ScreenGui")
	gui.Name = "FeedbackVignette"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -10
	local w = VIGNETTE_WIDTH
	-- UIGradient rotation picks which edge is opaque: 0 left, 180 right, 90 top, -90 bottom.
	local edges = {
		{ UDim2.fromScale(0, 0), UDim2.fromScale(w, 1), 0 },
		{ UDim2.fromScale(1 - w, 0), UDim2.fromScale(w, 1), 180 },
		{ UDim2.fromScale(0, 0), UDim2.fromScale(1, w), 90 },
		{ UDim2.fromScale(0, 1 - w), UDim2.fromScale(1, w), -90 },
	}
	for _, e in edges do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = DANGER_COLOR
		f.BackgroundTransparency = VIGNETTE_MIN
		f.Position = e[1] :: UDim2
		f.Size = e[2] :: UDim2
		f.Visible = false
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = e[3] :: number
		gradient.Transparency = NumberSequence.new(0, 1)
		gradient.Parent = f
		f.Parent = gui
		table.insert(vignetteEdges, f)
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- Flash and banner share one ScreenGui under the HUD and panels (negative DisplayOrder), never taking input.
local function buildCaptureGui()
	local gui = Instance.new("ScreenGui")
	gui.Name = "CaptureFx"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -5

	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.Active = false
	flash.BorderSizePixel = 0
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.Size = UDim2.fromScale(1, 1)
	flash.Parent = gui
	flashFrame = flash

	local group = Instance.new("CanvasGroup")
	group.Name = "Banner"
	group.BackgroundTransparency = 1
	group.GroupTransparency = 1
	group.Visible = false
	group.AnchorPoint = Vector2.new(0.5, 0)
	group.Position = UDim2.fromScale(0.5, 0.29) -- under two stacked toasts (UiKit.toast, from 0.19); below the map pill and its chips, between wallet and leaderboard
	group.Size = UDim2.fromScale(0.5, 0.12) -- 110 px on desktop (capped below), about 46 px on a 381 px phone so it clears the runner
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(560, 110)
	limit.Parent = group
	local scale = Instance.new("UIScale")
	scale.Parent = group
	local function line(name: string, y: number, h: number, color: Color3): TextLabel
		local l = Instance.new("TextLabel")
		l.Name = name
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromScale(0, y)
		l.Size = UDim2.fromScale(1, h)
		l.Font = Enum.Font.GothamBlack
		l.TextScaled = true
		l.TextColor3 = color
		l.TextStrokeColor3 = STROKE_COLOR
		l.TextStrokeTransparency = 0
		l.Parent = group
		return l
	end
	bannerTitle = line("Title", 0, 0.58, Color3.new(1, 1, 1))
	bannerCombo = line("Combo", 0.6, 0.4, COIN_COLOR)
	group.Parent = gui
	bannerGroup = group
	bannerScale = scale

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

function FeedbackController.start()
	if started then
		return
	end
	started = true

	local folder = Instance.new("Folder")
	folder.Name = "Feedback"
	folder.Parent = workspace
	effectsFolder = folder

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "DeathDesaturate"
	cc.Enabled = false
	cc.Parent = Lighting
	colorCorrection = cc

	local b = Instance.new("Part")
	b.Name = "KingBeam"
	b.Anchored = true
	b.CanCollide = false
	b.CanTouch = false
	b.CanQuery = false
	b.CastShadow = false
	b.Material = Enum.Material.Neon
	b.Color = COIN_COLOR
	b.Transparency = 0.35
	b.Size = Vector3.new(BEAM_WIDTH, BEAM_HEIGHT, BEAM_WIDTH)
	beam = b

	task.spawn(buildVignette)
	task.spawn(buildCaptureGui)

	local function readSettings()
		local s = settings()
		if s then
			CameraController.shakeEnabled = s.shake
		end
		startMusic()
		checkQuests()
	end
	ClientState.profileChanged:Connect(readSettings)
	readSettings()

	ClientState.arenaEvent:Connect(onEvent)
	ClientState.reward:Connect(onReward)
	ClientState.death:Connect(desaturate)
	RunService.Heartbeat:Connect(step)
end

return FeedbackController
