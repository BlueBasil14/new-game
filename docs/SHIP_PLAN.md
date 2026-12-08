# Ship plan: Turf Loop live and earning by 2026-01-08

_Written 2026-12-07 by the lead. Detail for each step lives in `docs/LAUNCH_CHECKLIST.md`; this file only sets the order and the dates._

**Why these dates:** US schools break around Dec 19–20 and Roblox traffic peaks from then through New Year. Launching **Fri Dec 19** catches the whole holiday wave and leaves time for one content update and a data-driven fix pass before Jan 8.

## State on 2026-12-07
- All checks pass (51 files, specs, xref 0, headless 18/18). Every Critical/High security item is fixed in code; only headless-verified.
- Cloud place TurfLoop Main is at saved version 14 (codes + dash). **Never published.**
- Never done: a real purchase, two real accounts, a real phone, a person playing with sound.

## Two budgets, used every day
Both reset **Thursday 5:00 AM** (owner's time). Unused budget is lost, so spread it evenly.

| Budget | What runs on it | Daily pace |
|---|---|---|
| **Pro plan** (this Claude app: code, Studio, side sessions) | Code, Studio checks, side sessions, commits. Anything that needs this PC or Roblox Studio. | One batch (2 side sessions + one Studio pass) used ≈ 45% of a 5-hour window and ≈ 5% of the week (measured 2026-12-07). So about **3 batches a day**, each in its own 5-hour window (morning, afternoon, overnight), and never two batches in one window. |
| **Claude Duet** ($500/week) | Work that needs no Studio and no repo: store page copy, icon/thumbnail briefs and critiques, shorts scripts and captions, balance math, launch posts, reading player feedback after launch. Paste the result into the repo or chat here. | Use it every day; target about $70 per day. |

**Pace check:** each morning the lead reads the Pro weekly %. Target is about 14% per day so the week ends near 100% on Thursday. Behind means add a batch in the next free window. Ahead means drop the overnight batch.

**Duet task queue (owner pastes these into Duet):**
1. Store page: experience description, three title-card taglines, and 5 thumbnail concepts on the grey floor (briefs in `docs/CHATGPT_TASKS.md`).
2. Launch post texts for the codes PAPERIO, NEONRUSH, KINGME and BIGLOOP, one per short.
3. Review the prices in `docs/BALANCE.md` against similar Roblox games, and suggest changes.
4. After launch: paste the analytics numbers and get a day-by-day read on retention.

## Week 1 — Dec 7–13: make it launch-safe
| Who | Task |
|---|---|
| Owner | Creator Dashboard: check all passes/products exist with the right prices (2x Speed → 399). Create the **Fast Dash** pass (149) and send its id. |
| Owner | Play 10 min with sound on; say what feels wrong. |
| Owner + 1 friend | Two-account test in the cloud place (checklist A). |
| Lead | Phone layout pass at 750x381 (HUD, shop cards, daily, banner). |
| Lead | Capture moment critic round two + HUD pulse on capture (queue item 6). |
| Lead | Sky Chest purchase/save money review (queue item 8). |
| Lead | One real 9-Robux Skip Music purchase on a live private server, **with owner go-ahead**. |

## Week 2 — Dec 14–20: storefront and launch
| Who | Task |
|---|---|
| Lead | Icon, 3–5 thumbnails, 20–30 s gameplay video on the grey floor (checklist D). |
| Owner | Maturity questionnaire (**declare paid random items**), name, description, devices, 16 players, private servers on (checklist C). |
| Owner | **Publish Fri Dec 19.** Post the launch codes (PAPERIO, NEONRUSH, KINGME, BIGLOOP) with the first shorts. |
| Lead | Watch the first sessions' errors and analytics; hotfix and republish with migration. |

## Week 3 — Dec 21–27: grow
- Day 1–3: read D1 retention, under-60 s leavers, purchases (`docs/ALGORITHM_PLAN.md`).
- If D1 looks healthy: owner decides a small daily ad budget (owner's money, owner's call).
- Post one short a day from `marketing/videos` (best graded first).
- **Fri Dec 26:** switch on week-two content (`Config.WeekTwo.Start`, Crown Rush that weekend), republish, post CROWNRUSH.

## Week 4 — Dec 28–Jan 8: tune for money
- Fix the biggest drop-off the data shows (first-minute flow, shop prices, Starter Pack conversion).
- One more small update around New Year so the game reads as active.
- Jan 8: review revenue per player and retention; decide what comes next.

## What earns money here
Passes (VIP 399, 2x Speed 399, 2x Coins 249, Neon 199, Fast Dash 149, Skip Music 9), Starter Pack 79, gem packs, Sky Chest spins 39, Second Chance 15. With no players there are no sales, so weeks 2–3 (storefront, shorts, retention) matter more than more features.
