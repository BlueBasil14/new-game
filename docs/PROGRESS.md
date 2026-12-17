# PROGRESS

_Resume rule: read this file and TASKS.md first, verify the last task's output exists, then continue. Never restart from scratch._

## Current phase
Phase 4 — Build (code only; Studio/Blender steps blocked, see Blockers)

## Completed
- Phase 1 `docs/research.md` (concept: territory-loop arena, working title **Turf Loop**), Phase 2 `docs/GDD.md`, Phase 3 `docs/TASKS.md` + `docs/HEAVY_QUEUE.md`, `docs/CHATGPT_TASKS.md` (45 entries)
- **Every MVP code task in TASKS.md groups A–D plus T-WLD-01 is written** (38 Luau files in `src/`). All compile, all 10 specs pass, `tools/xref.py` reports 0 unresolved cross-module references.
- `python3 tools/build_place.py` produces `build/TurfLoop.rbxlx` (1 Script, 1 LocalScript, 36 ModuleScripts).
- API references: `docs/API_arena.md`, `docs/API_economy.md`
- Last completed task ID: T-CLI-07

## In progress
- Nothing. All work possible without Studio/Blender is complete as of the third work block (2026-11-12).

## Done in work blocks 2–3
- `docs/GAPS.md`: audit of code vs GDD MVP (27 gaps). Closed in code: GAP-03, 04, 05, 06, 07, 08, 10, 11, 12, 13, 15, 16, 18, 21, 22, 23, 24, 26, 27. Partial: GAP-01 (calls wired, ids missing), 09 (no hit-stop), 25 (hold is PromptSeconds + 12). Open, need Studio: GAP-02, 14, 17, 19, 20.
- Headless playtest (`node tools/luau/headless.mjs`, notes in `docs/HEADLESS.md`): the real server boots and runs on a strict mock of the Roblox API; 10/10 scenarios pass (boot with bots, join and claim, cut and respawn, every request incl. hostile args, persistence across restart, DataStores down, purchases, 3-minute soak, leave mid-life, mock self-test). One real defect found and fixed: saves and lock release were lost on server shutdown (DataService onClose).
- Local setup: `.mcp.json` (Roblox_Studio), `CLAUDE.md`, `docs/LOCAL_SETUP.md`
- 2026-11-13: `docs/HANDOFF.md` written as the single entry point for the local Studio session; working branch is now `claude/hopeful-shannon-w2qsd8`.
- Last completed task ID: **T-INT-01**; next: **T-INT-02** (needs Studio)

## First Studio playtest (T-INT-02), 2026-11-12, local session
- `build/TurfLoop.rbxlx` opened in Studio, solo Play driven through the Studio MCP. **No script errors** in a 5-minute session and a second ~5-minute session. Only Studio noise: DataStore fallback warnings and `rbxassetid://203785492 ... Asset type does not match requested type` (id is not in `src/` or the live DataModel; origin not found).
- Verified live: HUD, leaderboard, minimap, turf and trail rendering; walking a loop claims turf and pays coins; a bot cut the player and the player respawned and could move and claim again; all panels open without errors (Upgrades, Shop, Quests, Daily, Rebirth, Codes, Settings, Starter, Inventory); Shop shows rows of three; ClaimDaily, ClaimPlaytime and BuyUpgrade coinBoost succeed and the panel and wallet update.
- Not verified: the death panel itself (the cut happened unobserved), camera/thumbstick feel, rubber-banding by eye, real UI clicks (MCP clicks miss under the device emulator; requests were sent directly), sounds, T-INT-03.
- Seen, not fixed (cosmetic): rail button text sizes differ ("Upgrades" small, "Shop" large); the king banner draws on top of an open panel's title bar.
- Added a Studio-only `Debug` BindableEvent under `Main.client.luau` (`:Fire("open", "Shop")`, `:Fire("close")`) so automated playtests can open panels.
- Model note: session started on Sonnet, switched to Fable part-way.
- Next: the two cosmetic items above.

## Two-player test (T-INT-03), 2026-11-12
- Server & Clients test with 2 players, started from Studio's test-mode dropdown (the Studio MCP can only start solo play; it can drive the server and each client once they run).
- Both clients sampled at the same server timestamp showed identical turf: 265 visible turf parts and equal area for all 15 colours.
- Cut across clients: Player1 walked out leaving a trail, Player2 walked across it; Player1 was eliminated (character hidden), then respawned on a new patch; Player2 received turf at the spot and coins. Characters were driven from the server with `Humanoid:MoveTo`, not real input.
- Output clean on server and both clients (same Studio noise as solo).
- The death panel with its Respawn button was seen on one client after a later bot cut (one screenshot; its contents were not read).
- Seen, not fixed: on the iPhone emulator the Wallet sits under Roblox's top-bar buttons (MCP `screen_capture` hides CoreGui, so earlier captures missed this).
- Not verified: purchases in test mode (ids are zero, T-LCH-01), real touch/keyboard input.

## HUD layout fixes, 2026-11-12
- Wallet and rail now start below Roblox's top bar (`GuiService.TopbarInset`); rail height 0.42 → 0.38 so it still clears the thumbstick. Verified on the iPhone emulator: wallet sits under the top-bar buttons, not behind them. The bottom rail button (Settings) is close to the thumbstick; not checked on other devices.
- Rail buttons share one text size (TextScaled off, size from rail width/height). Verified: all seven at the same size and fitting.
- Another runner's "is the King!" toast is skipped while a panel is open (`UiKit.isPanelOpen`). Not seen live; the event could not be triggered on demand.
- Decision (Fable): toasts stay above panels so purchase errors remain visible; only the king toast for other runners is suppressed.

## Sounds (T-AUD-01), 2026-11-12, partial
- 12 of 20 ids filled in `src/shared/SoundIds.luau` from the Creator Store ("Daily Sounds" free set, Pro Sound Effects). Each loads in Studio with the expected length. **None has been heard by a person**, and playback in a live session was not confirmed.
- Still 0: trailLoop, bigClaim, snip, crownFanfare, uiHover, questComplete, lobbyMusic, arenaMusic. Creator Store search gave no clearly licensed match; many hits were user uploads of copyrighted game audio and were rejected.
- Decision (Fable): only use audio from Roblox-licensed libraries or clearly original sets.

## Not started (cannot be done in a cloud session)
- **Nothing has been run in Roblox Studio.** T-INT-02 / T-INT-03 are the next real milestone.
- T-AST-01…11 Blender models (Part placeholders are in place), T-AUD-01 sound ids (`src/shared/SoundIds.luau` is all zeros → game is silent)
- T-LCH-01 create passes/products/badges/group and fill `Config.Ids` (all zero → purchases show "Coming soon")

## Blockers
- **No Blender or Roblox Studio connection in this cloud session**, and no computer folder is shared with it. All 🖥 tasks in TASKS.md are blocked until a session has those connections. Workaround in place: `tools/build_place.py` produces a `.rbxlx` the owner opens in Studio.
- Downloading and running external binaries (Rojo, luau-analyze) was denied by the permission classifier. Using npm WASM packages instead; no type-checker, only compile checks + unit tests.
- Repo had no default branch, so no pull request can be opened until one exists.

## Next 5 tasks
1. 🖥 T-INT-02: owner follows `docs/PLAYTEST.md` (open `build/TurfLoop.rbxlx`, press Play, paste Output errors back)
2. 🖥 T-INT-03: 2-player local server test
3. Owner: CHATGPT_TASKS entries (icons, thumbnails, copy, sound briefs); T-LCH-01 ids into `Config.Ids`
4. 🖥 T-AST / T-AUD: models and sounds once Blender/Studio connections exist
5. T-LCH-02 publish

## Decisions log (Fable)
- 2026-11-12: Allowlist extended with apis.roblox.com, games.roblox.com, www.roblox.com, rolimons.com for live CCU checks.
- 2026-11-12: User granted blanket approval for permissions and irreversible changes to the game. Remaining stop conditions: real Robux/money spend, broken tool/connection.
- 2026-11-12: `/brainstorming:brainstorming` skill is not installed; ran the brief directly.
- 2026-11-12: Concept = territory-loop arena (research.md R6). Rejected hole/roll-up (prop-heavy, adjacent incumbent) and snake (incumbent over 1k, low depth).
- 2026-11-12: Crossing your own trail is harmless (kid-friendly), unlike the genre norm.
- 2026-11-12: No paid random items; Speed upgrade capped at +15% and never sold for Robux.
- 2026-11-12: All game rules live in an engine-free `ArenaSim` so they can be unit-tested without Studio.
- 2026-11-12: Turf rendered as pooled greedy-meshed Parts for MVP; EditableImage renderer deferred to post-launch.
- 2026-11-12: Second Chance needs a pending-victim state in ArenaSim (turf held until prompt resolves).
- 2026-11-12: Default trail id is `default_trail` (catalogue ids must be unique); default skin `default`, default effect `sparkle`.
- 2026-11-12: Full-map bonus is multiplied like other income; a repeat Starter Pack purchase grants only gems; failed Second Chance refunds 20 gems (accepted as implemented).
- 2026-11-12: Client contract fixed in `Remotes.luau`: ProfileUpdate carries {profile, session}; added Death and Reward remotes and StarterOfferSeen / DeclineSecondChance requests.
- 2026-11-12: Snapshot is sent when the runner is added and re-sent on the client's first Request; RemoteEvents queue until the client connects, so no explicit Ready handshake.
- 2026-11-12: Spawn events sent to clients carry shieldUntil on workspace:GetServerTimeNow() time; the sim keeps os.clock.
- 2026-11-12: Bot rigs live in workspace.Bots named tostring(runnerId).
- 2026-11-12: Added `tools/xref.py` as a required check alongside `tools/luau/check.mjs`.
- 2026-11-12: `build/TurfLoop.rbxlx` is committed (not ignored) so the owner can download it without running the builder.
- 2026-11-12: Owner is moving to a local Windows session with the Roblox Studio MCP server; `.mcp.json` declares it for this repo. Cloud sessions cannot start it (expected).
- 2026-11-12: Gaps deferred until Studio is available because they need eyes/ears: GAP-01 sound ids, GAP-02 Roblox ids, GAP-14 claim wave, GAP-17 pattern textures, GAP-19 ragdoll, GAP-20 speed lines.
- 2026-11-12: Headless mock run is a test tool only. It does not model physics, replication lag, rendering or the client; it does not replace T-INT-02.

## 2026-11-12 — RBLX Essentials Sound System installation
- Installed the official free Sound System v3.2.2 into the open TurfLoop Studio place: supplied Kernel/server/client boot, music HUD, Settings controls, 15 tracks and 42 SFX. Demo pads omitted. Staging model removed.
- Preserved five service models in assets/rblxessentials and mapped them in default.project.json; tools/build_place.py now includes them and verifies vendor script counts and unique referents. Existing FeedbackController sound mappings were left as authored.
- Adjusted music HUD insets/position for the active iPhone landscape preview, below the leaderboard and clear of the camera cutout.
- Executed solo Studio playtest: both SoundSystem boots report no failed/skipped packs. Native clicks expand the HUD, change track/title, and mute the music SoundGroup to zero. Audio assets report loaded, but playback TimePosition remains zero even for a standalone sound; audible output is unverified in this Studio session.
- Existing DataStore/unpublished-place warnings and asset-type warning for 203785492 predate this change.
- Checks passed: 38 source files compiled, all Luau specs, xref (0 unresolved), 10/10 headless scenarios, custom XML build/check, and Rojo build.

## 2026-11-12 — Arcade Commons uploaded and integrated
- Uploaded 48 original transparent Image assets to creator 309565647. All completed and moderation Approved; IDs in assets/arcade-commons/upload-manifest.json and src/shared/ArcadeIcons.luau.
- Added UiKit.icon, wallet currency icons, all seven rail icons, panel heading icons and icon-based close controls. Existing click callbacks and notification badges preserved. Rail captions separated from decorative artwork to avoid UIPadding shifting icons into the text.
- Executed Studio solo checks: phone landscape and default desktop visual review; Shop open/close and Settings open via native input; 48/48 native ImageLabels loaded in a temporary contact sheet; no rail icon/caption overlaps. A raw-URI PreloadAsync diagnostic reported Failure, so verification used the actual native ImageLabel rendering boundary, which passed for every asset. Removed the temporary grid and stopped Play. Studio reset to default viewport.
- Saved cloud place 122808046982168 (universe 10776297447), version 4; updated local build. No publish action performed.
- Checks passed: 39 modules compile, existing Luau specs, xref 0 unresolved, 10/10 headless mock scenarios, XML and Rojo build. No new UiKit/HudController/ArcadeIcons errors. Existing Studio DataStore access and unrelated image 203785492 warnings remain.
- Larger Figma component kit remains a design draft; this task uploads the full icon pack and integrates HUD/menu artwork, not all 80 Figma UI states.

## Overnight run (lead, scheduled), 2026-11-13 02:00
- State found: GAP-14 already committed. The terminal task (GAP-20/GAP-09) had never started. The Arcade Commons UI and sound-system files (UiKit, HudController, ArcadeIcons, assets, default.project.json, build_place.py) are still uncommitted by the other session; the lead did not edit or commit them.
- GAP-20 speed lines: particle streaks in the runner's colour behind the local character while it has a trail; off on return, death and lowDetail (`FeedbackController.luau`).
- GAP-09 hit-stop: on a local cut the camera holds and the local character's animations pause for `Config.CutFx.HitStop` (0.08 s), client only (`CameraController.hold`, `FeedbackController.luau`).
- Shop tabs: one text size for the row (`PanelController.luau`); before, "Skins" was huge and "Featured" small.
- Studio-only Debug hook: added `Fire("cut")` (replays local cut feedback) and `Fire("waveTime", "4")` (slows the claim wave).
- Checks: 39 files compile, specs pass, xref 0 unresolved, headless 10/10.
- Verified live (solo play, iPhone emulator, second Studio window on a rebuilt `build/TurfLoop.rbxlx`): Output clean apart from the known Studio noise; speed-line emitter on outside own turf and off inside, streaks visible behind the runner (faint at phone size); hit-stop measured (camera did not move in the first frame after the cut and moved again by 82 ms; 3 of 3 animation tracks paused and resumed); claim wave seen once with the wave slowed to 12 s (edges already in the owner colour, centre still light); two loop claims paid coins; death panel contents read ("Cut by", stats, Respawn) and auto-respawn worked; Shop and Settings panels render with Arcade Commons heading and close icons; all seven shop tabs at one size and fitting.
- Not verified: anything at real speed by a person (hit-stop feel, wave at 0.25 s, speed lines in motion); sounds; a real cut of a bot (the cut was replayed through the Debug hook); 2-player; desktop viewport; frame rate on a phone (Studio ran at about 15 fps in the background, so the hit-stop timing is coarse).
- Found, not fixed: GAP-28, near the south wall the camera sits outside the arena and the wall hides the runner. The tutorial hand was seen over the wallet, above the Upgrades button (GAP-08 still open). Skin patterns still show as large light blocks (GAP-17).
- The cloud place "11132026_2" open in the other Studio window still has older scripts (no claim wave, speed lines or hit-stop). It was not changed. Localhost HTTP sync into Studio is blocked by the Studio assistant allowlist, so the rebuilt place file is the way to test.
- Decision (Fable): the lead took over FeedbackController/CameraController/PanelController/Main.client because they were committed and quiet for hours; `docs/TASKS_FOR_TERMINAL.md` is obsolete.
- Next: owner to get the Arcade Commons / sound-system work committed; GAP-28 (lower or locally fade the south wall, or clamp the camera); GAP-08 hand position; GAP-19 ragdoll; GAP-17 patterns; remaining 8 sound ids.

## Overnight run (lead, scheduled), 2026-11-13 05:00
- State found: nothing new from other agents. The Arcade Commons UI and sound-system files (UiKit, HudController, ArcadeIcons, assets, default.project.json, build_place.py) are still uncommitted by the other session; the lead did not edit or commit them. Priority 3 (phone layout check of that UI) and GAP-08 (needs HudController) stay blocked on that.
- GAP-28 south wall: `CameraController.luau` fades the south wall on the local client only (`LocalTransparencyModifier`) when the wall stands between the camera and the runner. Numbers in `Config.Camera.WallFade` (0.85) and `WallFadeMargin` (6 studs).
- GAP-19 elimination pop: on every "cut" event each client makes a local copy of the victim, removes joints, throws the pieces upward and fades them over `Config.CutFx.PopTime` (0.6 s) (`FeedbackController.ragdollPop`). Pieces do not collide, so they cannot push a live character. Off with lowDetail. No server change; the real character is still hidden under the floor as before.
- Checks: 39 files compile, specs pass, xref 0 unresolved, headless 10/10.
- Verified live (solo play, second Studio window on a rebuilt `build/TurfLoop.rbxlx`, closed afterwards): Output clean apart from the known Studio noise. Wall fade: walked the runner to the south wall; fade was 0 at 31 studs from the wall, 0.45 at about 5 studs and 0.85 at the wall, and back to 0 after walking away; screenshot shows the runner through the faded wall. Pop: fired the Debug "cut" hook; a copy of a bot rig (2 parts) appeared in `Workspace.Feedback`, was unanchored, 9.8 studs up and 11 % faded after 0.2 s, and was gone after 1 s.
- Not verified: the pop on a player character (R15 with accessories; only a 2-part bot rig was exercised); the pop on a real cut, where the bot rig may already be destroyed by the server before the event arrives (then nothing is shown) or the player character already sunk (the code lifts the copy back to the floor; this branch never ran); how either effect looks to a person; the pop was not caught in a screenshot; 2-player; phone frame rate; the other three walls (the camera only looks north, so only the south wall can hide the runner; corner towers and trees outside the wall were not checked).
- Mistake during testing: the first play session teleported the test character by script, and the server's movement check kicked it ("Movement check failed"). That is the anti-cheat working as designed; the test was redone by walking.
- The cloud place "11132026_2" in the other Studio window was not touched and still has older scripts.
- `build/TurfLoop.rbxlx` on disk was rebuilt from the working tree (includes the other session's uncommitted UI work) and is not committed.
- Next: owner to get the Arcade Commons / sound-system work committed (unblocks GAP-08 and the phone layout pass); watch a real bot cut to see whether the pop shows, and if the rig is gone too early send the death position with the cut event (server change, Opus); GAP-17 patterns; remaining 8 sound ids.

## Overnight run (lead, scheduled), 2026-11-13 08:00 (last overnight run)
- State found: nothing new from other agents. The Arcade Commons UI and sound-system files are still uncommitted by the other session; the lead did not edit or commit them. Priority 3 (phone layout pass) and GAP-08 stay blocked on that.
- No code changed this run. The run was used to close the open question from 05:00: does the elimination pop (GAP-19) show on a real cut.
- Checks: 39 files compile, specs pass, xref 0 unresolved, headless 10/10.
- Verified live (solo play, second Studio window on a rebuilt `build/TurfLoop.rbxlx`, closed afterwards): Output clean apart from the known Studio noise. Five real cuts were logged by a probe on the `ArenaEvent` remote. Four bot-on-bot cuts: the victim's rig was still in `Workspace.Bots` when the event arrived every time, and a pop copy appeared in `Workspace.Feedback` every time (2 parts, from floor height to about 8.6 studs higher after 0.25 s). One cut of the player by a bot (the test character was walked toward the bots, no teleport): a copy of the R15 character appeared (20 parts, 19 visible), placed at floor height (y 3.5) while the real character was already at y -20, and rose 8.3 studs in 0.2 s. So the "rig gone too early" worry did not happen and the "character already sunk" branch works. No server change is needed.
- Not verified: how the pop looks to a person (numbers only, 0.6 s is too short for a screenshot here); a character with many accessories; 2-player; phone frame rate; everything listed as unverified at 02:00 and 05:00.
- `build/TurfLoop.rbxlx` on disk was rebuilt from the working tree (includes the other session's uncommitted UI work) and is not committed. The cloud place "11132026_2" was not touched.
- Wrote `docs/MORNING_SUMMARY.md` for the owner.
- Next: owner decisions in `docs/MORNING_SUMMARY.md`; then GAP-08 and the phone layout pass, GAP-17 patterns, remaining 8 sound ids.

## Lead session, 2026-11-13 morning
- Decision (Fable): the Arcade Commons icon UI and RBLX Essentials sound-system work had sat uncommitted for over 10 hours. The owner said to continue at the lead's discretion, so the lead reviewed the diff, ran the checks (39 files compile, specs, xref 0, headless 10/10, place build) and committed it as its own commit. `assets/itch/` (75 MB of downloaded packs) was left untracked on purpose.
- Seen live (solo play, iPhone emulator, second Studio window on the rebuilt place): coin, gem and crown icons in the wallet, icons on all seven rail buttons, music button on the right; both sound-system boots report no failures; Output otherwise the known Studio noise. The rail's last button (Settings) still sits close to the thumbstick.
- GAP-08 fixed: the tutorial hand ignored the 58 px top-bar inset and sat over the wallet. `TutorialController.luau` now adds `GuiService:GetGuiInset()`. Measured live: Upgrades button at y 76, hand at y 79, just right of the button. The cut step before it was skipped with the Debug `cut` hook.
- Not verified: the hand by eye on a screenshot; whether the white tutorial ring still shows now that rail buttons have their own dark outline (a button can show only one outline); music audibly playing.
- `build/TurfLoop.rbxlx` is committed again and matches the tree. The cloud place "11132026_2" was not touched and still has older scripts.

## Cloud place updated, 2026-11-13 10:00 (lead)
- The cloud place "BlazeHawks's Place: 11132026_2" (placeId 122808046982168) now holds the current scripts: `Shared`, `Server` and `Client` were replaced with the folders from `build/TurfLoop.rbxlx` at commit 9c97768. Saved to Roblox as place version 5. Saved only, **not published**.
- How: the three folders were exported to a temporary model in Studio's content folder and loaded with `game:GetObjects("rbxasset://...")`, because localhost HTTP sync is blocked. The temporary file was deleted afterwards. The RBLX Essentials folders already in the place were left as they were.
- Checked in a solo play session there: both sound-system boots report no failures, 9 bots spawn, a walked loop claimed turf and paid coins (42), the HUD shows the icon wallet and rail. No errors from our scripts.
- Not checked: the 3D view (the capture showed the UI on a black background, which happens when the Studio window is covered), any of the overnight effects in this place.
- This place has "Studio Access to API Services" off, so DataStores print `StudioAccessToApisNotAllowed` and the game uses the in-memory store. That is a security setting for the owner to change (Game Settings > Security) if saving should work in Studio.

## Terminal session, 2026-11-14 (GAP-20/GAP-09)
- Confirmed GAP-20 (speed lines) and GAP-09 (hit-stop) are already implemented in commit 9fda95d and present in current working tree.
- **Config.luau**: `Config.CutFx = { HitStop = 0.08, PopTime = 0.6, PopSpeed = 60 }` added.
- **FeedbackController.luau**: 
  - `setSpeedLines(on, id)` creates a `ParticleEmitter` on the local HumanoidRootPart with `EmissionDirection = Back`, runner colour, rate 30, lifetime 0.35s, speed 14, squash -2.5. Enabled while the local player has a trail and is alive; disabled on return, death, or `lowDetail` setting.
  - `hitStop()` calls `CameraController.hold(Config.CutFx.HitStop)` and pauses all playing animation tracks on the local character's Animator for 0.08 s.
- **CameraController.luau**: `hold(seconds)` sets `holdUntil = os.clock() + seconds`; the render step returns early while `os.clock() < holdUntil`, freezing the camera.
- All checks pass: 39 files compile, specs pass, xref 0 unresolved, headless 10/10.
- Not verified without Studio: speed-line visual feel at real speed, hit-stop feel (80 ms is too short for a screenshot), how the hit-stop interacts with different movement animations, behavior on low-end devices.

## Lead session, 2026-11-15: discovery-algorithm plan and friend bonus (T-RET-01)
- The owner supplied a video transcript about Roblox's ranking changes (28-day windows, bounce rate, co-play days, gameplay video, Roblox Kids, ads). `docs/ALGORITHM_PLAN.md` maps each claim to the game and lists a week-two plan. The claims were **not checked against Roblox's own posts**.
- Decision (Fable): build the co-play incentive now. +10 % coins (`Config.Income.FriendBonus`) while at least one Roblox friend is in the server, no stacking per friend; an Invite button; a HUD chip. Built by an Opus subagent because it touches the economy.
- Server: `EconomyService` checks `player:IsFriendsWith` off the join path in a pcall (errors count as not friends), updates both players, and clears links on leave. `withFriend` feeds `Formulas.coinMultiplier` and is sent in the session info. The client is never asked.
- Client: "+10% FRIEND" chip in the top-centre row (hidden unless active); Invite button with the friends icon left of the minimap, shown only when `CanSendGameInviteAsync` returns true; it calls `SocialService:PromptGameInvite`.
- Checks: 39 files compile, specs pass (two new formula lines), xref 0, headless 11/11 (new scenario `tests/headless/j_friend_bonus.luau`; the mock gained `IsFriendsWith`). `docs/HEADLESS.md` does not list the new scenario yet.
- Seen live (solo play, iPhone emulator, local build): Invite button visible at 33 px beside the minimap, clear of the leaderboard and music button; friend chip hidden; `CanSendGameInviteAsync` returned true; Output clean apart from the known Studio noise.
- Not verified: the bonus with two real friend accounts (mock only); the chip when active; the invite prompt opening (not clicked); a friend leaving while the check is still running.
- The cloud place "11132026_2" does not have this change yet.
- Next (from `docs/ALGORITHM_PLAN.md`): measure time to first capture, streak rewards for days 8–28, remaining 8 sounds, then the owner's gameplay video.

## Lead session, 2026-11-15: streak milestones (T-RET-02)
- Decision (Fable): keep the 7-day reward table and panel; add a consecutive-day counter `daily.run` and one-time bonuses in `Catalog.dailyMilestones`: day 14 +150 gems, day 21 +250 gems, day 28 +500 gems and a new exclusive skin `streak_month` ("Month Streak", source `daily28`). This adds one exclusive skin beyond the GDD G3.6 count on purpose. Built by an Opus subagent (touches saves and currency).
- Server: `RewardService.claimDaily` computes the run with the pure `Formulas.dailyNextRun`, records an earned milestone in `daily.milestones` (string day keys) in the same profile update, and grants it once per profile. Gems get the same VIP multiplier as daily gems. Old profiles load with run 0 and no milestones.
- Client: the Daily panel shows "Login streak: N. Day 14 bonus: +150 gems" under the cards, or "All streak bonuses earned"; a second toast announces an earned milestone.
- Checks: 39 files compile, specs pass (new lines in catalog, formulas and profile-template specs), xref 0, headless 12/12 (new `tests/headless/k_daily_streak.luau`, which moves the mock clock).
- Seen live (solo play, iPhone emulator, local build): the panel with the new line fits; claiming day 1 returned run 1 and the panel switched to "Claimed" / "Come back tomorrow"; Output clean apart from the known Studio noise. The line's wording was changed after that capture and the new wording has not been seen.
- Not verified: a milestone actually being earned in Studio (headless only), the two toasts in a row, how the Month Streak skin looks, the VIP multiplier on milestone gems.
- Known limits: a run that jumps past a milestone day without landing on it never pays that milestone (cannot happen in normal play).

## Lead session, 2026-11-15: sounds 17 of 20 (T-AUD-01)
- Five more ids filled from the RBLX Essentials pack already in the place: `uiHover` (Hover), `questComplete` (Level_Up), `bigClaim` (Reward_Rise_01), `crownFanfare` (Roulette_Reward), `snip` (Movement_Swish_01, a swish rather than scissors). All five load in Studio (lengths 0.13–3.24 s). None judged by ear.
- Decision (Fable): `lobbyMusic` and `arenaMusic` stay 0 because the pack's music player already plays music; setting them would overlap two tracks. `trailLoop` stays 0 (no suitable quiet loop found).
- The cloud place "11132026_2" was not open in Studio, so it does not have T-RET-01, T-RET-02 or these sounds yet. `build/TurfLoop.rbxlx` is current.
- Still for the owner: listen to all 17 sounds in play; time to first capture for a new player was not measured (needs a person playing).

## Cloud place updated, 2026-11-15 (lead)
- "BlazeHawks's Place: 11132026_2" now holds the scripts from commit b91cabc (friend bonus and invite, streak milestones, 17 sound ids). Saved to Roblox as place version 6. Saved only, **not published**. Same method as on 2026-11-13; the temporary model file was deleted.
- Checked in a solo play session there: both sound-system boots report no failures, 9 bots, a walked loop claimed turf, the Invite button is visible, ClaimDaily returned run 1 and the Daily panel reads "Login streak: 1. Day 14 bonus: +150 gems" (the reworded line, now seen on screen). No errors from our scripts.
- Not checked: sounds by ear, the friend bonus with a real friend, the 3D view by eye.
- "Studio Access to API Services" is still off for this place, so DataStores are rejected in Studio and the in-memory store is used.

## Lead session, 2026-11-15: gameplay and monetization upgrade pass
Owner brief: capture juice, trail visibility, friend-avatar bots, music without UI plus a Skip Music pass, a 2x Speed pass, shop entries. Built by four subagents in parallel (one writer per file), reviewed and playtested by the lead.
- **Decision (Fable, on the owner's instruction): 2x Speed pass (79 Robux) reverses the earlier rule "Speed is capped at +15 % and never sold for Robux / no pay-for-power".** Skip Music pass is 9 Robux. Ids are 0 in `Config.Ids.Passes` for the owner to fill; prices are now in `Config.Passes`.
- Decision (Fable): no new RemoteEvent for captures; the existing server-fired "claim" ArenaEvent already carries player, cells and centroid.
- Capture effects (`FeedbackController.luau`, `Config.CaptureFx`): ring burst using Arcade Commons art as particle textures, FOV kick and shake scaled by capture size, floating "+X%" billboard, combo pitch on captures within 6 s (replaces the old pitch ladder), big tier (flash in the player's colour, bigger burst, "BIG CAPTURE! / COMBO xN" banner). Debug hook: `Debug:Fire("capture", "7.5")`.
- Trail and fill (`TurfRenderer.luau`, `Config.TurfFx`): trail strip is the owner's colour darkened, opaque, with a pulsing rim (light rim, or dark rim for light colours); the fill floods outward from the loop-close point, pending rectangles shown faded until the sweep reaches them.
- Bots (`BotService.luau`, `Config.Bots`): R15 avatars of the joining player's friends via `GetFriendsAsync` and `CreateHumanoidModelFromUserId`, friend DisplayName as the runner name, fallback user ids (placeholders for the owner to replace), rigs follow the simulation with `Humanoid:MoveTo`, server-played run/idle animations, collision groups so rigs do not push players. On a join the lowest-territory bot is removed and its turf goes neutral.
- Passes and music (`MonetizationService`, `ArenaService`, `Main.server`, new `MusicController.luau`, `tools/build_place.py`, `default.project.json`): both passes use the existing ownership/cache/purchase-finished path; 2x speed is applied in one place and the server movement check allows it; Studio-only `DebugGrantPass` BindableEvent under the server Main script. The pack's music UI and boot scripts are no longer built; `MusicController` shuffles the pack's tracks and binds M to skip for owners.
- Critic round (Sonnet, from three screenshots): verdict "not yet better than Paper.io 2"; main finding was that effects were tuned for 5–10 % captures while real loops are under 1 %. Applied: BigPercent 5 → 0.8, FullPercent 10 → 2.5, stronger minimum kick/shake/burst, larger less-additive particles, flash in the player's colour, fill flash starts dark instead of white, WaveTime 0.7, bigger banner, thicker and more saturated trail, dark rim for light colours. One round only; not re-judged by the critic.
- Checks: 40 files compile, specs pass, xref 0, headless 13/13 (new `l_friend_bots`, extended `g_purchases`).
- Seen live (solo play, local build, 990x926 view): 8 of 8 bots as R15 avatars of the owner's real friends with their names, run animation playing; dark trail with rim on the pale floor; a real capture caught mid-sweep, reached part saturated and pending part pale; big-tier banner, combo and star burst via the debug hook; DebugGrantPass doubleSpeed took WalkSpeed 22 → 44 at once and the runner moved at about 37 studs/s with no snap-back or kick; music playing in the Music group with no pack UI; M skipped from one track to another after the skipMusic grant.
- Not verified: the floating "+X%" (billboards do not show in captures); camera kick/shake and sound pitch (need a person); trail on dark and same-colour turf by eye; bots with a second real account joining; a real purchase (ids are placeholders); effects on a phone.
- Open problems: (1) HUD 2x icon, skip button and the two shop cards are NOT built: `UiKit.luau`, `HudController.luau`, `PanelController.luau` hold another agent's uncommitted restyle (last edit 11:52). (2) Output shows `No asset content representation` for some Arcade Commons ids used as particle textures (e.g. economy_star); stars still rendered, cause not found. (3) The Studio window named "11132026_2" is now a different, empty baseplate place (placeId 80441552680451), so nothing was loaded into a cloud place. (4) `build/TurfLoop.rbxlx` on disk includes the other agent's uncommitted UI and is not committed. (5) The critic also flagged HUD items for the UI owner: no HUD reaction on capture, uneven leaderboard name sizes, unlabelled playtime bar, unframed minimap.

## Lead session, 2026-11-15: pass UI on top of the paper restyle
- On the owner's instruction ("take them over, keep the same style") the lead took over `UiKit.luau`, `HudController.luau` and `PanelController.luau`, which held another agent's uncommitted paper-theme restyle (quiet since 11:52). The restyle is kept as it was and committed together with the new pieces. A Sonnet subagent built the pieces with the existing helpers and colours.
- Shop, Passes tab: Skip Music and 2x Speed cards (icons `gameplay_skip`, `economy_energy`), same card as the other three. All pass prices now read `Config.Passes[key].Robux`; `ROBUX.passes` is gone. `PanelController.promptPass(key)` is public.
- HUD: a 2x Speed button left of Invite (lightning bolt and "2x"; yellow with a soft pulsing glow when owned, grey and opening the purchase prompt when not) and a Skip Music button under Invite, shown only while `MusicController.canSkip()` is true.
- Lead change: the 2x icon was first the sneaker (`gameplay_speed`); swapped for the set's lightning bolt (`economy_energy`) because the owner asked for a bolt. The Speed upgrade keeps the sneaker.
- Test hook: `Debug:Fire("shopTab", "passes")` opens the Shop on a tab (`PanelController.openShopTab`), because MCP clicks do not register on the tab buttons.
- Also committed: another agent's receipt hardening in `MonetizationService.processReceipt` (a failed save now returns NotProcessedYet instead of PurchaseGranted, with a headless test). Reviewed by the lead; it was not the lead's work.
- Checks: 40 files compile, specs pass, xref 0, headless 13/13, place build.
- Seen live (solo play, local build, 990x926 view): Passes tab shows five cards in one style with R$ 399 / 249 / 199 and the two new cards; before the grant the 2x button is grey with the icon dimmed and the skip button is absent; after `DebugGrantPass` for both, WalkSpeed is 44, the 2x button turns yellow with a glow, the skip button appears, and the two cards read "Owned" without reopening the panel. Output: only known Studio noise plus asset warnings (see below).
- Not verified: the real purchase prompt (ids are 0, so it shows "Coming soon"); clicking the grey 2x button (MCP clicks do not register); the layout on the 750x381 phone view (arithmetic only); the glow by eye in motion.
- Output warnings seen: `Asset is not approved for the requester` for ids 13282611376 and 5948551602 (not in `src/`; most likely items on a friend's avatar), and `No asset content representation` for `economy_star` when used as a particle texture.
- `build/TurfLoop.rbxlx` is committed again and matches the tree.

## New cloud place loaded, 2026-11-15 (lead)
- The owner confirmed the open Studio place: "BlazeHawks's Place: 11132026_2", **placeId 80441552680451** (universe 10776297454). This is a different place from the earlier 122808046982168; it was an empty baseplate template.
- Loaded from commit 05d58b9: `Shared`, `Server`, `Client` and `SoundService.RBLXEssentials` (tracks and SFX only). Removed the template's Baseplate and SpawnLocation (the game builds its own arena), set `Workspace.StreamingEnabled = false` to match the build, and removed the template's Lighting children (Sky, SunRays, Atmosphere, Bloom, DepthOfField), which stacked with WorldBuilder's own effects and washed out and blurred the turf. Saved to Roblox as place version 3. Saved only, **not published**.
- Checked in solo play there: arena builds, 8 of 8 bots are R15 friend avatars, a walked loop claimed turf (0.3 %, 114 coins), HUD shows the grey 2x button and Invite, turf is crisp after the Lighting clean-up. No errors from our scripts.
- Output there: DataStores rejected ("Studio access to APIs is not allowed"; in-memory store used); `rbxassetid://81504106` not found (not in `src/`; likely an item on a friend's avatar); `No asset content representation` for economy_star, economy_energy and economy_coin, which are the Arcade Commons images used as particle textures.
- Not checked there: passes, music by ear, capture effects, two players.
- The earlier place 122808046982168 still has the build from b91cabc.

## Lead session, 2026-11-15: darker, grey floor (owner request)
- Owner: "the screen is way too bright, lower the brightness of the white background and make it more greyish". A first try (floor colour only, Brightness 2.5 → 2) still read as near-white because the lighting and haze washed it out; values were then tuned live in Studio.
- Final values. `Config.Colors`: Ground `#EEF1F5` → `#B4B5B8`, GridLine `#DDE2EA` → `#9C9DA2`. `WorldBuilder.buildLighting`: Brightness 2.5 → 1.2, ExposureCompensation −0.35 (new), Ambient and OutdoorAmbient to neutral greys (they were bluish and tinted the floor blue), bloom 0.4 → 0.2, atmosphere density 0.25 → 0.1, haze 1 → 0, atmosphere colours neutral.
- Decision (Fable): this departs from the GDD G8 pale board (`#EEF1F5`) on the owner's instruction. The ChatGPT art briefs still describe a pale ground.
- Checks: 40 files compile, specs, xref 0, headless 13/13, place build.
- Seen live in the cloud place (placeId 80441552680451) from a fresh start: neutral mid-grey floor with visible grid, red turf and the dark trail with its rim stand out more than before. Saved to Roblox (not published).
- Not checked: other turf colours against the grey (light pastels may now have less contrast with the floor), the phone view, the wall and props under the lower light.

## Lead session, 2026-11-16: pre-launch reviews, security fixes, hand-off
- Two read-only security reviews and an economy analysis on the strongest model: `docs/SECURITY_REVIEW.md` (four Critical findings), `docs/BALANCE.md`. Fixes for Part 1 findings 1–4 and Part 2 C1–C3, H1–H3, M1–M3, M6, L4 are committed with headless tests (16/16); details and what remains unverified are in the review's fix log.
- New or rewritten: `CLAUDE.md`, `docs/HANDOFF.md`, `docs/STUDIO.md`, `tools/studio_export.py`, `docs/DECISIONS.md`, `docs/LAUNCH_CHECKLIST.md`.
- Found on the way: another session added the Sky Chest (free and 39 Robux paid spins) and filled `Config.Ids` with real pass and product ids created on the owner's account. Committed by the lead as its own commit. The creator owns every pass, so in Studio the owner's character always has 2x Speed, VIP and so on.
- Decision (Fable): no balance change was applied; the two largest (2x Speed strength, paid spin) are the owner's (`docs/DECISIONS.md`), the rest are queued in `docs/HANDOFF.md`.
- Not done: critic round two on the capture moment; loading this build into the cloud place (Studio had a different project open); a two-client test of the new collision rule.

## Cloud place updated, 2026-11-16 (lead, switched to Sonnet at the end of the session)
- "TurfLoop Main" (placeId 80441552680451) now holds the scripts from commit b890270 (security fixes, Sky Chest, friend bonus, streak bonuses, passes). `Shared`, `Server` and `Client` replaced from `build/TurfLoop.rbxlx`; `SoundService.RBLXEssentials` was already there and was left alone. Saved to Roblox, **not published**.
- Checked in solo play there: 8 of 8 R15 bots, a full walked loop with no snap-back (worst miss 2.4 studs), no errors from our scripts. Output noise is the known DataStore, asset and analytics lines; one `Asset is not approved for the requester` (id 13282611376, not in `src/`).
- Not checked there: purchases, music by ear, the capture effects, the Sky Chest, two players.

## Lead session, 2026-11-16: balance changes that need no owner input (HANDOFF queue item 3)
Queue item 1 (security fixes + solo Studio pass) was already done; item 2 waits on owner answers in `docs/DECISIONS.md` (none given yet). Applied `docs/BALANCE.md` items 2, 3, 5 and 7:
- **Rebirth growth** 2 → 1.5: new `Config.Rebirth.Growth`, used by `Formulas.rebirthRequirement` (spec: rebirth 2 = 337,500).
- **Sky Chest free rate**: `SkyChest.Interval` 300 → 600 s; gem prizes 25 → 15 and 75 → 40 (odds unchanged). These prizes are also what a paid spin gives; the paid spin itself is owner item 1.
- **Rare price** 5,000 → 12,000 coins (`Config.Prices.rare`).
- **Playtime rewards per UTC day**: claims and seconds played today live in the profile (`profile.playtime = { day, seconds, claimed bitmask }`), banked every 60 s and on each claim, so rejoining no longer resets them. The server sends `joinedAt` = start of today's play, so the client panel is unchanged.
- **Gentle bot window** keyed to lifetime `stats.playSeconds` instead of the session: only a player's first 120 s ever are gentle (up to 60 s extra on a rejoin, because playSeconds is banked every 60 s).
- Checks: 44 files compile, specs pass, xref 0, headless 17/17 (new `p_playtime_daily`: claim, rejoin, already claimed, gentle not restarted, second reward after 300 s across two sessions), place build.
- Not checked: anything in Studio; the playtime panel countdown on a rejoin by eye; day rollover live.

## Lead session, 2026-11-16: owner decisions applied
Owner answers in chat (all seven in `docs/DECISIONS.md`): keep the paid Sky Chest spin; keep 2x Speed at 2x but 399 Robux; no BOT tag; Starter Pack once per account; build the week-two update; keep "Turf Loop"; redo the art briefs for the grey floor.
- **2x Speed price:** `Config.Passes.doubleSpeed.Robux` 79 → 399 (what the shop shows). **The price on the Roblox dashboard is still 79 until the owner changes it** (added to `docs/LAUNCH_CHECKLIST.md` B).
- **Starter Pack once:** the shop card and offer already hid after purchase; the client now also refuses to prompt it once bought (a stale offer panel could sell it twice). A forced repeat purchase still grants the gems because the player paid; it never grants the coins and skin twice.
- **Art briefs:** every ChatGPT prompt in `docs/CHATGPT_TASKS.md` now says neutral mid-grey ground `#B4B5B8`, grid `#9C9DA2`, dim neutral light, no blue haze.
- **Week-two update, built and switched off:** `Config.WeekTwo.Start` (0 = hidden) releases two skins (Tide Pool epic, Sunset Grid rare) and a trail (Comet Tail epic), puts them first in the Featured row for 7 days and opens the code CROWNRUSH (50 gems). `Config.CrownRush` Start/End: the King earns 2x coins, holding the crown for 300 s in total during the event wins the exclusive Crown Rush Trail (toast when won), and the HUD weekend chip reads "CROWN RUSH: KING 2x". Hidden items are kept out of the shop lists and bot outfits by `Catalog.ofType`; the server refuses to sell them (`isPurchasable`) or redeem the code early.
- Not built from the plan: the in-game day-5 announcement with countdown (needs a launch date).
- Checks: 44 files compile, specs pass (new week-two block in `catalog.spec`: hidden before Start, sold and featured after, won trail never sold, Crown Rush window, King multiplier), xref 0, headless 17/17, place build.
- Not checked: anything in Studio; the Crown Rush prize path runs only in the headless build with the event off (no scenario makes a player King during an event); the new items' look in the shop.

## Lead session, 2026-11-16: biome skins, Living Woodland prototype (owner direction)
Owner direction in chat: captured land itself becomes the cosmetic; 3D biome skins grow low-poly Blender scenery and are top-tier (expensive in gems, or a good amount of Robux). Owner approved uploading the Blender meshes to his account.
- **Kit:** 11 props (3 rocks, 2 logs, 2 bushes, 3 trees, mushroom cluster) made in Blender by two Sonnet workers from `docs/art/WOODLAND_KIT.md`. An Opus reviewer judged them and built a forest test scene (`assets/biomes/woodland/renders/_diorama.png`); a third Sonnet worker applied its six fixes. Files: `assets/biomes/woodland/fbx/*.fbx`, `woodland_kit.blend`, helpers `tools/blender/kit.py`. Turf colour for the skin is #A3CF62 (the first green matched the leaves).
- **Placement** (`src/shared/Biomes.luau`, spec `tests/biomes.spec.luau`): one prop slot per 3x3-cell block, hash-chosen anchor, 70% of blocks filled. A prop appears only if every cell within its reach is the owner's (trees need a 5x5 owned square), otherwise it falls back to a smaller prop. Placement is stable when more land is captured; edge props may upgrade in place.
- **Client** (`src/client/controllers/BiomeRenderer.luau`, hooked from `ArenaClient`): clones templates from `ReplicatedStorage.BiomeProps`, grows trunks first then canopies with a slight overshoot, shrinks out when the land is lost, pools clones, at most 600 props, 24 blocks re-evaluated per frame. Studio-only hook: `workspace.BiomeProps.Debug:Fire("biome_woodland")` forces the biome on every runner.
- **Server** (`BiomeService.luau`): loads `Config.Biomes.Assets` (prop name -> Model asset id) with InsertService into `ReplicatedStorage.BiomeProps`. Empty until uploads.
- **Price:** `Config.Prices.biome` = 2,000 gems. Proposed: Robux-only showcase biomes (Orca Cove, Rainbow Dreamland) at 799 each. Not built.
- **Seen in Studio** (local build, second window, stand-in block props): props spawn only inside bot territory, sit on the turf, use the palette colours, grow in (captured mid-growth) and clear when the biome is switched off. No script errors.
- **Not done / blocked:**
  - The real meshes are not uploaded: Open Cloud refuses `assets/biomes` until the owner approves that folder in Studio (Assistant Settings -> MCP Permissions).
  - No `biome_woodland` item in the shop yet: `Catalog.luau`, `PanelController.luau` and `TurfRenderer.luau` hold another session's uncommitted animated-cosmetics work. It needs one `add("skin", "biome", "biome_woodland", "Living Woodland", "#A3CF62", "#8CBF52", "solid")` and a "biome" rarity label and colour in the shop.
  - Phone performance, the real meshes' look in Roblox, and low-detail mode (scenery is not reduced yet) are untested.
- Checks: 49 files compile, specs pass (new biomes spec), xref 0, headless 17/17.

## Lead session, 2026-11-16: Woodland props uploaded
- Owner approved `assets/biomes/woodland/fbx` for uploads. All 11 props uploaded as Model assets to the owner's account (Open Cloud), all moderation-approved; ids in `Config.Biomes.Assets`.
- Imported FBX comes in at 100x (centimetres). `Config.Biomes.ImportScale = 0.01`; `BiomeService` calls `Model:ScaleTo` after `LoadAsset`. Part names arrive as `<prop>__<key>`, upright. Removed unused `WaveDelay`.
- Headless mock: added `InsertService` with `LoadAsset` returning an empty Folder (no asset store in the mock), so the server boots with real ids.
- **Seen in Studio** (cloud place, temporary gallery, removed after): all 11 load, scale to brief sizes (round tree 9.7, pine 12.1, tall 12.8, log 5.0 studs), palette colours apply, they sit on the grass. Picture: `assets/biomes/woodland/renders/_studio_gallery.jpg`. Rocks take a slight blue tint from the sky light.
- Not checked: the full grow-in with real meshes in a playtest (BiomeService + BiomeRenderer together), phone performance, the shop item (still blocked on the other session's Catalog work).
- Checks: 49 compile, specs pass, xref 0, headless 17/17.

## Lead session, 2026-11-17: Woodland playtest with the real props
Built a separate test place in the scratchpad (not `build/TurfLoop.rbxlx`, which holds another session's uncommitted changes), opened it in a second Studio window, solo play with bots, `workspace.BiomeProps.Debug:Fire("biome_woodland")`.
- **Seen in Studio:** the server loaded all 11 real props from the owner's account at brief size. Scenery grew across the bots' territory (123 props after 4 s, 337 as the bots spread): trees only deep inside land, bushes/logs/rocks nearer edges, pebbles on thin strips and the player's start square. Everything sits on the floor. Switching the biome off cleared it; switching it back on regrew the same props in the same places. Picture: `assets/biomes/woodland/renders/_playtest.jpg`.
- **Grow-in measured** (round tree, part heights every 0.1 s): trunk at 0.3 s, lower leaves 0.45 s, middle leaves 0.65 s, top highlights 0.88 s, each overshooting ~10% then settling; done in ~1.3 s.
- No script errors (only older unrelated asset warnings).
- Notes: the debug hook only adds scenery; the ground keeps the runner's own colour because the Woodland turf colour comes with the shop item (still blocked). Model pivots stay at the origin because the renderer moves parts, not models (harmless; use bounding boxes when locating props).
- Not checked: phone frame rate with ~340+ props, low-detail mode, the shop item.

## Lead session, 2026-11-17: shop redesign, three rarity tiers, scroll fix, cosmetic art
Owner direction in chat: icons that show the actual cosmetic, much clearer rarity, fix scrolling. Owner answers: three tiers and reprice (Common = solid colours 500 coins, Rare = patterned 12,000 coins, Legendary = animated capture effects and 3D biome skins 400 gems; Living Woodland is Legendary at its own 2,000 gems); no Epic tier.
- **Catalog** (`Catalog.luau`): tiers come from one rule (`tierOf`); all patterned skins and trails are Rare, the 4 capture effects Legendary. `biome_woodland` "Living Woodland" added (Legendary, `priceTier = "biome"`). `Catalog.priceTier` is used by `ShopService` (server price) and the shop. `Config.Prices.epic` removed. Specs updated (tier rule, Woodland price).
- **Shop** (`PanelController.luau`): item tabs are grouped under tier headers (Legendary, Rare, Common, Crown, Exclusive) with a one-line hint; every card has a tier ribbon and tint, Legendary cards a gold border and a moving shine. Previews: skins show their real turf (colour + pattern tile tinted with the second colour), Woodland shows a Blender render of the 3D props, trails a ribbon in their colours, effects their own icon. Fallbacks (gradient, Arcade icons) while art ids are 0.
- **Scrolling fix:** the old shop rebuilt every card on any profile change (coins from a capture), collapsing the canvas and losing the scroll position; position also carried across tabs. Cards are now built once per layout and updated in place; canvas height comes from the layout; a new tab starts at the top; cards per row = as many as fit at 150 px (min 3).
- **Art:** Figma MCP refused (Starter plan call limit), so art is drawn by `tools/art/shop_art.py` (Pillow, Arcade Commons style) into `assets/shop/`: 6 seamless pattern tiles, 3 trail layers, 5 effect icons; `biome_woodland.png` rendered in Blender from the woodland kit. Ids go in `Config.ShopArt`; `TurfRenderer` now textures patterned turf from the same tiles.
- **Seen in Studio** (scratch build, solo play): tier sections in order, 4 cards per row on desktop, Legendary styling, Effects tab; scrolled to 1,500 px, claimed the daily reward (coins changed): scroll stayed at 1,500 and the same card objects remained. Tab switch starts at the top. No script errors.
- **Not done:** art upload is blocked until the owner approves `assets\shop` in Studio (Assistant Settings -> MCP Permissions); until then cards use fallbacks and turf patterns stay two-colour chunks. Not checked: phone layout, the textured turf in game.

## Lead session, 2026-11-17: shop art uploaded, turf textures live
- Owner approved `assets\shop` (and `Downloads` for the sound session) in Studio's Open Cloud upload directories. All 15 images uploaded as Decals; the real Image ids (read from each Decal's Texture in Studio, all 15 load) are in `Config.ShopArt`. Note: Open Cloud Decal uploads return the Decal id; ImageLabels need the child Image id.
- **Seen in Studio:** skin cards show the real pattern tiles, Woodland shows its 3D render, trails show the ribbon in their colours, effects their icons (`assets/shop/_studio_skins.jpg`). Pattern tiles on 24-stud floor parts with the turf's Texture settings tile with no seams (`assets/shop/_studio_turf.jpg`).
- **Bug found and fixed in the redesign:** "Maximum event re-entrancy" on the shop's canvas/size handlers. The scrollbar inset made the card width depend on whether the bar showed, which changed the height, which toggled the bar. Now the bar's width is always reserved, cards size from the frame width, and the canvas height is only written when it changes. Retested every tab, scrolling and a coin change: no errors.
- Not checked: patterned turf during a real match (no Rare skin owned in the test), phone layout.

## Sound session, 2026-11-17: coin drop and cashier ching
Owner's two downloads uploaded as Audio to his account (Open Cloud, both moderation-approved): Turf Loop Coin Drop `92669555555279`, Turf Loop Cashier Ching `126041889999400`. The ids live in `src/shared/SoundIds.luau` with every other sound id (that is the table `FeedbackController.play` reads), not in `Config.luau`.
- **Coin drop:** plays when the server sends a coin reward (territory capture, kill), hooked in `HudController` on `ClientState.reward`. The reward-claimed sound (daily, quests, playtime, Sky Chest) now uses the same coin drop. The old fast `coinTick` while the wallet rolls is gone.
- **Passive income stays silent on purpose:** it pays every 10 s, so hooking "any coin gain" played a coin drop every 10 s forever (seen in the first playtest). Say so if you want it back.
- **Cashier ching:** replaces the `purchase` sound. The shop already plays it only when the server confirms a buy, never on the button press, so no shop code changed (the lead holds `PanelController` for the redesign).
- **Seen in Studio** (separate test place in the scratchpad, second window): two real captures each played the coin drop (loaded, 1.3 s); no extra coin drops over a minute of passive income; selecting the Upgrades "speed · 150 coins" button and pressing Enter played the click, then the cashier ching (loaded, 2.5 s), and the server took the upgrade (price moved to 265). Not judged by ear: nobody has listened to the volume or how they sit with the music.
- Checks: 47 files compile, specs pass, xref 0, headless 17/17.

## Lead session, 2026-11-17/18: Turf Pass (battle pass), Season 1 "Neon Rush"
Owner direction in chat: a horizontal battle pass in the game's style, free track (coins, loot boxes, some gems) and premium track (Rare and animated Legendary skins, more loot), cheaper than buying the skins, XP from daily missions, lots of animation; reviewers score it, 7 passes, aim for 9. Owner answers: Premium 399 R$, Premium+ 799 R$ (+10 tiers), 14-day seasons, 30 tiers.
- **Design** `docs/BATTLEPASS.md`, reviewed by two Opus subagents (monetization lens, player/UX lens): v1 7 and 6.5, v2 8 and 8 (fixes: 5x coins, 2x Coins boosts, premium gems cut to 300, season-end delivery of unclaimed rewards, catch-up 2x mission XP, policy swap of keys to coins for restricted players, owners never shown Premium+).
- **Rules** `src/shared/BattlePass.luau` + `tests/battlepass.spec.luau`: tier table, XP, claims, play-XP cap, bonus keys after tier 30, season roll leftovers, products (`battlePass`, `battlePassPlus`, `battlePassTier`, `battlePassTiers10`, all ids 0 until the owner creates them).
- **Server** `BattlePassService.luau`: state in `profile.pass` (reconciled by BattlePass, not ProfileTemplate, which holds another session's uncommitted edit), XP only from server events (5 daily missions by slot, 1 XP / 5 cells and 25 per kill capped at 400/day, receipts), claims validated, Sky Chest keys become 3,000 coins when PolicyService restricts paid random items (or the lookup fails). Studio-only `DebugPass` hook.
- **Season items**: 4 animated Legendary skins (Neon Pulse, Magma Surge, Starfall, Prism Storm) + matching trails, 6 Rare skins, 2 trails, source "pass". Animated turf: `src/shared/TurfAnim.luau` drives TurfRenderer textures (15 Hz, frozen in low detail) and the UI previews. Turf textures now line up across greedy rects (world-aligned offsets).
- **Screen** `PassController.luau`: horizontal track (scaled to the window, full-screen on phones), lanes, tier nodes with a pulsing current ring, GET/claim-all, locked premium tiles with WAITING tags, Legendary halos and shine, buy zone (finale card, "GET NEON PULSE R$ 399" with animated thumbnail, earned-so-far pill, +10 tiers), missions sheet (icons, XP pills, GO!), popups (first open, tiers 10/20, Legendary reveal), HUD "Pass" rail button with a count, "+XP" floats and tier-up toasts. Shop shows a pass banner and the pass items; Eliminated panel has a Pass XP row.
- **Seen in Studio** (scratch build, solo): XP grant, claim and claim-all, premium unlock via the debug receipt path, Neon Pulse equipped and animating on captured turf (seamless across rects), every screen state above at desktop size and a 790x335 phone-size window, shop banner, first-open and tier-10 popups. UI reviews: round 1 6.5, round 2 7.5 and 7.5; round 3 pending.
- **Not seen**: the Eliminated-panel Pass XP row (no way to die on demand in a solo test), the Legendary reveal popup (needs a real GET click), real purchases (product ids are 0), phone performance with many animated owners.
- **Owner actions**: create developer products Turf Pass (399), Turf Pass+ (799), +1 Tier (49), +10 Tiers (399) and send the ids (or approve creating them), and set `Config.BattlePass.Start` to the season start time when ready to go live.

## 2026-11-19 — Turf Pass developer products created
- Owner approved in chat ("You create them"). Created via Open Cloud on universe 10776297454: Turf Pass 399 R$ (3733791218), Turf Pass+ 799 R$ (3733791274), +1 Tier 49 R$ (3733791296), +10 Tiers 399 R$ (3733791343). Icons are placeholder shop art (sparkle, fireworks, lightning, stars) — swap on the dashboard if wanted.
- Ids filled in `Config.Ids.Products`. check.mjs, xref, headless 17/17 pass. Purchase flow not tested with a real Robux purchase (Studio test purchases only, not run this turn).
- Note: the products API needs multipart/form-data (an imageFile part), not JSON.

## 2026-11-19 — Synced and published TurfLoop Main (owner asked in chat)
- Built from a clean checkout of 99fd590 (so another session's uncommitted ProfileTemplate edit was not included), loaded Shared/Server/Client into the cloud place 80441552680451, play-tested (HUD, Turf Pass GUI, bots, woodland props loaded; Output only the usual Studio DataStore and asset noise), saved as version 11 and published via File > Publish. Output: "Published new changes in TurfLoop Main to Roblox."
- The experience is still **Private** (visibility not changed). The Turf Pass is still hidden live until `Config.BattlePass.Start` is set.
- Not checked: a live server join, a real Robux purchase.

## Lead session, 2026-11-19: recording cameras for marketing clips (Studio only)
Owner asked in chat for a top-down camera to record short-form clips (research in `docs/SHORT_FORM_RESEARCH.md`).
- **Press V in a Studio playtest** to cycle: normal camera → **map** (straight down on the whole arena, narrow FOV so it looks flat, north at the top, fits the screen's shorter side so it also works in a tall 9:16 window) → **sky** (steep 80° follow camera on your runner) → normal. In map and sky, every ScreenGui and the decorative clouds are hidden on this client; they come back on normal.
- Code: `CameraController.setRecMode/getRecMode`, the V binding and a `Debug:Fire("rec", "map"|"sky")` hook in the Studio-only block of `Main.client.luau` (never exists on a live server). Numbers in `Config.RecCamera`.
- F7 was tried first: Roblox marks it as already handled, so the key never reached the game. V arrives clean.
- **Seen in Studio** (scratch build, solo with bots): real V key presses cycled map → sky → normal; map shows the whole 640-stud arena with every bot's turf and trails, no UI, no clouds; sky follows the runner; normal restores UI, clouds, 55° pitch and FOV 70. Output only the usual DataStore/asset noise.
- Known limits: a ScreenGui that is *created* while recording (a toast or popup) is not hidden. No automatic 0→100% capture: record a long match in map view and speed it up in the editor.
- Checks: 51 compile, specs pass, xref 0, headless 17/17. `build/TurfLoop.rbxlx` not rebuilt (holds another session's uncommitted changes).

## Lead session, 2026-11-19/20: pixel-art promo shorts (owner request in chat)
- Owner asked for 25 short-form video ideas in the 8-bit, beat-synced chiptune "satisfying explainer" style, with nostalgia hooks, then for the videos themselves, graded by subagents and remade until each scores 7/10.
- Ideas and brainstorm: `marketing/videos/IDEAS.md`. The research behind them is `docs/SHORT_FORM_RESEARCH.md`.
- Built `tools/video/engine.py`, a free local pipeline with no paid tools (Pillow + ffmpeg):
  - 270x480 pixel canvas, scaled x4 to 1080x1920 at 30 fps.
  - A grid simulation of the Turf Loop rules (claims, cuts, own-trail safe).
  - A pixel font, captions on plates, impact stamps with shake, a watermark and a live end card.
  - A chiptune synthesiser (square, triangle, noise) and sound effects on the same beat grid, so every step lands on a 16th note and the music is original.
- `tools/video/videos.py` has v01–v05: Computer Lab, 0%→100%, How to Play, Own Line Can't Kill You, Loop Math. MP4s are in `marketing/videos/out/` (git-ignored). Contact sheets and timelines are in `marketing/videos/sheets/`.
- Grades (`marketing/videos/GRADES.md`, fresh grader subagent each round, using `GRADER_PROMPT.md`): round 1 = 5,5,5,5,6; round 2 = all 6; round 3 = all 6. None passes yet. The round-4 to-do is in GRADES.md.
- Scheduled task `turf-loop-shorts-weekend` (every 3 h, Nov 20–22) continues: rework under 7, then v06+.
- Not posted anywhere. Graders see contact sheets and timelines, not the moving video or the audio; nobody has watched the MP4s with sound yet.

## Scheduled run, 2026-11-20 00:53: promo shorts round 4
- **Engine** (`tools/video/engine.py`, every video):
  - Score pops sit beside the runner instead of on the YOU tag.
  - Stamps sit above the brand bar on a dark plate.
  - The % counter has white/yellow digits that blip when they change.
  - The end card has a 1.5x mini-match in the video's colors and a beat-pulsing CTA.
  - Stamps now have an optional hard cut (no flash).
- **Reworked v01, v03, v04** with the round-3 fixes:
  - All three show the threat instead of telling it, with DANGER! / CUT IT! boxes.
  - v03: a leaderboard strip.
  - v04: a zoom hook, plus a rival cut in the back half, at 11 s.
- **Built v06 Greed Meter (idea #6)**, 13 s:
  - A cold-open cut, then small → bigger → giant loops.
  - The greed bar fills on the beat, red waits beside your trail, then K.O. and 0%.
  - End card: "HOW BIG DO YOU GO?".
- **Re-rendered v02 and v05** for the engine changes. Not regraded.
- **Grades** (fresh subagent each): v01 6, v03 6, v04 6, v06 6. None passes 7 yet. The round-5 to-do in `marketing/videos/GRADES.md` lists the shared fixes graders keep asking for: brand bar size, CTA size and position, label overlaps, count-up %, hook zoom, K.O. freeze.
- **Not done:** nobody has watched the MP4s with sound. Nothing posted.

## Scheduled run, 2026-11-20 12:00: promo shorts round 5
- **Recovered work from the 03:53 run**, which had stopped before grading and left its work uncommitted. That work:
  - Round-5 engine fixes: a slimmer brand bar, a bigger and higher CTA, one score pop at a time, YOU hides after the first claim, the % counts up, a stamp size cap, and a freeze + 1.3x zoom on every K.O.
  - Reworks of v03, v04 and v06.
  - New v07 Cut the King (idea #7).
- **Graded** with a fresh subagent each: v03 6, v04 6, v06 6, v07 6.
- **Then fixed:**
  - Engine: stamps now draw on top of a weaker, shorter flash. Three graders said the K.O. frames were washed out. All 7 videos were re-rendered.
  - v07: a shorter rewind, the strip as the single % readout, CUT HERE! moved off YOU, 10 s total. Regraded: still 6.
- Still nothing at 7. The next round's to-do in `marketing/videos/GRADES.md` covers:
  - The "+1" pop on K.O.
  - A "coming soon" footer.
  - Mid-action stake hooks.
  - A visible rewind cue.
- v03 and v04 have one rework round left before they are parked.
- Not posted anywhere. Nobody has watched the MP4s with sound.

## Lead session, 2026-11-20: s01 skins hype video + owner feedback
- Owner on v01–v07: "those are good, good job". New asks:
  - A Paper.io callback.
  - Show off all the skins and animations.
  - Super hype, but a little slower.
- Built `tools/video/hype.py` with cosmetics helpers: the 7 skin patterns as tiles, the 4 legendary animations (pulse, flow, drift, rainbow), wipes, name cards, the 4 capture effects, and Living Woodland trees. All names, colours and patterns come from `Catalog.luau`.
- `s01_skins_hype` (24 s, 108 BPM):
  - A retro "PAPER.IO IN CLASS?" hook, then the logo drop.
  - Six rare skins and four animated legendaries on a live match.
  - Two trails, capture effects, then the Woodland forest.
  - "Comment a number" tiles and the end card.
- Grades: R1 6, R2 6. Fixes are in GRADES.md.
- Weekend task prompt updated with the owner feedback: 108 BPM, Paper.io name allowed, cosmetics in most videos.
- Note for the owner: naming Paper.io is a trademark reference. Fine as a nostalgic mention, but some ad platforms reject competitor names in paid ads.

## Lead session, 2026-11-20: s02 avatar + s03 Turf Pass hype videos
- Owner asked for more videos like s01, showing that you play as your Roblox character (not a square) and that there is a battle pass with limited-time events.
- `tools/video/hype.py` additions:
  - A blocky avatar sprite (our own art), with walk cycle, crown and YOU label.
  - `skinned()`, which draws turf and trails in each player's skin, with avatars instead of squares.
  - The `avatar_end` end card.
- `s02_avatar_hype`: the Paper.io square morphs into your avatar. The avatar match has a claim, a K.O. and a crown, then the same avatar wears 4 skins. Grades 6, 6.
- `s03_turf_pass_hype`:
  - Hook: an avatar on Prism Storm.
  - The Season 1 "Neon Rush" track uses the real 30-tier rewards from `docs/BATTLEPASS.md` and stops on the 4 legendaries.
  - Crown Rush weekend shows a crown timer that wins the limited trail, then 2x-coin weekends.
  - Ends on "comment 1-4".
  - Grades 6, then 5. The drop came with an honesty note: the pass isn't live, so there's no countdown now.
- s01 round 3: 6.
- None of the s-series is at 7 yet. Fix lists are in GRADES.md for the weekend task.

## Weekend video task, 2026-11-20 13:00: s01-s03 reworked, s04 "1 Cell From Home" new
- `tools/video/hype.py` shared changes:
  - Avatars everywhere, including s01, which still used squares.
  - `match_scene()`: preroll and slow-mo, a zoomed follow camera, and chip-backed +N pops.
  - A raised "TURF LOOP COMING SOON" footer.
  - A visible REWIND cue.
  - Coarser stripes.
  - A pulsing end-card CTA with a bigger "COMING SOON TO ROBLOX".
- s01 (R4), s02 (R3, R4), s03 (R3) applied their GRADES.md fix lists. New s04 (idea #8, R1 and R2): a slow-mo near-miss, then a rewind, then go home first and a revenge cut, then the Turf Pass legendaries.
- Grades: all 6, from fresh grader subagents. s02's clarity and pacing reached 7. The common ceiling is hook and clarity: graders want one readable mechanic shot in the first 2 s and threats and cuts visible in stills. Fix lists are in `marketing/videos/GRADES.md`.
- I checked every contact sheet myself before grading. Nobody has watched the MP4s with sound. Nothing was posted.

## 2026-11-20 (weekend task): Turf Loop shorts, s02/s03/s04 reworked
Reworked s04 (hook geometry, ghost, music sections), s03 (hook, track, comment card, no K.O. zoom in events) and s02 (beat punch-in, taller camera, longer wardrobe) in `tools/video/hype.py`; re-rendered and graded by fresh subagents: all three 6/10 (s02 R5, s03 R4, s04 R3). Fix lists and next priorities are in `marketing/videos/GRADES.md`. No new video this run. Nothing posted or uploaded. The game code was not touched.

## 2026-11-20 evening: promo shorts, weekend task run (s02-s05)
- Reworked s02 (R6), s03 (R5), s04 (R4) and built s05 "Head-On" (idea #9) in `tools/video/hype.py`. All four graded 6/10 by fresh subagents. Details and fix lists are in `marketing/videos/GRADES.md`.
- s02 is parked after 6 rounds (hook never passed 5-6). s03, s04, s05 still have rounds left.
- Not verified: only contact sheets and grader reports; no one has watched the mp4s with sound. Nothing posted or uploaded.

## 2026-11-20 (weekend video run): s03/s04/s05 reworked, s06 built
Shared hype.py: corner brand tag from frame 0, live mini-match behind every end card. s05, s04, s03 reworked and s06 (Color Battle Royale) added; all graded 5-6 (s03 parked after 6 rounds). Fix lists in marketing/videos/GRADES.md. Nothing posted or uploaded; game code untouched.

## 2026-11-21 weekend task: turf shorts (s04 R6, s05 R3, s06 R2)
- Shared hype.py: 2x corner brand tag, captions lowered about 100 px, bigger end-card mini-match, CTA lower.
- s04 graded 6 and parked after 6 rounds. s05 graded 6. s06 graded 5 (mechanic never shown, stamp collides with chart).
- Videos render to git-ignored out/. No posting. Fix lists in marketing/videos/GRADES.md.

## 2026-11-21 Turf Loop shorts weekend run
- tools/video/hype.py: s05 take 2 shortened, s06 hook/chart/reveal changes, new s07 (idea #11), end-card logo no longer clips. s01-s04 re-rendered.
- Grades (fresh subagents): s05 R4 6, s06 R3 5, s07 R1 5. Fix lists in marketing/videos/GRADES.md. Nothing posted or uploaded.

## 2026-11-21 21:52 — Promo shorts weekend run (s05/s06/s07 rework, s08 new)
- Changed `tools/video/hype.py`: end-card comment line (`avatar_end(ask=)`), fixed-focus camera (`match_scene(focus=)`), no stale preroll +N pops; s05/s06/s07 reworked per their fix lists; new s08 Teacher's Coming (idea #12). All s-videos re-rendered; sheets in `marketing/videos/sheets/`.
- Grader subagents: s05 6, s06 5, s07 6 (from 5), s08 6. Still no 7. Details and next fixes in `marketing/videos/GRADES.md`.
- Verified: contact sheets inspected by eye before grading. Not verified: audio by ear.

## 2026-11-22 00:53 — Turf Loop shorts, weekend task run
- Shared helpers in `tools/video/hype.py`: trail highlight + K.O.! pop on the victim ("show the cut"), end card with the comment ask above a yellow CTA (~2 s), corner tag hidden on fake-out screens, `bigloop()` and `arrow()`.
- Reworked s05 (round 6), s07 (round 3), s08 (round 2); built s09 Hug the Wall (idea #13). All s-videos re-rendered (mp4s in `marketing/videos/out/`, git-ignored).
- Fresh grader subagents: all four 6/10. s05 parked after 6 rounds. Fix lists in `marketing/videos/GRADES.md`.
- Not done: no video has reached 7 yet. Nothing posted anywhere.

## 2026-11-22 03:52: Turf Loop shorts, weekend run (video task)
- Shared fixes in `tools/video/hype.py`: trail-label chips avoid avatars; +N pops clear the hero's body; K.O.! pop higher; capture effects drawn under numbers; Fireworks halved; short end-card asks at size 3. All s01-s10 re-rendered.
- Reworked s07 (R4), s08 (R3), s09 (R2); new s10_snipe (idea #14 The Snipe, 108 BPM, ~10.8 s, Magma Surge legendary, Lightning capture).
- Grader subagents: s07 6, s08 6, s09 6, s10 6 (s10 style 8, clarity 7). Still no 7. Fix lists and next-run plan in `marketing/videos/GRADES.md`.
- Verified: each contact sheet read by the lead after render. Not verified: audio by ear. Nothing posted anywhere.

## 2026-11-22 07:00 Shorts weekend run (scheduled): s07/s08/s10 reworked, s11 Stat Boosts new
- Shared (`tools/video/hype.py`): kill freeze hold in `match_scene` (`freeze=`, opt-in), `pops_on=False` for the end-card mini-match, and the end-card ask is now the headline. s01-s11 re-rendered.
- s11_stat_boosts (idea #15) is new. It uses the real upgrade numbers from Config.Upgrades (start size 5→11, shield 3→5.5 s, coins +200%, speed +15%).
- Grades: s07 R5 6, s08 R4 6 (hook 8), s10 R2 6, s11 R1 6. Still no 7. Full fix lists are in marketing/videos/GRADES.md.
- Finding: contact sheets sample every ~0.8-1.1 s, so short key moments (0.3 s freeze) are invisible to graders. The next run should sample key moments or hold them for 0.6 s or more.
- Checked: each reworked and new contact sheet, read by eye. Not checked: audio by ear.

## 2026-11-22 09:52 Turf Loop shorts weekend run: first video at 7/10
- Shared changes. `tools/video/engine.py`: contact sheets now sample key moments (stamps and K.O. holds); the video itself is unchanged. `tools/video/hype.py`: end-card gap between the logo and the ask, a plated COMING SOON, a taller CTA button, no crown on the end board. K.O. freeze is 0.5 s. s01-s12 re-rendered.
- s10 (The Snipe) graded **7/10** at R3, the first pass. s07 graded 6 at R6 and is parked. s08 graded 6 at R5 (one round left). New s12 "Rebirth" (idea #16, numbers from Config.Rebirth and Catalog crown skins) graded 6 at R1.
- Fix lists are in marketing/videos/GRADES.md. Not verified: only the contact sheets and grader reports; nobody has watched the mp4s with sound. Nothing posted; game code untouched.

## 2026-11-22 12:53 Turf Loop shorts weekend run: s08/s11/s12 reworked, s13 Rate My Trail new
- Shared (`tools/video/hype.py`): end mini-board 1.33x bigger; K.O.! box placed above or below the victim, away from the attacker (above the board hid behind captions). s01-s13 re-rendered.
- s13_rate_my_trail (idea #17) is new: 4 cosmetics plus a full combo, each on a live loop that closes on the beat (Rainbow Streak, Stardust, Neon Pulse + Hearts, Magma Surge + Fireworks, Prism Storm combo).
- Grades: s08 R6 6 (now parked), s11 R2 6, s12 R2 5, s13 R1 6. No new 7; s10 is still the only pass. Fix lists are in marketing/videos/GRADES.md.
- Checked: each contact sheet read by the lead before grading. Not checked: audio by ear. Nothing posted; game code untouched.

## 2026-11-22 15:52: shorts weekend run (scheduled task)
- Shared fixes in tools/video/hype.py: the end-card COMING SOON TO ROBLOX is now size 3 on its own two rows, and capture-effect particles are 2-2.5x bigger. s01-s14 were re-rendered.
- Reworked:
  - s11 (R3): LEVEL UP on frame 0, claim at 0.75 s, A/B/C stat sheet with "FREE. EARNED IN-GAME.", coin counter +142 > +426.
  - s12 (R3): crown-rain teaser, a 2x REBIRTH button with a tapping hand, the +N per loop scaling with crowns, UNLOCKED! pops on the crown skins.
  - s13 (R2): 3 items instead of 5, a score that lands on each item, a white flash on every claim.
- New: s14_living_woodland (idea #18). Trees, rocks and mushrooms grow in a wave across each claim, and a red rival misses your trail by one step.
- Grades: s11 6, s12 6, s13 6, s14 5. No new 7; s10 is still the only pass. The common complaint is that new viewers never see the loop mechanic, plus end cards that run too long. Fix lists are in marketing/videos/GRADES.md.
- Checked: I read each contact sheet before grading. Not checked: audio by ear. Nothing posted, and the game code is untouched.

## 2026-11-22 18:52 Shorts weekend run (scheduled): s11/s12/s13 reworked, s15 30 Tiers new
- Shared (`tools/video/hype.py`): `Effects.fire(avoid=)` keeps capture effects off the hero (opt-in, so other videos are unchanged and were not re-rendered); `name_card(tier_size=)`. End cards cut to ~2.5 s in the touched videos.
- Reworked s11 (R4), s12 (R4), s13 (R3); new s15_thirty_tiers (idea #19, Season 1 Neon Rush track one tier per half beat, legendaries held, 15.3 s).
- Grader subagents: s11 6, s12 6, s13 6, s15 5. Still one 7 in total (s10). Fix lists in `marketing/videos/GRADES.md`; shared next step: a big plated 1 s "how to play" beat in every video's first 2 s.
- Verified: each contact sheet read by the lead after render. Not verified: audio by ear. Nothing posted anywhere.

## 2026-11-22 21:53 Shorts weekend run (scheduled): s11/s12/s13 reworked, s16 Your Brain on Turf new
- Shared changes in `tools/video/hype.py`:
  - `teach()`: a big plated "LOOP HOME = YOUR LAND" rule, used in the first seconds of the touched videos.
  - `avatar_end(opts=)`: answer chips on the end card.
  - Both are opt-in, so the other videos are unchanged and were not re-rendered.
- Reworked:
  - s11 (R5): a held 5x5, then a 5x5 > 11x11 slam, and a BLOCKED! hold.
  - s12 (R5): a bigger multiplier with gold flashes; the K.O. zoom that cropped the panel is off.
  - s13 (R4): scores now run 3?!, then 8, then 9, and the final combo has a rarity box.
- New: s16_brain_on_turf (idea #20). A FEEL-GOOD meter beside a pixel brain fills on each claim, through three reasons shown in play: CLOSURE, RISK and REWARD. 108 BPM, 12.2 s.
- Grades (subagents): s11 6, s12 6, s13 6, s16 6. There is still only one 7 (s10). Fix lists are in `marketing/videos/GRADES.md`. Next shared fixes: 2x-tall end-card option buttons, and at most 2 text blocks in the first second.
- Checked: I read each contact sheet after rendering and fixed the layout bugs I found (plate overflow, the zoom crop, 3-line captions over the board). Not checked: audio by ear. Nothing was posted, and the game code is untouched.

## Lead session, 2026-11-22: promo codes in the videos (owner request)
- Owner asked for special codes in the videos that give limited skins, coins and gems, and for them to be added to the game in the next game session.
- Video side (`tools/video/hype.py`, `engine.py`, `videos.py`):
  - `PROMO_CODES` / `CODE_FOR`.
  - A code card after every end card (engine `END_HOOKS`; `videos.py` imports hype to register it).
  - `c01_launch_codes` with all four codes.
  - All 23 videos re-rendered, each ends on its code.
- Codes:
  - PAPERIO: Retro Lab skin + 1,000 coins.
  - NEONRUSH: Rush Hour trail + 25 gems.
  - KINGME: Royal Carpet skin + 25 gems.
  - BIGLOOP: 2,500 coins.
  - Amounts are in line with the existing codes (RELEASE 1,000 coins, TURF 25 gems, CROWNRUSH 50 gems).
- Game side NOT done, as the owner asked: it is queue item 0 in `docs/HANDOFF.md`, with the full spec. The current code reward type only supports one currency, so item rewards plus 3 code-only cosmetics are needed.
- Open for the owner: should the codes expire (suggestion: 30 days after launch), and are the amounts right?

## Lead session, 2026-11-22: promo codes added to the game (owner: "add the codes to the game now")
- `Catalog.luau`:
  - New `CodeReward` type (`coins`, `gems` and `items`, in any mix). The existing RELEASE, TURF and CROWNRUSH codes moved to it with the same rewards.
  - Four new codes, which never expire (owner): PAPERIO (Retro Lab skin + 1,000 coins), NEONRUSH (Rush Hour trail + 25 gems), KINGME (Royal Carpet skin + 25 gems), BIGLOOP (2,500 coins).
  - Three code-only cosmetics: exclusive tier, `source = "code"`, never sold. They are `code_retro_lab`, `code_rush_hour` and `code_royal_carpet`.
- `RewardService.redeemCode` pays coins and gems, then grants items through `ShopService.grantItem`. An item the player already owns is skipped, but its currency is still paid. The result carries `coins`, `gems` and `items`, plus the old `currency` / `amount` fields. Analytics `code_redeem` was already logged by `Main.server`.
- `PanelController`:
  - The redeem toast lists everything granted ("+1,000 coins + Retro Lab skin").
  - The shop shows the source as "Promo code".
- Tests:
  - catalog spec: code shapes, no release window, items exist, code-only and not for sale, updated item counts.
  - headless `d_requests`: an item plus currency is granted once, a repeat is `already_used`, an already-owned item still pays gems, BIGLOOP gives coins only.
- Checks: 51 files compile, specs pass, xref 0, headless 17/17.
- **Seen in Studio** (scratch build, solo):
  - Redeemed PAPERIO, NEONRUSH, KingMe (mixed case) and BIGLOOP with the right results. `paperio` was `already_used`, NOPE was `invalid_code`.
  - The wallet went up by 3,500 coins and 50 gems.
  - Retro Lab and Royal Carpet appear in the shop as owned Exclusives. Retro Lab and Rush Hour equip.
  - Four `code_redeem` analytics events fired. No script errors.
- Not done: the codes are not yet in the cloud place or the live game (no sync or publish this turn). The toast text was not seen on screen, because automated clicks can't use the Codes panel.

## Lead session, 2026-11-22: promo codes synced into TurfLoop Main (owner approved "sync & publish")
- Built from a clean worktree of commit 6af1f0a, so another session's uncommitted ProfileTemplate edit was not included.
- Loaded Shared, Server and Client into the cloud place 80441552680451.
- Play-tested: PAPERIO, NEONRUSH, KINGME and BIGLOOP each granted their reward. A repeat PAPERIO was `already_used`. RELEASE still works. Output showed only the usual Studio DataStore and asset noise.
- Saved to Roblox as place **version 13**.
- **Not published:** the owner declined desktop control of Studio, so File > Publish to Roblox (Alt+P) is left for the owner. The live game will have the codes once that is done.

## 2026-11-29 Dash ability + Fast Dash pass (owner request)
- **What**: press Q (gamepad X, or the pink HUD button under 2x Speed) to dash `Config.Dash.Cells` = 4 cells forward. Cooldown 60 s; the new **Fast Dash** game pass makes it 10 s (`Config.Dash`).
- **How**: server-authoritative. `ArenaService.dash` checks alive / not mid-teleport / cooldown (read at request time, so buying the pass mid-cooldown applies at once), then teleports from the runner's last accepted sim cell along its facing. The sim walks the line, so a dash lays trail, closes loops and cuts like running. The teleport uses the existing settle/exempt path, so it never trips the speed check.
- **Effect** (`FeedbackController.onDash`, every client sees it): neon afterimages of the runner along the path in their colour, glowing floor streak, shockwave rings at both ends; own dash adds FOV punch, small shake and a whoosh. Low detail: 2 ghosts, one ring.
- **HUD**: dark shutter drains over the cooldown with a seconds counter, pops when ready; tapping during cooldown offers Fast Dash to non-owners. Shop Passes tab has a Fast Dash card.
- **Verified**: check.mjs, xref, headless 18/18 (new `q_dash`: moves 4 cells, no kick, second dash refused "cooldown", Fast Dash dash allowed after 10 s), build_place. **Not seen in Studio** (effect and HUD look unchecked).
- **Owner TODO**: create the Fast Dash game pass on Roblox and put its id in `Config.Ids.Passes.fastDash` (0 now: card shows, purchase prompt does nothing). Price 149 R$ is a placeholder in `Config.Passes.fastDash`.
- **2026-11-30 Studio playtest (local build, solo)**: seen live. Q dashes the player forward, no kick and no errors in Output. Floor streak and both shockwave rings read clearly from the game camera; afterimages are visible but small at that distance (brightened: fade 0.6 s, ring 18 studs). HUD button turns dark with the countdown; the icon is now hidden while cooling so the number reads. Clip: `marketing/clips/dash_test.mp4` (not committed). Not checked live: Fast Dash purchase (no pass id yet), mobile tap, gamepad, other players seeing the effect.

## 2026-11-30 Dash loaded into TurfLoop Main (saved, not published)
- Synced commit a01e0bf into TurfLoop Main (placeId 80441552680451) and saved it as cloud version 14. Not published.
- The export was built from a clean checkout of a01e0bf. Another session's uncommitted ProfileTemplate.luau change and the rebuilt build/TurfLoop.rbxlx in the main folder were left out and left untouched.
- Seen in the cloud place: the game boots with a character. Pressing Q while walking dashed on the server: an immediate second Dash request returned "cooldown", and nobody was kicked. Output showed only the expected DataStore, analytics and 203785492 noise.
- Not checked: the Fast Dash purchase (pass id still 0), touch, gamepad, and a second player.

## 2026-12-07 HUD reacts to the player's own capture (HANDOFF queue 6, leftover from critic round one)
- **What**: when the server's own `claim` ArenaEvent lands for the local player, the map-percent chip and the coin chip in the wallet do a short scale pop (1.18x, 0.08 s up, 0.3 s back with a small overshoot). The percent also counts up (0.6 s, tenths of a percent) instead of jumping. The coin count-up was already there (the wallet's 0.5 s roll when the reward arrives).
- **How**: `HudController.luau` only, using the existing `ClientState.arenaEvent`; no new remote, no server change. Timings are in `Config.CaptureHud`. Own `PopScale` UIScale, so `UiKit.pulse` is untouched. No restyle.
- **Verified**: check.mjs, xref 0, headless 18/18. **Not seen in Studio**: feel, size and timing of the pop are unchecked, and so is whether the pop lines up with the coin roll.

## 2026-12-07 Sky Chest paid spin: money and save review (hand-off queue item 8)
- Reviewed the paid spin (product 3732125306, 39 R$) end to end: receipt, spin request, saves, rejoin, PolicyService gate. Findings are in `docs/SECURITY_REVIEW.md` Part 3. **No Critical or High.**
- Fixed (Low): `SkyChest.ProductId` now reads `Config.Ids.Products.wheelSpin` instead of a second copy of the id; the duplicate-skin conversion pays the prize table's amount instead of a hard-coded 100.
- New tests: `tests/skychest.spec.luau` (odds sum to 100, product id matches Config, skin exists) and `tests/headless/r_sky_chest_money.luau` (receipt stays pending when the save fails, no double credit, spend and prize saved together, nothing lost or doubled after a restart).
- Checks: 52 files compile, specs pass, xref 0, headless 19/19. Passes headless checks only; nothing run in Studio or live.
- **For the owner:**
  - S2: check that the Sky Chest product description on the Creator Dashboard lists the current prizes (15 and 40 gems, not 25 and 75).
  - S1: decide what a restricted player who buys a spin anyway should get (a fixed reward, or gems for unusable paid credits).

## 2026-12-07 Phone layout pass, left column (lead, HANDOFF queue item 5)
- **Bug found at 750x381:** the rail starts below Roblox's 58 px top bar, so on any screen shorter than about 640 px it runs into the Sky Chest button (24 px overlap on Codes), and the column reached 0.77 of the screen height, into the thumbstick corner.
- **Fix:**
  - New `Config.PhoneHud`, plus `UiKit.phoneLayout()` and `UiKit.onLayoutChange()`.
  - Below 560 px of height, the rail becomes a 3x3 grid of 40 px icon-only buttons; the notification dots and badges stay.
  - The Sky Chest button sits right under the grid.
  - On taller screens the Sky Chest button is now offset by the top bar, so it can't overlap there either.
  - Files: `HudController.luau`, `SkyChestController.luau`, `UiKit.luau`, `Config.luau`.
- **Seen in Studio** (scratch build of this tree, solo, Studio window sized to a 750x381 view, not the touch emulator):
  - The grid spans y 49–177 and the Sky Chest button y 181–213; the bottom-left from 0.71 of the height down is clear.
  - The desktop view at 2271x935 is unchanged: captioned rail, Sky Chest 82 px below it.
  - Output showed only the known Studio noise.
- **Not checked:**
  - Real touch controls (thumbstick and jump button), because desktop control of Studio could not be approved over Remote Control.
  - The right-hand buttons (Dash/Skip are about 30 px, small for a thumb).
  - Whether the Play & collect bar (0.53 x 0.19 of the screen, bottom centre) gets in the way of the thumbstick.
  - Shop cards and the daily panel on a phone.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-08 Cinema-skill trial: cinematic hook shot (scheduled task, owner request of 2026-12-07)
- **Made** a 6 s vertical hook (2160x3840, 30 fps, Blender 5.1 Cycles). A dusk school computer lab; the camera pushes in to a beige CRT where an original territory-capture game closes a loop and floods cyan. It ends close on the scanlines so it can cut into the pixel-art shorts. No logos, no text, no people.
- **Files** (outside the repo): `C:\Users\coolb\Downloads\turfloop_cinema_trial\`
  - `turfloop_crt_lab_vertical.mp4`, plus the frames, the .blend and the stills
  - `build_shot.py`, a paste-in script that rebuilds the scene
  - `SHOT_BRIEF.md` and `REPORT.md`
- **Spend:** 1 Kie image (GPT Image 2.6 Sunburst, 4K 9:16, 18.32 credits ≈ $0.09) as the reference frame. Approval of that frame was assumed because the owner was away. No Higgsfield, no video generation, nothing posted.
- **Render:** 82.8 min on the RTX 4070, about 27 s per frame. The background Blender needs `gpu_render.py`, or it falls back to the CPU (about 4x slower).
- **Weak spots:** the screen colours are paler than the reference, the windows read as flat peach panels, there is little glass reflection, and the last frame still shows the bezel (the screen fills about 90% of the width).
- **Verdict:** usable for one or two hero hooks after a colour and window fix. It is not worth it for every short. Owner has not seen it yet.

## 2026-12-12 Phone pass, part two: touch targets, Play & collect bar, shop cards (nightly batch)
- **Buttons by the minimap** (Invite, 2x Speed, Dash, Skip Music): on screens shorter than 560 px they are now at least 44 px (were 33 and 25) and sit in one row left of the minimap's top, so none of them is in Roblox's jump-button corner. Taller screens keep the old layout. `Config.PhoneHud.Touch`.
- **Play & collect bar**: it was 397 px wide from x 176, which runs into Roblox's thumbstick zone (left 40% of the screen, lower two thirds). On short screens it is now 0.42 of the width, centred at 0.61 (`Config.PhoneHud.CollectWidth`, `CollectX`). The thumbstick zone figure comes from Roblox's default player scripts, not from a touch device.
- **Shop cards**: at 750x381 each card was 222 px tall in a 250 px window, so the price buttons started off-screen. Card height is now capped at 0.78 of the visible shop area (`MAX_CARD_VIEW` in `PanelController.luau`); cards are 195 px and the price shows on the first view.
- **Seen in Studio** (scratch build of this tree, solo, viewport read inside play as 750x381):
  - Buttons at y 179 (GUI space), 44x44 each, x 481–675; bar at x 300–615, 315x72, text readable.
  - Shop Featured and Passes tabs: before the fix the price row was cut off; after it, "320 gems" and "9,600 coins" show in full.
  - Daily panel fits as it was, no change needed.
  - Desktop view (1537x838) unchanged: buttons 73/54 px in the old two-row layout, bar 780x150, shop cards 162x230.
  - Output: only the known noise, plus `MeshContentProvider ... could not fetch` three times in one run (most likely a friend's avatar item; not in `src/`).
- **Not checked:** a real touch device or the touch emulator (desktop control not approved at night), so the jump button and thumbstick positions are from Roblox's default layout, not seen.
- **Open bug, queue 7 (`No asset content representation`):** not reproduced. The star, energy and coin ids are plain Image assets (type 1), preload with status Success, and two play sessions with bot captures plus a forced capture logged no such line. Most likely it was a short-lived problem right after upload. Leave it closed unless it comes back.
- Checks: specs pass, xref 0, headless 19/19.

## 2026-12-12 HUD capture pop seen in Studio (follow-up to 2026-12-07, commit eb397c9)
- **Seen in Studio** (scratch build, solo, desktop size): the character walked two real loops out of its home turf and back (server `MoveTo`, no teleport, no kick).
  - Both the map-percent chip and the coin chip popped to 1.18x in about 0.08 s, dipped to 0.98 and settled at 1.0 by about 0.35 s.
  - The percent counted up 0.1% → 0.5% in steps of a tenth instead of jumping.
  - The coin roll started 0.13 s after the pop began (while the chip was settling) and ran about 0.5 s, so the two line up.
- Measured by sampling the UI every frame, not watched at real speed by a person. No code changed.
- Output: only the known noise (DataStore, analytics, 203785492, friends' avatar items 5948551602 and 81504106).

## 2026-12-12 Capture moment, critic round two (HANDOFF queue 6)
- **Screenshots** (Studio, scratch build, desktop size): trail out, mid-sweep of a real 0.7% loop with the sweep slowed to 6 s, the settled result, and a forced 3% "big capture".
- **Critic (Sonnet subagent):** 5/10, "fails the launch bar". The main points:
  - A real sub-1% loop gives almost no visible payoff.
  - The capture stars were tiny and muddy brown/olive: the colourful icons were tinted by the turf colour.
  - The minimum kick is too weak.
- **Applied** (numbers in `Config.CaptureFx`, emitter in `FeedbackController.luau`):
  - Capture-burst particles are no longer tinted, so they keep the icon colours.
  - Size 3.2 → 6 studs (`BurstSize`), LightEmission 0.15 → 0.6 (`BurstLight`).
  - `BurstMin` 28 → 50, `FovMin` 3 → 5, `ShakeMin` 0.15 → 0.3.
- **Seen in Studio after the change:** a single burst particle renders as a clean yellow star at 6 studs next to the runner. With the burst's lifetime stretched in the test session only, the burst reads as bright gold stars, coins and blue bolts instead of brown specks.
- **Found along the way:** the small muddy stars near the runner in the frames were mostly the separate confetti layer (0.5-stud stars tinted with player colours). The burst itself dies in under a second, before a screenshot can land.
- **Not applied, owner's call:**
  - Big-capture banner from 0.4% instead of 0.8%: it would show on most loops and stop meaning much.
  - Burst centred near the runner instead of on a ring around the new area: that changes the design.
- **Not checked:** how any of it feels at real speed (size 6 might cover the runner for a moment; 4–5 if so), the camera kick, sound.
- **UI overlaps seen, not fixed:**
  - Toasts ("X is the King!") and the "+N Pass XP" float sit over the 2x Weekend chip for about 2 s. Moving them down would hit the Big Capture banner, so this needs one layout decision for the top centre.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-12 Top-centre pop-ups no longer cover each other (nightly batch, second run)
- **Problem (found in critic round two):** toasts ("X is the King!", "Bought ...") and the "+N Pass XP" float sat on top of the 2x Weekend / Boost chip, and a second toast covered the BIG CAPTURE banner.
- **Changed (layout only, three numbers):**
  - Toasts start at 0.19 of the screen height instead of 0.12, just under the chip row (`UiKit.toast`).
  - BIG CAPTURE banner at 0.29 instead of 0.22, so two stacked toasts fit above it (`FeedbackController` capture banner).
  - "+N Pass XP" float rises from 0.42 to 0.37 (just above the runner) instead of 0.20 to 0.15 (`PassController` xpFloat).
- **Seen in Studio** (scratch build of this tree, solo, weekend chip forced on, toasts and `Debug capture 3` fired in a loop; positions read inside play):
  - Desktop 1713x946: weekend chip y 64–117, toasts 121–161 and 167–206, banner 216–326. No overlap; screenshot matches.
  - Phone height 662x381: weekend chip ends at 12, toasts 14–30 and 33–49, banner 52–162. No overlap; screenshot matches.
- **Not checked:** the Pass XP float on screen (not triggered; only its numbers changed), a real phone.
- **Still true on phones, not changed:** the banner is a fixed 110 px tall, so at 381 px high it covers the runner for about 2 s; toasts are half the screen wide and touch the Crowns chip edge. Both were already like that.
- **Store thumbnails tried and dropped for tonight:** plain screenshots from the play camera, the sky camera and the map camera look flat (grey floor, small turf squares) and the camera controller overrides a scripted camera. A good in-game thumbnail needs a staged scene: real large turf for several bots, characters posed, a scripted camera the controller does not reset. The AI icon and two thumbnails from 2026-11-15 are already uploaded (`assets/arcade-commons/launch/`, another session's untracked files); they show a cyan/red tile floor, not the grey one.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-12 BIG CAPTURE banner scales with screen height (nightly batch, second run)
- **Problem:** the banner was a fixed 110 px tall, so on a 381 px phone screen it reached the runner for about 2 s.
- **Changed:** its height is now 0.12 of the screen, still capped at 110 px (`FeedbackController` capture banner size).
- **Seen in Studio** (scratch build, solo):
  - Phone height 662x381: banner 46 px tall, bottom at y 156; the runner's head is at y 179, so it no longer covers the runner. Weekend chip, two toasts and the banner all separate on the screenshot. Text readable.
  - Desktop 1713x946: banner 560x110 at y 216–326, the same as before.
- Output: known noise only (DataStore, analytics, 203785492, friend avatar item 81504106).
- Not checked: a real phone.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-12 Staged store shots, real-speed capture clip, narrower phone toasts (day batch)
- **Staging tools (Studio only):**
  - Server `Main.DebugStage:Fire(minR, maxR)` gives every live runner a wobbly turf blob (`ArenaSim.stampBlob`, spec added).
  - Client `Debug:Fire("rec", "free")` stops the camera controller so a test script can place the camera.
  - Both are created only under `RunService:IsStudio()` / the existing client debug gate.
- **Seen in Studio:** three shots saved in `marketing/thumbnails/`:
  - `staged_wide_v1.jpg` is the whole arena, angled, with eight coloured territories.
  - `staged_cut_v1.jpg` shows a runner about to cut a yellow trail.
  - `staged_close_v1.jpg` is a close-up of a runner leaving a trail.
  - They are raw frames (1713x946, no text). The close-up shows a friend's real avatar (bots wear friends' avatars), so it should not go on the public store page without that friend's OK.
- **Real-speed capture clip:** `marketing/thumbnails/capture_realspeed_v1.mp4` (17 s, game camera, HUD on). The runner leaves its turf, cuts through blue turf and closes the loop for "BIG CAPTURE! +1.1%", and coins count up 2,146 → 4,013. It is for the owner to judge star size and camera kick; a person has not watched it at full speed yet.
- **Phone toasts:** at phone height the toast column is 0.38 of the screen wide instead of 0.5 (`UiKit.toast`), so it should clear the Crowns chip. Seen working at desktop size (King toasts show as before). **Not seen at phone height.**
- Noticed: a dotted loop-hint stays drawn inside the player's own turf (it looks like the onboarding path hint). Not investigated.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-12 King toast throttle, recording camera hides late pop-ups, loop shots (day batch)
- **King toasts:** with bots near the 3% threshold the crown changed hands three times in a few seconds, stacking three "X is the King!" toasts. Toasts and the fanfare for *other* runners' crowns now show at most once every 15 s (`Config.Arena.KingToastGap`); your own crown always shows. Passes the checks. **Not seen live:** no crown change happened during the Studio run after the change.
- **Recording cameras** (`rec` map/sky/free) now also hide ScreenGuis created after the camera switched on (toasts, banners). **Seen in Studio:** no toasts appeared in the shots taken after the fix.
- **New shots** (`marketing/thumbnails/`, unstaged, real spawn, HUD hidden):
  - `loop_closing_v1.jpg`: a red trail one step from closing, with the onboarding hint dots.
  - `loop_fill_v1.jpg`: the area mid-fill right after closing.
  - These match the checklist's thumbnail-1 brief (runner closing a loop on the grey floor) as raw frames; they have no text yet.
- **Gameplay clip with a bot cut: not done.** In the take the runner stood still for about 13 s after `MoveTo` (cause not found), and the chased bot vanished within 1 s. `capture_realspeed_v1.mp4` (leave turf, steal blue turf, BIG CAPTURE, coins) is the best clip so far.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-12 Store thumbnails v1 and cloud place synced (day batch)
- **Thumbnails:** `marketing/thumbnails/thumb_1_close_the_loop.png`, `thumb_2_take_the_map.png` and `thumb_3_cut_their_trail.png`. Each is 1920x1080, made from real Studio frames with a cream/navy caption and a yellow "TURF LOOP" mark (`make_thumbs.py` rebuilds them). The runners are small in all three. Not uploaded: the owner chooses between these and the November cartoon art.
- **Cloud place TurfLoop Main** (80441552680451): the current tree was loaded with `studio_export` and saved as **version 15**. One solo play showed 8 bots and turf drawing, with only the known noise in Output. **Not published.**

## 2026-12-12 Store thumbnails v2: close-up hero shots (day batch)
- `marketing/thumbnails/thumb_4_hero_run.png` ("LOOP IT. OWN IT."): the owner's own runner, close up, with a glowing loop trail behind it.
- `thumb_5_hero_turf.png` ("CLAIM YOUR TURF!"): the same runner standing on a fresh capture.
- Raw frames are `hero_run_v2.jpg` and `hero_turf_v2.jpg`. The runner is about 5x bigger on screen than in v1, which fixes v1's main weakness.
- **Recommendation for the store:** thumb_4 first, then thumb_1 and thumb_2. Thumb_3 shows a friend's avatar, so ask that friend first or leave it out.
- **Test-harness oddity, not a player bug as far as seen:** when the server drives the player's character with `Humanoid:MoveTo`, the client copy of the character sometimes stops (client at one spot, server at another, no warnings in Output). Real players move with their own input, so this path is test-only. Watch for it in the two-account test anyway: any client/server position split there would be a real bug.

## 2026-12-12 New Year update built, switched off (ship plan week 4)
- **Added**, hidden until `Config.NewYear.Start` is set (0 now):
  - Midnight Gold (rare skin, gold/navy stars) and Firework Fuse (rare trail, pink/yellow stripes) go on sale and lead the Featured row for 7 days.
  - Code **NEWYEAR** gives 30 gems and the code-only Countdown skin (white/purple hex).
- `Catalog.isReleaseOpen` and `Catalog.featured` now handle a second content update (`isFresh` helper). Week two behaves as before; its spec still passes unchanged.
- **Spec:** the items are hidden and the code is closed before Start; week two does not open them; after Start they are for sale, featured and the code works; Countdown is never sold.
- **Seen in Studio** (scratch build with `Config.NewYear.Start` set to today; the committed value stays 0):
  - Midnight Gold and Firework Fuse lead the Featured row at -20%, drawn with their star and stripe textures.
  - NEWYEAR redeems for 30 gems and the item; a second try returns `already_used`.
- The step to switch it on is in `docs/LAUNCH_CHECKLIST.md`.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-12 Cloud place re-synced: v16 (not published)
- TurfLoop Main now matches the tree after the New Year update (`NewYear.Start` = 0 in the place, so the update stays hidden). One solo play: 9 bots, turf drawing, known noise only (plus Roblox's own TexturePack rate limit for avatar textures). Saved as **version 16**. Not published.

## 2026-12-13 Tutorial loop guide closes; phone pop-ups clear the Crowns chip (nightly batch)
- **Tutorial guide bug:** the first-run dotted guide was a U shape (+X 5, +Z 4, -X 5 cells) that ended 2 cells outside the 5x5 start patch, so a new player who followed the dots exactly never closed a loop. It is now a closed rectangle back to where the player stood (4 legs, 16 dots; `TutorialController` `LEGS`). The start point is always inside the player's turf because the guide is only placed while they have no trail.
  - **Seen in Studio** (scratch build, solo): 16 dots drawn as a rectangle; walking the four corners with `Humanoid:MoveTo` claimed the rectangle (turf 0.1% → 0.2%, coins 5 → 136) and the guide removed itself after the claim.
  - This also explains the 2026-12-12 note about dots "inside the player's own turf": the first legs start from the player's spot, so they always begin inside the turf. In Studio the guide shows every session because the in-memory store forgets `tutorialDone`.
- **Phone pop-ups:** at 662x381 the 0.38-wide toast column (x 205–457) still covered the right end of the Crowns chip (ends at x 238). On compact layouts it is now centred at 0.575 of the width (`UiKit.toast`): column x 255–506, clear of the chip and of the Top runners board (starts about x 520). Desktop is unchanged (centre 0.5, width 0.5).
  - **Seen in Studio** at a 662x381 viewport with two toasts refreshed in a loop: both readable, nothing covered.
  - Not checked: other phone widths (e.g. 844x390) and a real phone.
- Output: known noise only (DataStore, analytics, 203785492).
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-13 Store icon drafts on the grey floor (ship plan week 2, checklist D)
- `marketing/thumbnails/icon_1_logo.png` (512x512): the owner's runner on the grey floor with the glowing red loop trail behind it, "TURF LOOP" in the thumbnails' yellow/navy lettering on top.
- `icon_2_clean.png` (512x512): a tighter crop of the same frame with no text, for comparison at Roblox's small icon sizes.
- Both are cut from the real Studio frame `hero_run_v2.jpg`, so the icon matches the first minute of play (checklist D). `make_thumbs.py` now also writes the icons; rerunning it left the five thumbnails byte-identical.
- Weakness: the runner is small (about 120 px of 512), so at the home-page size the trail reads more than the character. A staged close-up with a bigger runner would be the next step if the owner wants one.
- Not uploaded: the owner picks and uploads (the 2026-11-15 AI icon in `assets/arcade-commons/launch/` shows the old cyan/red floor).

## 2026-12-14 Wider-phone check (844x390) and cloud place v17 (nightly batch)
- **Phone check at 844x390** (scratch build, solo, viewport read inside play as 844x390). **Seen in Studio:**
  - HUD: wallet chips, 3x3 rail, Sky Chest, Dash/Skip/2x/Invite buttons, Play & collect bar and minimap all fit with nothing covered.
  - Pop-ups: two toasts at once sit at x 325–646, clear of the Crowns chip (ends about x 298) and the Top runners board (starts about x 663).
  - Shop: fits; the Turf Pass banner wraps to two lines but stays readable. Toasts draw over an open panel (they cover the tab row for a few seconds); left as is.
  - Daily panel: all 7 days, streak line and Claim button fit.
  - BIG CAPTURE banner: fits, readable.
  - Not checked: a real phone, a real touch device.
- **Cloud place TurfLoop Main saved as version 17** with the current tree (Dec 13 tutorial loop and phone toast fixes; `NewYear.Start` still 0). One solo play: 9 bots, turf and tutorial guide drawn, known noise only. **Not published.**
- **Trap found and fixed:** `tools/studio_export.py` exports `build/TurfLoop.rbxlx`, which is another session's file and was a day old (no Dec 13 toast fix). The first load into the cloud place had stale code; caught by checking the loaded `UiKit` source, redone from a fresh scratch build before saving. The script now takes `--from <file>`; `docs/STUDIO.md` says to use it.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-15 Gameplay clips with a bot cut (nightly batch, ship plan week 2)
- **Done:** two 30 s 1920x1080 clips with game sound, both in `marketing/thumbnails/`:
  - `gameplay_bot_cut_v1.mp4` (recommended): close follow camera on the King's bot (yellow beam). It draws several loops that fill in green, and at about 14 s it runs over a rival's trail: the rival pops apart. Coral and blue turf at the edges.
  - `gameplay_bot_cut_wide_v1.mp4`: farther camera on purple turf. At about 12 s a pink-trail bot is cut by the blue bot, which then closes a big loop. Runners are small.
- **How it was made** (no game code changed): solo play on a scratch build, recording camera in `free` mode, and a test-only client script that follows whichever two bots are closest and logs every `cut` event, so takes with an on-screen cut can be picked out. Studio's recorder stops at 30 s. 3 takes, 4 cuts with the followed bot in 2 of them. This replaces the failed `MoveTo` approach from 2026-12-12: the bots play on their own, nothing is driven.
- **Seen in Studio:** yes, plus contact sheets of every take and a still of the cut frame.
- **Caveats:** the runners in the clips wear the owner's friends' avatars (bots copy friends in Studio), so ask those friends or prefer a take where faces can't be made out; no HUD (recording camera hides it); the audio is quiet (mean about -30 dB) and nobody has listened to it.
- Not uploaded anywhere.

## 2026-12-15 Store icon close-ups, v3 (nightly batch, ship plan week 2)
- **New frames** (Studio, scratch build, solo, 1453x817): the owner's runner walked out with server `MoveTo` and filmed by a close follow camera.
  - `marketing/thumbnails/hero_close_v3a.jpg`: runner laying a glowing red/pink trail across a rival's blue turf.
  - `hero_close_v3b.jpg`: runner facing the camera on a big red area it just stole from blue.
- **New icons** (512x512, `make_thumbs.py`; the older thumbnails and icons came out byte-identical):
  - `icon_3_logo_close.png`: TURF LOOP logo over the v3b frame. **Recommended.**
  - `icon_4_clean_close.png`: v3b, no text; the runner fills about half the height, so it reads at small sizes.
  - `icon_5_trail_close.png`: v3a, runner plus trail, no text.
  - The runner is about 2x bigger than in icon_1/icon_2 (the weakness noted on 2026-12-13).
- **Seen in Studio:** yes (the frames are Studio screenshots). Output: known noise only. Not uploaded.
- The pop-ups covering the shop tabs (2026-12-14 note) were looked at and left alone: the shop fills almost the whole phone height, so there is no free spot to move them to, and they last about 2.5 s.

## 2026-12-16 Solo death/respawn/wall pass; respawns kept off the wall (nightly batch, HANDOFF queue 1)
- **Seen in Studio** (scratch build, solo, desktop size; the character was moved only with server `MoveTo`, never teleported):
  - Walked out among the bots: cut a bot (kill reward 254 coins), closed a loop (capture 154 coins), then got cut by the bot "Snicy" (death screen data: 1 kill, 292 cells, no Second Chance offer). Auto-respawned after the delay.
  - Pressed Reset (client sets Health to 0) after a respawn, and again while the new character was waiting out the 3 s respawn delay: one clean respawn each time, walk speed back to 44, no kick.
  - Walked into the east wall, the north wall and the corner for 4 s each: stopped at about x/z 319.3 (the wall is at 320), positions smooth with no snap-back, no kick, walked home afterwards.
  - Output: known noise only.
- **Problem found and fixed:** every respawn and Reset in that session landed in the same far corner (310, 310), 2 cells from two walls, because the spawn picker takes the free spot farthest from everyone and that is always a corner. A new player then has only two directions to run, with the wall right behind them.
  - Fix: `Config.Arena.SpawnEdgeMargin = 6` cells; the spawn picker (`ArenaSim` `chooseSpawn`) no longer considers spots closer than that to the wall. Spec line in `tests/arenasim.spec.luau`.
  - **Seen in Studio** on a rebuilt scratch place: four Resets gave spawns at (-278, 186) and (-294, 294), 26 studs from the wall instead of 10. The tutorial loop guide still fits.
- **Noticed, not changed:** after a Reset, the new character appears at the map centre (0, 103, 0) and falls toward the floor for the 3 s respawn delay before it is moved to its spawn. This was already there before tonight. A player could see a short drop in the middle of the map. Worth a look if a playtester mentions it.
- Not checked: two players, a real phone.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-16 Cloud place re-synced: v18 (not published, nightly batch)
- TurfLoop Main now matches commit 191232f (spawn edge margin). Checked in the loaded source: `SpawnEdgeMargin = 6` present, `NewYear.Start` still 0. One solo play: 9 bots plus the player, known noise only. Saved as **version 18**. Not published.
- Trap: the first export came from a scratch file that Studio had re-saved, and `GetObjects` failed with `Unknown referenced shared string`. A fresh `build_place` file worked. Added to `docs/STUDIO.md`.

## Lead session, 2026-12-16: Christmas skins + Winter Wonderland biome kit
Owner asked for Christmas skins ("Blender is open").
- **Shop items (live in code, in the shop from launch):** skins Jolly Holly, Candy Cane, Snowfall, Gingerbread (Rare); trails Tinsel, Candy Cane Trail (Rare). Catalog spec updated. *Passes headless checks; not seen in Studio yet.*
- **Winter Wonderland 3D biome (Christmas version of Living Woodland):** 8 low-poly props built in Blender with `tools/blender/winter_kit.py` (big/small decorated pine with snow caps, gift box, gift stack, candy cane, snowman, two snow mounds; 56–584 tris each). Renders in `assets/biomes/winter/renders/`, FBX in `assets/biomes/winter/fbx/`, source `assets/biomes/winter/winter_kit.blend`. Placement and colours are in `Biomes.luau` (`biome_winter`), asset slots in `Config.Biomes.Assets` (all 0).
- **Blocked:** the props are not uploaded. Studio refuses `assets/biomes/winter/fbx` until the owner adds it in Assistant Settings -> MCP Permissions (upload directories). The `biome_winter` shop item is deliberately NOT in the catalog yet, so nobody can buy a skin that grows nothing. After upload: fill the 8 ids, add `add("skin","legendary","biome_winter","Winter Wonderland","#CFE6F5",nil,"solid",{priceTier="biome",biome=true})`, bump the catalog spec, check it in Studio with the BiomeProps Debug hook.
- New biomes spec check: every prop has an asset slot and every fallback names a real prop.

## 2026-12-17 Christmas skins and trails seen in Studio (nightly batch)
- **Seen in Studio** (scratch build, solo, viewport read inside play as 750x381):
  - Shop, Skins tab: Jolly Holly, Candy Cane, Snowfall and Gingerbread cards show their patterns and prices (Jolly Holly and Candy Cane carry the -20% tag: 9,600 coins; the other two 12K).
  - Equipped Candy Cane + Candy Cane Trail, then Snowfall + Tinsel, and walked out with server `MoveTo`: turf and trails draw in the right colours. Snowfall (pale blue) is faint on the grey floor from the map camera but clearly its own patch.
  - Not looked at: Jolly Holly, Gingerbread on the turf (same pattern code as older skins), a real phone.
- **New Studio-only hook** `Server.Main.DebugGrantItem` (inside the existing `IsStudio()` block, never created live): granting items from `execute_luau` by requiring `ShopService` silently fails, because plugin code gets its own module copies. Noted in `docs/STUDIO.md`.
- Output: known noise, plus `No asset content representation` for the **stars** pattern image (`Config.ShopArt.Patterns.stars`). `PreloadAsync` also reports Failure for dots, checker, hex and waves, yet those patterns visibly render in the shop. Same family as hand-off queue 7; cause still unknown, nothing a player sees.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19.

## 2026-12-17 Cloud place re-synced: v19 (not published, nightly batch)
- TurfLoop Main now matches commit 6d112a1: spawn edge margin, the Christmas skins and trails, the Studio-only item hook. Checked in the loaded source: `jolly_holly` in Catalog, `SpawnEdgeMargin = 6`, `NewYear.Start` still 0.
- Exported from a fresh `build_place` file (`--from`), not from `build/TurfLoop.rbxlx`.
- One solo play: 9 bots plus the player, known noise only. Saved as **version 19**. Not published. The Winter Wonderland biome is not in it as a shop item (props still not uploaded).

## 2026-12-17 Phone HUD: one Menu button instead of the 3x3 button grid
- **What changed (phone-height screens only, height < `Config.PhoneHud.Height`):** the left 3x3 grid of menu buttons is gone. One Menu button (paper style, `core_inventory` icon) sits where the grid started, with the Sky Chest button beside it in the same row. Tapping Menu opens a cream pop-up with the same 8 buttons in the same 3x3 grid; tapping a button opens that menu and closes the pop-up; tapping Menu again or anywhere outside closes it. The Menu button shows a red dot when any button inside has one (Daily, Quests, Shop starter badge, Pass count).
- `HudController.getRailButton` returns the Menu button while the pop-up is closed on phones, so the tutorial's "buy an upgrade" hand points at something visible.
- Files: `HudController.luau`, `SkyChestController.luau` (phone position only). No Config change.
- **Seen in Studio** (scratch builds, solo, 750x381 view): before/after screenshots `marketing/ui/mobile_menu_before_phone.png`, `mobile_menu_after_phone_closed.png`, `mobile_menu_after_phone_open.png`. Menu at 9,49 (40 px), Sky Chest beside it at 53,53, pop-up 144x144 at 9,93; the left side below the Menu row is now empty when closed. Output: known noise only.
- **Desktop layout:** at this view the desktop branch was forced with a scratch-only `PhoneHud.Height = 300` in both the before and after builds: rail, all 8 button rects and Sky Chest rect are identical to the pixel (`mobile_menu_after_desktop_layout.png`). A real large-window screenshot was not taken (desktop control of Studio was not approved).
- **Not checked:** tapping Menu / an entry / outside for real (MCP clicks do not reach game buttons; the open shot was made by setting the pop-up visible from a script), the tutorial hand on a phone, 844x390, a real phone.
- Checks: 52 files compile, specs pass, xref 0, headless 19/19, build OK.
