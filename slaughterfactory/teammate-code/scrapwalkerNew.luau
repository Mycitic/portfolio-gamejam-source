local enemy = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerStorage = game:GetService("ServerStorage")
local EnemyModule = require(ReplicatedStorage.Modules.EnemyModule)

enemy.Name = "Scrapwalker" -- the enemy name
enemy.DeathTip = "Hit or parry it." -- the tip given to the player after dying to this enemy
enemy.Health = 50 -- health
enemy.WalkSpeed = 20 -- walkspeed
enemy.SpawnStart = 1 -- what room number this enemy can start spawning at and after
enemy.SpawnEnd = 0 -- what room number this enemy stops spawning at and after.
enemy.EnemyType = "Melee"
enemy.YieldMin = 3
enemy.YieldMax = 6

function enemy.SpawnEnemy(atPoint:CFrame, inRoom:Model)
	local en = script:FindFirstChild("Enemy"):Clone()
	en.Parent = inRoom:WaitForChild("Enemies", 12)
	en:PivotTo(atPoint)
	EnemyModule.setupEnemy(en, script)
	en.AI.Enabled = true
end

return enemy
