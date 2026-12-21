local Upgrade = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)
local batModule = require(game.Players.LocalPlayer.PlayerGui.armSlop.batController)

Upgrade.UpgradeName = "Strong Arms"
Upgrade.UpgradeDescription = "Reduces endlag by 50%, animations may clip."
Upgrade.AppearsOn = 35
Upgrade.Cost = 500
Upgrade.Bought = false
Upgrade.Instance = script

function Upgrade.WhenBought()
	if Upgrade.Bought == false then
		Upgrade.Bought = true
		batModule.hEndlag = batModule.hEndlag * 0.5
		batModule.lEndlag = batModule.lEndlag * 0.5
	end
end

return Upgrade
