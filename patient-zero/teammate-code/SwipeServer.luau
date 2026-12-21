local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)
local InfectionZoneModule = require(ReplicatedStorage.ModulesRS.InfectionZoneModule)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local attackEvent = script:FindFirstChild("Attack")
local hitEvent = script:FindFirstChild("Hit")

local Particles = ReplicatedStorage.Particles
local effectsModule = require(ReplicatedStorage.ModulesRS.effectsModule)

local ApplyImpulse = ReplicatedStorage.Events.ApplyImpulse

attackEvent.OnServerEvent:Connect(function(plr)
	local swing = script:FindFirstChild("Swing"):Clone()
	effectsModule.emitParticleParent(Particles:FindFirstChild("BlueExplosion"), character:FindFirstChild("Left Arm"))
	swing.Parent = hrp
	swing:Play()
	swing.Ended:Once(function()
		swing:Destroy()
	end)
	
	task.spawn(function()
		for i = 1, 6, 1 do
			InfectionZoneModule.CreateInfectionPool(hrp.CFrame * CFrame.new(math.random(-12, 12), -4, -45), Vector3.new(0.5, 26, 26), 1, 0.2, 0.4)
			task.wait(0.04)
		end
	end)
end)

hitEvent.OnServerEvent:Connect(function(plr, affected:Model, intersection)
	local attack = script:FindFirstChild("Slap"):Clone()
	attack.Parent = hrp
	attack:Play()
	attack.Ended:Once(function()
		attack:Destroy()
	end)
	if game.Players:GetPlayerFromCharacter(affected) then
		if game.Players:GetPlayerFromCharacter(affected).Team == game:GetService("Teams").survivor then
			if affected:FindFirstChild("Humanoid") then
				local hum:Humanoid = affected:FindFirstChild("Humanoid")
				if game.Players:GetPlayerFromCharacter(affected) then
					local plr2 = game.Players:GetPlayerFromCharacter(affected)
					ApplyImpulse:FireClient(plr2, Vector3.new(humanoid.RootPart.CFrame.LookVector.X * 244, 250, humanoid.RootPart.CFrame.LookVector.Z * 244))
				else
					hum.RootPart:ApplyImpulse(Vector3.new(humanoid.RootPart.CFrame.LookVector.X * 244, 250, humanoid.RootPart.CFrame.LookVector.Z * 244))
				end
				effectsModule.emitParticleCFrame(Particles:FindFirstChild("BlueExplosion"), CFrame.new(intersection.X, intersection.Y, intersection.Z))
				hum:TakeDamage(10)
				hum:ChangeState(Enum.HumanoidStateType.Ragdoll)
			end
		end
	end
end)