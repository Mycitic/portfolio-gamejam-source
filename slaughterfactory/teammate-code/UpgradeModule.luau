local module = {}

function module.BuyUpgrade(upgrade:ModuleScript)
	upgrade:SetAttribute("Bought", 1)
	local req = require(upgrade)
	req.WhenBought()
	print("bought " .. req.UpgradeName)
end

return module
