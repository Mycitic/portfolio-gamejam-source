local player = game.Players.LocalPlayer
local runService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ParticleModule = require(ReplicatedStorage.Modules.ParticleModule)
local Particles = ReplicatedStorage.Assets.Particles

local HitboxModule = require(ReplicatedStorage.Modules.HitboxModule)

local Assets = ReplicatedStorage.Assets

local enemy = script.Parent

local sounds = enemy:WaitForChild("Sounds")

local Root = script.Parent:WaitForChild("HumanoidRootPart", 20)
local Humanoid = script.Parent.Humanoid
local Animator = Humanoid.Animator

local Animations = {
	Idle = Animator:LoadAnimation(script.Animations.Idle),
	ShootStart = Animator:LoadAnimation(script.Animations.ShootStart),
	Shoot = Animator:LoadAnimation(script.Animations.Shoot),
}

local plrChar = player.Character or player.CharacterAdded:Wait()
local plrHrp:BasePart = plrChar:WaitForChild("HumanoidRootPart", 12)

local plrHum:Humanoid = plrChar:WaitForChild("Humanoid", 12)

----- FUNCTIONS -----

local shootDB = false
local shootCD = 2.75
local shooting = false

local inDistance = false

local ogWalkspeed = Humanoid.WalkSpeed
local function shoot()
	shooting = true
	shootDB = true
	sounds:FindFirstChild("Shoot_Charge"):Play()
	Animations.ShootStart:Play(0.1)
	
	task.delay(shootCD, function()
		shootDB = false
		shootCD = Random.new():NextNumber(2.75, 4.75)
	end)
	
	Animations.ShootStart.Stopped:Once(function()
		sounds:FindFirstChild("Laser_Layer1"):Play()
		sounds:FindFirstChild("Laser_Layer2"):Play()
		sounds:FindFirstChild("Laser_Layer3"):Play()
		Animations.Shoot:Play()
		ParticleModule.SpawnParticle(Particles.HitGlow, 1, enemy.shootPart.Position)
		ParticleModule.SpawnParticle(Particles.HitHuge, 1, enemy.shootPart.Position)
		
		local bullet = Assets:FindFirstChild("Projectiles").projectile:Clone()
		bullet.Parent = workspace
		bullet.Anchored = false
		bullet.CFrame = enemy.shootPart.CFrame
		bullet.CanCollide = false
		local att = Instance.new("Attachment")
		att.Parent = bullet
		
		local vel = Instance.new("LinearVelocity")
		vel.Parent = bullet
		vel.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		vel.Attachment0 = att
		vel.VectorVelocity = Vector3.new(enemy.shootPart.CFrame.LookVector.X * 42.5, 0, enemy.shootPart.CFrame.LookVector.Z * 42.5)
		
		shooting = false
		
		local connection
		
		connection = bullet.Touched:Connect(function(otherpart)
			if otherpart.CanCollide == true then
				if otherpart.Parent ~= enemy then
					sounds:FindFirstChild("Laser_Layer2"):Play()
					HitboxModule.CreateHitbox(bullet.CFrame, nil, enemy, Enum.PartType.Ball, Vector3.new(5, 5, 5), true, 0.5, 15)
					bullet:Destroy()
				end
			end
		end)
		
		task.delay(5, function()
			bullet:Destroy()
		end)
		
	end)
end

task.spawn(function()
	while task.wait(0.05) do
		if Humanoid.Health > 0 then
			local distance = (Root.Position - plrHrp.Position).Magnitude

			if distance <= 150 then
				if inDistance == false then
					inDistance = true
				else
					enemy.PrimaryPart.CFrame = CFrame.lookAt(enemy.PrimaryPart.Position, plrHrp.Position)

					if shootDB == false then
						shoot()
					end
				end
			end
		end
	end

end)

Animations.Idle:Play(0.5)