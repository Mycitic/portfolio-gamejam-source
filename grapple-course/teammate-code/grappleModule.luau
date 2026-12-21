local module = {}

local player = game.Players.LocalPlayer
local char = script.Parent
local replicatedStorage = game:GetService("ReplicatedStorage")
local userInputService = game:GetService("UserInputService")
local modules = replicatedStorage:FindFirstChild("Modules")
local interfaceModules = modules:FindFirstChild("Interfaces")
local interfaceEffects = require(interfaceModules.InterfaceEffects)
local tweenService = game:GetService("TweenService")
local runService = game:GetService("RunService")
local shakes = replicatedStorage:FindFirstChild("Events"):FindFirstChild("Shakes")

module.gS = Instance.new("Animation")
module.gS.AnimationId = "rbxassetid://106951241249383"
module.gL = Instance.new("Animation")
module.gL.AnimationId = "rbxassetid://133536632522791"
module.gF = Instance.new("Animation")
module.gF.AnimationId = "rbxassetid://85025731919271"

local grappleStart = char.Humanoid.Animator:LoadAnimation(module.gS)
local grappleLatch = char.Humanoid.Animator:LoadAnimation(module.gL)
local grappleFreefall = char.Humanoid.Animator:LoadAnimation(module.gF)

local soundService = game:GetService("SoundService")

local MODULE = require(interfaceModules.InterfaceEffects)

local key = Enum.UserInputType.MouseButton1

local debounce = false
local cooldown = 0.24
local beamPart
local beamPart2

local ropeExtended = false

function module.loadHook(player:Player, hook:Part)
	local usingHook = hook:Clone()
	usingHook.Parent = player.Character
	local motor = Instance.new("Motor6D")
	usingHook.Name = "Hook"
	motor.Parent = char:FindFirstChild("Right Arm")
	usingHook.CFrame = char:FindFirstChild("Right Arm").CFrame * CFrame.new(0, -19, 0)
	motor.Part0 = char:FindFirstChild("Right Arm")
	motor.Part1 = usingHook
	usingHook:AddTag("hookImmune")
	char.Humanoid:SetAttribute("Grappling", false)

	local att = Instance.new("Attachment")
	att.Name = "ConstraintAtt"
	att.Parent = char.PrimaryPart

	print("hook placed on ".. player.Name)
end

-- {{ NON MOVEMENT FUNCTIONS }}

function module.undebounce()
	if debounce == true then
		debounce = false
	end
end

local function breakGlass(part:Part)
	local ogPos = part.CFrame
	part.Anchored = false
	part.CanCollide = false
	local sound = soundService:FindFirstChild("glassPush"):Clone()
	sound.Parent = part
	sound:Play()
	part:ApplyImpulse(Vector3.new(math.random(-100, 100), math.random(-100, 100), math.random(-100, 100)))
	local ti = TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	local t = tweenService:Create(part, ti, {Transparency = 1})
	local eff = replicatedStorage.Effects.GlassShatter:Clone()
	eff.Parent = part
	t:Play()
	part:AddTag("hookImmune")
	
	module.undebounce()

	task.delay(0.3, function()
		eff.Enabled = false
	end)

	sound.Ended:Connect(function()
		task.delay(6, function()
			part.CFrame = ogPos
			part.Anchored = true
			eff:Destroy()
			part:RemoveTag("hookImmune")
		end)
	end)
end

local function pressButton(part:Part)
	if part:GetAttribute("Touched") == false then
		part:SetAttribute("Touched", true)
		part.Color = Color3.new(0.0509804, 1, 0)
		local sou = soundService.LeverV2:Clone()
		sou.Parent = part
		sou:Play()
		
		module.undebounce()
		
		local buttonPart = part.Parent:FindFirstChild("button")
		local point = part.Parent:FindFirstChild("buttonPoint")
		
		local ogPos = part.CFrame
		local ogCol = part.Color
		
		local ti = TweenInfo.new(0.15, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		local t = tweenService:Create(buttonPart, ti, {CFrame = point.CFrame})
		local t2 = tweenService:Create(buttonPart, ti, {Color = Color3.new(0.0509804, 1, 0)})
		
		local t3 = tweenService:Create(buttonPart, ti, {CFrame = ogPos})
		local t4 = tweenService:Create(buttonPart, ti, {Color = ogCol})
		t:Play()
		t2:Play()
		
		t.Completed:Connect(function()
			t:Destroy()
			t2:Destroy()
		end)

		task.delay(0.1, function()
			for i, v in part:GetChildren() do
				if v:IsA("ObjectValue") then
					local a = require(v.Value:FindFirstChild("SpecialEffect"))
					a.SpecialEffect()
					
					task.delay(5, function()
						a.ResetSpecial()
						part:SetAttribute("Touched", false)
						t3:Play()
						t4:Play()
					end)
				end
			end
		end)
	end
end

local function ToggleDisabler(part:Part)
	local ti = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	local t = tweenService:Create(part, ti, {Color = Color3.fromRGB(27, 42, 53)})
	local ogCol = part.Color
	t:Play()
	local sou = soundService.disablerToggle:Clone()
	sou.Parent = part
	sou:Play()
	part:AddTag("hookImmune")
	
	local buttonPart = part.Parent:FindFirstChild("northSide")
	local point = part.Parent:FindFirstChild("buttonPoint")

	local ti = TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	local t2 = tweenService:Create(buttonPart, ti, {Color = Color3.new(27, 42, 53)})
	t2:Play()
	
	t2.Completed:Connect(function()
		t2:Destroy()
	end)
	
	module.undebounce()
	
	task.delay(4, function()
		part.Color = ogCol
		part:RemoveTag("hookImmune")
		buttonPart.Color = ogCol
	end)
end


-- {{ function }}

function module.repelHook()
	if ropeExtended == false then
		local sh = char:FindFirstChild("shotPart")
		if sh then
			sh:Destroy()
		else
			return
		end
		script:FindFirstChild("repel"):Play()
		char.PrimaryPart:ApplyImpulse(Vector3.new(0, 1755, 0))
		char.Humanoid:SetAttribute("Grappling", false)
		beamPart:Destroy()
		beamPart = nil
		beamPart2:Destroy()
		beamPart = nil
		if grappleFreefall.IsPlaying == true then
			grappleFreefall:Stop()
		end
		if grappleLatch.IsPlaying == true then
			grappleLatch:Stop()
		end
		if grappleStart.IsPlaying == true then
			grappleStart:Stop()
		end
	end
end

local function spawnRope(origin:Vector3, direction:Vector3, part:Part)
	if debounce == false then
		script:FindFirstChild("ropeExtend"):Play()
		local rope = Instance.new("Part")
		rope.Shape = Enum.PartType.Block
		rope.Anchored = true
		rope:AddTag("hookImmune")
		ropeExtended = true
		rope.Parent = workspace
		rope.Size = Vector3.new(2, 2, direction.Magnitude)
		rope.Position = origin
		rope.CanCollide = true
		rope.Name = "Rope"
		rope.TopSurface = Enum.SurfaceType.Smooth
		rope.Material = Enum.Material.SmoothPlastic
		rope.Color = Color3.fromRGB(16, 16, 16)

		coroutine.wrap(function()
			repeat
				rope.CFrame = CFrame.lookAt(origin, workspace.CurrentCamera.Focus.Position + workspace.CurrentCamera.Focus.LookVector)
				task.wait()
			until ropeExtended == false
		end)()
		local Ttick = script:FindFirstChild("ropeTick")
		task.wait(1.5)
		Ttick.PlaybackSpeed = 1
		Ttick:Play()
		task.wait(1.5)
		Ttick.PlaybackSpeed = 1.25
		Ttick:Play()
		task.wait(1.5)
		Ttick.PlaybackSpeed = 1.5
		Ttick:Play()
		task.wait(1.5)
		Ttick.PlaybackSpeed = 1.75
		Ttick:Play()

		rope:Destroy()
		script:FindFirstChild("ropeExtend"):Play()
		task.delay(0.35, function()
			script:FindFirstChild("ropeExtend"):Stop()
			script:FindFirstChild("ropeRetract"):Play()

			rope:Destroy()
			ropeExtended = false

			module.undebounce()
			module.repelHook()
		end)
	end
end

function module.shootHook()
	if debounce == false then
		local hook = char:FindFirstChild("Hook")
		local cam = workspace.CurrentCamera


		local partsToInclude = {}
		for i, v in workspace:GetDescendants() do
			if v:IsA("BasePart") then
				if v:HasTag("hookImmune") == true or v.Parent:FindFirstChild("Humanoid") or v.Parent:IsA("Accessory") then
					table.insert(partsToInclude, v)
				end
			end
		end

		local params = RaycastParams.new()
		params.FilterDescendantsInstances = partsToInclude
		params.FilterType = Enum.RaycastFilterType.Exclude

		local cf = cam:GetPivot()
		local origin = cf.Position
		local direction = cf.LookVector * 300
		local Result = workspace:Raycast(origin, direction, params)
		print(direction)
		
		if Result then
			print("got result!>!>!>!>")
			print(Result.Instance.Name)
			debounce = true
			--local part = Instance.new("Part")
			--part.Position = Result.Position
			--part.Anchored = true
			--part.Parent = workspace
			--part.Size = Vector3.new(1, 1, 1)
			--part.Name = "remainder"
			--local hl = Instance.new("Highlight")
			--hl.Parent = Result.Instance

			script:FindFirstChild("shoot"):Play()

			local shotPart = Instance.new("Part")
			shotPart.Parent = char
			shotPart.CFrame = CFrame.lookAt(hook.Position, Result.Position)
			shotPart.Size = Vector3.new(1, 1, 1)
			shotPart.Name = "shotPart"
			shotPart.Anchored = true
			shotPart:AddTag("hookImmune")
			
			beamPart = Instance.new("Part")
			beamPart.Parent = workspace
			beamPart.Size = Vector3.new(1, 1, 1)
			beamPart.Anchored = true
			beamPart.CanCollide = false
			beamPart.CFrame = hook.CFrame
			
			beamPart2 = Instance.new("Part")
			beamPart2.Parent = workspace
			beamPart2.Size = Vector3.new(1, 1, 1)
			beamPart2.Anchored = true
			beamPart2.CanCollide = false
			beamPart2.CFrame = shotPart.CFrame

			local beam = hook:FindFirstChild("Beam"):Clone()
			beam.Parent = beamPart2
			local att0 = Instance.new("Attachment")
			att0.Parent = beamPart
			local att1 = Instance.new("Attachment")
			att1.Parent = beamPart2
			beam.Attachment0 = att0
			beam.Attachment1 = att1
			shotPart.CanCollide = false
			beamPart:AddTag("hookImmune")
			beamPart2:AddTag("hookImmune")
			
			coroutine.wrap(function()
				while beamPart ~= nil do
					beamPart.CFrame = hook.CFrame
					beamPart2.CFrame = shotPart.CFrame
					task.wait()
				end
			end)()

			local fr = Instance.new("Decal")
			fr.Texture = "rbxassetid://6441960457"
			fr.Face = Enum.NormalId.Front
			fr.Parent = shotPart


			local secCf = shotPart:GetPivot()
			local secdirection = secCf.LookVector * 12
			local secdirection2 = secCf.LookVector * 25
			local secdirection3 = secCf.LookVector * 25

			local alignOrientation = Instance.new("AlignOrientation")
			alignOrientation.Parent = shotPart
			alignOrientation.Attachment0 = att1
			alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
			alignOrientation.LookAtPosition = Result.Position
			alignOrientation.Responsiveness = 400

			--shotPart:ApplyImpulseAtPosition(direction, Result.Position)
			local partTweenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
			local twee = tweenService:Create(shotPart, partTweenInfo, {Position = Result.Position})
			local result2 = nil
			grappleStart:Play()
			twee:Play()
			repeat
				secdirection = secCf.LookVector * 12
				result2 = workspace:Raycast(shotPart.Position, secdirection, params)
				task.wait()
			until result2 ~= nil
			
			interfaceEffects.RegenEffect(player, "grappleRegen")
			
			if Result.Instance:HasTag("Rope") then
				if debounce == false then
					spawnRope(shotPart.Position, Result.Position, shotPart)
					debounce = true
				end
			end
			
			local function Go(result:RaycastResult)
				print("got result2")
				shotPart.Anchored = true
				script:FindFirstChild("latch"):Play()
				shotPart.Position = result.Position
				print("the part instance is ".. result.Instance.Name)


				task.delay(0.2, function()
					if ropeExtended == false then
						if result.Instance:HasTag("Button") == false then
							char.PrimaryPart:ApplyImpulse(cam.CFrame.LookVector * 3100)
							char.Humanoid:SetAttribute("Grappling", true)
						end
						script.Parent:FindFirstChild("hookShot"):Fire()
						local AlignPosition = Instance.new("AlignPosition")
						local ti = TweenInfo.new(0.86, Enum.EasingStyle.Circular, Enum.EasingDirection.Out)
						local goals = {}
						goals.MaxVelocity = 55
						--goals.MaxForce = 355
						char.Humanoid:SetAttribute("Grappling", true)
						local t = tweenService:Create(AlignPosition, ti, goals)
						AlignPosition.Parent = att1
						MODULE.FovBoost(player, 211, true, 1)
						AlignPosition.Attachment0 = char.PrimaryPart:FindFirstChild("ConstraintAtt")
						AlignPosition.Attachment1 = att1
						AlignPosition.Responsiveness = 77777
						AlignPosition.MaxForce = 1111
						AlignPosition.MaxVelocity = 10000
						AlignPosition.Visible = true
						AlignPosition.ApplyAtCenterOfMass = false
						AlignPosition.RigidityEnabled = false
						AlignPosition.ReactionForceEnabled = false
						AlignPosition.ForceLimitMode = Enum.ForceLimitMode.Magnitude
						grappleLatch:Play()
						grappleLatch.Stopped:Connect(function()
							grappleFreefall:Play()
						end)
						--t:Play()
						--char:PivotTo(shotPart:GetPivot())
						script:FindFirstChild("dash"):Play()
					else
						grappleLatch:Play()
						grappleLatch.Stopped:Connect(function()
							grappleFreefall:Play()
						end)
					end
					--char.PrimaryPart:ApplyImpulse(Vector3.new(0, 1222, 0))
				end)
				if result.Instance:HasTag("Glass") then
					breakGlass(result.Instance)
					module.repelHook()
				end
				if result.Instance:HasTag("Button") then
					pressButton(result.Instance)
					module.repelHook()
				end
				if result.Instance:HasTag("Disabler") then
					ToggleDisabler(result.Instance)
					module.repelHook()
					char.PrimaryPart:ApplyImpulse(cam.CFrame.LookVector * 4755 * -1)
				end
			end

			if result2 then
				Go(result2)
			else
				Go(Result)
			end
		else
			print("oops")
			script:FindFirstChild("tooFar"):Play()
			local chance = math.random(1, 99)
			if chance == 1 then
				MODULE.NotifyPlayer(player, "Not grappable.", MODULE.Warn, UDim2.new(0, 343, 0, 255), 0.03)
				task.delay(2, function()
					MODULE.NotifyPlayer(player, "Wait.", MODULE.Warn, UDim2.new(0, 343, 0, 255), 0.03)
					task.delay(1, function()
						MODULE.NotifyPlayer(player, "Grappable?", MODULE.Error, UDim2.new(0, 343, 0, 255), 0.03)
						task.delay(1.4, function()
							MODULE.NotifyPlayer(player, "Is that even a word??", MODULE.Error, UDim2.new(0, 343, 0, 255), 0.045)
							task.delay(1.6, function()
								MODULE.NotifyPlayer(player, "Ugh, this is confusing", MODULE.Message, UDim2.new(0, 343, 0, 255), 0.03)
								task.delay(1.7, function()
									MODULE.NotifyPlayer(player, "...This entire thing is confusing, to be honest.", MODULE.Message, UDim2.new(0, 343, 0, 255), 0.03)
									task.delay(2, function()
										MODULE.NotifyPlayer(player, "Why does a grappling hook affect gravity that much, anyway?", MODULE.Message, UDim2.new(0, 343, 0, 255), 0.045)
									end)
								end)
							end)
						end)
					end)
				end)
			else
				MODULE.NotifyPlayer(player, "Not applicable.", MODULE.Error, UDim2.new(0, 111, 0, 111), 0.0065, nil, nil, 0.3)
			end
		end
	end
end

char.Humanoid.StateChanged:Connect(function(old, new)
	if new == Enum.HumanoidStateType.Landed then
		if ropeExtended == false then
			task.delay(cooldown, function()
				module.undebounce()
			end)
		end
	end
end)
-- hi

return module
