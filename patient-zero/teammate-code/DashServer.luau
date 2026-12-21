local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)
local InfectionZoneModule = require(ReplicatedStorage.ModulesRS.InfectionZoneModule)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local dashEvent = script:FindFirstChild("Dash")
local hitEvent = script:FindFirstChild("Hit")
local endEvent = script:FindFirstChild("End")
local changeStateEvent:RemoteEvent = character:FindFirstChild("ChangeStateEvent")

local params = OverlapParams.new()
params.FilterDescendantsInstances = {character}
params.FilterType = Enum.RaycastFilterType.Exclude

local ApplyImpulse = ReplicatedStorage.Events.ApplyImpulse

local effectsModule = require(ReplicatedStorage.ModulesRS.effectsModule)
local Particles = ReplicatedStorage.Particles

changeStateEvent.OnServerEvent:Connect(function(plr, stateName, boolean)
	if stateName == "Dashing" and boolean == true then
		local startSound = script:FindFirstChild("StartSound"):Clone()
		startSound.Parent = hrp
		startSound:Play()
		
		startSound.Ended:Once(function()
			startSound:Destroy()
		end)
	end
end)

dashEvent.OnServerEvent:Connect(function(plr)
	local deb = script:FindFirstChild("DebrisSound"):Clone()
	deb.Parent = hrp
	deb:Play()

	deb.Ended:Once(function()
		deb:Destroy()
	end)
	local das = script:FindFirstChild("DashSound"):Clone()
	das.Parent = hrp
	das:Play()

	das.Ended:Once(function()
		das:Destroy()
	end)
	
	effectsModule.emitParticlePart(Particles:FindFirstChild("Crash"), Vector3.new(24, 0.5, 24), (hrp.CFrame + Vector3.new(0, -4, 0)).Position, 4)
	effectsModule.emitParticleParent(Particles:FindFirstChild("Dust"), hrp)
	effectsModule.emitParticleCFrame(Particles:FindFirstChild("Dust"), hrp.CFrame)
	
	local hitbox = RaycastModule.HitboxSphere(hrp.Position, Vector3.new(20, 20, 20), params)
	if hitbox ~= 0 then
		for i, v in hitbox do
			
			if game.Players:GetPlayerFromCharacter(v) then
				if game.Players:GetPlayerFromCharacter(v).Team == game:GetService("Teams").survivor then
					local hitHumanoid:Humanoid = v:FindFirstChild("Humanoid")
					local hitHRP = hitHumanoid.RootPart

					hitHumanoid:TakeDamage(5)

					if game.Players:GetPlayerFromCharacter(v) then
						local plr2 = game.Players:GetPlayerFromCharacter(v)
						ApplyImpulse:FireClient(plr2, Vector3.new(hrp.CFrame.LookVector.X * 50, 250, hrp.CFrame.LookVector.Z * 50))
					else
						hitHRP:ApplyImpulse(Vector3.new(hrp.CFrame.LookVector.X * 50, 250, hrp.CFrame.LookVector.Z * 50))
					end

					hitHumanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
				end
			end
		end
	end
end)


hitEvent.OnServerEvent:Connect(function(plr, affected:Model, intersection)
	print("boo")
	print(affected:GetFullName())
	if game.Players:GetPlayerFromCharacter(affected) then
		if game.Players:GetPlayerFromCharacter(affected).Team == game:GetService("Teams").survivor then
			local affHumanoid:Humanoid = nil
			if affected:IsA("Player") then
				error("wtf why are you a player affected")
			end
			if affected:FindFirstChild("Humanoid") then
				print("got humanoid")
				affHumanoid = affected:FindFirstChild("Humanoid")
			else
				warn("no humanoid")
				for i, v in affected:GetChildren() do
					if v.Name == "Humanoid" then
						print("for some reason it didnt wanna get it")
						print(v.ClassName)
						affHumanoid = v
					end
				end
			end
			local affHRP = affected:FindFirstChild("HumanoidRootPart")

			local imp = script:FindFirstChild("Impact"):Clone()
			imp.Parent = affHRP
			imp:Play()

			imp.Ended:Once(function()
				imp:Destroy()
			end)

			InfectionZoneModule.CreateInfectionPool(hrp.CFrame * CFrame.new(0, -4, 0), Vector3.new(0.5, 11, 11), 1, 0.01, 4)

			affHumanoid:TakeDamage(2)
			if game.Players:GetPlayerFromCharacter(affected) then
				local plr2 = game.Players:GetPlayerFromCharacter(affected)
				ApplyImpulse:FireClient(plr2, Vector3.new(hrp.CFrame.LookVector.X * 250, 250, hrp.CFrame.LookVector.Z * 250))
			else
				affHRP:ApplyImpulse(Vector3.new(hrp.CFrame.LookVector.X * 250, 250, hrp.CFrame.LookVector.Z * 250))
			end
			affHumanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
		end
	end
end)

endEvent.OnServerEvent:Connect(function(plr)
	local en = script:FindFirstChild("EndSound"):Clone()
	en.Parent = hrp
	en:Play()

	en.Ended:Once(function()
		en:Destroy()
	end)
	
	InfectionZoneModule.CreateInfectionExplosion(hrp.Position, Vector3.new(14, 14, 14), 16, character)
	effectsModule.emitParticlePart(Particles:FindFirstChild("Crash"), Vector3.new(24, 0.5, 24), (hrp.CFrame + Vector3.new(0, -4, 0)).Position, 6)
	effectsModule.emitParticleParent(Particles:FindFirstChild("Dust"), hrp)
	effectsModule.emitParticleCFrame(Particles:FindFirstChild("Dust"), hrp.CFrame)
	effectsModule.emitParticleCFrame(Particles:FindFirstChild("BlueExplosion"), hrp.CFrame)
	
	local hitbox = RaycastModule.HitboxSphere(hrp.Position, Vector3.new(20, 20, 20), params)
	if hitbox ~= 0 then
		for i, v in hitbox do
			if game.Players:GetPlayerFromCharacter(v) then
				if game.Players:GetPlayerFromCharacter(v).Team == game:GetService("Teams").survivor then
					local hitHumanoid:Humanoid = v:FindFirstChild("Humanoid")
					local hitHRP = hitHumanoid.RootPart

					hitHumanoid:TakeDamage(3)
					if game.Players:GetPlayerFromCharacter(v) then
						local plr2 = game.Players:GetPlayerFromCharacter(v)
						ApplyImpulse:FireClient(plr2, Vector3.new(hrp.CFrame.LookVector.X * 50, 250, hrp.CFrame.LookVector.Z * 50))
					else
						hitHRP:ApplyImpulse(Vector3.new(hrp.CFrame.LookVector.X * 50, 250, hrp.CFrame.LookVector.Z * 50))
					end
					hitHumanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
				end
			end
		end 
	end
end)