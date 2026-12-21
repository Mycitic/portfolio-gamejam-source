task.wait(3)

local character = script.Parent
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local hrp:BasePart = character:FindFirstChild("HumanoidRootPart")
local plr = game.Players:GetPlayerFromCharacter(character)

local controller:ControllerManager = character:FindFirstChild("ControllerManager")
local sensor:ControllerPartSensor = controller:FindFirstChild("PartSensor")

local folder = script:FindFirstChild("Sounds")

local emitter = script:FindFirstChild("FootstepEmitter")
local ogwalkspeed = humanoid.WalkSpeed / 1.5

local sounds = {
	Brick = emitter:FindFirstChild("Brick"),
	Concrete = emitter:FindFirstChild("Concrete"),
	Dirt = emitter:FindFirstChild("Dirt"),
	Fabric = emitter:FindFirstChild("Fabric"),
	Grass = emitter:FindFirstChild("Grass"),
	Gravel = emitter:FindFirstChild("Gravel"),
	Marble = emitter:FindFirstChild("Marble"),
	Metal = emitter:FindFirstChild("Metal"),
	Rock = emitter:FindFirstChild("Rock"),
	Sand = emitter:FindFirstChild("Sand"),
	Wood = emitter:FindFirstChild("Wood"),
	Carnis = emitter:FindFirstChild("Carnis")
}

local brickCalls = {
	[1] = Enum.Material.Brick,
	[2] = Enum.Material.ClayRoofTiles,
	[3] = Enum.Material.RoofShingles
}


local concreteCalls = {
	[1] = Enum.Material.Concrete.Name,
	[2] = Enum.Material.Pavement.Name,
	[3] = Enum.Material.ClayRoofTiles.Name,
	[4] = Enum.Material.Asphalt.Name
}

local dirtCalls = {
	[1] = Enum.Material.Ground.Name
}

local fabricCalls = {
	[1] = Enum.Material.Fabric.Name,
	[2] = Enum.Material.Leather.Name,
	[3] = Enum.Material.Carpet.Name
}

local grassCalls = {
	[1] = Enum.Material.Grass.Name,
	[2] = Enum.Material.LeafyGrass.Name
}

local gravelCalls = {
	[1] = Enum.Material.Salt.Name,
	[2] = Enum.Material.Pebble.Name
}

local marbleCalls = {
	[1] = Enum.Material.CeramicTiles.Name,
	[2] = Enum.Material.SmoothPlastic.Name,
	[3] = Enum.Material.Plastic.Name,
	[4] = Enum.Material.ClayRoofTiles.Name,
	[5] = Enum.Material.Granite.Name
}

local metalCalls = {
	[1] = Enum.Material.Metal.Name,
	[2] = Enum.Material.CorrodedMetal.Name,
	[3] = Enum.Material.DiamondPlate.Name,
	[4] = Enum.Material.Glass.Name,
	[5] = Enum.Material.Neon.Name
}

local rockCalls = {
	[1] = Enum.Material.Rock.Name,
	[2] = Enum.Material.Limestone.Name,
	[3] = Enum.Material.Slate.Name,
	[4] = Enum.Material.Basalt.Name,
	[5] = Enum.Material.Glacier.Name,
	[6] = Enum.Material.Sandstone.Name,
	[7] = Enum.Material.Cobblestone.Name
}

local sandCalls = {
	[1] = Enum.Material.Sand.Name,
	[2] = Enum.Material.Snow.Name
}

local woodCalls = {
	[1] = Enum.Material.Wood.Name,
	[2] = Enum.Material.WoodPlanks.Name,
	[3] = Enum.Material.Plaster.Name
}

local carnisCalls = {
	[1] = Enum.Material.Mud.Name
}

emitter.Parent = hrp
local currentsound = emitter:FindFirstChild("CurrentSound")

sensor:GetPropertyChangedSignal("SensedMaterial"):Connect(function()
	--print("got")
	--print(sensor.SensedMaterial.Name)
	--print(table.find(woodCalls, Enum.Material.Wood.Name))
	for i, v in emitter:GetChildren() do
		if v:IsA("AudioPlayer") then
			if v.IsPlaying == true then
				v:Stop()
			end
		end
	end
	if sensor.SensedMaterial == Enum.Material.Brick or sensor.SensedMaterial == Enum.Material.ClayRoofTiles or sensor.SensedMaterial == Enum.Material.RoofShingles then
		currentsound.Value = sounds.Brick
	elseif sensor.SensedMaterial == Enum.Material.Concrete or sensor.SensedMaterial == Enum.Material.Pavement or sensor.SensedMaterial == Enum.Material.ClayRoofTiles or sensor.SensedMaterial == Enum.Material.Asphalt then
		currentsound.Value = sounds.Concrete
	elseif sensor.SensedMaterial == Enum.Material.Ground then
		currentsound.Value = sounds.Dirt
	elseif sensor.SensedMaterial == Enum.Material.Fabric or sensor.SensedMaterial == Enum.Material.Leather or sensor.SensedMaterial == Enum.Material.Carpet then
		currentsound.Value = sounds.Fabric
	elseif sensor.SensedMaterial == Enum.Material.Grass or sensor.SensedMaterial == Enum.Material.LeafyGrass then
		currentsound.Value = sounds.Grass
	elseif sensor.SensedMaterial == Enum.Material.Salt or sensor.SensedMaterial == Enum.Material.Pebble then
		currentsound.Value = sounds.Gravel
	elseif sensor.SensedMaterial == Enum.Material.Marble or sensor.SensedMaterial == Enum.Material.Granite or sensor.SensedMaterial == Enum.Material.Plastic or sensor.SensedMaterial == Enum.Material.CeramicTiles or sensor.SensedMaterial == Enum.Material.SmoothPlastic then
		currentsound.Value = sounds.Marble
	elseif sensor.SensedMaterial == Enum.Material.Rock or sensor.SensedMaterial == Enum.Material.Limestone or sensor.SensedMaterial == Enum.Material.Slate or sensor.SensedMaterial == Enum.Material.Glacier or sensor.SensedMaterial == Enum.Material.Sandstone or sensor.SensedMaterial == Enum.Material.Cobblestone then
		currentsound.Value = sounds.Rock
	elseif sensor.SensedMaterial == Enum.Material.Metal or sensor.SensedMaterial == Enum.Material.CorrodedMetal or sensor.SensedMaterial == Enum.Material.DiamondPlate then
		currentsound.Value = sounds.Metal
	elseif sensor.SensedMaterial == Enum.Material.Snow or sensor.SensedMaterial == Enum.Material.Sand then
		currentsound.Value = sounds.Sand
	elseif sensor.SensedMaterial == Enum.Material.Wood or sensor.SensedMaterial == Enum.Material.WoodPlanks or sensor.SensedMaterial == Enum.Material.Plaster then
		currentsound.Value = sounds.Wood
	elseif sensor.SensedMaterial == Enum.Material.Mud then
		currentsound.Value = sounds.Carnis
	end
end)

local SoundVal
local factor = 1
humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
	SoundVal = currentsound.Value
	SoundVal.PlaybackSpeed = humanoid.WalkSpeed / (ogwalkspeed + 3.5)
	if humanoid.MoveDirection.Magnitude > 0 and sensor.SensedMaterial ~= Enum.Material.Air then
		if SoundVal.IsPlaying == false then
			SoundVal:Play()
		end
	else
		SoundVal:Stop()
	end
end)

--plr.PlayerGui:FindFirstChild("SpeedFactorChanged").OnServerEvent:Connect(function(plr, num)
--	factor = num
--end)