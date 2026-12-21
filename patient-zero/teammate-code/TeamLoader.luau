local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")

local teamLoader = {}

local ServerStorage = game:GetService("ServerStorage")
local SurvivorLoader = ServerStorage.modules.TeamModules.TeamLoader.SurvivorLoader
local ZombieLoader = ServerStorage.modules.TeamModules.TeamLoader.ZombieLoader
local PatientZeroLoader = ServerStorage.modules.TeamModules.TeamLoader.PatientZeroLoader

local PZ_Scripts = PatientZeroLoader:FindFirstChild("ScriptLoader")
local SRV_Scripts = SurvivorLoader:FindFirstChild("ScriptLoader")
local ZB_Scripts = ZombieLoader:FindFirstChild("ScriptLoader")

local function tweenScale(startScale : number, endScale : number, tweenInfo : TweenInfo, model : Model)
	local elapsed = 0
	local scale = 0
	local tweenConnection

	local function onStep(deltaTime : number)
		elapsed = math.min(elapsed + deltaTime, tweenInfo.Time)

		local alpha = TweenService:GetValue(elapsed / tweenInfo.Time, tweenInfo.EasingStyle, tweenInfo.EasingDirection)

		scale = startScale + alpha * (endScale - startScale)

		model:ScaleTo(scale)

		if elapsed == tweenInfo.Time then
			tweenConnection:Disconnect()
		end
	end

	tweenConnection = RunService.Heartbeat:Connect(onStep)
end

function teamLoader.LoadBasicScripts(Character:Model)
	for i, v:BaseScript in script:FindFirstChild("BasicScriptLoader"):GetChildren() do
		if v:IsA("BaseScript") then
			local clone:BaseScript = v:Clone()
			clone.Parent = Character
		end
		if v:IsA("RemoteEvent") then
			local evClone = v:Clone()
			evClone.Parent = Character
		end
	end
end

local screamTI = TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local lightTI = TweenInfo.new(2.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut, 0, true)

local cylTI = TweenInfo.new(1, Enum.EasingStyle.Circular, Enum.EasingDirection.Out)
local cylTI2 = TweenInfo.new(1.6, Enum.EasingStyle.Circular, Enum.EasingDirection.In)

function teamLoader.LoadPatientZero(Player:Player)
	local oldCharacter = Player.Character
	local oldHumanoid:Humanoid = oldCharacter:WaitForChild("Humanoid", 5)
	local oldAnimator:Animator = oldHumanoid:WaitForChild("Animator", 5)
	
	local equippedSkin:Folder = Player:WaitForChild("EquippedSkin").Value
	
	Player.Team = Teams.patientZero
	
	oldHumanoid.EvaluateStateMachine = false
	local turninto = oldAnimator:LoadAnimation(PatientZeroLoader:FindFirstChild("TurnInto"))
	
	turninto:Play()
	
	local scream = PatientZeroLoader:FindFirstChild("Scream"):Clone()
	local chorus = scream:FindFirstChild("ChorusSoundEffect")
	local pitchShift = scream:FindFirstChild("PitchShiftSoundEffect")
	
	local screamTweenChorus = TweenService:Create(chorus, screamTI, {Depth = 0.325})
	local screamTweenPitchShift = TweenService:Create(pitchShift, screamTI, {Octave = 0.1})
	
	scream.Parent = oldHumanoid.RootPart
	scream:Play()
	screamTweenChorus:Play()
	screamTweenPitchShift:Play()
	
	--tweenScale(1, 2, screamTI, oldCharacter)
	
	local light = Instance.new("PointLight")
	light.Parent = oldHumanoid.RootPart
	light.Brightness = 0
	light.Range = 0
	light.Color = Color3.fromRGB(94, 110, 255)
	
	local lightTween = TweenService:Create(light, lightTI, {Brightness = 111, Range = 90})
	lightTween:Play()
	
	oldHumanoid.RootPart.Anchored = true
	
	local cylinder = Instance.new("Part")
	cylinder.Shape = Enum.PartType.Cylinder
	cylinder.Anchored = true
	cylinder.CanCollide = false
	cylinder.CanQuery = false
	cylinder.Material = Enum.Material.Neon
	cylinder.Parent = workspace
	cylinder.Position = oldCharacter.PrimaryPart.Position
	cylinder.Orientation = Vector3.new(0,0,90)
	cylinder.Color = Color3.fromRGB(108, 152, 255)
	cylinder.Size = Vector3.new(900, 0, 0)
	
	local cylTween1 = TweenService:Create(cylinder, cylTI, {Size = Vector3.new(900, 50, 50)})
	cylTween1:Play()
	cylTween1.Completed:Once(function()
		cylTween1:Destroy()
	end)

	turninto.Stopped:Wait()
	
	turninto:Destroy()
	
	lightTween:Destroy()
	screamTweenChorus:Destroy()
	screamTweenPitchShift:Destroy()

	local controllerManager = PZ_Scripts:FindFirstChild("ControllerManager"):Clone()
	
	local controllerScript = PZ_Scripts:FindFirstChild("ControllerScript"):Clone()
	local animateScript = PZ_Scripts:FindFirstChild("Animate"):Clone()
	local leapServer = PZ_Scripts:FindFirstChild("LeapServer"):Clone()
	local dashServer = PZ_Scripts:FindFirstChild("DashServer"):Clone()
	
	animateScript.walk.WalkAnim.AnimationId = equippedSkin:FindFirstChild("WalkAnim").AnimationId
	animateScript.run.RunAnim.AnimationId = equippedSkin:FindFirstChild("WalkAnim").AnimationId
	animateScript.jump.JumpAnim.AnimationId = equippedSkin:FindFirstChild("JumpAnim").AnimationId
	animateScript.fall.FallAnim.AnimationId = equippedSkin:FindFirstChild("FallAnim").AnimationId
	animateScript.idle.Animation1.AnimationId = equippedSkin:FindFirstChild("IdleAnim").AnimationId
	animateScript.idle.Animation2.AnimationId = equippedSkin:FindFirstChild("IdleAnim").AnimationId
	
	controllerScript.Fall.AnimationId = equippedSkin:FindFirstChild("FallAnim").AnimationId
	controllerScript.Land.AnimationId = equippedSkin:FindFirstChild("LandAnim").AnimationId
	controllerScript.RunAnim.AnimationId = equippedSkin:FindFirstChild("RunAnim").AnimationId
	controllerScript.Jump.AnimationId = equippedSkin:FindFirstChild("JumpAnim").AnimationId
	controllerScript.jumpStart.AnimationId = equippedSkin:FindFirstChild("jumpStartAnim").AnimationId
	controllerScript.dashAnims.Dash.AnimationId = equippedSkin:FindFirstChild("DashAnim").AnimationId
	controllerScript.dashAnims.DashEnd.AnimationId = equippedSkin:FindFirstChild("DashEndAnim").AnimationId
	controllerScript.dashAnims.DashStart.AnimationId = equippedSkin:FindFirstChild("DashStartAnim").AnimationId
	
	local NewCharacter = equippedSkin:FindFirstChild("PlayerModel"):Clone()
	NewCharacter.Parent = workspace
	
	NewCharacter.Name = Player.Name
	
	leapServer.Parent = NewCharacter
	dashServer.Parent = NewCharacter
	controllerManager.Parent = NewCharacter
	controllerManager.RootPart = NewCharacter:FindFirstChild("HumanoidRootPart")
	
	NewCharacter:PivotTo(oldCharacter:GetPivot())
	
	controllerScript.Parent = NewCharacter
	animateScript.Parent = NewCharacter
	
	local humanoid:Humanoid = NewCharacter:FindFirstChild("Humanoid")
	humanoid.EvaluateStateMachine = false
	
	oldCharacter:Destroy()
	Player.Character = NewCharacter
	
	teamLoader.LoadBasicScripts(NewCharacter)
	NewCharacter:SetAttribute("Team", "PatientZero")
	
	local states = PatientZeroLoader:FindFirstChild("States"):Clone()
	states.Parent = NewCharacter
	
	for i, part:BasePart in NewCharacter:GetChildren() do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end
	
	task.wait(0.1)
	
	local cylTween1 = TweenService:Create(cylinder, cylTI2, {Size = Vector3.new(900, 0, 0)})
	cylTween1:Play()
	cylTween1.Completed:Once(function()
		cylTween1:Destroy()
	end)
	
	local newHum:Humanoid = NewCharacter:FindFirstChild("Humanoid")
	local newAnimator = newHum:FindFirstChild("Animator")
	
	newHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	
	newHum.RootPart.CFrame = newHum.RootPart.CFrame * CFrame.Angles(math.rad(0), math.rad(0), math.rad(0))
	
	newHum.RootPart.Anchored = true
	
	local scream2 = PatientZeroLoader:FindFirstChild("PZ_Scream"):Clone()
	scream2.Parent = newHum.RootPart
	scream2:Play()
	
	local wakeUpAnim = newAnimator:LoadAnimation(PatientZeroLoader:FindFirstChild("WakeUp"))
	wakeUpAnim:Play()
	
	wakeUpAnim.Stopped:Connect(function()
		wakeUpAnim:Destroy()
		newHum.RootPart.Anchored = false
		leapServer.Enabled = true
		dashServer.Enabled = true
		animateScript.Enabled = true
		controllerScript.Enabled = true

		local punchLocal = PZ_Scripts:FindFirstChild("PunchLocal"):Clone()
		local punchServer = PZ_Scripts:FindFirstChild("PunchServer"):Clone()
		
		punchLocal.PunchAnim.AnimationId = equippedSkin:FindFirstChild("PunchAnim").AnimationId
		punchLocal.DownslamAnim.AnimationId = equippedSkin:FindFirstChild("DownslamAnim").AnimationId

		punchLocal.Parent = NewCharacter
		punchServer.Parent = NewCharacter
		punchLocal.Enabled = true
		punchServer.Enabled = true

		local swipeLocal = PZ_Scripts:FindFirstChild("SwipeLocal"):Clone()
		local swipeServer = PZ_Scripts:FindFirstChild("SwipeServer"):Clone()
		
		swipeLocal.SwipeAnimation.AnimationId = equippedSkin:FindFirstChild("SwipeAnim").AnimationId

		swipeLocal.Parent = NewCharacter
		swipeServer.Parent = NewCharacter
		swipeLocal.Enabled = true
		swipeServer.Enabled = true

		local soundScript = PZ_Scripts:FindFirstChild("SoundScript"):Clone()
		soundScript.Parent = NewCharacter
		soundScript.Enabled = true
		
		local passiveInfection = PZ_Scripts:FindFirstChild("PassiveInfection"):Clone()
		passiveInfection.Parent = NewCharacter
		passiveInfection.Enabled = true
		
		--Player.Character.Torso.placeholderZeroChase:Play()
		--game.ReplicatedStorage.music.placeholderAmbience:Stop()
	end)
end

function teamLoader.LoadSurvivor(player:Player)
	local character = player.Character
	local humanoid:Humanoid = character:WaitForChild("Humanoid", 5)
	
	player.Team = Teams.survivor
	
	character:SetAttribute("Team", "Survivor")
	for i, scr:BaseScript in character:GetChildren() do
		if scr:IsA("BaseScript") then
			scr.Enabled = false
			scr:Destroy()
		end
	end
	
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	
	local states = SurvivorLoader:FindFirstChild("States"):Clone()
	states.Parent = character
	teamLoader.LoadBasicScripts(character)
	
	local ControllerManager = SRV_Scripts:FindFirstChild("ControllerManager"):Clone()
	ControllerManager.Parent = character
	humanoid.EvaluateStateMachine = false
	
	local animate = SRV_Scripts:FindFirstChild("Animate"):Clone()
	animate.Parent = character
	animate.Enabled = true
	
	local controllerScript = SRV_Scripts:FindFirstChild("ControllerScript"):Clone()
	controllerScript.Parent = character
	controllerScript.Enabled = true
	ControllerManager.RootPart = humanoid.RootPart
	
	local rollServer = SRV_Scripts:FindFirstChild("RollServer"):Clone()
	rollServer.Parent = character
	rollServer.Enabled = true
	
	local infectionScript = SRV_Scripts:FindFirstChild("InfectionScript"):Clone()
	infectionScript.Parent = character
	infectionScript.Enabled = true
	
	character:SetAttribute("InfectionLevel", 0)
	character:SetAttribute("Team", "Survivor")
	character:SetAttribute("Infecting", false)
	
	local plrGui:PlayerGui = player:WaitForChild("PlayerGui", 11)
	local statsui = plrGui:FindFirstChild("StatsUI")
	local mainFrame = statsui:FindFirstChild("MainFrame")
	
	local infectionMeter = SurvivorLoader:FindFirstChild("infectionMeter"):Clone()
	infectionMeter.Parent = mainFrame
	
	local infectionVisual = SurvivorLoader:FindFirstChild("pzInfectionVisual"):Clone()
	infectionVisual.Parent = character:FindFirstChild("Head")
	
	--for i, part:BasePart in character:GetChildren() do
	--	if part:IsA("BasePart") then
	--		part.CanCollide = false
	--	end
	--end
end

local zombieTweenInf = TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
function teamLoader.LoadZombie(player:Player)
	local character = player.Character
	local humanoid:Humanoid = character:FindFirstChild("Humanoid")
	local animator:Animator = humanoid:FindFirstChild("Animator")
	
	player.Team = Teams.zombie
	if character.Head:FindFirstChild("pzInfectionVisual") then
		character.Head:FindFirstChild("pzInfectionVisual"):Destroy()
	end

	character:SetAttribute("Team", "Zombie")
	for i, scr:BaseScript in character:GetChildren() do
		if scr:IsA("BaseScript") then
			scr.Enabled = false
			scr:Destroy()
		end
	end
	
	for i, man:BaseScript in character:GetChildren() do
		if man:IsA("ControllerManager") then
			man:Destroy()
		end
	end
	
	character:SetAttribute("Team", "Zombie")
	humanoid.EvaluateStateMachine = false
	
	for i, v in character:GetChildren() do
		if v:IsA("BasePart") then
			if v:FindFirstChildOfClass("SpecialMesh") then
				local mesh = v:FindFirstChildOfClass("SpecialMesh")
				mesh.TextureId = ""
				v.Material = Enum.Material.CorrodedMetal
			end
		elseif v:IsA("Accessory") then
			local handle:BasePart = v:FindFirstChild("Handle")
			print(handle:GetFullName())
			if handle:FindFirstChildOfClass("SpecialMesh") then
				local mesh = handle:FindFirstChildOfClass("SpecialMesh")
				mesh.TextureId = ""
				handle.Material = Enum.Material.CorrodedMetal
			else
				print("couldnt find")
			end
		end
	end
	
	local decal = ZombieLoader:FindFirstChild("Face"):Clone()
	decal.Parent = character:FindFirstChild("Head")
	
	local infectAnim = animator:LoadAnimation(ZombieLoader:FindFirstChild("Infect"))
	infectAnim:Play()
	
	for i, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			if part.Name ~= "Handle" then
				local tween = TweenService:Create(part, zombieTweenInf, {Color = Color3.fromRGB(49, 47, 68)})
				tween:Play()
			else
				local tween = TweenService:Create(part, zombieTweenInf, {Color = Color3.fromRGB(31, 30, 43)})
				tween:Play()
			end
		end
	end
	
	local states = ZombieLoader:FindFirstChild("States"):Clone()
	states.Parent = character
	teamLoader.LoadBasicScripts(character)
	
	local ControllerManager = ZB_Scripts:FindFirstChild("ControllerManager"):Clone()
	ControllerManager.Parent = character
	humanoid.EvaluateStateMachine = false
	ControllerManager.RootPart = humanoid.RootPart
	
	local controllerScript = ZB_Scripts:FindFirstChild("ControllerScript"):Clone()
	controllerScript.Parent = character
	controllerScript.Enabled = true
	
	humanoid.RootPart.Anchored = true
	
	task.wait(zombieTweenInf.Time)

	local animate = ZB_Scripts:FindFirstChild("Animate"):Clone()
	animate.Parent = character
	animate.Enabled = true
	
	local punchLocal = ZB_Scripts:FindFirstChild("PunchLocal"):Clone()
	punchLocal.Parent = character
	punchLocal.Enabled = true
	
	local punchServer = ZB_Scripts:FindFirstChild("PunchServer"):Clone()
	punchServer.Parent = character
	punchServer.Enabled = true
	
	local leapServer = ZB_Scripts:FindFirstChild("LeapServer"):Clone()
	leapServer.Parent = character
	leapServer.Enabled = true
	
	humanoid.RootPart.Anchored = false
	
	infectAnim:Stop(3)
	
	infectAnim.Stopped:Connect(function()
		infectAnim:Destroy()
	end)
end

return teamLoader
