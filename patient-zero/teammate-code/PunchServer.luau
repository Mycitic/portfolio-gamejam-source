local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local attackEvent = script:FindFirstChild("Attack")
local hitEvent = script:FindFirstChild("Hit")

attackEvent.OnServerEvent:Connect(function(plr)
	local swing = script:FindFirstChild("Swing"):Clone()
	swing.Parent = hrp
	swing:Play()
	swing.Ended:Once(function()
		swing:Destroy()
	end)
end)

hitEvent.OnServerEvent:Connect(function(plr, affected:Model)
	local attack = script:FindFirstChild("FunnyPunch"):Clone()
	attack.Parent = hrp
	attack:Play()
	attack.Ended:Once(function()
		attack:Destroy()
	end)
	
	if game.Players:GetPlayerFromCharacter(affected) then
		if game.Players:GetPlayerFromCharacter(affected).Team == game:GetService("Teams").survivor then
			if affected:FindFirstChild("Humanoid") then
				local hum:Humanoid = affected:FindFirstChild("Humanoid")
				hum:TakeDamage(3)
				hum.RootPart:ApplyImpulse(Vector3.new(humanoid.RootPart.CFrame.LookVector.X * 1255, 955, humanoid.RootPart.CFrame.LookVector.Z * 1255))
				hum:ChangeState(Enum.HumanoidStateType.FallingDown)
				affected:SetAttribute("InfectionLevel", affected:GetAttribute("InfectionLevel") + 5)
			end
		end
	end
end)