local enemy = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerStorage = game:GetService("ServerStorage")
local EnemyModule = require(ReplicatedStorage.Modules.EnemyModule)

enemy.Name = "Tower" -- the enemy name
enemy.DeathTip = "Hit it, or parry its bullet." -- the tip given to the player after dying to this enemy
enemy.Health = 35 -- health
enemy.WalkSpeed = 0 -- walkspeed
enemy.SpawnStart = 5 -- what room number this enemy can start spawning at and after
enemy.SpawnEnd = 0 -- what room number this enemy stops spawning at and after.
enemy.EnemyType = "Ranged"
enemy.YieldMin = 2
enemy.YieldMax = 4

function enemy.SpawnEnemy(atPoint:CFrame, inRoom:Model)
	local en = script:FindFirstChild("Enemy"):Clone()
	en.Parent = inRoom:WaitForChild("Enemies", 12)
	en:PivotTo(atPoint)
	EnemyModule.setupEnemy(en, script)
	en.AI.Enabled = true
end

return enemy
