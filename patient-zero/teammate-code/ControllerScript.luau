local runService = game:GetService("RunService")
local cas = game:GetService("ContextActionService")
local uis = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")

local cam = workspace.CurrentCamera

local player:Player = game.Players.LocalPlayer
local char:Model = player.Character or player.CharacterAdded:Wait()
local hum:Humanoid = char:WaitForChild("Humanoid")
local animator:Animator = hum:WaitForChild("Animator")
local hrp:BasePart = char:WaitForChild("HumanoidRootPart")

local controllerManager:ControllerManager = char:WaitForChild("ControllerManager", 25)
local groundController:GroundController = controllerManager:WaitForChild("GroundController")
local airController: AirController = controllerManager:WaitForChild("AirController")
local partSensor: ControllerPartSensor = controllerManager:WaitForChild("PartSensor")

local anim = script:WaitForChild("RunAnim", 20)
local runAnim = animator:LoadAnimation(anim)

local info = TweenInfo.new(0.46, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
local tween = tweenService:Create(groundController, info, {MoveSpeedFactor = 2.35})
local tween2 = tweenService:Create(groundController, info, {MoveSpeedFactor = 1})
local speed_tween = tweenService:Create(anim.Speed, info, {Value = 1})
local speed_tween2 = tweenService:Create(anim.Speed, info, {Value = 0})

local hurt = animator:LoadAnimation(script:WaitForChild("hurtAnim", 11))

local sprintBind = Enum.KeyCode.LeftShift

local replicatedStorage = game:GetService("ReplicatedStorage")

local canSprint = true
local canMove = true
local canJump = true
local canRoll = true

local sprinting = false
local rolling = false
local jumping = false

local rollKeybind = Enum.KeyCode.LeftControl
local rollAnimation = animator:LoadAnimation(script:FindFirstChild("RollAnim"))
local rollDB = false
local rollCD = 4

local jumpDB = false
local jumpCD = 2.25

local rollServer = char:WaitForChild("RollServer", 6)

local changeStateEvent:RemoteEvent = char:FindFirstChild("ChangeStateEvent")

local RaycastModule = require(replicatedStorage.ModulesRS.RaycastModule)
local effectsModule = require(replicatedStorage.ModulesRS.effectsModule)
local Particles = replicatedStorage.Particles

cam.FieldOfView = 70

local events = replicatedStorage:FindFirstChild("Events")
local apply = events:FindFirstChild("ApplyImpulse")

apply.OnClientEvent:Connect(function(impulse:Vector3)
	hrp:ApplyImpulse(impulse)
end)

local function updateMovementDirection()
	local direction = hum.MoveDirection
	if canMove == true then
		controllerManager.MovingDirection = direction
	end
	
	if direction.Magnitude > 0 then
		controllerManager.FacingDirection = direction
	else
		controllerManager.FacingDirection = hrp.CFrame.LookVector
	end
end

local function updateSensor()
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {char}
	params.FilterType = Enum.RaycastFilterType.Exclude
	
	local raycast = workspace:Raycast(hrp.Position, Vector3.new(0, -4.5, 0), params)
	if raycast then
		partSensor.SensedPart = raycast.Instance
		partSensor.HitNormal = raycast.Normal
		partSensor.HitFrame = CFrame.new(raycast.Position)
		
		hum:ChangeState(Enum.HumanoidStateType.Running)
		controllerManager.ActiveController = groundController
	else
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
		controllerManager.ActiveController = airController
	end
	
	--local frontcast = workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * 5, params)
	--if frontcast then
	--	print(frontcast.Instance.Name)
	--	if states:FindFirstChild("Running").Value == true then
	--		if frontcast.Instance.Parent:HasTag("Door") then
	--			local door = frontcast.Instance.Parent
	--			local mod = require(door:FindFirstChild("DoorModule"))

	--			if door:GetAttribute("Open") == false then
	--				gameplayevents.BustDoor:FireServer(door)
	--			end
	--		end
	--	end
	--end
	
	return controllerManager.ActiveController
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = {char}

local jumpPower

local jsAnimation = animator:LoadAnimation(script:FindFirstChild("jumpStart"))
local landAnimation = animator:LoadAnimation(script:FindFirstChild("Land"))

local moduleGUI = require(player:WaitForChild("PlayerGui", 11):WaitForChild("ModuleGUI"))

local TweenInfDash = TweenInfo.new(1, Enum.EasingStyle.Circular, Enum.EasingDirection.Out, 0, false)
local function Roll()
	
	if rollDB == false then
		for i, v in hrp:GetChildren() do
			if v.Name == "dashAttachment" or v.Name == "dashVelocity" then
				v:Destroy()
			end
		end

		hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
		local attachment = Instance.new("Attachment")
		attachment.Name = "dashAttachment"
		attachment.Parent = hrp

		local vel = Instance.new("LinearVelocity")

		vel.Name = "dashVelocity"
		vel.ForceLimitsEnabled = false
		vel.Parent = hrp
		vel.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
		vel.Attachment0 = attachment
		vel.ForceLimitsEnabled = false
		vel.LineDirection = hrp.CFrame.LookVector
		vel.MaxForce = 9999
		vel.LineVelocity = 200.5
		
		effectsModule.emitParticleCFrame(Particles:FindFirstChild("DustSmall"), hrp.CFrame)
		effectsModule.emitParticleParent(Particles:FindFirstChild("Dust"), hrp)

		local Tween1 = tweenService:Create(vel, TweenInfDash, {LineVelocity = 0})
		
		hrp.AssemblyLinearVelocity = Vector3.zero

		rollServer:FindFirstChild("Roll"):FireServer()
		rollAnimation:Play()

		changeStateEvent:FireServer("Rolling", true)

		local direction = Vector3.new(cam.CFrame.LookVector.X * 3333, 55, cam.CFrame.LookVector.Z * 3333)
		hrp.CFrame = CFrame.lookAt(hrp.Position, direction)


		rollAnimation.Stopped:Once(function()
			changeStateEvent:FireServer("Rolling", false)
		end)

		Tween1:Play()
		Tween1.Completed:Once(function()

			Tween1:Destroy()
			if vel ~= nil then
				vel:Destroy()
				attachment:Destroy()
				vel = nil
				attachment = nil
			end

		end)
	end
	
	if rollDB == false then
		rollDB = true
		moduleGUI.CooldownBar("Roll", rollCD)
		task.delay(rollCD, function()
			rollDB = false
			script:FindFirstChild("CooledDown"):Play()
		end)
	end
	
	--if rollDB == false then
	--	rollDB = true
	--	task.delay(rollCD, function()
	--		rollDB = false
	--		script:FindFirstChild("CooledDown"):Play()
	--	end)
		
	--	hrp.AssemblyLinearVelocity = Vector3.zero
		
	--	rollServer:FindFirstChild("Roll"):FireServer()
	--	rollAnimation:Play()
		
	--	changeStateEvent:FireServer("Rolling", true)
		
	--	local direction = Vector3.new(cam.CFrame.LookVector.X * 4000, 25, cam.CFrame.LookVector.Z * 4000)
	--	hrp.CFrame = CFrame.lookAt(hrp.Position, direction)
		
	--	hrp:ApplyImpulse(direction)
		
	--	rollAnimation.Stopped:Once(function()
	--		changeStateEvent:FireServer("Rolling", false)
	--	end)
	--end
end

local function Jump(action_name, inputState)
	if action_name == "JUMP_ACTION" and inputState == Enum.UserInputState.Begin then
		if jumpDB == false then
			if canJump == true then
				canMove = false
				canSprint = false
				jumping = true
				
				for i, v in hrp:GetChildren() do
					if v.Name == "dashAttachment" or v.Name == "dashVelocity" then
						v:Destroy()
					end
				end

				jumpDB = true
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.Anchored = true
				
				jsAnimation:Play()
				jsAnimation.Stopped:Once(function()
					hrp.Anchored = false
					controllerManager.RootPart.AssemblyLinearVelocity = Vector3.zero

					canMove = true

					jumpPower = Vector3.new(hrp.CFrame.LookVector.X * 2000, 855, hrp.CFrame.LookVector.Z * 2000)
					print("jump")
					controllerManager.RootPart:ApplyImpulse(jumpPower)
					hum.Jump = true

					hum:ChangeState(Enum.HumanoidStateType.Jumping)
					
					local floor = partSensor.SensedPart
					if floor then
						floor:ApplyImpulseAtPosition(-jumpPower, partSensor.HitNormal)
					end
				end)

			end
		end
	end
end
hum.StateChanged:Connect(function(old, new)
	if new == Enum.HumanoidStateType.Landed then
		print("landed")
		if jumping == true then
			moduleGUI.CooldownBar("Jump", jumpCD)
			jumping = false
			canSprint = true
			effectsModule.emitParticleCFrame(Particles:FindFirstChild("DustSmall"), hrp.CFrame)

			landAnimation:Play()

			task.delay(jumpCD, function()
				jumpDB = false
			end)
		end
	end
end)
hum.StateChanged:Connect(function(oldState, newState)
	if oldState == Enum.HumanoidStateType.Freefall and newState == Enum.HumanoidStateType.Running then
		hum:ChangeState(Enum.HumanoidStateType.Landed)
		--print("landed")
	end
end)

hum.HealthChanged:Connect(function(health)
	if health <= 0 then
		print("Died")
		hum:ChangeState(Enum.HumanoidStateType.Dead)
		replicatedStorage:FindFirstChild("Events"):FindFirstChild("PlayerDead"):FireServer()
	end
end)

local function Update()
	updateSensor()
	updateMovementDirection()
	
	--print("smh")
	
	airController.MoveMaxForce = hrp.AssemblyLinearVelocity.Magnitude * controllerManager.BaseMoveSpeed
	airController.MoveSpeedFactor = math.clamp((hrp.AssemblyLinearVelocity.Magnitude) / 165, 1, 4)
	airController.TurnSpeedFactor = math.clamp((hrp.AssemblyLinearVelocity.Magnitude) / 165, 1, 4)
	--groundController.MoveSpeedFactor = math.clamp((hrp.AssemblyLinearVelocity.Magnitude) / 165, 1, 4)
	--groundController.TurnSpeedFactor = math.clamp((hrp.AssemblyLinearVelocity.Magnitude) / 165, 1.65, 4)
	
	if controllerManager.ActiveController == groundController then
		cas:BindAction("JUMP_ACTION", Jump, false, Enum.KeyCode.Space)
	else
		cas:UnbindAction("JUMP_ACTION")
	end
end

local function Sprint()
	if canSprint == true then
		sprinting = true
		runAnim:AdjustWeight(0)
		runAnim:AdjustSpeed(0)
		tween:Play()
		runAnim:Play(1)
		speed_tween2:Cancel()
		speed_tween:Play()
	end
end
local function StopSprint()
	sprinting = false
	runAnim:Stop(1)
	tween2:Play()
	--speed_tween:Cancel()
	--speed_tween2:Play()
end

uis.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == sprintBind then
		Sprint()
	elseif input.KeyCode == rollKeybind then
		Roll()
	end
end)

uis.InputEnded:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == sprintBind then
		StopSprint()
	end
end)

runService.RenderStepped:Connect(function()
	runAnim:AdjustSpeed(anim.Speed.Value)
	runAnim:AdjustWeight(anim.Speed.Value)
end)

partSensor:GetPropertyChangedSignal("SensedPart"):Connect(function()
	local part = partSensor.SensedPart
end)

local hurted = false
hum.HealthChanged:Connect(function(hp)
	if hp <= hum.MaxHealth / 2 then
		if hurted == false then
			hurted = true
			hurt.Looped = true
			hurt:Play(3)
		end
	else
		if hurted == true then
			hurted = false
			hurt:Stop(3)
		end
	end
end)

runService.RenderStepped:Connect(Update)

local currentPz = nil
local hasMusic = false
local mus

local music = replicatedStorage.music
local remoteEvents = replicatedStorage.remoteEvents
local Events = replicatedStorage.Events

runService.RenderStepped:Connect(function()
	for i, player in game.Players:GetPlayers() do
		if player.Team == game:GetService("Teams").patientZero then
			currentPz = player
			if hasMusic == false then
				hasMusic = true
				mus = music:FindFirstChild("placeholderZeroChase"):Clone()
				mus.Parent = currentPz.Character.PrimaryPart
			end
		end
	end

	if currentPz ~= nil then
		local distance = (hrp.Position - currentPz.Character.HumanoidRootPart.Position).Magnitude
		local chasing = false
		if distance <= 50 then
			if chasing == false then
				chasing = true
				mus:Play()
				if Events.LmsActive.Value == false then
					mus.Volume = 1
					remoteEvents.playSongBindable:Fire(music.placeholderAmbience)
				else
					mus.Volume = 0
					remoteEvents.stopSongBindable:Fire(music.placeholderAmbience)
				end
			end
		else
			if chasing == true then
				tween2:Play()
			end
			chasing = false
			mus.Volume = 0
		end
	end
end)