local TweenService = game:GetService("TweenService")
local batModule = {}

--game.Players.LocalPlayer.CharacterAdded:Wait()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShakeModule = require(ReplicatedStorage.Modules.ShakeModule)
local ParticleModule = require(ReplicatedStorage.Modules.ParticleModule)

local Particles = ReplicatedStorage.Assets.Particles

local Events = ReplicatedStorage.Events

local player = game.Players.LocalPlayer
local character = player.Character --or player.CharacterAdded:Wait()
local parrying:BoolValue = character:WaitForChild("PlayerStates"):FindFirstChild("Parrying")

local sounds = script.Sounds
local ti = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.In)

local chargeTween = TweenService:Create(script.Sounds.heavyCharge, ti, {Volume = 1})

local loadedAnim = {
	idle = workspace.CurrentCamera.arms.Humanoid.Animator:LoadAnimation(workspace.CurrentCamera.arms.animations.hold),
	charge = workspace.CurrentCamera.arms.Humanoid.Animator:LoadAnimation(workspace.CurrentCamera.arms.animations.charge),
	hSwing = workspace.CurrentCamera.arms.Humanoid.Animator:LoadAnimation(workspace.CurrentCamera.arms.animations.heavySwing),
	lSwing = workspace.CurrentCamera.arms.Humanoid.Animator:LoadAnimation(workspace.CurrentCamera.arms.animations.lightSwing),
	parry = workspace.CurrentCamera.arms.Humanoid.Animator:LoadAnimation(workspace.CurrentCamera.arms.animations.parry),
	activateParry = workspace.CurrentCamera.arms.Humanoid.Animator:LoadAnimation(workspace.CurrentCamera.arms.animations.parry_counter)
}

local function coolStunEffect(anim:AnimationTrack, stuntime:number, og_speed:number)
	local OG_SPEED = og_speed
	
	anim:AdjustSpeed(0)
	task.delay(stuntime, function()
		anim:AdjustSpeed(OG_SPEED)
	end)
end

local function randomSound()
	local swings = script.Sounds.swings:GetChildren()
	local pick:Sound = swings[math.random(1, #swings)]
	pick.PlaybackSpeed = Random.new():NextNumber(1.4, 1.8)
	pick:Play()
end

local function activateTrail(heavy:boolean)
	task.delay(0.085, function()
		if heavy == false then
			workspace.CurrentCamera.arms["le bat"].BatTrail.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255))
		else
			workspace.CurrentCamera.arms["le bat"].BatTrail.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 255, 255))
		end
		workspace.CurrentCamera.arms["le bat"].BatTrail.Enabled = true
		task.delay(0.335, function()
			workspace.CurrentCamera.arms["le bat"].BatTrail.Enabled = false
		end)
	end)
end

local function SWING_EFFECTS(swingType:number, position:Vector3)
	if swingType == 1 then
		script.Sounds.lightHitEnemy:Play()
		ShakeModule.Shake(player, 0.185, 0.015, 0.175)
		
		ParticleModule.SpawnParticle(Particles.SparkBig, 3, position)
		ParticleModule.SpawnParticle(Particles.SparkSmall, 12, position)
		ParticleModule.SpawnParticle(Particles.Hit, 1, position)
		
		coolStunEffect(loadedAnim.lSwing, 0.15, loadedAnim.hSwing.Speed)
	elseif swingType == 2 then
		script.Sounds.heavyHitEnemy:Play()
		ShakeModule.Shake(player, 0.36, 0.01, 0.175)
		
		ParticleModule.SpawnParticle(Particles.SparkBig, 5, position)
		ParticleModule.SpawnParticle(Particles.SparkSmall, 24, position)
		ParticleModule.SpawnParticle(Particles.Hit, 2, position)
		
		coolStunEffect(loadedAnim.hSwing, 0.25, loadedAnim.hSwing.Speed)
	elseif swingType == 3 then
		ShakeModule.Shake(player, 0.36, 0.01, 0.175)
		
		ParticleModule.SpawnParticle(Particles.SparkBig, 5, position)
		ParticleModule.SpawnParticle(Particles.SparkSmall, 24, position)
		ParticleModule.SpawnParticle(Particles.HitBig, 3, position)
		ParticleModule.SpawnParticle(Particles.HitGlow, 3, position)
		ParticleModule.SpawnParticle(Particles.HitHuge, 3, position)
		
		coolStunEffect(loadedAnim.activateParry, 0.275, 1)
	end
end

local currentAction = 0
-- 0 = none, 1 = lightAttack, 2 = charging, 3 = able to swing charge, 4 = heavy swing, 5 = parry, 6 = charge whiff, 7 = stalling

function batModule.castAttack(castSize, castCFrame, castDirection, damage, swingType : number)
	local blockBox = Instance.new("Part")
	blockBox.Parent = game.Workspace
	blockBox.Name = "hitbox"
	blockBox.Anchored = true
	blockBox:PivotTo(castCFrame * CFrame.new(0, 0, -7.5))
	blockBox.CanCollide = false
	blockBox.CanQuery = false
	blockBox.Size = castSize * Vector3.new(1, 1, 100000)
	blockBox.Transparency = 1
	blockBox.BrickColor = BrickColor.new("Really red")
	task.delay(0.25, function()
		blockBox:Destroy()
	end)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {player.Character}
	
	local areaResult = workspace:GetPartsInPart(blockBox)
	
	if next(areaResult) then
		local tempList = {}
		
		if swingType == 1 then
			script.Sounds.lightHit:Play()
		elseif swingType == 2 then
			script.Sounds.heavyHit:Play()
		end
		
		for _, result in areaResult do
			if result:FindFirstAncestorWhichIsA("Model") then
				local parentModel = result:FindFirstAncestorWhichIsA("Model")
				if parentModel:FindFirstChild("Humanoid") then
					if not game.Players:GetPlayerFromCharacter(result.Parent) then
						--warn("npc hit")
						if not table.find(tempList, result.Parent) then
							table.insert(tempList, result.Parent)
							warn("added to list")
							game.ReplicatedStorage.Events.RemoteEvents.attackEvent:FireServer(result, damage, swingType, workspace.CurrentCamera.CFrame.LookVector)
							--[[if swingType == 1 then
								SWING_EFFECTS(1, result)
							elseif swingType == 2 then
								SWING_EFFECTS(2, result)
							end]]
						else
							--hi
						end
					else
						--warn("player was hit")
					end
				else
					--warn("only model hit")
				end
			else
				--warn("no model found")
			end
		end
	end
	
	local result = workspace:Blockcast(castCFrame, castSize, castDirection, params)
	if result then

		if swingType == 1 then
			script.Sounds.lightHit:Play()
		elseif swingType == 2 then
			script.Sounds.heavyHit:Play()
		end

		print(result.Instance:GetFullName())
		if result.Instance.Parent:FindFirstChild("Humanoid") then
			if not game.Players:GetPlayerFromCharacter(result.Instance.Parent) then
				
				--for damage and physics
				game.ReplicatedStorage.Events.RemoteEvents.attackEvent:FireServer(result.Instance, damage, swingType, workspace.CurrentCamera.CFrame.LookVector)
				
				--result.Instance.Parent:FindFirstChild("Humanoid").Health = result.Instance.Parent:FindFirstChild("Humanoid").Health - damage
				
				if swingType == 1 then
					SWING_EFFECTS(1, result.Position)
				elseif swingType == 2 then
					--[[local lookVector = workspace.CurrentCamera.CFrame.LookVector
					for _, part in result.Instance.Parent:GetChildren() do
						if part:IsA("Part") then
							part:ApplyImpulse(Vector3.new(lookVector.X, lookVector.Y, lookVector.Z) * 125)
						end
					end]]
					SWING_EFFECTS(2, result.Position)
				end
				
			end
		elseif result.Instance.Parent:HasTag("Smashable") then
			if result.Instance.Parent:GetAttribute("Smashed") == 0 then
				SWING_EFFECTS(2, result.Position)
				Events.RemoteEvents.ContainerSmashed:FireServer(result.Instance.Parent)
			end
		elseif result.Instance.Parent:HasTag("Breakable") then
			if swingType == 2 then
				SWING_EFFECTS(2, result.Position)
				Events.RemoteEvents.BreakableSmashed:FireServer(result.Instance.Parent)
			end
		end
	end
	--blockBox:Destroy()
end

batModule.lEndlag = 0.75
batModule.lDamage = 50

function batModule.lightAttack(actionName, inputState, inputObject, endLag, castCFrame, castSize, castDirection, damage)
	endLag = batModule.lEndlag
	damage = batModule.lDamage
	castSize = Vector3.new(8, 12.5, 0.0001)
	if currentAction == 0 then
		if inputState == Enum.UserInputState.Begin then
			if actionName == "lightSwing" then
				currentAction = 1
				if inputState == Enum.UserInputState.Begin then
					
					loadedAnim.lSwing:Play()
					
					randomSound()
					activateTrail(false)
					
					task.delay(0.225, function()
						castCFrame = workspace.CurrentCamera.CFrame
						batModule.castAttack(castSize, castCFrame, workspace.CurrentCamera.CFrame.LookVector * 9, damage, 1)
					end)
				end
				currentAction = 7
				task.wait(endLag)
				currentAction = 0
			end
		end
	end
end

batModule.hEndlag = 0.75
batModule.hDamage = 50

function batModule.chargeHeavy(actionName, inputState, inputObject, endLag, castSize, castCFrame, castDirection, damage)
	endLag = batModule.hEndLag
	castSize = Vector3.new(15, 25, 0.0001)
	damage = batModule.hDamage
	if currentAction == 0 or currentAction == 2 or currentAction == 3 then
		if actionName == "heavySwing" then
			if inputState == Enum.UserInputState.Begin then
				currentAction = 2
				script.Sounds:FindFirstChild("heavyCharge").Volume = 0
				script.Sounds:FindFirstChild("heavyCharge"):Play()
				chargeTween:Play()
				loadedAnim.charge.Looped = true
				loadedAnim.charge:Play(1)
				task.delay(1, function()
					if currentAction == 2 then
						currentAction = 3
						workspace.CurrentCamera.arms["le bat"].Top.HeavyChargeAtt.HeavyChargeIndicator:Emit(1)
						script.Sounds:FindFirstChild("heavyReady"):Play()
					else
						if currentAction ~= 0 and currentAction ~= 5 and currentAction ~= 7 then
							loadedAnim.charge:Stop()
							script.Sounds:FindFirstChild("heavyCharge"):Stop()
							script.Sounds:FindFirstChild("whiff"):Play()
							currentAction = 0
						end
					end
				end)
			end
			if inputState == Enum.UserInputState.End then
				if currentAction == 3 then
					
					currentAction = 4
					
					script.Sounds:FindFirstChild("heavyCharge"):Stop()
					script.Sounds:FindFirstChild("heavyCharge").Volume = 0
					
					script.Sounds:FindFirstChild("HeavySwing"):Play()
					script.Sounds:FindFirstChild("HeavySwingLayer"):Play()
					
					activateTrail(true)
					
					ShakeModule.Shake(player, 0.025, 0.0125, 0.05)
					
					
					loadedAnim.hSwing:Play()
					
					loadedAnim.charge.Looped = false
					loadedAnim.charge:Stop()
					
					task.delay(0.115, function()
						castCFrame = workspace.CurrentCamera.CFrame
						batModule.castAttack(castSize, castCFrame, workspace.CurrentCamera.CFrame.LookVector * 13, damage, 2)
					end)
					
					currentAction = 7
					task.wait(endLag)
					currentAction = 0
				elseif currentAction == 2 then
					script.Sounds:FindFirstChild("heavyCharge").Volume = 0
					script.Sounds:FindFirstChild("heavyCharge"):Stop()
					
					loadedAnim.charge:Stop()
					loadedAnim.hSwing:Play()
					loadedAnim.hSwing:Stop()
					--currentAction = 6
					--task.wait(0.35)
					currentAction = 0
				end
			end
		end
	end	
end

batModule.pEndlag = 1

function batModule.parry(actionName, inputState, inputObject, endLag)
	endLag = batModule.pEndlag
	if currentAction == 0 then
		if inputState == Enum.UserInputState.Begin then
			if actionName == "parry" then
				currentAction = 5
				if inputState == Enum.UserInputState.Begin then
					workspace.CurrentCamera.arms["le bat"].Top.ParticleAtt.ParryIndicator:Emit(4)
					script.Sounds:FindFirstChild("parryActivate"):Play()
					loadedAnim.parry.Looped = true
					loadedAnim.parry:Play()
					parrying.Value = true
					task.delay(0.25, function()
						loadedAnim.parry.Looped = false
						parrying.Value = false
						loadedAnim.parry:Stop(0.8)
					end)
				end
				currentAction = 7
				task.wait(endLag)
				currentAction = 0
			end
		end
	end
end

function batModule.ActivateParry(onEnemy:Model)
	loadedAnim.activateParry:Play(0.1)
	sounds:FindFirstChild("parryTaunt"):Play()
	
	task.delay(0.435, function()
		sounds:FindFirstChild("parrySuccess"):Play()
		sounds:FindFirstChild("parrySuccess_Layer"):Play()
		sounds:FindFirstChild("parrySuccess_Layer2"):Play()
		
		local explosion = Instance.new("Explosion")
		explosion.Parent = workspace
		explosion.Position = onEnemy.PrimaryPart.Position
		explosion.Visible = true
		explosion.BlastRadius = 0
		explosion.BlastPressure = 0
		SWING_EFFECTS(3, onEnemy.PrimaryPart.Position)
		--onEnemy:FindFirstChild("Humanoid").Health = 0
		game.ReplicatedStorage.Events.RemoteEvents.attackEvent:FireServer(onEnemy.PrimaryPart, 99999999, 3, workspace.CurrentCamera.CFrame.LookVector)
		for i, v in onEnemy:GetDescendants() do
			if v:IsA("BasePart") then
				v.Anchored = false
				v:ApplyImpulse(Vector3.new(math.random(-700, 700), 500, math.random(-700, 700)))
			end
		end
	end)
end



return batModule
