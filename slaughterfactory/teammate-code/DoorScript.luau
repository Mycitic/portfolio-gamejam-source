local ServerStorage = game:GetService("ServerStorage")
local RoomGenerated = ServerStorage.BindableEvents.RoomGenerated
local DoorOpened = ServerStorage.BindableEvents.DoorOpened
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteEvents = ReplicatedStorage.Events.RemoteEvents

local TweenService = game:GetService("TweenService")

local ti = TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)

local door = script.Parent

local hitbox:BasePart = door.DoorHitbox
local opened = false

local Players = game:GetService("Players")

hitbox.Touched:Connect(function(PART)
	if Players:GetPlayerFromCharacter(PART.Parent) then
		RemoteEvents.EnteredRoom:FireClient(Players:GetPlayerFromCharacter(PART.Parent))
		if opened == false then
			opened = true
			local opTween = TweenService:Create(door.door, ti, {CFrame = door:FindFirstChild("cf2").CFrame})
			
			opTween:Play()
			opTween.Completed:Once(function()
				opTween:Destroy()
			end)
			door.Sounds:FindFirstChild("Open"):Play()
			DoorOpened:Fire(door, door.Parent)
		end
	end
end)