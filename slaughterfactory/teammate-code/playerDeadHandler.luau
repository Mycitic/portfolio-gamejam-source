local event = game.ReplicatedStorage.Events.RemoteEvents.Player_Died
local GeneratedRooms = workspace["_GeneratedRooms"]

local ServerStorage = game:GetService("ServerStorage")
local GenerationModule = require(ServerStorage.Modules.Generation.GenerationModule)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameStats = ReplicatedStorage.GameStats

local StartRoom = ServerStorage.Modules.Generation.GenerationModule.StartRoom

event.OnServerEvent:Connect(function(plr)
	GeneratedRooms:ClearAllChildren()
	--hi
	plr.Character:Destroy()
	local plrGui = plr.PlayerGui
	GameStats:WaitForChild("CurrentRooms", 11).Value = -1
	GenerationModule.GenerateRoom(StartRoom.Value, nil)
	GeneratedRooms:FindFirstChild("startRoom"):SetAttribute("RoomNumber", 0)
	GameStats:WaitForChild("CurrentRooms", 11).Value = 0
	plr:LoadCharacterAsync()
	event:FireClient(plr)
end)
