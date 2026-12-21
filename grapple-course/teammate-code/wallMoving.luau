local plr = game.Players.LocalPlayer
local ts = game:GetService("TweenService")
local musicEffects = require(game.ReplicatedStorage.Modules.Interfaces.MusicEffects)
local ss = game:GetService("SoundService")

local pointsTab = {}
local tweenTable = {}

local w, p, m, sp, v, s


task.wait(3.65)

local function returnal(w, p, m, sp, v, s)
	return w, p, m, sp, v, s
end

game.ReplicatedStorage.startNodedWall.OnClientEvent:Connect(function(wall:Part, points:Folder, music: ObjectValue, speed:number, visualBarrier: Folder, startBarrier)
	visualBarrier:FindFirstChild("wallPart"):Destroy()
	print(wall.Name)
	print(wall.Name)
	startBarrier.CanCollide = false
	startBarrier:AddTag("hookImmune")
	local distance
	local twI
	local currentTween = 1
	pointsTab = {}
	tweenTable = {}
	local t
	for i, v in points:GetChildren() do
		table.insert(pointsTab, tonumber(v.Name), v)
	end
	musicEffects.PlayMusic(music.Value , 1, 0.3, 0.45, true)
	
	print(#pointsTab .. " points")
	
	for i, v in pointsTab do
		distance = (v.Position - wall.Position).Magnitude
		print(distance)
		print(distance/104.5)
		twI = TweenInfo.new(distance / (speed + (tonumber(v.Name) * 10)), Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
		local t = ts:Create(wall, twI, {CFrame = v.CFrame})
		t.Name = tonumber(v.Name)
		table.insert(tweenTable, tonumber(t.Name), t)
	end
	
	print(#tweenTable .. " tweens")
	
	local function playTweenSequence()
		if currentTween <= #tweenTable then
			local twe = tweenTable[currentTween]
			twe:Play()
			twe.Completed:Wait()
			currentTween += 1
			print(currentTween)
			playTweenSequence()
		end
	end
	
	print("began moving ".. wall.Name)
	playTweenSequence()
	
	w, p, m, sp, v, s = returnal(wall, points, music, speed, visualBarrier, startBarrier)
end)

game.ReplicatedStorage.bindStartNodedWall.Event:Connect(function(wall:Part, points:Folder, music: ObjectValue, speed:number, visualBarrier: Folder, startBarrier)
	visualBarrier:FindFirstChild("wallPart"):Destroy()
	print(wall.Name)
	print(wall.Name)
	startBarrier.CanCollide = false
	startBarrier:AddTag("hookImmune")
	local distance
	local twI
	local currentTween = 1
	pointsTab = {}
	tweenTable = {}
	local t
	for i, v in points:GetChildren() do
		table.insert(pointsTab, tonumber(v.Name), v)
	end
	if music ~= nil then
		musicEffects.PlayMusic(music.Value , 1, 0.3, 0.45, true)
	end

	print(#pointsTab .. " points")

	for i, v in pointsTab do
		distance = (v.Position - wall.Position).Magnitude
		print(distance)
		print(distance/104.5)
		twI = TweenInfo.new(distance / (speed + (tonumber(v.Name) * 10)), Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
		local t = ts:Create(wall, twI, {CFrame = v.CFrame})
		t.Name = tonumber(v.Name)
		table.insert(tweenTable, tonumber(t.Name), t)
	end

	print(#tweenTable .. " tweens")

	local function playTweenSequence()
		if currentTween <= #tweenTable then
			local twe = tweenTable[currentTween]
			twe:Play()
			twe.Completed:Wait()
			currentTween += 1
			print(currentTween)
			playTweenSequence()
		end
	end

	print("began moving ".. wall.Name)
	playTweenSequence()

	w, p, m, sp, v, s = returnal(wall, points, music, speed, visualBarrier, startBarrier)
end)

game.ReplicatedStorage.stopNodedWall.OnClientEvent:Connect(function(wall:Part, points:Folder, music: ObjectValue, speed:number, visualBarrier: Folder, startBarrier)
	musicEffects.PlayMusic(ss.Music:FindFirstChild("stopMus"), 0.01, 0.01, 0.1, false)
	task.delay(1, function()
		musicEffects.PlayMusic(ss.Music:FindFirstChild("lobby"), 1, 1, 0.6, true)
	end)
end)

game.ReplicatedStorage.bindStopNodedWall.Event:Connect(function(wall:Part, points:Folder, music: ObjectValue, speed:number, visualBarrier: Folder, startBarrier)
	musicEffects.PlayMusic(ss.Music:FindFirstChild("stopMus"), 0.01, 0.01, 0.1, false)
	task.delay(1, function()
		musicEffects.PlayMusic(ss.Music:FindFirstChild("lobby"), 1, 1, 0.6, true)
	end)
end)