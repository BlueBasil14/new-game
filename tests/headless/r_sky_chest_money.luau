-- (r) Sky Chest paid spin money path: receipt idempotency under save failure, and paid credit and
-- spin result surviving a server restart without being lost or doubled.
H.boot({ jobId = "job-R1" })
H.run(1)
local Config = H.shared("Config")
local Arena = H.svc("ArenaService")
local Data = H.svc("DataService")
local G = H.Enum.ProductPurchaseDecision.PurchaseGranted
local NP = H.Enum.ProductPurchaseDecision.NotProcessedYet
local p = H.addPlayer({ userId = 707, name = "Spinner" })
p:SetAttribute("PaidRestricted", false)
H.runUntil(function() return Arena.runnerIdOf(p) ~= 0 end, 10, "runner")
local function receipt(pid)
	return H.processReceipt({ PlayerId = 707, ProductId = Config.Ids.Products.wheelSpin, PurchaseId = pid, CurrencySpent = 39 })
end
-- A failed save must leave the receipt pending, and retries must never add a second credit.
local realSave = Data.save
Data.save = function() return false end
H.eq(receipt("SPIN_A"), NP, "failed save acknowledged")
H.eq(receipt("SPIN_A"), NP, "unsaved retry acknowledged")
Data.save = function() error("injected save failure") end
H.eq(receipt("SPIN_A"), NP, "throwing save acknowledged")
H.eq(Data.get(p).wheelPaid, 1, "retries added extra credits")
Data.save = realSave
H.eq(receipt("SPIN_A"), G, "retry after recovery not granted")
H.eq(Data.get(p).wheelPaid, 1, "recovered retry added a credit")
local stored = H.M.dsBacking.stores["PlayerData_v1/global"]["u_707"]
H.check(stored.wheelPaid == 1 and table.find(stored.receipts, "SPIN_A") ~= nil, "credit and receipt not persisted together")
-- Spend the credit: the decrement and the prize are saved together.
H.run(0.2)
local gems0, coins0 = Data.get(p).gems, Data.get(p).coins
local ok, reward = H.invoke(p, "SkyChest", "spin")
H.check(ok and reward.paid == 0, "paid spin failed")
H.check(not H.invoke(p, "SkyChest", "spin"), "second spin on one credit")
stored = H.M.dsBacking.stores["PlayerData_v1/global"]["u_707"]
H.eq(stored.wheelPaid, 0, "spent credit not saved")
H.check(stored.gems ~= gems0 or stored.coins ~= coins0 or stored.speedBoostUntil > 0 or stored.owned.sky_blue, "prize not saved with the spend")
local after = { gems = stored.gems, coins = stored.coins }
-- A late duplicate delivery of the same receipt after spending must not restore the credit.
H.eq(receipt("SPIN_A"), G, "late duplicate not acknowledged")
H.eq(Data.get(p).wheelPaid, 0, "late duplicate restored a credit")
H.removePlayer(p)
H.run(2)
H.check(H.shutdown(), "shutdown did not finish")
-- Rejoin on a new server: nothing lost, nothing doubled.
H.boot({ jobId = "job-R2" })
H.run(1)
Arena = H.svc("ArenaService")
Data = H.svc("DataService")
local p2 = H.addPlayer({ userId = 707, name = "Spinner" })
H.runUntil(function() return Arena.runnerIdOf(p2) ~= 0 or #H.S.kicks > 0 end, 30, "rejoin")
H.eq(#H.S.kicks, 0, "kicked on rejoin")
H.eq(Data.get(p2).wheelPaid, 0, "credit came back after rejoin")
H.eq(Data.get(p2).gems, after.gems, "gems changed across rejoin")
H.eq(Data.get(p2).coins, after.coins, "coins changed across rejoin")
H.eq(H.processReceipt({ PlayerId = 707, ProductId = H.shared("Config").Ids.Products.wheelSpin, PurchaseId = "SPIN_A", CurrencySpent = 39 }), G, "receipt replay on new server")
H.eq(Data.get(p2).wheelPaid, 0, "receipt replay on new server granted again")
