local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)

local plr = game.Players.LocalPlayer
local character = plr.Character or plr.CharacterAdded:Wait()
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local UIS = game:GetService("UserInputService")

local punchKeycode = Enum.UserInputType.MouseButton1

local punchDB = false
local punchCD = 2.25

local pAnim = script:WaitForChild("PunchAnim", 5)
local punchAnim = animator:LoadAnimation(pAnim)

local startSound = script:FindFirstChild("PunchStart")
local cooldownFinish = script:FindFirstChild("CooldownFinish")

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = {character}

local serverSide = script.Parent:FindFirstChild("PunchServer")
local attackEvent = serverSide:FindFirstChild("Attack")
local hitEvent = serverSide:FindFirstChild("Hit")

local tweenservice = game:GetService("TweenService")

local states = character:FindFirstChild("States")

local moduleGUI = require(plr:WaitForChild("PlayerGui", 11):WaitForChild("ModuleGUI"))

local changeStateEvent:RemoteEvent = character:WaitForChild("ChangeStateEvent", 5)

local TweenInfDash = TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.InOut, 0, false)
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

	local Tween1 = tweenservice:Create(vel, TweenInfDash, {LineVelocity = 74.5})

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
	for i = 1, 15, 1 do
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

local function PunchStart()
	if punchDB == false then
		punchDB = true
		startSound:Play()
		
		moduleGUI.CooldownBar("Punch", punchCD)
		
		punchAnim:Play(0.2)
		
		changeStateEvent:FireServer("Punching", true)
		
		task.delay(punchCD, function()
			cooldownFinish:Play()
			punchDB = false
		end)

		Dash()

		punchAnim:GetMarkerReachedSignal("Attack"):Once(function()
			local character, intersection = nil, nil

			attackEvent:FireServer()

			for i = 0, 87, 1 do
				if character == nil then
					character, intersection = RaycastModule.HitboxBlockcast(hrp, Vector3.new(5, 5, 0.1), hrp.CFrame.LookVector, 4, params, true)
					task.wait(0.00215)
				end
			end
			if character ~= nil then
				hitEvent:FireServer(character)
			end
			changeStateEvent:FireServer("Punching", false)
		end)
	end
end

UIS.InputBegan:Connect(function(inp)
	if inp.UserInputType == punchKeycode then
		print("Start")
		PunchStart()
	end
end)