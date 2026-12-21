local chr = script.Parent
local plr = game.Players:GetPlayerFromCharacter(chr)
local rs = game:GetService("RunService")
local bank = game.ReplicatedStorage.Load.Footsteps
local hum = chr.Humanoid

local folder = bank:Clone()
folder.Parent = chr:FindFirstChild("HumanoidRootPart")

local currentSound = Instance.new("Sound")
currentSound.Parent = chr:FindFirstChild("HumanoidRootPart")
currentSound.Name = "currentSound"

local playing = false
--local sound

local concreteTable = {}
local grassTable = {}
local woodTable = {}
local softTable = {}
local dirtTable = {}
local rockTable = {}
local plasticTable = {}
local metalTable = {}

local materialConcrete = {
	[1] = Enum.Material.Concrete,
	[2] = Enum.Material.Marble,
	[3] = Enum.Material.Pebble,
	[4] = Enum.Material.CeramicTiles
}

local materialPlastic = {
	[1] = Enum.Material.Plastic,
	[2] = Enum.Material.SmoothPlastic
}

local materialWood = {
	[1] = Enum.Material.Wood,
	[2] = Enum.Material.WoodPlanks,
}

--make sure to make your new sound a number
local function createTable(folder: Folder, table)
	for i, v in folder:GetChildren() do
		if v:IsA("Sound") then
			table.insert(concreteTable, tonumber(v.Name), v) 

		end
	end
end

for i, v in folder.Concrete:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(concreteTable, tonumber(v.Name), v) 
			print(v.Name .. ", ".. v.SoundId)
		end
	end
end

for i, v in folder.Grass:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(grassTable, tonumber(v.Name), v) 
		end
	end
end

for i, v in folder.Wood:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(woodTable, tonumber(v.Name), v) 
		end
	end
end

for i, v in folder.Soft:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(softTable, tonumber(v.Name), v) 
		end
	end
end

for i, v in folder.Dirt:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(dirtTable, tonumber(v.Name), v)
		end 
	end
end

for i, v in folder.Rock:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(rockTable, tonumber(v.Name), v)
		end
	end
end

for i, v in folder.Plastic:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(plasticTable, tonumber(v.Name), v) 
		end
	end
end

for i, v in folder.Metal:GetChildren() do
	if v:IsA("Sound") then
		if v ~= nil then
			table.insert(metalTable, tonumber(v.Name), v) 
		end
	end
end

local function footstep(materialUsed)
	if playing == true then return end
	playing = true
	local rand = math.random(1, #materialUsed)
	local sound = materialUsed[rand]
	print("play")
	if sound == nil then
		warn("removing nonexistent sound")
		table.remove(materialUsed, rand)
	else
		currentSound.TimePosition = 0
		currentSound.SoundId = sound.SoundId
		currentSound.PlaybackSpeed = sound.PlaybackSpeed
		currentSound.RollOffMaxDistance = sound.RollOffMaxDistance
		currentSound.RollOffMinDistance = sound.RollOffMinDistance
		currentSound.Playing = true
	end

	task.wait(hum.WalkSpeed / (hum.WalkSpeed * (hum.WalkSpeed / 24)))
	playing = false
end

chr.Humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
	if chr.Humanoid.MoveDirection.Magnitude > 0 then

		if chr.Humanoid.FloorMaterial == Enum.Material.Plastic then
			footstep(plasticTable)
		elseif chr.Humanoid.FloorMaterial == Enum.Material.Concrete then
			footstep(concreteTable)
		elseif chr.Humanoid.FloorMaterial == Enum.Material.Wood then
			footstep(woodTable)
		end

	end
end)