local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)
local InfectionZoneModule = require(ReplicatedStorage.ModulesRS.InfectionZoneModule)
local ServerStorage = game:GetService("ServerStorage")
local TeamLoader = require(ServerStorage.modules.TeamModules.TeamLoader)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local infected = false

character:GetAttributeChangedSignal("InfectionLevel"):Connect(function()
	if character:GetAttribute("InfectionLevel") >= 100 then
		if infected == false then
			infected = true
			TeamLoader.LoadZombie(plr)
		end
	end
end)

character:GetAttributeChangedSignal("Infecting"):Connect(function()
	if character:GetAttribute("Infecting") == true then
		task.delay(2, function()
			character:SetAttribute("Infecting", false)
		end)
	end
end)