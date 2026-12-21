local players = game:GetService("Players")
local char = script.Parent.Parent
local plr = players:GetPlayerFromCharacter(char)

local function setupControllers(character:Model)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	
	--- Manager
	local controllerManager = script:FindFirstChild("ControllerManager")
	controllerManager.Parent = character
	controllerManager.RootPart = hrp
	controllerManager.FacingDirection = controllerManager.RootPart.CFrame.LookVector
	
	--- Controller Part Sensor
	
	local PartSensor = script:FindFirstChild("ControllerPartSensor"):Clone()
	PartSensor.Name = "PartSensor"
	PartSensor.SensorMode = Enum.SensorMode.Floor
	PartSensor.UpdateType = Enum.SensorUpdateType.OnRead
	PartSensor.SearchDistance = 2
	
	---- Controllers
	local groundController = script:FindFirstChild("GroundController"):Clone()
	local airController = script:FindFirstChild("AirController"):Clone()
	
	---- Setup
	PartSensor.Parent = controllerManager
	airController.Parent = controllerManager
	groundController.Parent = controllerManager
	controllerManager.GroundSensor = PartSensor
	controllerManager.ActiveController = groundController
	
	print("set up")
	
	script:Destroy()
end

local hum = char:WaitForChild("Humanoid")
hum.EvaluateStateMachine = false
setupControllers(char)