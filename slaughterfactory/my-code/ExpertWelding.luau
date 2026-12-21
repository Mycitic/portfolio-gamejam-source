local Upgrade = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)
local batModule = require(game.Players.LocalPlayer.PlayerGui.armSlop.batController)

Upgrade.UpgradeName = "Expert Welding"
Upgrade.UpgradeDescription = "2x damage; overkill much?"
Upgrade.AppearsOn = 75
Upgrade.Cost = 2500
Upgrade.Bought = false
Upgrade.Instance = script

function Upgrade.WhenBought()
	if Upgrade.Bought == false then
		Upgrade.Bought = true
		batModule.hDamage = batModule.hDamage * 2
		batModule.lDamage = batModule.lDamage * 2
	end
end

return Upgrade
