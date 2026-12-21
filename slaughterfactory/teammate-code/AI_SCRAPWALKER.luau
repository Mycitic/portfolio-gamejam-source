local player = game.Players.LocalPlayer
local runService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ParticleModule = require(ReplicatedStorage.Modules.ParticleModule)
local Particles = ReplicatedStorage.Assets.Particles

local enemy = script.Parent

local HitboxModule = require(ReplicatedStorage.Modules.HitboxModule)

local sounds = enemy:WaitForChild("Sounds")

local Root = script.Parent:WaitForChild("HumanoidRootPart", 20)
local Humanoid = script.Parent.Humanoid
local Animator = Humanoid.Animator

local Animations = {
	Idle = Animator:LoadAnimation(script.Animations.Idle),
	Walk = Animator:LoadAnimation(script.Animations.Walk),
	AttackStart = Animator:LoadAnimation(script.Animations.AttackStart),
	Attack = Animator:LoadAnimation(script.Animations.Attack)
}

local plrChar = player.Character or player.CharacterAdded:Wait()
local plrHrp:BasePart = plrChar:WaitForChild("HumanoidRootPart", 12)

local plrHum:Humanoid = plrChar:WaitForChild("Humanoid", 12)

----- FUNCTIONS -----

local AttackDB = false
local AttackCD = 1.75
local attacking = false

local ogWalkspeed = Humanoid.WalkSpeed

local function Attack()
	Humanoid.WalkSpeed = 0
	AttackDB = true
	attacking = true
	
	Animations.Walk:Stop()
	Animations.Idle:Stop()
	
	sounds:FindFirstChild("AttackIndicator"):Play()
	
	ParticleModule.SpawnParticle(Particles.HeavyChargeIndicator, 2, enemy["Right Arm"].Position)
	
	enemy.HumanoidRootPart:ApplyImpulse(-Root.CFrame.LookVector * 90)
	
	Animations.AttackStart:Play()
	
	Animations.AttackStart.Stopped:Once(function()
		
		sounds:FindFirstChild("Attack"):Play()
		Animations.Attack:Play(0, 1, 0.5)
		
		enemy.HumanoidRootPart:ApplyImpulse(Root.CFrame.LookVector * 180)
		HitboxModule.CreateHitbox(Root.CFrame, Root, enemy, Enum.PartType.Block, Vector3.new(6, 6, 12), true, 0.35, 25)
		
		task.delay(1, function()
			Humanoid.WalkSpeed = ogWalkspeed
			attacking = false
			task.delay(AttackCD, function()
				AttackDB = false
			end)
		end)
	end)
end

task.spawn(function()
	while task.wait(0.05) do
		if Humanoid.Health > 0 then
			local distance = (Root.Position - plrHrp.Position).Magnitude

			if distance <= 50 then
				--print("in pos")
				Humanoid:MoveTo(plrHrp.Position, plrHrp)
			end

			if distance <= 15 then
				if AttackDB == false then
					Attack()
				end
			end
		end
	end

end)

task.spawn(function()
	while task.wait(0.05) do
		if attacking == false then
			if Root.AssemblyLinearVelocity.Magnitude > 3 then
				if Animations.Walk.IsPlaying == false then
					print("walking")
					Animations.Idle:Stop()
					Animations.Walk:Play(0.5)
				end
			else
				if Animations.Idle.IsPlaying == false then
					print("idle")
					Animations.Walk:Stop()
					Animations.Idle:Play(0.5)
				end
			end
		end
	end
end)

Animations.Walk:GetMarkerReachedSignal("Step"):Connect(function()
	local num = math.random(1, 2)
	if num == 1 then
		sounds:FindFirstChild("step1"):Play()
	else
		sounds:FindFirstChild("step2"):Play()
	end
end)