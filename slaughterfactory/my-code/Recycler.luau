local Upgrade = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)

Upgrade.UpgradeName = "Recycler"
Upgrade.UpgradeDescription = "Heal 2 HP per enemy kill."
Upgrade.AppearsOn = 15
Upgrade.Cost = 75
Upgrade.Bought = false
Upgrade.Instance = script

function Upgrade.WhenBought()
	if Upgrade.Bought == false then
		Upgrade.Bought = true
		local scriptClone = script:Clone()
		scriptClone.Parent = game.Players.LocalPlayer.Character
	end
end

game.ReplicatedStorage.Events.RemoteEvents.enemyDeath.OnClientEvent:Connect(function()
	if Upgrade.Bought then
		game.Players.LocalPlayer.Character.hp.CurrentHP.Value = game.Players.LocalPlayer.Character.hp.CurrentHP.Value + 2
	end
end)

return Upgrade
