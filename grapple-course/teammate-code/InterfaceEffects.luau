local module = {}

local soundService = game:GetService("SoundService")
local tweenService = game:GetService("TweenService")

--- notificationPresets
module.Notification = Color3.new(0,0,0)
module.Message = Color3.new(255, 255, 255)
module.Warn = Color3.new(1, 0.615686, 0.172549)
module.Error = Color3.new(1, 0.192157, 0.192157)

function module.NotifyPlayer(plr:Player, text:string, color:Color3, size:UDim2, interval:number, sound:Sound, fontUsed:Font, timeOut:number)
	local playerGui = plr.PlayerGui
	local textGui = playerGui:FindFirstChild("TextGUI")
	
	if text == nil then
		text = "failsafe"
	end
	if size == nil then
		size = UDim2.new(0, 255, 0, 65)
	end
	if interval == nil then
		interval = 0.005
	end
	if color == nil then
		color = module.Error
	end
	if sound == nil then
		sound = soundService:FindFirstChild("typing")
	end
	if fontUsed == nil then
		fontUsed = Enum.Font.Fantasy
	end
	
	local typingsound = sound
	
	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	
	local label = textGui.Frame.testLabel:Clone()
	label.Parent = textGui.Frame
	label.MaxVisibleGraphemes = 0
	label.Text = text
	local amount = string.len(text)
	label.TextColor3 = color
	label.Visible = true
	label.Font = fontUsed
	
	label.Size = UDim2.new(0, 0, 0, 0)
	local t = tweenService:Create(label, tweenInfo, {Size = size})
	t:Play()
	
	coroutine.wrap(function()
		repeat
			local s = typingsound:Clone()
			s.PlayOnRemove = true
			s.Parent = soundService
			s:Destroy()
			label.MaxVisibleGraphemes += 1
			task.wait(interval)
		until label.MaxVisibleGraphemes == amount
		
		task.wait(timeOut)
		repeat
			local s = typingsound:Clone()
			s.PlayOnRemove = true
			s.Parent = soundService
			s:Destroy()
			label.MaxVisibleGraphemes -= 1
			task.wait(interval)
		until label.MaxVisibleGraphemes == 0
	end)()
end

function module.FovBoost(plr:Player, FOV:number, fadeOut:boolean, fadeOutTime:number)
	local cam = workspace.CurrentCamera
	local oldFov = cam.FieldOfView
	local tiIn = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
	local tiOut = TweenInfo.new(fadeOutTime, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
	
	local tIn = tweenService:Create(cam, tiIn, {FieldOfView = FOV})
	local tOut = tweenService:Create(cam, tiOut, {FieldOfView = oldFov})
	
	tIn:Play()
	tIn.Completed:Connect(function()
		if fadeOut == true then
			tOut:Play()
		end
	end)
end

function module.Shake(player: Player, intensity: number, speed: number, duration: number)
	--hi
	print(duration)
	print(intensity)
	local hum = player.Character:FindFirstChild("Humanoid")
	local int = Instance.new("NumberValue")
	print(hum.Parent)
	int.Parent = hum
	int.Value = intensity
	local rand = Random.new()
	local ogOffset = hum.CameraOffset
	local ti = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	local twe = tweenService:Create(int, ti, {Value = 0})
	local function camShake()
		hum.CameraOffset = Vector3.new(
			rand:NextNumber(-int.Value, int.Value), 
			rand:NextNumber(-int.Value, int.Value), 
			rand:NextNumber(-int.Value, int.Value)
		)
		print(hum.CameraOffset)
	end
	twe:Play()
	repeat
		camShake()
		task.wait(speed)
	until int.Value == 0
	hum.CameraOffset = ogOffset
	twe:Destroy()
	int:Destroy()
end

function module.Countdown(player:Player, text:string, sound:Sound)
	local plrGui = player.PlayerGui
	local effectsGui = plrGui:FindFirstChild("EffectsGui")
	local countdownFrame = effectsGui:FindFirstChild("CountDownFrame")
	local numb = countdownFrame.CountdownLabel:Clone()
	numb.Visible = true
	numb.TextTransparency = 1
	numb.Parent = countdownFrame
	numb.Position = countdownFrame.CountdownLabel.Position
	numb.Size = UDim2.new(0, 500, 0, 500)
	numb.Text = text
	
	local ti = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.In)
	local ti3 = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
	local ti2 = TweenInfo.new(2, Enum.EasingStyle.Circular, Enum.EasingDirection.Out)
	
	local tTransparency = tweenService:Create(numb, ti, {TextTransparency = 0})
	local tTransparency1 = tweenService:Create(numb, ti, {TextTransparency = 1})
	
	local tSize = tweenService:Create(numb, ti, {Size = countdownFrame.CountdownLabel.Size})
	local tSize2 = tweenService:Create(numb, ti2, {Size = UDim2.new(0, 125, 0, 125)})
	local tSize3 = tweenService:Create(numb, ti3, {Size = UDim2.new(0, 0, 0, 0)})
	
	tTransparency:Play()
	tSize:Play()
	soundService.Countdown:FindFirstChild("countdown_swoosh"):Play()
	tSize.Completed:Connect(function()
		tSize2:Play()
		tTransparency:Destroy()
		tSize:Destroy()
		sound:Play()
		task.delay(0.8, function()
			tSize2:Destroy()
			tSize3:Play()
			tTransparency1:Play()
			
			tTransparency1.Completed:Connect(function()
				numb:Destroy()
				tSize3:Destroy()
				tTransparency1:Destroy()
			end)
		end)
	end)
end

function module.FadeEffect(player:Player, fadeInTime:number, Duration:number, fadeOutTime:number, Color:Color3)
	local plrGui = player.PlayerGui
	local effectsGui = plrGui:FindFirstChild("EffectsGui")
	local Frame = effectsGui:FindFirstChild("WhiteFrame"):Clone()
	Frame.Parent = effectsGui
	Frame.Visible = true
	Frame.BackgroundTransparency = 1
	Frame.BackgroundColor3 = Color
	Frame.Name = "NewFrame"
	local ti = TweenInfo.new(fadeInTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
	local ti2 = TweenInfo.new(fadeOutTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
	
	local t = tweenService:Create(Frame, ti, {BackgroundTransparency = 0})
	local t2 = tweenService:Create(Frame, ti2, {BackgroundTransparency = 1})
	
	t:Play()
	t.Completed:Connect(function()
		task.delay(Duration,function()
			t:Destroy()
			t2:Play()
			t2.Completed:Connect(function()
				t2:Destroy()
				Frame:Destroy()
			end)
		end)
	end)
end

function module.RegenEffect(player:Player, statRegen:string)
	local plrGui = player.PlayerGui
	local effectsGui = plrGui:FindFirstChild("StatusGui")
	local stat
	
	if statRegen == "doubleJumpRegen" then
		effectsGui:FindFirstChild("Regens"):FindFirstChild("jumpRegenS"):Play()
		stat = effectsGui:FindFirstChild("Regens"):FindFirstChild("doubleJumpRegen")
	elseif statRegen == "grappleRegen" then
		effectsGui:FindFirstChild("Regens"):FindFirstChild("grappleRegenS"):Play()
		stat = effectsGui:FindFirstChild("Regens"):FindFirstChild("grappleRegen")
	elseif statRegen == "dashRegen" then
		effectsGui:FindFirstChild("Regens"):FindFirstChild("dashRegenS"):Play()
		stat = effectsGui:FindFirstChild("Regens"):FindFirstChild("dashRegen")
	end
	
	stat.ImageTransparency = 0
	
	local ti = TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
	local t = tweenService:Create(stat, ti, {ImageTransparency = 1})
	stat.Visible = true

	task.delay(0.6, function()
		t:Play()
		t.Completed:Connect(function()
			t:Destroy()
			stat.Visible = false
		end)
	end)
end

return module
