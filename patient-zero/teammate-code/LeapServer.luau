local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)
local InfectionZoneModule = require(ReplicatedStorage.ModulesRS.InfectionZoneModule)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local landEvent = script:FindFirstChild("Land")
local changeStateEvent:RemoteEvent = character:FindFirstChild("ChangeStateEvent")

local params = OverlapParams.new()
params.FilterDescendantsInstances = {character}
params.FilterType = Enum.RaycastFilterType.Exclude

local Particles = ReplicatedStorage.Particles
local effectsModule = require(ReplicatedStorage.ModulesRS.effectsModule)

changeStateEvent.OnServerEvent:Connect(function(plr, st, tr)
	
	if st == "Leaping" and tr == true then
		local swsh = script:FindFirstChild("SwishSpin2"):Clone()
		swsh.Parent = hrp
		swsh:Play()

		swsh.Ended:Once(function()
			swsh:Destroy()
		end)
		task.delay(0.1, function()
			local jump = script:FindFirstChild("jump"):Clone()
			jump.Parent = hrp
			jump:Play()
			
			
			effectsModule.emitParticlePart(Particles:FindFirstChild("Crash"), Vector3.new(12, 0.5, 12), (hrp.CFrame + Vector3.new(0, -4, 0)).Position, 2)
			effectsModule.emitParticleParent(Particles:FindFirstChild("DustSmall"), hrp)
			
			local hitbox = RaycastModule.HitboxSphere(hrp.Position, Vector3.new(8, 8, 8), params)
			if hitbox ~= 0 then
				for i, v in hitbox do
					if game.Players:GetPlayerFromCharacter(v) then
						if game.Players:GetPlayerFromCharacter(v).Team == game:GetService("Teams").survivor then
							local hitHumanoid:Humanoid = v:FindFirstChild("Humanoid")
							local hitHRP = hitHumanoid.RootPart

							hitHumanoid:TakeDamage(10)
							hitHRP:ApplyImpulse(Vector3.new(hrp.CFrame.LookVector.X * 25, 86, hrp.CFrame.LookVector.Z * 25))
							hitHumanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
						end
					end
				end
			end

			jump.Ended:Once(function()
				jump:Destroy()
			end)
		end)
	end
end)

landEvent.OnServerEvent:Connect(function(plr)
	local impact = script:FindFirstChild("Impact"):Clone()
	impact.Parent = hrp
	impact:Play()
	
	
	impact.Ended:Once(function()
		impact:Destroy()
	end)
	
	task.delay(0.2, function()
		
		effectsModule.emitParticlePart(Particles:FindFirstChild("Crash"), Vector3.new(7, 0.5, 7), (hrp.CFrame + Vector3.new(0, -4, 0)).Position, 3)
		effectsModule.emitParticleParent(Particles:FindFirstChild("Dust"), hrp)
		effectsModule.emitParticlePart(Particles:FindFirstChild("BlueExplosion"), Vector3.new(21, 0.5, 21), (hrp.CFrame + Vector3.new(0, -4, 0)).Position, 7)

		local hitbox = RaycastModule.HitboxSphere(hrp.Position, Vector3.new(36, 36, 36), params)
		if hitbox ~= 0 then
			for i, v in hitbox do
				if game.Players:GetPlayerFromCharacter(v) then
					if game.Players:GetPlayerFromCharacter(v).Team == game:GetService("Teams").survivor then
						local hitHumanoid:Humanoid = v:FindFirstChild("Humanoid")
						local hitHRP = hitHumanoid.RootPart

						hitHumanoid:TakeDamage(30)
						hitHRP:ApplyImpulse(Vector3.new(hrp.CFrame.LookVector.X * 25, 111, hrp.CFrame.LookVector.Z * 25))
						hitHumanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
					end
				end
			end
		end
	end)
end)