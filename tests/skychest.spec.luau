--!strict
-- Sky Chest odds and product id: the panel shows each weight as a percent, so they must sum to 100,
-- and the purchase prompt and the receipt handler must use the same product id.
local SkyChest = require(script.Parent.SkyChest)
local Config = require(script.Parent.Config)
local Catalog = require(script.Parent.Catalog)

local total = 0
for i, prize in SkyChest.Prizes do
	assert(prize.weight > 0 and prize.weight % 1 == 0, "prize " .. i .. " weight must be a positive integer")
	total += prize.weight
	if prize.kind == "skin" then
		assert(Catalog.byId(prize.skin) ~= nil, "skin prize " .. tostring(prize.skin) .. " missing from Catalog")
	else
		assert(prize.kind == "coins" or prize.kind == "gems" or prize.kind == "speed", "unknown prize kind " .. prize.kind)
	end
end
assert(total == 100, "weights sum to " .. total .. ", not 100")
assert(SkyChest.ProductId == Config.Ids.Products.wheelSpin, "SkyChest.ProductId differs from Config.Ids.Products.wheelSpin")
return "ok"
