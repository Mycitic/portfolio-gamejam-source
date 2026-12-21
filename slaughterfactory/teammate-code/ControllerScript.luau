local runService = game:GetService("RunService")
local cas = game:GetService("ContextActionService")
local uis = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")

local player:Player = game.Players.LocalPlayer
local char:Model = player.Character or player.CharacterAdded:Wait()
local hum:Humanoid = char:WaitForChild("Humanoid")
local animator:Animator = hum:WaitForChild("Animator")
local hrp:BasePart = char:WaitForChild("HumanoidRootPart")

hrp.Anchored = true

local controllerManager:ControllerManager = char:WaitForChild("ControllerManager", 25)
local groundController:GroundController = controllerManager:WaitForChild("GroundController")
local airController:AirController = controllerManager:WaitForChild("AirController")
local partSensor:ControllerPartSensor = controllerManager:WaitForChild("PartSensor")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDied = ReplicatedStorage.Events.RemoteEvents["Player_Died"]

local WeLoveMath = require(ReplicatedStorage.Modules.WeLoveMath)
local PlayerStats = script.Parent:WaitForChild("PlayerStats")

local fldS = script:FindFirstChild("Sounds")

local sounds = {
	Jump = fldS:FindFirstChild("Jump"),
	Land = fldS:FindFirstChild("Land"),
	Land_Heavy = fldS:FindFirstChild("Land_Heavy"),
	Drift = fldS:FindFirstChild("Drift")
}

local animations = {
	Jump = animator:LoadAnimation(script.Animations.Jump),
	Drift = animator:LoadAnimation(script.Animations.Drift)
}

local coyoteTime = false
local fallVel = 0

---- STATS ----
local maxAccelTime = 0.6
local minAccelTime = 0.15
local removeAmount = 0.005
local addAmount = 0.075

local TurnSpeedFactor = 0.225
local MoveSpeedFactor = 1
local normalFriction = 2

local oldMoveDirection = controllerManager.MovingDirection
local compareNum = 1

local jumpChainTime = 0.25
local jumping = false

---- ACTIONS ----

local function Jump(action_name, inputState)
	if action_name == "JUMP_ACTION" and inputState == Enum.UserInputState.Begin then
		if jumping == false then
			coyoteTime = false
			jumping = true
			controllerManager.RootPart.AssemblyLinearVelocity = Vector3.new(controllerManager.RootPart.AssemblyLinearVelocity.X, 0, controllerManager.RootPart.AssemblyLinearVelocity.Z)
			local jumpPower = Vector3.new(0, 625, 0)
			controllerManager.RootPart:ApplyImpulse(jumpPower)
			hum.Jump = true
			hum:ChangeState(Enum.HumanoidStateType.Jumping)

			animations.Jump:Play()

			sounds.Jump.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
			sounds.Jump:Play()

			local floor = partSensor.SensedPart
			if floor then
				floor:ApplyImpulseAtPosition(-jumpPower, partSensor.HitNormal)
			end
		end
	end
end

local drifting = false

local function Skrrt()
	if drifting == false then
		drifting = true
		animations.Drift:Play()
		sounds.Drift:Play()
		groundController.Friction = 0.8
		groundController.TurnSpeedFactor = 4
		groundController.MoveSpeedFactor = 0
		task.delay(0.35, function()
			groundController.Friction = normalFriction
			groundController.TurnSpeedFactor = TurnSpeedFactor
			groundController.MoveSpeedFactor = MoveSpeedFactor
			drifting = false
		end)
	end
end

---- UPDATE ----

local function updateMovementDirection()
	local direction = hum.MoveDirection
	controllerManager.MovingDirection = direction
	
	if controllerManager.ActiveController == airController then
		fallVel = hrp.AssemblyLinearVelocity.Magnitude
	end
	
	airController.MoveMaxForce = hrp.AssemblyLinearVelocity.Magnitude * controllerManager.BaseMoveSpeed
	groundController.MoveSpeedFactor = math.clamp(groundController.MoveSpeedFactor - (1 / hrp.AssemblyLinearVelocity.Magnitude), 1, 999)
	airController.MoveSpeedFactor = math.clamp(airController.MoveSpeedFactor - (1 / hrp.AssemblyLinearVelocity.Magnitude), 1, 999)
	--groundController.TurnSpeedFactor = math.clamp((hrp.AssemblyLinearVelocity.Magnitude / hrp.AssemblyLinearVelocity.Magnitude) / controllerManager.BaseTurnSpeed, 0.225, 1)
	
	if direction.Magnitude > 0 then
		controllerManager.FacingDirection = direction
	else
		controllerManager.FacingDirection = hrp.CFrame.LookVector
	end
	
	--if compareNum % 15 == 0 then
	--	if controllerManager.MovingDirection:Dot(controllerManager.MovingDirection) > 0 then
	--		if oldMoveDirection:Dot(controllerManager.MovingDirection) < groundController.DecelerationTime then
	--			print("turnt")
	--			print(controllerManager.MovingDirection)
	--			print(oldMoveDirection)
	--			--Skrrt()
	--		end
	--	end
		
	--	oldMoveDirection = controllerManager.MovingDirection
	--end
	
	compareNum += 1
end

local function updateSensor()
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {char}
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	
	local raycast = workspace:Raycast(hrp.Position, Vector3.new(0, -4.5, 0), params)
	if raycast then
		partSensor.SensorMode = Enum.SensorMode.Floor
		partSensor.SensedPart = raycast.Instance
		partSensor.HitNormal = raycast.Normal
		partSensor.SensedMaterial = partSensor.SensedPart.Material
		partSensor.HitFrame = CFrame.new(raycast.Position)
		
		hum:ChangeState(Enum.HumanoidStateType.Running)
		controllerManager.ActiveController = groundController
	else
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
		partSensor.SensedPart = nil
		partSensor.SensedMaterial = Enum.Material.Air
		controllerManager.ActiveController = airController
	end
	
	return controllerManager.ActiveController
end

---- SET ----

local function Update()
	if hum:GetState() ~= Enum.HumanoidStateType.Dead then
		updateSensor()
		updateMovementDirection()

		if controllerManager.ActiveController == groundController or coyoteTime == true then
			cas:BindAction("JUMP_ACTION", Jump, false, Enum.KeyCode.Space)
		else
			cas:UnbindAction("JUMP_ACTION")
		end
	end
end

hum.StateChanged:Connect(function(oldState, newState)
	if oldState == Enum.HumanoidStateType.Freefall and newState == Enum.HumanoidStateType.Running then
		hum:ChangeState(Enum.HumanoidStateType.Landed)
		print("landed")
		jumping = false
		controllerManager.RootPart.AssemblyLinearVelocity = Vector3.new(
			controllerManager.RootPart.AssemblyLinearVelocity.X, 
			0, 
			controllerManager.RootPart.AssemblyLinearVelocity.Z
		)
		if fallVel > 150 then
			sounds.Land.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
			sounds.Land_Heavy.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
			sounds.Land_Heavy:Play()
			sounds.Land:Play()
		elseif fallVel > 65 then
			sounds.Land.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
			sounds.Land:Play()
		end
	end
	if newState == Enum.HumanoidStateType.Freefall and oldState == Enum.HumanoidStateType.Running and coyoteTime == false then
		coyoteTime = true
		task.delay(0.25,function()
			coyoteTime = false
		end)
	end
end)

hum.HealthChanged:Connect(function(health)
	if health <= 0 then
		hum:ChangeState(Enum.HumanoidStateType.Dead)
		PlayerDied:FireServer()
	end
end)

char.Destroying:Connect(function()
	hum:ChangeState(Enum.HumanoidStateType.Dead)
	PlayerDied:FireServer()
end)

PlayerStats.AttributeChanged:Connect(function(att)
	if att == "SpeedPercentage" then
		controllerManager.BaseMoveSpeed = WeLoveMath.IncreaseByPercentage(controllerManager.BaseMoveSpeed, PlayerStats:GetAttribute("SpeedPercentage"))
	end
end)

runService.RenderStepped:Connect(Update)