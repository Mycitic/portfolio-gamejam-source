local playerCharacter = script.Parent
local player = game.Players:GetPlayerFromCharacter(playerCharacter)

local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local repstorage = game:GetService("ReplicatedStorage")

local interfaceEffects = require(repstorage.Modules.Interfaces.InterfaceEffects)
local tutora = require(repstorage.tutoria)
local musicEffects = require(repstorage.Modules.Interfaces.MusicEffects)
local soundService = game:GetService("SoundService")

local fovGoal1 = {}
fovGoal1.FieldOfView = 105
local fovGoal2 = {}
fovGoal2.FieldOfView = 70
local fovGoal3 = {}
fovGoal3.FieldOfView = 170

local tweenService = game:GetService("TweenService")
local runTweenTrack = tweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Circular, Enum.EasingDirection.Out), fovGoal1)
local stopTweenTrack = tweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Circular, Enum.EasingDirection.Out), fovGoal2)
local dashTweenTrack = tweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.25, Enum.EasingStyle.Circular, Enum.EasingDirection.Out), fovGoal3)

local wallRunning = true
local vaulting = true


local grappleModule = require(playerCharacter:WaitForChild("grappleModule"))
player.CameraMode = Enum.CameraMode.LockFirstPerson
playerCharacter.Humanoid.CameraOffset = Vector3.new(0,-1.5,-1)
playerCharacter.Humanoid.WalkSpeed = 100
playerCharacter.Humanoid.JumpHeight = 12
playerCharacter.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
playerCharacter.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
local HRP = playerCharacter:WaitForChild("HumanoidRootPart")
playerCharacter:SetAttribute("tutorialAdvancement", 1)

local moving = false
playerCharacter.Humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
if playerCharacter.Humanoid.MoveDirection.Magnitude > 0 then
	if moving == false then
		runTweenTrack:Play()
		moving = true
	end
elseif playerCharacter.Humanoid.MoveDirection.Magnitude <= 0 then
	if moving == true then
		stopTweenTrack:Play()
		moving = false
	end
end
end)

local limit = 0
local allowedToJump = true
userInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if allowedToJump == true then
		if input.KeyCode == Enum.KeyCode.Space then
			if limit < 2 then
				playerCharacter.Humanoid:ChangeState("Jumping")
				playerCharacter:FindFirstChild("doubleJumpEvent"):Fire()
				interfaceEffects.RegenEffect(player, "doubleJumpRegen")
				limit = limit + 1
			end
		end
	end
end)

local dashLimit = 0
local dashTrack = playerCharacter.Humanoid:LoadAnimation(script.dashTest)
userInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if dashLimit == 0 then
		if input.KeyCode == Enum.KeyCode.LeftShift then
			if playerCharacter.Humanoid:GetState() == Enum.HumanoidStateType.Freefall then
				dashLimit = dashLimit + 1
				local lookVector = workspace.CurrentCamera.CFrame.LookVector
				playerCharacter.Head:ApplyImpulse(Vector3.new(lookVector.X * 2500, 500, lookVector.Z * 2500))
				game.SoundService.dash:Play()
				playerCharacter.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
				dashTrack:Play()
				dashTweenTrack:Play()
				playerCharacter:FindFirstChild("dashEvent"):Fire()
				interfaceEffects.RegenEffect(player, "dashRegen")
				wait(dashTweenTrack.TweenInfo.Time)
				if moving == true then
					runTweenTrack:Play()
				else
					stopTweenTrack:Play()
				end
			end
		end
	end
end)


local yPos = false
local yNeg = false
local yNeut = true
local slideTrack = playerCharacter.Humanoid.Animator:LoadAnimation(script.slideTest)
local monkeyBarTrack = playerCharacter.Humanoid.Animator:LoadAnimation(script.monkeyBarTest)
local velocity = Instance.new("LinearVelocity")
local attachment = Instance.new("Attachment")
local jumpSlideCancel = false
local slideBool = false
userInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if input.KeyCode == Enum.KeyCode.C then
		if slideBool == false then
			if playerCharacter.Humanoid.MoveDirection.Magnitude > 0 then
				slideBool = true
				if playerCharacter.Humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
					slideTrack = playerCharacter.Humanoid.Animator:LoadAnimation(script.slideTest)
					slideTrack:Play()
					userInputService.JumpRequest:Connect(function()
						jumpSlideCancel = true
						return
					end)
					--local playerOrientation = playerCharacter:GetPivot():ToOrientation()
					--playerCharacter.Humanoid.WalkSpeed = 0
					playerCharacter.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
					playerCharacter.Humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
					attachment = Instance.new("Attachment")
					attachment.Parent = playerCharacter.PrimaryPart
					attachment.Name = "temp0"
					velocity = Instance.new("LinearVelocity")
					velocity.Parent = playerCharacter.PrimaryPart
					velocity.Attachment0 = attachment
					velocity.Name = "temp1"
					velocity.RelativeTo = Enum.ActuatorRelativeTo.World
					velocity.MaxForce = 15000
					playerCharacter.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
					local lookVector = workspace.CurrentCamera.CFrame.LookVector
					local zVector = workspace.CurrentCamera.CFrame.ZVector
					slideTrack:Play()
					if yNeg then
						playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, -2500, 0))
						velocity.MaxForce = 15000
					else
						velocity.MaxForce = 15000
					end
					slideTrack:Play()
					playerCharacter:FindFirstChild("slideEvent"):Fire()
					while input.KeyCode == Enum.KeyCode.C do
						if playerCharacter.Humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
							if yNeg then
								velocity.VectorVelocity = Vector3.new(lookVector.X * 10000, -2500, lookVector.Z * 10000)
							elseif yPos then
								break
							elseif yNeut then
								velocity.VectorVelocity = velocity.VectorVelocity/1.3
							end
						else
							break
						end
						if jumpSlideCancel == true then
							jumpSlideCancel = false
							slideTrack:Stop()
							slideTrack:Destroy()	
							break
						end
						runService.Heartbeat:Wait()
					end
					jumpSlideCancel = false
					if slideTrack.IsPlaying then
						slideTrack:Stop()
						slideTrack:Destroy()
					end
					playerCharacter.Humanoid.WalkSpeed = 100
					velocity:Destroy()
					attachment:Destroy()
					return
				else
					jumpSlideCancel = false
					if slideTrack.IsPlaying then
						slideTrack:Stop()
						slideTrack:Destroy()
					end
					return
				end
			end
		end
	end		
end)

userInputService.InputEnded:Connect(function(input, gp)
	if gp then
		return
	end
	if input.KeyCode == Enum.KeyCode.C then
		playerCharacter.Humanoid.WalkSpeed = 100
		if slideTrack.IsPlaying then
			slideTrack:Stop()
			slideTrack:Destroy()
		end
		velocity:Destroy()
		jumpSlideCancel = false
		attachment:Destroy()
		playerCharacter.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		playerCharacter.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running, true)
		allowedToJump = true
		slideBool = false
	end
end)

local debounce = false
local MbarDebounce = false
local tpDebounce = false
local wallDB = false
local winnerDebounce = false
local finalTutorial = false

local yState = playerCharacter:GetPivot().Position.Y
runService.RenderStepped:Connect(function()
	for _, characterPart in playerCharacter:GetChildren() do
		if characterPart:IsA("BasePart") or characterPart:IsA("Beam") and characterPart.Name ~= "Head" then
			characterPart.LocalTransparencyModifier = 0
		end
	end
		yState = playerCharacter:GetPivot().Position.Y - yState
		if yState > 0.05  then
			yNeut = false
			yPos = true
			yNeg = false
			--print("positive, y = " .. yState)
			yState = playerCharacter:GetPivot().Position.Y
		elseif yState < -0.05 then
			yNeut = false
			yPos = false
			yNeg = true
			--print("negative, y = " .. yState)
			yState = playerCharacter:GetPivot().Position.Y
		else
			yNeut = true
			yPos = false
			yNeg = false
			yState = playerCharacter:GetPivot().Position.Y
		end
		
	if playerCharacter.Humanoid:GetState() == Enum.HumanoidStateType.Landed then
		limit = 0
		dashLimit = 0
	end
	if playerCharacter.Humanoid:GetState() == Enum.HumanoidStateType.Freefall then
		--
	end
	
	task.spawn(function()
		playerCharacter:WaitForChild("HumanoidRootPart").Touched:Connect(function(hit:BasePart)
			if hit:HasTag("recoveryPart") then
				if debounce then
					return
				end
				debounce = true
				playerCharacter.PrimaryPart.AssemblyLinearVelocity = Vector3.new(nil,0,nil)
				playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, 3000, 0))
				playerCharacter.Humanoid.Health = playerCharacter.Humanoid.Health - 20
				dashLimit = 0
				limit = 0
				grappleModule.undebounce()
				playerCharacter:FindFirstChild("hitKillFloor"):Fire()
				wait(0.1)
				debounce = false
			elseif hit:HasTag("MonkeyBar") then
				if MbarDebounce then
					return
				end
				MbarDebounce = true
				playerCharacter:FindFirstChild("monkeyBarEvent"):Fire()
				--playerCharacter.PrimaryPart:ApplyImpulse(hit.CFrame.LookVector * 1240 * -1)
				--playerCharacter.PrimaryPart.CFrame = hit.CFrame * CFrame.new(0, hit.Size.Magnitude * -1, 0)
				
				limit = 0
				dashLimit = 0
				grappleModule.undebounce()
				
				monkeyBarTrack.Looped = false
				monkeyBarTrack:Play()
				playerCharacter.PrimaryPart:ApplyImpulse(hit.CFrame.LookVector * 2000)
				playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, 2125, 0))
				playerCharacter:PivotTo(hit:GetPivot())
				grappleModule.undebounce()
				task.delay(0.25, function()
					MbarDebounce = false
				end)
				
			elseif hit:HasTag("teleporter") then
				if tpDebounce then
					return
				end
				game.SoundService:FindFirstChild("comp"):Play()
			   tpDebounce = true
			   print("hit")
			   repstorage.Events.Interfaces.fadeEffectBindable:Fire(0.35, 0.75, 0.5, Color3.new(1, 1, 1))
				game.SoundService:FindFirstChild("teleport"):Play()
			   task.delay(1, function()
					playerCharacter:PivotTo(hit:FindFirstChild("teleportTo").Value:GetPivot())
					tutora.AdvanceTutorial(player, hit:GetAttribute("setTutorialAdvancement"))
					
					task.delay(0.1, function()
						tpDebounce = false
					end)
			   end)
			elseif hit:HasTag("debugTeleport") then
				tpDebounce = true
				print("hit")
				repstorage.Events.Interfaces.fadeEffectBindable:Fire(0.35, 0.75, 0.5, Color3.new(1, 1, 1))
				game.SoundService:FindFirstChild("teleport"):Play()
				task.delay(1, function()
					playerCharacter:PivotTo(hit:FindFirstChild("toTeleport").Value:GetPivot())
					
					task.delay(0.1, function()
						tpDebounce = false
					end)
				end)
				
			elseif hit:HasTag("killWall") then
				if wallDB == false then
					playerCharacter.Humanoid.Health -= 79
					playerCharacter.PrimaryPart:ApplyImpulse(hit.CFrame.LookVector * 4555)
					playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, 4500, 0))
					playerCharacter:FindFirstChild("hitWall"):Fire()
					
					limit = 0
					dashLimit = 0
					grappleModule.undebounce()
					
					wallDB = true
					task.delay(1, function()
						wallDB = false
					end)
				end
			elseif hit:HasTag("tpRecovery") then
				if tpDebounce == false then
					playerCharacter:PivotTo(hit:FindFirstChild("to").Value:GetPivot())
					tpDebounce = true
					task.delay(0.1, function()
						tpDebounce = false
					end)
				end
			elseif hit:HasTag("winPart") then
				if winnerDebounce then
					return
				end
				repstorage.playerWon:FireServer(player)
				playerCharacter:PivotTo(workspace.loadTeleport.winTeleport:GetPivot())
				winnerDebounce = true
				playerCharacter:FindFirstChild("Humanoid").Health = 100
				task.delay(1, function()
					winnerDebounce = false
				end)
			elseif hit:HasTag("wallRun") then
				if wallDB == false then
					wallDB = true
					playerCharacter.PrimaryPart:ApplyImpulse(hit.CFrame.LookVector * 2444)
					playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, 2450, 0))
					playerCharacter:FindFirstChild("wallHopEvent"):Fire()
					
					task.delay(0.75, function()
						wallDB = false
					end)
				end
			elseif hit:HasTag("startBigTutorial") then
				if finalTutorial == false then
					finalTutorial = true
					local ma = workspace.tutorialMap.Model:FindFirstChild("DISPLAYUSETHISONE")
					
					workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
					workspace.CurrentCamera.CFrame = workspace.tutorialMap.Model:FindFirstChild("DISPLAYUSETHISONE").camera.CFrame
					musicEffects.PlayMusic(soundService.Music:FindFirstChild("tutorialThemes"):FindFirstChild("14"), 1, 1, 0.6, true)
					local ogW = playerCharacter.Humanoid.WalkSpeed
					
					print("starting")
					
					playerCharacter.Humanoid.WalkSpeed = 0
					task.delay(3, function()
						local killWall = ma.KillWall.killWall
						local points = ma.KillWall.points.mpoints
						killWall.tutWall.ParticleEmitter.Enabled = true
						task.delay(4, function()
							interfaceEffects.Countdown(player, "Run!", soundService:FindFirstChild("specialType"))
							task.delay(2, function()
								repstorage.bindStartNodedWall:Fire(killWall.tutWall, points, nil, 65, ma.visualWall, ma.startBarrier)
								workspace.CurrentCamera.CFrame = playerCharacter.Head.CFrame
								workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
								killWall.tutWall:AddTag("tutorialWall")
								playerCharacter.Humanoid.WalkSpeed = ogW
							end)
						end)
					end)
				end
			elseif hit:HasTag("tutorialWall") then
				if wallDB == false then
					playerCharacter.PrimaryPart:ApplyImpulse(hit.CFrame.LookVector * 4555)
					playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, 4500, 0))
					playerCharacter:FindFirstChild("hitWall"):Fire()

					limit = 0
					dashLimit = 0
					grappleModule.undebounce()

					wallDB = true
					task.delay(1, function()
						wallDB = false
					end)
				end
			elseif hit:HasTag("tutorialRecovery") then
				if debounce then
					return
				end
				debounce = true
				playerCharacter.PrimaryPart.AssemblyLinearVelocity = Vector3.new(nil,0,nil)
				playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, 3000, 0))
				dashLimit = 0
				limit = 0
				grappleModule.undebounce()
				playerCharacter:FindFirstChild("hitKillFloor"):Fire()
				wait(0.1)
				debounce = false
			elseif hit:HasTag("winTutorial") then
				if winnerDebounce then
					return
				end
				repstorage.finishTutorial:FireServer(player)
				playerCharacter:PivotTo(workspace.loadTeleport.winTeleport:GetPivot())
				winnerDebounce = true
				playerCharacter:FindFirstChild("Humanoid").Health = 100
				task.delay(1, function()
					winnerDebounce = false
				end)
			end
		end)
	end)
	
	-------
	
	if moving == true then
		if vaulting == false and playerCharacter.Humanoid:GetAttribute("Grappling") == false then
			local params = RaycastParams.new()
			local fil = {}
			params.FilterType = Enum.RaycastFilterType.Exclude
			-- wait
			for i, v in workspace:GetDescendants() do
				if v:HasTag("NonVaultable") then
					table.insert(fil, v)
				end
			end
			for i, v in playerCharacter:FindFirstChild("Left Leg"):GetTouchingParts() do
				table.insert(fil, v)
			end
			for i, v in playerCharacter:FindFirstChild("Right Leg"):GetTouchingParts() do
				table.insert(fil, v)
			end
			--can you pause for a second i need to test sliding
			local LegsResult = nil
			LegsResult = workspace:Raycast(playerCharacter.HumanoidRootPart.Position, playerCharacter.HumanoidRootPart.CFrame.LookVector * 7 + playerCharacter.HumanoidRootPart.CFrame.UpVector * -5, params)
			if playerCharacter.Humanoid.FloorMaterial ~= Enum.Material.Air then
				if LegsResult then
					print("got legsResult")
					local headResult = nil

					headResult = workspace:Raycast(playerCharacter.Head.Position, Vector3.new(playerCharacter.Head.CFrame.LookVector.X * 6, playerCharacter.Head.CFrame.LookVector.Y * 25, playerCharacter.Head.CFrame.LookVector.Z * 6), params)
					local part = Instance.new("Part")

					if headResult then
						print("got headresult..")
						return
					else
						vaulting = true
						print("vaulted!")
						playerCharacter.PrimaryPart:ApplyImpulse(LegsResult.Instance.CFrame.LookVector * 85)
						playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, math.clamp(LegsResult.Instance.Size.Y * 200, 100, 900), 0))
						script:FindFirstChild("sl"):Play()
						for i, v in playerCharacter:GetChildren() do
							if v:IsA("BasePart") then
								v.CanCollide = false
							end
						end
						task.delay(0.1, function()
							for i, v in playerCharacter:GetChildren() do
								if v:IsA("BasePart") then
									--playerCharacter:PivotTo(LegsResult.Instance.CFrame + Vector3.new(0, 3, 0))
									v.CanCollide = true
								end
							end
						end)
						task.delay(0.75, function()
							vaulting = false
						end)
					end
				end
			end
		end
	end
	
	local HRP = playerCharacter:FindFirstChild("HumanoidRootPart")
	local primaryAtt = Instance.new("Attachment")
	primaryAtt.Parent = playerCharacter.PrimaryPart
	local hrpAtt = Instance.new("Attachment")
	hrpAtt.Parent = HRP
	local velocity = Instance.new("LinearVelocity")
	velocity.Parent = playerCharacter.PrimaryPart
	velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	velocity.Enabled = false
	velocity.MaxForce = 100
	velocity.Attachment0 = primaryAtt
	velocity.ForceLimitsEnabled = false
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	
	local wallRunAlign = Instance.new("AlignPosition")
	wallRunAlign.Parent = playerCharacter.PrimaryPart
	wallRunAlign.Attachment0 = primaryAtt
	wallRunAlign.Enabled = false
	wallRunAlign.Responsiveness = 1
	wallRunAlign.MaxForce = 35
	wallRunAlign.MaxVelocity = 35
	wallRunAlign.ApplyAtCenterOfMass = true
	wallRunAlign.RigidityEnabled = true
	
	local function rayStop()
		if velocity.Enabled == true then
			if velocity.Attachment1 ~= nil then
				velocity.Enabled = false
				velocity.Attachment1:Destroy()
				velocity.Attachment1 = nil
				task.delay(0.25, function()
					wallRunning = false
				end)
			end
		end
	end
	if moving == true then
		if wallRunning == false then
			if playerCharacter.Humanoid:GetAttribute("Grappling") == false then
				
				
				local WRParams = RaycastParams.new()
				WRParams.FilterType = Enum.RaycastFilterType.Include
				local filter = {}
				for i, v in game:GetDescendants() do
					if v:IsA("BasePart") then
						if v:HasTag("WallRun") then
							table.insert(filter, v)
						end
					end
				end
				WRParams.FilterDescendantsInstances = filter
				
				local leftRay = workspace:Raycast(HRP.Position, HRP.CFrame.RightVector*-8, WRParams)
				local rightRay = workspace:Raycast(HRP.Position, HRP.CFrame.RightVector*8, WRParams)
				
				
				print("raying!")
				
				local function rayStart(rayResult:RaycastResult)
					print(rayResult.Normal)
					if rayResult.Normal ~= 0 then
						wallRunning = true
						local vectorUsed = rayResult.Normal * Vector3.new(0, 1, 0)
						velocity.Enabled = true
						wallRunning = true
						local atta = Instance.new("Attachment")
						atta.Parent = rayResult.Instance
						velocity.MaxForce = 455
						velocity.LineVelocity = 75
						playerCharacter.PrimaryPart:ApplyImpulse(Vector3.new(0, 1000, 0))
						playerCharacter:FindFirstChild("wallHopEvent"):Fire()
						velocity.LineDirection = vectorUsed
						velocity.Attachment1 = atta
						print("wallRunning!!!!")
						
						task.delay(0.2, function()
							rayStop()
						end)
					end
				end
				
				
				if rightRay then
					rayStart(rightRay)
					print("gotRightRay")
				elseif leftRay then
					rayStart(leftRay)
					print("gotLeftRay")
				elseif rightRay and leftRay then
					if rightRay.Distance < leftRay.Distance then
						rayStart(rightRay)
						print("gotRightRay")
					else
						rayStart(leftRay)
						print("gotLeftRay")
					end
				elseif not rightRay then
					rayStop()
				elseif not leftRay then
					rayStop()
				end
			end
		end
	end
	
	playerCharacter.Humanoid.StateChanged:Connect(function(o, n)
		if n == Enum.HumanoidStateType.Jumping or Enum.HumanoidStateType.Landed then
			if velocity.Enabled == true then
				if velocity.Attachment1 ~= nil then
					rayStop()
				end
			end
	
		end
	end)
	
	userInputService.JumpRequest:Connect(function()
		
		if velocity.Enabled == true then
			if velocity.Attachment1 ~= nil then
				rayStop()
			end
		end
	end)
end)

playerCharacter:FindFirstChild("hookShot").Event:Connect(function()
	limit = 0
	dashLimit = 0
end)

	-- look at discord!!!!!!!!!!!!!!!!!!!




-- can I turn first person mode off real quick I
--sure

--camera will be a lil offset though
-- that's fine
