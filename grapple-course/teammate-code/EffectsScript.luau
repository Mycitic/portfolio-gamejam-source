local plr = game.Players.LocalPlayer
local char = script.Parent
local uis = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local cam = workspace.CurrentCamera
local HRP = char:FindFirstChild("HumanoidRootPart")
local hum = char:FindFirstChild("Humanoid")
local replicatedStorage = game:GetService("ReplicatedStorage")
local effects = replicatedStorage.Effects
local interfaceEffects = require(replicatedStorage.Modules.Interfaces.InterfaceEffects)

local events = replicatedStorage.Events

hum.StateChanged:Connect(function(oS, nS)
	if nS == Enum.HumanoidStateType.Jumping then
		script:FindFirstChild("jump"):Play()
		interfaceEffects.FovBoost(plr, 185, true, 1)
	end
end)

replicatedStorage.Events.Shakes.Shake.OnClientEvent:Connect(function(int, speed, dur)
	interfaceEffects.Shake(plr, int, speed, dur)
end)

replicatedStorage.Events.Shakes.ShakeBindable.Event:Connect(function(int, speed, dur)
	interfaceEffects.Shake(plr, int, speed, dur)
end)

replicatedStorage.Events.Interfaces.fadeEffect.OnClientEvent:Connect(function(fadeIn, dur, fadeOut, color)
	interfaceEffects.FadeEffect(plr, fadeIn, dur, fadeOut, color)
end)

replicatedStorage.Events.Interfaces.fadeEffectBindable.Event:Connect(function(fadeIn, dur, fadeOut, color)
	interfaceEffects.FadeEffect(plr, fadeIn, dur, fadeOut, color)
end)

local lines = effects.speedlinesPart:Clone()
lines.Parent = workspace

runService.RenderStepped:Connect(function()
	if not HRP then return end
	if not lines then return end
	if not cam then return end

	local vel = HRP.AssemblyLinearVelocity
	local offset = vel.Unit * 5
	local target = HRP.Position + offset
	if vel.Magnitude > 100 then
		lines.Position = target
		lines.CFrame = CFrame.lookAt(lines.Position, HRP.Position) * CFrame.Angles(math.rad(-90), 0, 0)
	else
		
	end
end)

hum.StateChanged:Connect(function(oS, nS)
	if nS == Enum.HumanoidStateType.Landed then
		script:FindFirstChild("land"):Play()
	end
end)

char:FindFirstChild("doubleJumpEvent").Event:Connect(function()
	--script:FindFirstChild("doubleJump"):Play()
	--interfaceEffects.FovBoost(plr, 155, true, 0.5)
end)

char:FindFirstChild("wallHopEvent").Event:Connect(function()
	script:FindFirstChild("wallHop"):Play()
	interfaceEffects.FovBoost(plr, 222, true, 0.5)
end)

char:FindFirstChild("hitKillFloor").Event:Connect(function()
	script:FindFirstChild("hitKillFloor"):Play()
	interfaceEffects.FovBoost(plr, 65, true, 0.5)
	replicatedStorage.Events.Interfaces.fadeEffectBindable:Fire(0.1, 0.02, 1, Color3.new(1, 1, 1))
end)

char:FindFirstChild("hitWall").Event:Connect(function()
	script:FindFirstChild("hitWall"):Play()
	interfaceEffects.FovBoost(plr, 225, true, 0.5)
	replicatedStorage.Events.Interfaces.fadeEffectBindable:Fire(0.05, 0.05, 2, Color3.new(1, 0, 0))
end)

char:FindFirstChild("slideEvent").Event:Connect(function()
	script:FindFirstChild("slide"):Play()
	interfaceEffects.FovBoost(plr, 165, true, 0.5)
end)

char:FindFirstChild("monkeyBarEvent").Event:Connect(function()
	script:FindFirstChild("monkeyBarSwing"):Play()
	interfaceEffects.FovBoost(plr, 200, true, 0.5)
end)

events.Interfaces.countdown.OnClientEvent:Connect(function(text, sound)
	interfaceEffects.Countdown(plr, text, sound)
end)