local enemy = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerStorage = game:GetService("ServerStorage")
local EnemyModule = require(ReplicatedStorage.Modules.EnemyModule)

enemy.Name = "Octract" -- the enemy name
enemy.DeathTip = "dodge its unparryable attack, then hit it." -- the tip given to the player after dying to this enemy
enemy.Health = 250 -- health
enemy.WalkSpeed = 9 -- walkspeed
enemy.SpawnStart = 10 -- what room number this enemy can start spawning at and after
enemy.SpawnEnd = 0 -- what room number this enemy stops spawning at and after.
enemy.EnemyType = "Melee"
enemy.YieldMin = 9
enemy.YieldMax = 17

function enemy.SpawnEnemy(atPoint:CFrame, inRoom:Model)
	local en = script:FindFirstChild("Enemy"):Clone()
	en.Parent = inRoom:WaitForChild("Enemies", 12)
	en:PivotTo(atPoint)
	EnemyModule.setupEnemy(en, script)
	en.AI.Enabled = true
end

return enemy
