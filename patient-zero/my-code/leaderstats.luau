local players = game.Players

local ServerStorage = game:GetService("ServerStorage")
local SkinModule = require(ServerStorage.modules.SkinModule)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Skins = ReplicatedStorage.Skins
local EquipSkin = ReplicatedStorage.remoteEvents.EquipSkin

players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = leaderstats
	coins.Value = 0
	
	local survivorWins = Instance.new("IntValue")
	survivorWins.Name = "Wins (Survivor)"
	survivorWins.Parent = leaderstats
	survivorWins.Value = 0
	
	local infectedWins = Instance.new("IntValue")
	infectedWins.Name = "Wins (Infected)"
	infectedWins.Parent = leaderstats
	infectedWins.Value = 0
	
	local skins = Instance.new("Folder")
	skins.Name = "Skins"
	skins.Parent = player
	
	local equippedSkin = Instance.new("ObjectValue")
	equippedSkin.Name = "EquippedSkin"
	equippedSkin.Parent = player
	
	--SkinModule.EquipSkin(player, Skins:WaitForChild("Default", 11))
end)

EquipSkin.OnServerEvent:Connect(function(plr, skin)
	SkinModule.EquipSkin(plr, skin)
end)