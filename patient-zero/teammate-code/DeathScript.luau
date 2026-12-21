local ReplicatedStorage = game:GetService("ReplicatedStorage")
local events = ReplicatedStorage:FindFirstChild("Events")

local playerDead = events:FindFirstChild("PlayerDead")

playerDead.OnServerEvent:Connect(function(player)
	local char = player.Character
	local hum:Humanoid = char:FindFirstChild("Humanoid")
	local animator:Animator = hum:FindFirstChild("Animator")
	
	local deathAnim = animator:LoadAnimation(script:FindFirstChild("deathAnim"))
	local dead = animator:LoadAnimation(script:FindFirstChild("dead"))
	hum:ChangeState(Enum.HumanoidStateType.Dead)
	
	
	deathAnim:Play()
	for i, v in char:GetChildren() do
		if v:IsA("BaseScript") then
			v:Destroy()
		end
	end
	
	hum.EvaluateStateMachine = true
	hum.WalkSpeed = 0
	
	deathAnim.Stopped:Once(function()
		dead:Play()
	end)
	
	task.delay(1.5, function()
		player.Team = game:GetService("Teams").lobby
		player:LoadCharacterAsync()
	end)
end)