local repstorage = game:GetService("ReplicatedStorage")
local soundservice = game:GetService("SoundService")
local countdownEvent = repstorage:FindFirstChild("Events"):FindFirstChild("Interfaces"):FindFirstChild("countdown")
local allPlayers = game:GetService("Players")
local gamePlaying = false
local rs = game:GetService("RunService")

local round = {}

function round.StartGame(players: Players, map: Folder)
	gamePlaying = true
	for _, player in players do
		if player.validPlayer.Value == true then
			player.Character:PivotTo(map.playerSpawn:GetPivot())
		end
		--use getpivot()
		--ur right
	end
	for i, v in game:GetService("Lighting"):GetChildren() do
		v:Destroy()
	end
	for i, v in map:FindFirstChild("Lighting"):GetChildren() do
		v:Clone().Parent = game:GetService("Lighting")
	end
	task.wait(3)
	countdownEvent:FireAllClients("3", soundservice.Countdown:FindFirstChild("countdown_three"))
	task.wait(1.2)
	countdownEvent:FireAllClients("2", soundservice.Countdown:FindFirstChild("countdown_two"))
	task.wait(1.2)
	countdownEvent:FireAllClients("1", soundservice.Countdown:FindFirstChild("countdown_one"))
	task.wait(1.2)
	countdownEvent:FireAllClients("GO!", soundservice.Countdown:FindFirstChild("countdown_go"))
	task.wait(1)
	if map.Name == "spaceMap" then
		game.ReplicatedStorage.startNodedWall:FireAllClients(map.KillWall.killWall:WaitForChild("killWall"), map.KillWall.points.mpoints, map.assignedSong, 104.5, map.visualWall, map.startBarrier)
	elseif map.Name == "retroslopMap" then
		game.ReplicatedStorage.startNodedWall:FireAllClients(map.KillWall.killWall:WaitForChild("killWall"), map.KillWall.points.mpoints, map.assignedSong, 85, map.visualWall, map.startBarrier)
	end
	
	while gamePlaying == true do
		rs.Heartbeat:Wait()
	end
end

function round.EndGame(winners: Players, validPlayers: Players, map: Folder)
	gamePlaying = false
	for _, player in allPlayers:GetChildren() do
		if player.validPlayer.Value == true then
			if player.validPlayer.Value == true then
				table.insert(validPlayers, player)
			end
		end
	end
	for _, winner in winners do
		for _, player in allPlayers:GetChildren() do
			if winner == player then
				table.remove(winners, table.find(winners, player))
			end
		end
	end
	map:Destroy()
	for i, v in game:GetService("Lighting"):GetDescendants() do
		v:Destroy()
	end
	game.ReplicatedStorage.stopNodedWall:FireAllClients()
	print(#validPlayers)
end
	
return round

--those tables should probably be in a serverscript, I think?

-- later
