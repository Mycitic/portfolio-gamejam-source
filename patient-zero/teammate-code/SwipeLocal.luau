local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)

local plr = game.Players.LocalPlayer
local character = plr.Character or plr.CharacterAdded:Wait()
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local UIS = game:GetService("UserInputService")

local punchKeycode = Enum.KeyCode.Q

local swipeDB = false
local swipeCD = 3.8

local sAnim = script:WaitForChild("SwipeAnimation", 6)
local swipeAnim = animator:LoadAnimation(sAnim)

local startSound = script:WaitForChild("SwipeStart")
local cooldownFinish = script:WaitForChild("CooldownFinish")

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = {character}

local serverSide = script.Parent:WaitForChild("SwipeServer", 6)
local attackEvent = serverSide:FindFirstChild("Attack")
local hitEvent = serverSide:FindFirstChild("Hit")

local tweenservice = game:GetService("TweenService")

local states = character:WaitForChild("States", 6)

local changeStateEvent:RemoteEvent = character:WaitForChild("ChangeStateEvent", 3)

local moduleGUI = require(plr:WaitForChild("PlayerGui", 11):WaitForChild("ModuleGUI"))

local TweenInfDash = TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.InOut, 0, false)
local function Dash()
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

	local Tween1 = tweenservice:Create(vel, TweenInfDash, {LineVelocity = 75.5})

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

	local ray = nil
	for i = 1, 11, 1 do
		ray = workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * 5, params)
		if ray then
			print(ray.Instance.Name)
			hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
			if vel ~= nil then
				vel:Destroy()
				attachment:Destroy()
				vel = nil
				attachment = nil
			end
		end
		task.wait(0.1)
	end
end

local function SwipeStart()
	startSound:Play()
	swipeAnim:Play(0.2)
	
	moduleGUI.CooldownBar("Alt", swipeCD)
	
	task.spawn(function()
		Dash()
	end)	
	swipeAnim:GetMarkerReachedSignal("Attack"):Once(function()
		local character, intersection = nil, nil
		
		attackEvent:FireServer()
		
		for i = 0, 99, 1 do
			if character == nil then
				character, intersection = RaycastModule.HitboxBlockcast(hrp, Vector3.new(6, 6, 0.1), hrp.CFrame.LookVector, 11, params, true)
				task.wait(0.006)
			end
		end
		if character ~= nil then
			hitEvent:FireServer(character, intersection)
		end
	end)
end

UIS.InputBegan:Connect(function(inp)
	if inp.KeyCode == punchKeycode then
		print("Start")
		if swipeDB == false then
			print("Start")
			swipeDB = true
			if states:FindFirstChild("Leaping").Value == false then
				SwipeStart()
			end
			task.wait(swipeCD)
			cooldownFinish:Play()
			swipeDB = false
		end
	end
end)