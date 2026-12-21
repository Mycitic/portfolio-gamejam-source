game.Players.PlayerAdded:Wait()

local ServerStorage = game:GetService("ServerStorage")
local GenerationModule = require(ServerStorage.Modules.Generation.GenerationModule)

local TweenService = game:GetService("TweenService")
local ti = TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)

local Rooms = ServerStorage.Rooms
local RoomsGuaranteed = ServerStorage["Rooms_Guaranteed"]

local GR_RO = script:FindFirstChild("GuaranteedRooms")
local shop = GR_RO:FindFirstChild("15")

local DoorOpened = ServerStorage.BindableEvents.DoorOpened

local StartRoom = ServerStorage.Modules.Generation.GenerationModule.StartRoom

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameStats = ReplicatedStorage.GameStats

local FlickerLights = ReplicatedStorage.Events.RemoteEvents.FlickerLights

local addNum = 1
local currentNum = 1
local destroyNum = 2

local function GEN()
	GameStats.CurrentRooms.Value += addNum
	if GR_RO:FindFirstChild(tostring(GameStats.CurrentRooms.Value + currentNum)) then
		GenerationModule.GenerateRoom(GR_RO:FindFirstChild(tostring(GameStats.CurrentRooms.Value + 1)).Value, GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value).RoomEnd)
		local P:Model = GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value - 1) 
		if P:FindFirstChild("Enemies") then
			local fold:Folder = P:FindFirstChild("Enemies")
			fold:ClearAllChildren()
		end
		
		local val = GR_RO:FindFirstChild(tostring(GameStats.CurrentRooms.Value + currentNum))
		
		if GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value - destroyNum) then
			GenerationModule.DestroyRoom(GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value - destroyNum))
		end
		
		if GR_RO:FindFirstChild(tostring(GameStats.CurrentRooms.Value + currentNum)).Value == RoomsGuaranteed.UpgradeShop then
			local num = tonumber(val.Name) + 20
			val.Name = tostring(num)
		end
		
	else
		GenerationModule.GenerateRoom(GenerationModule.RandomRoom(), GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value).RoomEnd)
		local P:Model = GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value - 1) 
		if P:FindFirstChild("Enemies") then
			local fold:Folder = P:FindFirstChild("Enemies")
			fold:ClearAllChildren()
		end
		
		if GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value - destroyNum) then
			GenerationModule.DestroyRoom(GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value - destroyNum))
		end
		
	end
end

local SuperiorEnemies = ReplicatedStorage.GameAssets.SuperiorEnemies

DoorOpened.Event:Connect(function(door, room:Model)
	GEN()
	GenerationModule.SetupEnemies(GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value))
	if game.Lighting ~= GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value):GetAttribute("Ambient") then
		local tween = TweenService:Create(game.Lighting, ti, {Ambient = GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value):GetAttribute("Ambient")})
		tween:Play()
		tween.Completed:Once(function()
			tween:Destroy()
		end)
	end
	if GenerationModule.GetRoomFromNum(GameStats.CurrentRooms.Value):FindFirstChild("Sideroom") then
		if GameStats.CurrentRooms.Value > 5 then
			local check = math.random(1, 5)
			if check == 1 then
				local req = require(SuperiorEnemies.Engineline)
				
				req.SpawnSenemy()
			end
		end
	end
end)

task.wait(1)

GenerationModule.GenerateRoom(StartRoom.Value, nil)
GameStats:WaitForChild("CurrentRooms", 11).Value = 0

local StartGame = ReplicatedStorage.Events.RemoteEvents.StartGame

local Players = game:GetService("Players")

local player_

for i, v in Players:GetPlayers() do
	player_ = v
end

task.wait(2)
player_:LoadCharacterAsync()

local char = player_.Character --or player_.CharacterAdded:Wait()
warn(player_.Character.Name)

StartGame.OnServerEvent:Connect(function(plr)
	GameStats.CurrentRooms.Value = 0
	GameStats.BitsAmount.Value = 0
	GameStats.BitMultiplier.Value = 1
	GameStats.KilledEnemies.Value = 0
	GameStats:WaitForChild("thyNumbers", 5):FindFirstChild("UpgradeShopRoom").Value = 15
	shop.Name = tostring(GameStats.thyNumbers.UpgradeShopRoom.Value)
	GenerationModule.GenerateRoom(RoomsGuaranteed.IntroRoom, GenerationModule.GetRoomFromNum(0).RoomEnd)
	local plrGui = plr.PlayerGui
	local armslop = script:FindFirstChild("armSlop"):Clone()
	armslop.Parent = plrGui
	armslop.Enabled = true
end)