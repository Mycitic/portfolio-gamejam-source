local generation = {}

local ServerStorage = game:GetService("ServerStorage")

local roomFolder = script.RoomFolder.Value
local startRoom = script.StartRoom.Value
local scripts = script.scripts

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyModule = require(ReplicatedStorage.Modules.EnemyModule)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameStats = ReplicatedStorage.GameStats

local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)

local Rooms = ServerStorage.Rooms
local Siderooms = ServerStorage.Siderooms
local gameAssets = ServerStorage.GameAssets

function generation.GetRoomFromNum(number:number)
	for i, room in roomFolder:GetChildren() do
		if room:GetAttribute("RoomNumber") == number then
			return room
		end
	end
end

function generation.CheckForOverlapUsing(room:Model, fromPoint:BasePart)
	local BOX_CF = room:GetBoundingBox()
	local BOX_SIZE = room:GetExtentsSize()
	local reference = Instance.new("Part")
	reference.Name = "reference"
	reference.Parent = workspace
	reference.Size = BOX_SIZE
	reference.CFrame = fromPoint.Parent.Door.DoorHitbox.CFrame:ToWorldSpace(CFrame.new(0, 0, -reference.Size.Z / 1.9))
	reference.Anchored = true
	reference.CanCollide = false
	reference.Transparency = 0.75
	reference.Color = Color3.fromRGB(21, 0, 255)
	
	local params = OverlapParams.new()
	params.MaxParts = 10
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = false
	params.FilterDescendantsInstances = {reference}
	
	local get = workspace:GetPartBoundsInBox(reference.CFrame, reference.Size, params)
	if #get > 8 then
		print("overlapping.")
		reference:Destroy()
		return true
	else
		print("not overlapping.")
		reference:Destroy()
		return false
	end
end

function generation.RandomRoom(useWeight:boolean)
	local go = {}
	for i, roomy:Model in Rooms:GetChildren() do
		if roomy:GetAttribute("StartGeneratingAfter") <= GameStats.CurrentRooms.Value then
			table.insert(go, roomy)
		end
	end
	local getchild = go
	local rand
	if useWeight == nil then
		useWeight = true
	end
	if useWeight == false then
		rand = getchild[math.random(1, #getchild)]
	else
		rand = WeLoveMath.GetWeight(getchild)
	end
	
	local OVERLAP
	local TRIES = 0
	local MAX_TRIES = 6
	
	local function restart()
		local ind = table.find(getchild, rand)
		table.remove(getchild, ind)
		
		if useWeight == false then
			rand = getchild[math.random(1, #getchild)]
		else
			rand = WeLoveMath.GetWeight(getchild)
		end
		
		OVERLAP = generation.CheckForOverlapUsing(rand, generation.GetRoomFromNum(GameStats.CurrentRooms.Value).RoomEnd)
		
		TRIES += 1
		
		if TRIES < MAX_TRIES then
			if OVERLAP == true then
				restart()
			else
				print("got " .. rand.Name)
			end
		else
			getchild = Rooms:GetChildren()
			if useWeight == false then
				rand = getchild[math.random(1, #getchild)]
			else
				rand = WeLoveMath.GetWeight(getchild)
			end
		end
		task.wait(0.00005)
	end
	restart()
	
	return rand
end

function generation.RandomSideroom(useWeight:boolean)
	local getchild = Siderooms:GetChildren()
	local rand
	if useWeight == nil then
		useWeight = true
	end
	if useWeight == false then
		rand = getchild[math.random(1, #getchild)]
	else
		rand = WeLoveMath.GetWeight(getchild)
	end
	
	return rand
end

function generation.LoadRoomStuff(inRoom:Model)
	local PREs = {}
	for i, point in inRoom:GetChildren() do
		if point:IsA("BasePart") then
			if point.Name == "PossibleRoomEnd" then
				point.Transparency = 1
				table.insert(PREs, point)
			end
		end
	end
	
	if #PREs > 0 then
		local pick = PREs[math.random(1, #PREs)]
		pick.Name = "RoomEnd"
		for i, pre in PREs do
			if pre:IsA("BasePart") then
				if pre ~= pick then
					pre.Name = "SideroomPoint"
					pre:SetAttribute("Filled", 0)
				end
			end
		end
	end
	
	local folder = Instance.new("Folder")
	folder.Parent = inRoom
	folder.Name = "Enemies"
	
	local door = gameAssets.Door:Clone()
	door.Parent = inRoom
	
	local max = 3
	
	local doornum
	
	local tostr = tostring(inRoom:GetAttribute("RoomNumber") + 1)
	
	local STRING_ = string.format("%.4i", tostr)
	
	door.LABEL.SurfaceGui.Frame.NumberLabel.Text = STRING_
	local doorScript = scripts.DoorScript:Clone()
	doorScript.Parent = door
	doorScript.Enabled = true
	door:PivotTo(inRoom.RoomEnd.CFrame * CFrame.Angles(math.rad(0), math.rad(90), math.rad(0)))
end


function generation.SetupEnemies(inRoom:Model)
	for i, enemySpawn in inRoom:GetDescendants() do
		if enemySpawn:IsA("BasePart") then
			if enemySpawn.Name == "EnemySpawnCF" then
				print("got")
				for i = 1, math.clamp(math.ceil(1 + math.min((GameStats.CurrentRooms.Value / 20), 1)), 1, (GameStats.CurrentRooms.Value)), 1 do
					EnemyModule.SpawnEnemyAt(
						EnemyModule.RandomEnemy(true), 
						enemySpawn.CFrame * CFrame.new(math.random(-11, 11), 5, math.random(-11, 11)),
						inRoom
					)
				end
			end
		end
	end
end

function generation.SetupSpawnStuff(inRoom:Model)
	for i, itemSpawn in inRoom:GetDescendants() do
		if itemSpawn:IsA("BasePart") then
			if itemSpawn.Name == "TrashCanSpawn" then
				local can = gameAssets.Trashcan:Clone()
				can.Parent = inRoom
				can:PivotTo(itemSpawn.CFrame)
			end
		end
	end
end

function generation.GenerateSideroom(sideroom:Model, from:BasePart, optionalParent:Model)
	local sideroomToGenerate = sideroom:Clone()
	
	if optionalParent == nil then
		sideroomToGenerate.Parent = from.Parent
	else
		sideroomToGenerate.Parent = optionalParent
	end
	sideroomToGenerate:PivotTo(from.CFrame)
	sideroomToGenerate.Name = "Sideroom"
	
	local door = gameAssets.Sidedoor:Clone()
	door.Parent = sideroomToGenerate
	door.Name = "Door"

	local doorScript = scripts.SidedoorScript:Clone()
	doorScript.Parent = door
	doorScript.Enabled = true
	door:PivotTo(from.CFrame * CFrame.Angles(math.rad(0), math.rad(90), math.rad(0)))
	
	print("generating " .. sideroomToGenerate.Name .. " from " .. from.Parent.Name)
	
	from:SetAttribute("Filled", 1)
end

function generation.GeneratePaths(iterate:number, mainRoom:Model)
	for i = 1, iterate, 1 do
		for i, POINT in mainRoom:GetDescendants() do
			if POINT:IsA("BasePart") then
				if POINT.Name == "SubroomExtension" then
					if POINT:GetAttribute("Filled") == 0 then
						local pick = math.random(1, 5)
						if pick ~= 1 then
							local gen = generation.RandomSideroom()
							if generation.CheckForOverlapUsing(gen, POINT) == false then
								generation.GenerateSideroom(gen, POINT, mainRoom)
							end
						end
						task.wait(0.01)
					end
				end
			end
		end
		task.wait(0.1)
	end
end

function generation.DestroyRoom(room:Model)
	room:Destroy()
end

function generation.GetNodes(inRoom:Model)
	return inRoom:FindFirstChild("Nodes"):GetChildren()
end

function generation.GenerateRoom(room:Model, from:BasePart)
	local roomToGenerate = room:Clone()
	roomToGenerate.Parent = roomFolder
	roomToGenerate.PrimaryPart.Transparency = 1
	if from ~= nil then
		roomToGenerate:PivotTo(from.CFrame:ToWorldSpace(CFrame.new(0, 0, -1)))
		print("generating " .. roomToGenerate.Name .. " from " .. from.Parent.Name)
	else
		roomToGenerate:PivotTo(workspace:FindFirstChild("ThyCenter").CFrame)
		print("generating " .. roomToGenerate.Name .. " from " .. tostring(workspace.ThyCenter.Position))
	end
	roomToGenerate:SetAttribute("RoomNumber", GameStats.CurrentRooms.Value + 1)
	
	generation.LoadRoomStuff(roomToGenerate)
	
	for i, point in roomToGenerate:GetChildren() do
		if point:IsA("BasePart") then 
			if point.Name == "SideroomPoint" then
				print("found")
				if point:GetAttribute("Filled") == 0 then
					local pick = math.random(1, 5)
					if pick ~= 1 then
						local gen = generation.RandomSideroom()
						if generation.CheckForOverlapUsing(gen, point) == false then
							generation.GenerateSideroom(generation.RandomSideroom(), point, roomToGenerate)
						end
					end
					task.wait(0.01)
				end
			end
		end
	end
	
	generation.GeneratePaths(math.random(1, 3), roomToGenerate)
	
	--generation.SetupEnemies(roomToGenerate)
	generation.SetupSpawnStuff(roomToGenerate)
	
	for i, v in roomToGenerate:GetDescendants() do
		if v:IsA("BasePart") then
			if v.Name == "SideroomPoint" or v.Name == "SubroomExtension" then
				if v:GetAttribute("Filled") == 0 then
					local fakeDoor = gameAssets:WaitForChild("Fakedoor"):Clone()
					fakeDoor.Parent = roomToGenerate
					fakeDoor:PivotTo(v.CFrame * CFrame.Angles(math.rad(0), math.rad(90), math.rad(0)))
				end
			end
		end
	end
end

return generation
