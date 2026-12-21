local ServerStorage = game:GetService("ServerStorage")
local RoomGenerated = ServerStorage.BindableEvents.RoomGenerated
local DoorOpened = ServerStorage.BindableEvents.DoorOpened

local TweenService = game:GetService("TweenService")

local ti = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

local door = script.Parent

local hitbox:BasePart = door.DoorHitbox
local opened = false

local Players = game:GetService("Players")

hitbox.Touched:Connect(function(PART)
	if Players:GetPlayerFromCharacter(PART.Parent) then
		if opened == false then
			opened = true
			door.Sounds:FindFirstChild("Open"):Play()
			local tween = TweenService:Create(door.Door, ti, {CFrame = door:WaitForChild("cf").CFrame})
		end
	end
end)