local round = {}
local eligiblePlayerCount = true
local gameStarted = false
local teams = game:GetService("Teams")
local ServerStorage = game:GetService("ServerStorage")
local TeamLoader = require(ServerStorage.modules.TeamModules.TeamLoader)
local tweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = ReplicatedStorage.Events

local timerStarted = false

local remoteEvents = ReplicatedStorage.remoteEvents
local music = ReplicatedStorage.music

function round.startTimer(timeNum:number?, plrs:Players)
	gameStarted = false
	eligiblePlayerCount = true
	timerStarted = true
	local time = timeNum
	local minute = math.floor(time/60)
	local seconds = time % 60
	task.spawn(function()
		while eligiblePlayerCount == true and gameStarted == false do
			task.wait(1)
			time -= 1
			if time == 0 then
				round.startRound(game.Players)
				gameStarted = true
				game.ReplicatedStorage.remoteEvents.gameStarted:Fire()
			end
		end
	end)
	for _, player in game.Players:GetPlayers() do
		player:WaitForChild("PlayerGui"):WaitForChild("ScreenGui"):WaitForChild("timerCount").Text = "Time: " .. string.format("%i:%02i", minute, seconds)
		task.spawn(function()
			while eligiblePlayerCount == true and gameStarted == false and time > 0 do
				task.wait(1)
				if eligiblePlayerCount == false then
					break
				end
				minute = math.floor(time/60)
				seconds = time % 60
				if player then
					player:WaitForChild("PlayerGui").ScreenGui.timerCount.Text = "Time: " .. string.format("%i:%02i", minute, seconds)
				else
					break
				end
			end
		end)
	end
end

function round.resetTimer(players:Players)
	eligiblePlayerCount = false
	timerStarted = false
	game.ReplicatedStorage.remoteEvents.gameEnded:Fire()
	gameStarted = false
	wait()
	for _, player in game.Players:GetPlayers() do
		player:WaitForChild("PlayerGui").ScreenGui.timerCount.Text = "2+ Players Required"
	end
end

function round.startRound(plrs:Players)
	local lms = false
	gameStarted = true
	Events:FindFirstChild("GameStarted").Value = true
	if #teams.survivor:GetPlayers() > 1 then
		Events:FindFirstChild("LmsActive").Value = false
	else
		Events:FindFirstChild("LmsActive").Value = true
	end
	
	local pzTime = 15
	local minute = math.floor(pzTime/60)
	local seconds = pzTime % 60
	local pzSpawned = false

	local roundTime = 315
	local rMinute = math.floor(roundTime/60)
	local rSeconds = roundTime % 60
	
	--constantly checks if the game can keep running
	task.spawn(function()
		while gameStarted == true and eligiblePlayerCount == true do
			task.wait(1)
			
			-- variable changers, round ender
			if pzTime > 0 then
				pzTime -= 1
				minute = math.floor(pzTime/60)
				seconds = pzTime % 60
			end
			if roundTime > 0 then
				roundTime -= 1
				rMinute = math.floor(roundTime/60)
				rSeconds = roundTime % 60
			end
			if roundTime == 0 then
				print("Round is over")
				round.endRound(game.Players)
				gameStarted = false
				break
			end
			
			--test
			--[[if pzSpawned == false then
				task.spawn(function()
					if pzTime <= 0 then
						pzSpawned = true
						game.ReplicatedStorage.music.placeholderAmbience:Stop()
						print("Patient Zero is: " .. chosenPatientZero.Name .. "!!!!!!")
						TeamLoader.LoadPatientZero(chosenPatientZero)
						task.wait(5)
						chosenPatientZero.Character.Torso.placeholderZeroChase:Play()
					end
					return
				end)
			end]]
			--end game if not enough guys
			task.spawn(function()
				teams.patientZero.PlayerRemoved:Once(function(player)
					if gameStarted == true then
						gameStarted = false
						lms = false
						round.endRound(game.Players)
						return
					end
				end)
				
				teams.survivor.PlayerRemoved:Connect(function(player)
					if gameStarted == true and lms == false and #teams.survivor:GetPlayers() > 1 then
						print("gameContinue")
					elseif gameStarted == true and lms == false and #teams.survivor:GetPlayers() == 1 then
						lms = true
					elseif gameStarted == true and #teams.survivor:GetPlayers() < 1 then
						gameStarted = false
						lms = false
						round.endRound(game.Players)
						return
					end
				end)
			end)
		end
	end)
	
	-- visual timers and turns player into survivor
	for _, player:Player in game.Players:GetChildren()  do
		local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, 0, true)
		local tweenFadeTrack = tweenService:Create(player.PlayerGui.ScreenGui.transitionFrame, tweenInfo, {BackgroundTransparency = 0})
		tweenFadeTrack:Play()
		local char = player.Character
		task.spawn(function()
			wait(1.5)
			char:PivotTo(game.Workspace.TESTSPAWN.CFrame)
		end)
		game.ReplicatedStorage.remoteEvents.stopSong:FireClient(player, game.ReplicatedStorage.music.lobby)
		game.ReplicatedStorage.remoteEvents.playSong:FireClient(player, game.ReplicatedStorage.music.placeholderAmbience)
		--game.ReplicatedStorage.music.placeholderAmbience:Play()

		TeamLoader.LoadSurvivor(player)

		--round timer
		task.spawn(function()
			player:WaitForChild("PlayerGui").ScreenGui.timerCount.Text = "Time: " .. string.format("%i:%02i", rMinute, rSeconds)
			while gameStarted == true and eligiblePlayerCount == true do
				wait(1)
				if gameStarted == true and roundTime == 0 then
					break
				end	
				if gameStarted == false then
					break
				end
				if player then
					player:WaitForChild("PlayerGui").ScreenGui.timerCount.Text = "Time: " .. string.format("%i:%02i", rMinute, rSeconds)
				else
					break
				end
			end
		end)
		
		-- pz timer
		task.spawn(function()
			player:WaitForChild("PlayerGui").ScreenGui.pzTimer.Text = "Zero Fall (First Contact: " .. string.format("%i:%02i", minute, seconds)
			while gameStarted == true and eligiblePlayerCount == true and pzTime > 0 do
				wait(1)
				if gameStarted == false then
					break
				end
				if player then
					if pzTime > 0 then
						player:WaitForChild("PlayerGui").ScreenGui.pzTimer.Text = "Zero Fall (First Contact) in: " .. string.format("%i:%02i", minute, seconds)
					else 
						player:WaitForChild("PlayerGui").ScreenGui.pzTimer.Text = "Patient Zero Arrived"
					end
				else 
					break
				end
			end
		end)
	end
	
	--patient zero
	local chosenPatientZero:Player
	chosenPatientZero = teams.survivor:GetPlayers()[math.random(1, #plrs:GetChildren())]
	
	--manual pz spawn
	task.spawn(function()
		wait(pzTime)
		if gameStarted == true then
			TeamLoader.LoadPatientZero(chosenPatientZero)
		end
	end)
end

function round.endRound(plr:Players)
	timerStarted = false
	game.ReplicatedStorage.remoteEvents.gameEnded:Fire()
	gameStarted = false
	Events:FindFirstChild("GameStarted").Value = false
	Events:FindFirstChild("LmsActive").Value = false
	game.ReplicatedStorage.music.placeholderAmbience:Stop()
	remoteEvents.stopSong:FireAllClients(music.placeholderLMS)
	remoteEvents.stopSong:FireAllClients(music.placeholderZeroChase)
	
	task.spawn(function()
		for _, player:Player in game.Players:GetPlayers() do
			player.PlayerGui.ScreenGui.winLabel.Visible = true
			wait(3)
			player.PlayerGui.ScreenGui.winLabel.Visible = false
		end
	end)
	task.spawn(function()
		if #teams.survivor:GetPlayers() > 0 then
			for _, player:Player in game.Players:GetPlayers() do
				player.PlayerGui.ScreenGui.winLabel.Text = "Winner: Survivors"
			end
		else
			for _, player:Player in game.Players:GetPlayers() do
				player.PlayerGui.ScreenGui.winLabel.Text = "Winner: Patient Zero and The Infected"
			end
		end
	end)
	for _, player:Player in game.Players:GetPlayers() do
		local tweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, 0, true)
		local tweenFadeTrack = tweenService:Create(player.PlayerGui.ScreenGui.transitionFrame, tweenInfo, {BackgroundTransparency = 0})
		tweenFadeTrack:Play()
		player.Team = teams.lobby
		wait(2)
		player.PlayerGui.ScreenGui.pzTimer.Text = "---"
		game.ReplicatedStorage.remoteEvents.playSong:FireClient(player, game.ReplicatedStorage.music.lobby)
		game.ReplicatedStorage.remoteEvents.stopSong:FireClient(player, game.ReplicatedStorage.music.placeholderAmbience)
		player.Character:Destroy()
		task.delay(0.5, function()
			player:LoadCharacterAsync()
		end)
	end
	round.checkPlayerCount()
end



function round.checkPlayerCount()
	if #game.Players:GetChildren() >= 2 and timerStarted == false then
		eligiblePlayerCount = true
		timerStarted = true
		round.startTimer(30, game.Players)
		game.ReplicatedStorage.remoteEvents.enoughPlayers:Fire()
	elseif #game.Players:GetChildren() <= 1 then
		eligiblePlayerCount = false
		timerStarted = false
		round.resetTimer(game.Players)
	else
		warn("what? starting game 4 debug/fix, short timer")
		eligiblePlayerCount = true
		timerStarted = true
		round.startTimer(5, game.Players)
	end
end

return round
