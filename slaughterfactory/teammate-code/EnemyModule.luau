local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enemies = ReplicatedStorage.GameAssets.Enemies

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentRooms = ReplicatedStorage.GameStats.CurrentRooms

local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)

local module = {}

function module.RandomEnemy(useWeight:boolean)
	local ENEMIES = {}
	
	for i, enemy in Enemies:GetChildren() do
		if enemy:IsA("ModuleScript") then
			local req = require(enemy)
			if req.SpawnStart <= CurrentRooms.Value then
				table.insert(ENEMIES, enemy)
			end
		end
	end
	
	local chosen
	
	if useWeight == true then
		chosen = WeLoveMath.GetWeight(ENEMIES)
	else
		chosen = ENEMIES[math.random(1, #ENEMIES)]
	end
	
	return chosen
end

function module.setupEnemy(enemy:Model, MOD:ModuleScript)
	print(MOD.Name)
	local req = require(MOD)
	local value = Instance.new("ObjectValue")
	value.Name = "originalEnemy"
	value.Parent = enemy
	value.Value = MOD
	local plr:Player
	for i, pla in game.Players:GetPlayers() do
		plr = pla
	end
	local hum:Humanoid = enemy:WaitForChild("Humanoid", 15)
	hum.WalkSpeed = req.WalkSpeed
	hum.MaxHealth = req.Health
	hum.Health = req.Health
	enemy.PrimaryPart:SetNetworkOwner(plr)
end

function module.SpawnEnemyAt(enemy:ModuleScript, at:CFrame, inRoom:Model)
	local req = require(enemy)
	print("spawning " .. enemy.Name .. " in " .. inRoom.Name .. " at " .. tostring(at))
	req.SpawnEnemy(at, inRoom)
end

return module
