local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StartGame = ReplicatedStorage.Events.RemoteEvents.StartGame
local teleportService = game:GetService("TeleportService")

script.Parent.MouseButton1Click:Connect(function()
	script.Parent.Visible = false
	script.Parent.Parent.Parent.Enabled = false
	--teleportService:Teleport(135055263237497, game.Players.LocalPlayer)
	task.wait(3)
	StartGame:FireServer()
end)