local Upgrade = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)
local batModule = require(game.Players.LocalPlayer.PlayerGui.armSlop.batController)

Upgrade.UpgradeName = "Reinforced Heart"
Upgrade.UpgradeDescription = "+100 Max Hp"
Upgrade.AppearsOn = 55
Upgrade.Cost = 1250
Upgrade.Bought = false
Upgrade.Instance = script

function Upgrade.WhenBought()
	if Upgrade.Bought == false then
		Upgrade.Bought = true
		game.Players.LocalPlayer.Character.hp.MaxHP.Value = game.Players.LocalPlayer.Character.hp.MaxHP.Value + 100
		game.Players.LocalPlayer.Character.hp.CurrentHP.Value = game.Players.LocalPlayer.Character.hp.MaxHP.Value
	end
end

return Upgrade
