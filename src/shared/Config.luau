--!strict
-- Every tunable number in the game. Source of truth is docs/GDD.md; section ids are noted.
local Config = {}

-- G2 arena
Config.Arena = {
	GridSize = 160, -- cells per side
	CellSize = 4, -- studs
	FloorY = 0, -- world Y of the walkable surface
	MaxPlayers = 16,
	MinRunners = 10, -- bots fill up to this
	TickRate = 20, -- Hz, server simulation
	DeltaRate = 10, -- Hz, replication batches
	BaseWalkSpeed = 22,
	StartPatch = 5, -- cells per side before upgrades
	SpawnShield = 3, -- seconds before upgrades
	SpawnEdgeMargin = 6, -- cells kept between a spawn's centre and the wall (else 'farthest from everyone' is always a corner)
	RespawnDelay = 3,
	LeaveNeutralDelay = 5,
	KillerShare = 0.25, -- share of victim cells handed to the killer
	KingMinShare = 0.03, -- share of map needed to be King
	KingToastGap = 15, -- seconds between "X is the King!" toasts/fanfares for other runners (own crown always shows)
	FullMapBonus = 5000,
	TrailDangerRadius = 6, -- cells, client warning
	SkyChestPickupCells = 2, -- a Sky Chest is picked up by an alive runner within this many cells of its landing cell
}

-- G6 claim feel (client): flash start is delayed by up to WaveTime, sweeping out from the loop-close point
Config.ClaimFx = { WaveTime = 0.7 }
-- G6/G8 turf renderer looks (client only).
Config.TurfFx = {
	TrailDarken = 0.35, -- trail strip = owner's trail colour moved this far toward black
	FlashDarken = 0.25, -- claim flash starts this far toward black so it pops on a pale floor
	LightLuminance = 0.7, -- trail colours brighter than this get a dark rim instead of a light one
	EdgeDarkenLight = 0.2,
	EdgeWidth = 0.5, -- neon rim under the trail: extra width in cells (split over both sides)
	EdgeLighten = 0.45, -- rim = trail colour moved this far toward white...
	EdgeLightenDark = 0.8, -- ...or this far when the colour is darker than DarkLuminance
	DarkLuminance = 0.25, -- relative luminance 0..1
	PulseHz = 1.2, -- open-trail rim pulse speed
	PulseDepth = 0.6, -- max rim transparency at the pulse trough
	PulseSteps = 6, -- pulse is quantised so rims are rewritten only a few times per cycle
	PendingFade = 0.7, -- claimed rects not yet reached by the sweep: final colour this far toward Ground
	FlashMax = 400, -- max rects flashed per claim; the rest pop straight to their final colour
}
-- G6 cutting: client-only pause when the local player cuts someone.
Config.CutFx = { HitStop = 0.08, PopTime = 0.6, PopSpeed = 60 } -- Pop*: eliminated runner flies apart (seconds, studs/s)

-- Capture payoff (client only, local player's own captures). Percent = cells / map cells * 100.
-- FullPercent: capture size at which FOV kick, shake and burst reach their max. BigPercent: big-tier threshold.
Config.CaptureFx = {
	BigPercent = 0.8,
	FullPercent = 2.5,
	ComboWindow = 6, -- seconds between captures that keep the combo alive
	PitchStep = 0.06, -- claimPop PlaybackSpeed added per combo step and per note inside one capture (single ladder)
	PitchMax = 1.9,
	FovMin = 5, -- degrees of FOV kick at ~0% / at FullPercent
	FovMax = 9,
	ShakeMin = 0.3, -- studs of camera shake
	ShakeMax = 0.6,
	ShakeTime = 0.35,
	BurstPoints = 8, -- emitter positions around the new area (pooled)
	BurstMin = 50, -- total particles per capture at ~0% / at FullPercent
	BurstMax = 120,
	BigBurstMult = 3,
	BurstSize = 6, -- studs at birth, shrinking to 0; icons keep their own colours (critic round two)
	BurstLight = 0.6, -- particle LightEmission
	LowDetailBurst = 0.25, -- particle multiplier when lowDetail is on
	RingMaxRadius = 60, -- studs, cap for the sqrt(cells/pi) ring
	PopupTime = 1,
	PopupHeight = 7, -- studs above the floor
	PopupSize = 150, -- pixels wide at tier 1; big tier multiplies by BigPopupScale
	BigPopupScale = 1.5,
	FlashTime = 0.25, -- fade-in seconds
	FlashFade = 0.45, -- fade-out seconds
	FlashAlpha = 0.3, -- peak opacity
	BannerTime = 1.8,
}

-- HUD reaction to the local player's own capture: territory-percent chip and coin chip pop, percent counts up.
Config.CaptureHud = {
	PopScale = 1.18, -- peak UIScale of the chip
	PopUp = 0.08, -- seconds to reach the peak
	PopDown = 0.3, -- seconds back to 1 (Back easing overshoots slightly)
	CountSeconds = 0.6, -- percent count-up time
}

-- Phone HUD: below Height px of viewport the menu rail becomes a Cols x Rows grid of icon buttons
-- (Cell = fraction of screen height, Gap px) with the Sky Chest button under it, clear of the thumbstick.
Config.PhoneHud = { Height = 560, Cell = 0.105, Gap = 4, Cols = 3, Rows = 3, ChestHeight = 0.8 }
-- On compact screens: Touch = smallest side in px of the Invite/2x Speed/Dash/Skip buttons (one row above the jump button);
-- the Play & collect bar is CollectWidth of the screen wide, centred at CollectX, so it clears Roblox's thumbstick zone (left 40%).
Config.PhoneHud.Touch = 44
Config.PhoneHud.CollectWidth = 0.42
Config.PhoneHud.CollectX = 0.61

-- WallFade: local transparency of the south wall when it hides the runner; WallFadeMargin: studs over which it fades in.
Config.Camera = { Pitch = 55, MinDistance = 45, MaxDistance = 70, FieldOfView = 70, WallFade = 0.85, WallFadeMargin = 6 }
-- Studio-only recording cameras for marketing clips (key cycles game -> map -> sky -> game; UI hidden while recording).
-- Map: straight down on the whole arena, narrow FOV so it looks flat. Sky: steep follow camera on the player.
Config.RecCamera = { Key = "V", MapFov = 30, MapMargin = 16, SkyPitch = 80, SkyDistance = 130, SkyFov = 50 }

-- G3.2 income
Config.Income = {
	CellNeutral = 1,
	CellStolen = 2,
	KillBase = 25,
	KillVictimShare = 0.10,
	KingKillMultiplier = 2,
	PassiveInterval = 10, -- seconds
	PassiveCellsPerCoin = 20,
	CaptureBonus = { -- sorted ascending by MinCells
		{ MinCells = 100, Bonus = 0.10 },
		{ MinCells = 400, Bonus = 0.25 },
		{ MinCells = 1000, Bonus = 0.50 },
	},
	RebirthBonusPerCrown = 0.25,
	VipMultiplier = 1.2,
	DoubleCoinsMultiplier = 2,
	BoostMultiplier = 2,
	GroupBonus = 0.10,
	FriendBonus = 0.10, -- G5 co-play: at least one Roblox friend in the server (does not stack per friend)
	WeekendMultiplier = 2,
}

-- G3.3 upgrades: cost(level) = Base * Growth^level rounded to nearest 5 (level = current level, 0-based)
Config.Upgrades = {
	speed = { Max = 10, Base = 150, Growth = 1.75, PerLevel = 0.015 },
	startSize = { Max = 3, Base = 1000, Growth = 5.0, PerLevel = 2 },
	coinBoost = { Max = 20, Base = 100, Growth = 1.45, PerLevel = 0.10 },
	shield = { Max = 5, Base = 300, Growth = 2.0, PerLevel = 0.5 },
}
Config.UpgradeOrder = { "coinBoost", "speed", "shield", "startSize" }

-- G3.4 rebirth: requirement = Base * 2^crowns lifetime coins since last rebirth
-- Week-two update (owner decision 5, 2026-11-16). Start is a unix time at 00:00 UTC; 0 = not scheduled, so the new
-- items and the CROWNRUSH code stay hidden. Set it to day 8-10 after launch. From Start the new items are
-- for sale and fill the Featured row for FeaturedDays.
Config.WeekTwo = { Start = 0, FeaturedDays = 7 }
-- New Year update (ship plan week 4): same rules as WeekTwo. Start = 0 hides Midnight Gold, Firework Fuse and the
-- NEWYEAR code (30 gems + the code-only Countdown skin). Set it to 00:00 UTC of the day you republish.
Config.NewYear = { Start = 0, FeaturedDays = 7 }
-- Crown Rush weekend: between Start and End (unix, 0 = off) the King earns KingMultiplier x coins, and holding
-- the crown for PrizeSeconds in total during the event wins the limited Trail.
Config.CrownRush = { Start = 0, End = 0, KingMultiplier = 2, PrizeSeconds = 300, Trail = "crown_rush_trail" }
Config.Rebirth = { Base = 150000, Growth = 1.5, GemReward = 50 } -- requirement = Base * Growth ^ crowns

-- G3.6 cosmetic prices
Config.Prices = {
	common = { Currency = "coins", Amount = 500 },
	rare = { Currency = "coins", Amount = 12000 },
	legendary = { Currency = "gems", Amount = 400 }, -- owner 2026-11-17: common = colours, rare = patterns, legendary = animated/3D (no epic)
	biome = { Currency = "gems", Amount = 2000 }, -- owner 2026-11-16: 3D biome skins are the top tier (Legendary, own price)
	FeaturedDiscount = 0.20,
	FeaturedCount = 6,
}

-- G4 monetization. Ids are 0 until the owner creates them on Roblox (T-LCH-01).
Config.Ids = {
	GroupId = 0,
	Passes = { vip = 2089000422, doubleCoins = 2089708438, neonPack = 2087992464, skipMusic = 2088466350, doubleSpeed = 2088136357, fastDash = 0 },
	Products = {
		wheelSpin = 3732125306,
		starterPack = 3732085887,
		secondChance = 3732085948,
		boost15 = 3731884017,
		gemsS = 3731883650,
		gemsM = 3731883784,
		gemsL = 3731883882,
		gemsXL = 3731883942,
		battlePass = 3733791218, -- 399 R$ Turf Pass Premium
		battlePassPlus = 3733791274, -- 799 R$ Premium + 10 tiers
		battlePassTier = 3733791296, -- 49 R$ +1 tier
		battlePassTiers10 = 3733791343, -- 399 R$ +10 tiers (offered to Premium owners instead of Premium+)
	},
	Badges = {
		firstLoop = 0,
		firstCut = 0,
		king = 0,
		map10 = 0,
		map50 = 0,
		map100 = 0,
		firstRebirth = 0,
		streak7 = 0,
	},
}
Config.Products = {
	starterPack = { Gems = 300, Coins = 2500, Skin = "starter_spark", OfferAfterSeconds = 240, OfferWindowHours = 48 },
	secondChance = { MinMapShare = 0.03, PromptSeconds = 4, Shield = 3 },
	boost15 = { Seconds = 900 },
	gemsS = { Gems = 80 },
	gemsM = { Gems = 400 },
	gemsL = { Gems = 1000 },
	gemsXL = { Gems = 2600 },
}
Config.Vip = { DailyGemMultiplier = 2, Skin = "vip_gold", Trail = "vip_gold_trail" }
-- G4 game pass prices (Robux, shown in the shop; the real price is set on Roblox) and pass tunables.
-- doubleSpeed: WalkSpeed multiplier while owned (players only; 2026-11-15 owner decision reverses "speed never sold").
Config.Passes = {
	vip = { Robux = 399 },
	doubleCoins = { Robux = 249 },
	neonPack = { Robux = 199 },
	skipMusic = { Robux = 9 },
	doubleSpeed = { Robux = 399, SpeedMultiplier = 2 }, -- owner decision 2 (2026-11-16): keep 2x, price as VIP
	fastDash = { Robux = 149 }, -- dash cooldown Config.Dash.PassCooldown instead of Cooldown (price is a placeholder)
}
-- Dash (owner request 2026-11-29): server teleports the runner Cells forward along its facing; the sim walks the
-- line, so the dash lays trail, closes loops and cuts like running. Seconds between dashes; Key = Enum.KeyCode name.
Config.Dash = { Cells = 4, Cooldown = 60, PassCooldown = 10, Key = "Q", PadKey = "ButtonX" }
-- Server-side pass ownership checks (UserOwnsGamePassAsync). After a purchase prompt finishes the
-- server re-checks ownership up to Attempts times, RetrySeconds apart (the API can return a cached
-- false right after a real purchase). At join, only errored checks retry, with doubling delays.
Config.PassCheck = { Attempts = 6, RetrySeconds = 5 }
-- Background music (client): pack tracks shuffled under SoundService.RBLXEssentials.SoundSystem.Music.
-- Volume: multiplier on each track's authored (loudness-matched) Volume, inside the pack's Music SoundGroup (0.2).
-- SkipKey: Enum.KeyCode name, bound only for skipMusic owners. LoadTimeout: seconds before an unloaded track is skipped.
Config.Music = { Volume = 1, SkipKey = "M", LoadTimeout = 10 }

-- G10 bots
Config.Bots = {
	Tiers = {
		{ LoopMin = 4, LoopMax = 7, Reaction = 0.6 },
		{ LoopMin = 5, LoopMax = 10, Reaction = 0.35 },
		{ LoopMin = 6, LoopMax = 12, Reaction = 0.15 },
	},
	ThreatRadius = 8,
	HuntRadius = 6,
	GentleSeconds = 120, -- bots near a new player stay slow and never cut them (first 120 s of lifetime play)
	GentleSpeedScale = 0.8,
	-- Friend avatars: bots wear the avatars of joining players' Roblox friends.
	FriendsPerPlayer = 30, -- max friends fetched per joining player into the avatar pool
	-- PLACEHOLDERS (old Roblox staff/test accounts): the owner should replace these with real
	-- avatar UserIds. Used when the friend pool has no unused entry; such bots keep generated names.
	FallbackUserIds = { 1, 2, 3, 156, 261, 6, 7, 9, 13, 16, 20, 21 },
	AvatarCacheMax = 24, -- built avatar templates kept in ServerStorage (oldest dropped first)
	RigLookAheadCells = 1.5, -- Humanoid:MoveTo target is this far ahead of the simulated position
	RigSpeedScale = 1.1, -- rig WalkSpeed = simulated speed x this, so it keeps up instead of lagging
	RigSnapDistance = 8, -- studs; a rig further than this from its simulated position is PivotTo'd
	RigSnapHeight = 3, -- studs; a rig this far above or below its standing height (fallen, sunk) is PivotTo'd
	RunAnimationId = "rbxassetid://507767714", -- standard R15 run
	IdleAnimationId = "rbxassetid://507766666", -- standard R15 idle
	RunAnimationSpeed = 16, -- WalkSpeed at which the run animation plays at 1x
}

-- G11.6 anti-exploit
Config.Security = {
	SpeedTolerance = 1.5,
	SpeedStrikeTicks = 3,
	SpeedSlack = 2, -- studs: rolling jitter budget on top of SpeedTolerance (one late or bunched packet)
	SpeedSlackRefill = 2, -- studs per second the budget refills; sustained limit = tolerance x speed + this
	KickStrikes = 5,
	StrikeWindow = 60,
	RequestsPerSecond = 10,
	MaxCodeLength = 24,
}

-- ReleaseWaitSeconds: a rejoin to the same server waits this long for the previous session's final save.
Config.Data = { StoreName = "PlayerData_v1", AutosaveSeconds = 60, ReceiptHistory = 50, Version = 1, ReleaseWaitSeconds = 30 }
Config.Leaderboards = { RefreshSeconds = 120, Size = 50, Boards = { "cells", "kills", "bestPct", "crowns" } }

-- G8 palette
Config.Colors = {
	Ground = "#B4B5B8",
	GridLine = "#9C9DA2",
	Wall = "#2B2F3A",
	UiDark = "#1E2230",
	UiLight = "#FFFFFF",
	Yellow = "#FFC83D",
	Pink = "#FF4F8B",
	Gem = "#3DDCFF",
	Success = "#4ADE80",
	Danger = "#FF4D4D",
	Players = {
		"#FF4D4D", "#FF8A3D", "#FFC83D", "#B6E33B", "#4ADE80", "#2DD4BF", "#3DDCFF", "#4F8BFF",
		"#7C5CFF", "#C45CFF", "#FF5CD6", "#FF4F8B", "#A0704A", "#6B7A99", "#F5F5F5", "#2B2F3A",
	},
}

-- Turf Pass (battle pass, docs/BATTLEPASS.md). Owner 2026-11-17: 14-day seasons, 30 tiers, Premium 399 R$,
-- Premium+ 799 R$ (+10 tiers). Start = unix time the season opens; 0 = hidden in live servers (shown in Studio).
Config.BattlePass = {
	Season = 1,
	Name = "Neon Rush",
	Start = 0,
	Days = 14,
	Tiers = 30,
	XpPerTier = 1000,
	FinishDay = 12, -- catch-up schedule: tier 30 by this day
	CatchUpBehind = 3, -- tiers behind schedule before missions give double XP
	MissionXp = { 300, 300, 300, 500, 800 }, -- by daily mission slot
	Missions = 5, -- daily missions while a season is open (3 otherwise)
	CellsPerXp = 5,
	KillXp = 25,
	PlayXpPerDay = 400,
	BonusKeyXp = 1000, -- after tier 30: one Sky Chest Key per this much XP
	DailyXp = 300, -- Pass XP for claiming the daily reward (login streak)
	DailyXpDay7 = 1000, -- a full tier on streak day 7
	PlusXp = 10000,
	TierXp = 1000, -- the +1 tier product
	RestrictedKeyCoins = 3000, -- a key for players where paid random items are restricted
	DuplicatePremiumGems = 400, -- a stale Premium receipt while already premium
	PlusHideSeconds = 48 * 3600, -- Premium+ hidden in the last 48 h
	Robux = { premium = 399, plus = 799, tier = 49, tiers10 = 399 }, -- display only; must match the dashboard
}

-- Shop and turf art (tools/art/shop_art.py, Blender render for biomes), uploaded to the owner's account.
-- 0 = not uploaded yet: the shop falls back to plain colour cards and the turf to two-colour chunks.
Config.ShopArt = {
	Patterns = {
		stripes = 140252245518912,
		dots = 138455625728900,
		checker = 116641132904815,
		waves = 79636188706272,
		stars = 90991567260746,
		hex = 108418968139652,
	} :: { [string]: number },
	Trail = { band = 101914103618787, core = 112470643208525, line = 134943060518509 },
	Effects = {
		sparkle = 90878427070281,
		fireworks = 117566169384430,
		bubbles = 95790074171043,
		lightning = 83779033219197,
		hearts = 105956331785322,
	} :: { [string]: number },
	Biomes = { biome_woodland = 134790323882434 } :: { [string]: number },
}

-- Biome skins (owner direction 2026-11-16, placement in Biomes.luau). Assets = prop name -> uploaded
-- Model asset id (0 = not uploaded yet; that prop is skipped). Biome skins cost BiomePrice.
Config.Biomes = {
	BlockCells = 3, -- one prop slot per 3x3 cells
	MaxProps = 600, -- client cap across all biome owners
	GrowTime = 0.55, -- seconds per part to grow in
	StageDelay = 0.18, -- trunks first, then lower leaves, then tops
	ShrinkTime = 0.35,
	RebuildBudget = 24, -- blocks re-evaluated per frame
	ImportScale = 0.01, -- Blender FBX imports in centimetres; 1 Blender unit = 1 stud
	Assets = {
		wood_rock_a = 113616341709599,
		wood_rock_b = 72824790691565,
		wood_rock_c = 134126909078552,
		wood_log_a = 74174393112334,
		wood_log_b = 116419290587214,
		wood_bush_a = 128199485990104,
		wood_bush_b = 78220863884806,
		wood_tree_round = 129594677158427,
		wood_tree_pine = 85531218981816,
		wood_tree_tall = 123632714300785,
		wood_mushrooms = 109415043888671,
		-- winter (Christmas) kit: 0 until uploaded
		xmas_tree_big = 0,
		xmas_tree_small = 0,
		xmas_gift_a = 0,
		xmas_gift_stack = 0,
		xmas_candy_cane = 0,
		xmas_snowman = 0,
		xmas_snow_a = 0,
		xmas_snow_b = 0,
	} :: { [string]: number },
}

return Config
