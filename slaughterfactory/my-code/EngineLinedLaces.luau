local Upgrade = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)

Upgrade.UpgradeName = "Engine-Lined Laces"
Upgrade.UpgradeDescription = "+50% movement speed."
Upgrade.AppearsOn = 15
Upgrade.Cost = 250
Upgrade.Bought = false
Upgrade.Instance = script

function Upgrade.WhenBought()
	if Upgrade.Bought == false then
	Upgrade.Bought = true
		game.Players.LocalPlayer.Character:WaitForChild("ControllerManager").BaseMoveSpeed = game.Players.LocalPlayer.Character:WaitForChild("ControllerManager").BaseMoveSpeed * 1.50
	end
end

return Upgrade
