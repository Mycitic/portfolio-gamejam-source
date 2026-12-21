local currentHP = script:WaitForChild("CurrentHP")
local maxHP = script:WaitForChild("MaxHP")
local character = script.Parent

local plr = game.Players.LocalPlayer

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShakeModule = require(ReplicatedStorage.Modules.ShakeModule)

local oldHealth = currentHP.Value

local MusicModule = require(ReplicatedStorage.Modules.MusicModule)


currentHP.Changed:Connect(function()
	local player:Player = game.Players:GetPlayerFromCharacter(character)
	currentHP.Value = math.clamp(currentHP.Value, 0, maxHP.Value)
	if currentHP.Value < oldHealth then
		local s = script.sounds:GetChildren()
		s[math.random(1, #s)]:Play()
		ShakeModule.Shake(plr, 0.355, 0.065, 0.15)
	end
	player.PlayerGui.hp.hp.hpText.Text = currentHP.Value
	if currentHP.Value <= 0 then
		warn("YOU DIED")
		player.PlayerGui.Death.Enabled = true
		player.PlayerGui.Death.retryFrame.RetryButton.Visible = true
		for i, v in workspace:GetDescendants() do
			if v:IsA("Sound") then
				v:Stop()
				MusicModule.StopAll()
				player.PlayerGui.Death:FindFirstChild("Oof"):Play()
			end
		end
		
		local enemyThatKilled = require(script.LastDamage.Value)
		--player.PlayerGui.Death.EnemyDeath.DeathReason.Text = "DIED TO: " .. enemyThatKilled.Name
		--player.PlayerGui.Death.EnemyDeath.EnemyTip.Text = enemyThatKilled.DeathTip
		--player.PlayerGui.Death.EnemyDeath.RunStats.HighestLevel.Text = "REACHED: " .. tostring(ReplicatedStorage.GameStats.CurrentRooms.Value)
		--player.PlayerGui.Death.EnemyDeath.RunStats.HighestBits.Text = "BITS AT DEATH: " .. tostring(ReplicatedStorage.GameStats.BitsAmount.Value)
		--player.PlayerGui.Death.EnemyDeath.RunStats.SuperiorEnemiesSurvived.Text = "NONE"
		--player.PlayerGui.Death.EnemyDeath.RunStats.EnemiesKilled.Text = tostring(ReplicatedStorage.GameStats.KilledEnemies.Value)
		player.PlayerGui.armSlop.Enabled = false
		game.ReplicatedStorage.Events.RemoteEvents.Player_Died:FireServer()
		warn("player dead")
	end
end)
