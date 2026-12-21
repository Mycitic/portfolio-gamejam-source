local deathMessages = {
	[1] = "This isn't your end.",
	[2] = "It'll be okay.",
	[3] = "Sometimes, this is the way life has to be.",
	[4] = "I'm proud of you.",
	[5] = "It's okay, this happens.",
	[6] = "Don't quit.",
	[7] = "Don't give up on us.",
	[8] = "One step back, two steps forward.",
	[9] = "what, you wanna play Hide and Seek or something?",
	[10] = "you can't Sword Fight here! well, you Might be able to...",
	[11] = "it's Apocalyptic how much Chaos is going on in here! Defense",
	[12] = "Come now, don't be an Unwanted Guest!",
	[13] = "Breathe."
}

local plr = game.Players.LocalPlayer
local textColor = Color3.new(0.137255, 0.368627, 1)
local char = plr.Character
local humanoid = char:WaitForChild("Humanoid")
local ss = game:GetService("SoundService")
local repStorage = game:GetService("ReplicatedStorage")
local events = repStorage:WaitForChild("Events")
local cam = workspace.CurrentCamera
local ts = game:GetService("TweenService")

local ti = TweenInfo.new(1.75, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)

local mod = require(game:GetService("ReplicatedStorage").Modules.Interfaces.InterfaceEffects)

humanoid.Died:Connect(function()
	repStorage.Death:FireServer()
	
	mod.FadeEffect(plr, 0.05, 4.95, 2, Color3.new(0,0,0))
	for i, v in game:GetDescendants() do
		if v:IsA("Sound") then
			v:Stop()
		end
	end
	task.delay(1, function()
		local deathMessage = deathMessages[math.random(1, #deathMessages)]
		mod.NotifyPlayer(plr, deathMessage, textColor, UDim2.new(0, 444, 0, 355), 0.02, ss.specialType, Enum.Font.IndieFlower, 0.8)
		task.delay(1, function()
			ss:FindFirstChild("revive"):Play()
			task.delay(3, function()
				mod.FadeEffect(plr, 0.3, 1, 1, Color3.new(1, 1, 1))
				repStorage.Revive:FireServer()
			end)
		end)
	end)

end)

local function charAdded()
	task.delay(0.01, function()
		char = plr.Character
		humanoid = char:WaitForChild("Humanoid")
		print(char.Name, humanoid.Name)
	end)
end

plr.CameraMode = Enum.CameraMode.Classic
cam.FieldOfView = 300

local t = ts:Create(cam, ti, {FieldOfView = 70})

t:Play()
t.Completed:Connect(function()
	mod.FadeEffect(plr, 0.3, 1, 0.425, Color3.new(1, 1, 1))
	plr.CameraMode = Enum.CameraMode.LockFirstPerson
end)

plr.CharacterAdded:Connect(charAdded)