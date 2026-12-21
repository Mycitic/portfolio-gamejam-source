local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local playersTouching = {}

local zone = script.Parent
local Infection = script:FindFirstChild("Infection").Value
local Lifetime = script:FindFirstChild("Lifetime").Value
local Interval = script:FindFirstChild("Interval").Value
local Size = script:FindFirstChild("Size").Value

local ltInfo = TweenInfo.new(Lifetime, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local beginInfo = TweenInfo.new(0.3, Enum.EasingStyle.Circular, Enum.EasingDirection.Out)
local beginTween = TweenService:Create(zone, beginInfo, {Size = Size})
local lifetimeTween = TweenService:Create(zone, ltInfo, {Size = Vector3.zero})

zone.Size = Vector3.zero
print("starting")

beginTween:Play()
beginTween.Completed:Connect(function()
	lifetimeTween:Play()
end)

Debris:AddItem(zone, Lifetime + beginInfo.Time)

script.Parent.Touched:Connect(function(part)
	playersTouching[part] = true
end)

script.Parent.TouchEnded:Connect(function(part)
	playersTouching[part] = nil
end)

while task.wait(Interval) do
	local infect: {[Humanoid]: boolean} = {}
	for survivor, _ in playersTouching do
		local humanoid:Humanoid = survivor.Parent:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health == 0 then
			--print("no hum on" .. survivor:GetFullName())
			continue
		end
		local chr = humanoid.Parent
		local plr = game.Players:GetPlayerFromCharacter(chr)
		if not plr or chr:GetAttribute("Team") ~= "Survivor" then
			--print("no plr on " .. survivor:GetFullName())
			continue
		end
		--print("got")
		infect[chr] = true
	end
	
	for v, _ in infect do
		v:SetAttribute("Infecting", true)
		v:SetAttribute("InfectionLevel", math.clamp(v:GetAttribute("InfectionLevel") + Infection, 1, 100))
		--print("infecting " .. v.Name .. " level " .. v:GetAttribute("InfectionLevel"))
	end
end