local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InfectionZoneModule = require(ReplicatedStorage.ModulesRS.InfectionZoneModule)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local canSpread = true

humanoid.StateChanged:Connect(function(old, new)
	if new == Enum.HumanoidStateType.Freefall or Enum.HumanoidStateType.Jumping then
		canSpread = false
	else
		canSpread = true
	end
end)

while task.wait(0.25) do
	if canSpread == true then
		InfectionZoneModule.CreateInfectionPool(hrp.CFrame * CFrame.new(0, -4, 0), Vector3.new(0.5, 16, 16), 1, 0.01, 2.5)
	end
end