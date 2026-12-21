local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteEvents = ReplicatedStorage.Events.RemoteEvents

local ServerStorage = game:GetService("ServerStorage")
local BindableEvents = ServerStorage.BindableEvents

local BitsAmount = ReplicatedStorage.GameStats.BitsAmount
local BitMultiplier = ReplicatedStorage.GameStats.BitMultiplier

local enemyDeath = ReplicatedStorage.Events.RemoteEvents.enemyDeath

RemoteEvents.ContainerSmashed.OnServerEvent:Connect(function(plr, container:Model)
	if container:GetAttribute("Smashed") == 0 then
		container:SetAttribute("Smashed", 1)
		local yield = math.random(3, 6) * BitMultiplier.Value
		
		container.Hitbox.CanCollide = false
		container.partiPart.ParticleEmitter:Emit(math.ceil(yield))

		container.Highlight.Enabled = false

		container.Can.CanCollide = false
		container.Can.Anchored = false
		container.Can:ApplyImpulse(Vector3.new(math.random(-500, 500), 700, math.random(-500, 500)))

		container.Lid.CanCollide = false
		container.Lid.Anchored = false
		container.Lid:ApplyImpulse(Vector3.new(math.random(-500, 500), 700, math.random(-500, 500)))

		container.Sounds:FindFirstChild("Smash"):Play()
		container.Sounds:FindFirstChild("BitSound"):Play()


		BitsAmount.Value += yield
	end
end)

RemoteEvents.BreakableSmashed.OnServerEvent:Connect(function(plr, breakable:Model)
	if breakable:GetAttribute("Broken") == 0 then
		breakable:SetAttribute("Broken", 1)

		breakable.PrimaryPart.CanCollide = false
		breakable.GarageDoor.Anchored = false
		breakable.GarageDoor.CanCollide = false
		breakable.GarageDoor:ApplyImpulse(Vector3.new(math.random(-500, 500), 700, math.random(-500, 500)))

		breakable.Sounds:FindFirstChild("Smash"):Play()
	end
end)

BindableEvents.EnemyKilled.Event:Connect(function(enemy:Model, module:ModuleScript)
	local req = require(module)
	local yield = math.random(req.YieldMin, req.YieldMax) * BitMultiplier.Value
	
	
	
	enemyDeath:FireAllClients()
	
	BitsAmount.Value += yield
	
	task.delay(3, function()
		enemy:Destroy()
	end)
end)

local spendMoney = ReplicatedStorage.Events.RemoteEvents.spendMoney

spendMoney.OnServerEvent:Connect(function(plr, cost)
	BitsAmount.Value -= cost
end)