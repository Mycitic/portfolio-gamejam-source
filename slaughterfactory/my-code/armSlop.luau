local TweenService = game:GetService("TweenService")

--game.Players.LocalPlayer.CharacterAdded:Wait()

local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera or workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
local character = player.Character --or player.CharacterAdded:Wait()
print("CHARACTER")
local charHum:Humanoid = character:WaitForChild("Humanoid", 12)
print("HUM")
local charControl:ControllerManager = character:WaitForChild("ControllerManager", 15)
print("MANAGER")
local gCon:GroundController = charControl:FindFirstChild("GroundController")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BindableEventsRep = ReplicatedStorage:WaitForChild("Events", 5):FindFirstChild("BindableEvents_Rep")
print("BINDABLE")

local UserInputService = game:GetService("UserInputService")

local GeneratedRooms = workspace["_GeneratedRooms"]

local START_ROOM:Model = GeneratedRooms:WaitForChild("startRoom", 15)
print("START_ROOM")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShakeModule = require(ReplicatedStorage.Modules.ShakeModule)


player.CameraMode = Enum.CameraMode.LockFirstPerson

local runService = game:GetService("RunService")

local viewModel = game.ReplicatedStorage:WaitForChild("viewModel")
local newViewModel = viewModel:Clone()
newViewModel.Parent =  camera
newViewModel.Name = "arms"
camera:WaitForChild("arms")

if character:FindFirstChild("Shirt") then
	local shirt = character:FindFirstChild("Shirt"):Clone()
	shirt.Parent = newViewModel
end

print(character.Name)
print("ARMS")

local holdAnim:AnimationTrack = newViewModel.Humanoid.Animator:LoadAnimation(newViewModel.animations.hold)
holdAnim.Looped = true
--holdAnim:Play()

local auraAnim:AnimationTrack = newViewModel.Humanoid.Animator:LoadAnimation(newViewModel.animations.aura)
auraAnim.Looped = false

local fallAnim:AnimationTrack = newViewModel.Humanoid.Animator:LoadAnimation(newViewModel.animations.fall)
fallAnim.Looped = true

local bController = require(script:WaitForChild("batController"))
print("BAT")
local contextActionService = game:GetService("ContextActionService")

local fog = game.Lighting.FogEnd
local running = 0
local bobCF = CFrame.new()
local swayCF = CFrame.new()

runService.RenderStepped:Connect(function(deltaTime)
	if fallAnim.IsPlaying == true or auraAnim.IsPlaying == true then
		gCon.MoveSpeedFactor = 0
		gCon.TurnSpeedFactor = 0
		camera.CameraType = Enum.CameraType.Custom
		--camera.CFrame = newViewModel.campoint.CFrame
		math.min(deltaTime, 0.000000000001)
		camera.arms:PivotTo(camera.CFrame * CFrame.new(0.25, -4, -1.5))
	else
		local mouseDelta = UserInputService:GetMouseDelta() / 50

		gCon.MoveSpeedFactor = 1
		gCon.TurnSpeedFactor = 1
		camera.CameraType = Enum.CameraType.Custom
		math.min(deltaTime, 0.000000000001)

		if charControl.MovingDirection.Magnitude > 0 then
			running = 1
			print("is")
		else
			running = 0
		end

		local swayX = math.clamp(mouseDelta.X, -0.2, 0.2)
		local swayY = math.clamp(mouseDelta.Y, -0.2, 0.2)

		local bobX = math.cos(tick() * 5 * charControl.BaseMoveSpeed/30) * .2
		local bobY = math.abs(math.sin(tick() * 6 * charControl.BaseMoveSpeed/30) * .3)

		bobCF:Lerp(CFrame.new(bobX * running, bobY * running, 0), .4)
		swayCF:Lerp(CFrame.new(swayX, swayY, 0), .3)

		camera.arms.PrimaryPart.CFrame = (camera.CFrame * CFrame.new(0.25, -4, -1.5)) * bobCF * swayCF
	end
end)

local ti = TweenInfo.new(4.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut)

local fogTween = TweenService:Create(game.Lighting, ti, {FogEnd = fog})

game.Lighting.FogEnd = 25

print("good to go?")

holdAnim:Stop()

fallAnim:Play()
player.PlayerGui.Death.Enabled = false
script:FindFirstChild("fallingDown"):Play()
task.delay(0.35, function()
	charHum.RootPart.Anchored = false
end)

local touched = false

START_ROOM:WaitForChild("Start", 6).Touched:Connect(function(otherpart)
	if otherpart.Parent == character then
		if touched == false then
			touched = true
			fallAnim:Stop()
			fogTween:Play()
			script:FindFirstChild("fallingDown"):Stop()
			script:FindFirstChild("landing_LAYER1"):Play()
			script:FindFirstChild("landing_LAYER2"):Play()
			script:FindFirstChild("landing_LAYER3"):Play()
			auraAnim:Play(0.2, 1, 0.4)
			ShakeModule.Shake(player, 0.25, 0.025, 0.25)

			task.delay(1.5, function()
				auraAnim:Stop(1.5)
				newViewModel.campoint:Destroy()
				holdAnim:Play(0.5)
				contextActionService:BindAction("lightSwing", bController.lightAttack, true, Enum.UserInputType.MouseButton1)
				contextActionService:BindAction("heavySwing", bController.chargeHeavy, true, Enum.UserInputType.MouseButton2)
				contextActionService:BindAction("parry", bController.parry, true, Enum.KeyCode.R)
				script.Parent:WaitForChild("ScreenEffects").Enabled = true
				script.Parent:WaitForChild("PlayerStats").Enabled = true
				script.Parent:WaitForChild("hp").Enabled = true
			end)
		end
	end
end)

ReplicatedStorage.Events.BindableEvents_Rep:WaitForChild("ParryEnemy").Event:Connect(function(enemy:Model)
	bController.ActivateParry(enemy)
end)

task.wait(0.5)

local charBodyColors = character:WaitForChild("Body Colors", 15)

local rightArm = newViewModel:WaitForChild("Right Arm", 15)
local charRightArm = character:WaitForChild("Right Arm", 15)
if rightArm and charBodyColors then
	rightArm.Color = charBodyColors.RightArmColor3
end
local leftArm = newViewModel:WaitForChild("Left Arm", 15) 
local charLeftArm = character:WaitForChild("Left Arm", 15)
if leftArm and charBodyColors then
	leftArm.Color = charBodyColors.LeftArmColor3
end
