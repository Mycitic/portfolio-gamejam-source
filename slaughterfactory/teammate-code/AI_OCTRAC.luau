local player = game.Players.LocalPlayer
local runService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ParticleModule = require(ReplicatedStorage.Modules.ParticleModule)
local Particles = ReplicatedStorage.Assets.Particles


local ShakeModule = require(ReplicatedStorage.Modules.ShakeModule)

local enemy = script.Parent

local HitboxModule = require(ReplicatedStorage.Modules.HitboxModule)

local sounds = enemy:WaitForChild("Sounds")

local Root = script.Parent:WaitForChild("HumanoidRootPart", 20)
local Humanoid = script.Parent.Humanoid
local Animator = Humanoid.Animator

local Animations = {
	Walk = Animator:LoadAnimation(script.Animations.Walk),
	AttackStart = Animator:LoadAnimation(script.Animations.AttackStart),
	Attack = Animator:LoadAnimation(script.Animations.Attack)
}

local plrChar = player.Character or player.CharacterAdded:Wait()
local plrHrp:BasePart = plrChar:WaitForChild("HumanoidRootPart", 12)

local plrHum:Humanoid = plrChar:WaitForChild("Humanoid", 12)

----- FUNCTIONS -----

local AttackDB = false
local AttackCD = Random.new():NextNumber(3.5, 5.5)
local attacking = false

local ogWalkspeed = Humanoid.WalkSpeed

local function Attack()
	Humanoid.WalkSpeed = 0
	AttackDB = true
	attacking = true
	
	Animations.Walk:Stop()
	
	sounds:FindFirstChild("attackIndicator"):Play()
	sounds:FindFirstChild("attackStart"):Play()
	
	ParticleModule.SpawnParticle(Particles.HitHuge, 4, enemy.HumanoidRootPart.Position)
	
	enemy.HumanoidRootPart:ApplyImpulse(-Root.CFrame.LookVector * 100)
	
	Animations.AttackStart:Play(1, 1, 0.35)
	
	Animations.AttackStart.Stopped:Once(function()
		
		sounds:FindFirstChild("attackFull"):Play()
		Animations.Attack:Play(0, 1, 1)
	
		
		enemy.HumanoidRootPart:ApplyImpulse(Root.CFrame.LookVector * 135)
		ParticleModule.SpawnParticle(Particles.SparkBig, 15, enemy.HumanoidRootPart.Position)
		ParticleModule.SpawnParticle(Particles.HitGlow, 15, enemy.HumanoidRootPart.Position)
		HitboxModule.CreateHitbox(Root.CFrame, Root, enemy, Enum.PartType.Block, Vector3.new(18, 8, 18), false, 0, 50)
		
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

			if distance <= 75 then
				--print("in pos")
				Humanoid:MoveTo(plrHrp.Position, plrHrp)
			end

			if distance <= 25 then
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
					Animations.Walk:Play(0.5)
					if sounds:FindFirstChild("walking").Playing == false then
						sounds:FindFirstChild("walking"):Play()
					end
				end
			else
				print("idle")
				sounds:FindFirstChild("walking"):Stop()
				Animations.Walk:Stop()
			end
		end
	end
end)