# Morning summary, Saturday 2026-12-12 (day batch)

Everything is saved and pushed. Nothing was published or uploaded to your store page.

## Turf Loop: what got done
1. **Store thumbnails** are ready to choose from in `marketing/thumbnails/`, made from real gameplay with big captions.
   - My pick for #1 is `thumb_4_hero_run.png`: your runner, close up, with a glowing loop behind it.
   - Then `thumb_1_close_the_loop.png`, `thumb_2_take_the_map.png` and `thumb_5_hero_turf.png`.
   - `thumb_3_cut_their_trail.png` shows one of your friends' avatars, so ask them before using it.
2. **Store page text** is written: `docs/STORE_PAGE.md` has the description, a tagline ("Loop it. Own it. Don't get cut."), the thumbnail order, and one post text for each launch code.
3. **New Year update** is built and switched off. When it is turned on:
   - Two new shop items, Midnight Gold and Firework Fuse, go on sale and lead the Featured row for a week.
   - A new code, NEWYEAR, gives 30 gems and an exclusive Countdown skin.
   - I'll turn it on around Dec 30 – Jan 1.
   - *Seen working in Studio.*
4. **Fewer "X is the King!" pop-ups.** Bots passed the crown back and forth and stacked three pop-ups in a few seconds. Now other players' crowns are announced at most every 15 seconds; yours always shows. *Not yet seen in a live crown change.*
5. **Phone pop-ups are narrower** so they don't touch the Crowns counter. *Not seen at phone size yet.*
6. **Real-speed capture clip** so you can judge the stars and camera shake: `marketing/thumbnails/capture_realspeed_v1.mp4`, 17 seconds. Your runner steals blue turf, closes the loop for "BIG CAPTURE!" and the coins count up.
7. **The cloud place (TurfLoop Main) has all of today's work** (saved version 16). Not published.

## New game: Balloon Rush (started today, first playable version done)
In the `new game/balloon-rush` folder:
- **How it plays:** hold click, Space or PUMP to inflate your balloon and rise. The higher you are, the more coins per second; air leaks, so you keep pumping.
- **Five sky layers** (Meadow, Clouds, Storm, Aurora, Space), each with a first-visit coin bonus.
- **Four upgrades, rebirth for a x1.5 coin boost, and darts** to pop nearby balloons. A popped player parachutes down and drops coins.
- **Six bots** keep a solo server busy.
- **Seen in Studio by its session:**
  - Rising and earning; buying upgrades.
  - Getting popped by a bot.
  - All five layers.
  - Rebirth and sound effects.
  - Screenshots are in `balloon-rush/docs/screens/`.
- **I reran its checks myself:** everything compiles, the rules tests pass, and 5 of 5 server scenarios pass.
- **Not yet:** music, game passes (ids are 0 until you create them), a phone, two real players. It's local only, not on Roblox.
- Its own write-up is at the top of `balloon-rush/docs/PROGRESS.md`.

## Not done / blocked
- A 20–30 second gameplay video with a bot getting cut. Two scripted attempts failed, so it is easier if you play and record it.
- Nothing is broken. All Turf Loop checks pass.

## Your to-dos (unchanged, this week first)
1. Creator Dashboard: check pass and product prices (2x Speed should be 399). Create the **Fast Dash** pass (149) and send its id.
2. Pick the store thumbnails, upload them, and paste the description from `docs/STORE_PAGE.md`.
3. Play 10 minutes with sound on and watch `capture_realspeed_v1.mp4`. Are the stars too big? Is the camera shake right?
4. Two-account test with a friend.
5. Go-ahead for one real 9-Robux Skip Music purchase on a private server.
6. Next week: Maturity questionnaire (declare paid random items), devices, 16 players, private servers on. **Publish Friday Dec 19** and post the launch codes.
