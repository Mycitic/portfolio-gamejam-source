local Rooms = workspace:WaitForChild("_GeneratedRooms", 10)
local ServerStorage = game:GetService("ServerStorage")
local GenerationModule = require(ServerStorage.Modules.Generation.GenerationModule)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local currentRoom = ReplicatedStorage:WaitForChild("GameStats"):WaitForChild("CurrentRooms")

local currentNode
local main = script.Parent
local linearVelocity = main:FindFirstChild("LinearVelocity")

local speed = 150
local moving = false

main.CFrame = GenerationModule.GetRoomFromNum(currentRoom.Value - 1).PrimaryPart.CFrame
linearVelocity.Enabled = true

script.Parent.Sounds:FindFirstChild("warnFar"):Play()
script.Parent.Sounds:FindFirstChild("warn"):Play()
script.Parent.Sounds:FindFirstChild("normalFar"):Play()
script.Parent.Sounds:FindFirstChild("normalNear"):Play()
script.Parent.Sounds:FindFirstChild("normalNear2"):Play()
script.Parent.Sounds:FindFirstChild("normalNear3"):Play()

local function rushThrough(room:Model)
	local startP:BasePart, endP:BasePart = room:WaitForChild("RoomStart"), room:WaitForChild("RoomEnd")
	local nodes = GenerationModule.GetNodes(room)

	linearVelocity.Attachment1 = startP.Attachment
	linearVelocity.VectorVelocity = (main.Position - startP.Position).Unit * -speed + Vector3.new(0, 2, 0)
	
	main.CanCollide = false
	main.Anchored = false
	
	repeat
		moving = true

		startP.Touched:Once(function(otherpart)
			if otherpart == main then
				
				for i = 1, #nodes do
					linearVelocity.VectorVelocity = Vector3.zero
					main.AssemblyLinearVelocity = Vector3.zero
					moving = true
					linearVelocity.Attachment1 = nodes[i].Attachment
					linearVelocity.VectorVelocity = (main.Position - nodes[i].Position).Unit * -speed

					nodes[i].Touched:Wait(function(otherpart)
						if otherpart == main then
							if i < #nodes then
								i += 1
							else
								moving = false
							end
						end
					end)
				end
				
				linearVelocity.VectorVelocity = Vector3.zero
				main.AssemblyLinearVelocity = Vector3.zero
				moving = true
				
				linearVelocity.Attachment1 = endP.Attachment
				linearVelocity.VectorVelocity = (main.Position - endP.Position).Unit * -speed + Vector3.new(0, 2, 0)
			end
		end)

		endP.Touched:Once(function(otherpart)
			if otherpart == main then
				moving = false
			end
		end)
		wait()
	until moving == false
end

task.wait(3)

print("moving through "..currentRoom.Value - 1)
rushThrough(GenerationModule.GetRoomFromNum(currentRoom.Value - 1))
print("moving through "..currentRoom.Value)
rushThrough(GenerationModule.GetRoomFromNum(currentRoom.Value))
print("moving through "..currentRoom.Value + 1)
rushThrough(GenerationModule.GetRoomFromNum(currentRoom.Value + 1))

linearVelocity.VectorVelocity = Vector3.new(0, -35, 0)

task.wait(2)

main:Destroy()
print("finished")