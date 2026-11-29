-- (q) dash: server moves the runner Config.Dash.Cells forward, the sim walks the line (trail), the cooldown is
-- enforced server-side, Fast Dash shortens it, and a dash is never treated as a speed hack.
H.boot()
H.run(1)
local env = H.S.env
local Config = H.shared("Config")
local Arena = H.svc("ArenaService")
local Econ = H.svc("EconomyService")
local sim = Arena.sim
local GRID = Config.Arena.GridSize

local p = H.addPlayer({ userId = 901, name = "Dasher" })
H.runUntil(function()
	return Arena.runnerIdOf(p) ~= 0
end, 10, "runner")
H.run(0.8) -- spawn teleport landed and exempt window over
local r = sim:runner(Arena.runnerIdOf(p))
local sx, sy = r.x, r.y
local dirX = if sx < GRID / 2 then 1 else -1
local pos = H.pos(p)
H.character(p):PivotTo(env.CFrame.new(pos, pos + env.Vector3.new(dirX, 0, 0)))

local ok, res = H.invoke(p, "Dash")
H.check(ok == true and type(res) == "table", "dash refused: %s", tostring(res))
H.run(0.6)
H.eq(r.x, sx + dirX * Config.Dash.Cells, "dash target x")
H.eq(r.y, sy, "dash target y")
H.check(r.alive, "runner died from its own dash")
H.check(#H.S.kicks == 0, "dash counted as a speed hack (kicked)")

H.run(0.2)
local ok2, res2 = H.invoke(p, "Dash")
H.check(ok2 == false and res2 == "cooldown", "second dash inside cooldown: %s,%s", tostring(ok2), tostring(res2))

-- Fast Dash applies immediately to the running cooldown.
Econ.setPassOwned(p, "fastDash", true)
H.run(Config.Dash.PassCooldown + 0.2)
local x0 = r.x
pos = H.pos(p)
H.character(p):PivotTo(env.CFrame.new(pos, pos + env.Vector3.new(-dirX, 0, 0)))
local ok3, res3 = H.invoke(p, "Dash")
H.check(ok3 == true, "Fast Dash owner refused after PassCooldown: %s", tostring(res3))
H.run(0.6)
H.eq(r.x, x0 - dirX * Config.Dash.Cells, "second dash target x")
H.check(#H.S.kicks == 0, "second dash kicked")
