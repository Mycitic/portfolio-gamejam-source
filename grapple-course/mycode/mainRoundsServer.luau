local TTGBaseNum = 45
local timeTillGame = TTGBaseNum
local mainModule = require(script.Parent.mainRoundModule)
local players = game:GetService("Players")
local playersAlive = {}
local validPlayers = {}
local unvalidPlayers = {}
local winners = {}
local innitiateGameTimer = false
local timerStarted = false
local rs = game:GetService("RunService")
local map
local gameStarted = false
local gameStartedCheck = false
local whileForever = true
local mapSelection = 1
local badgeService = game:GetService("BadgeService")

game.ReplicatedStorage.playerWon.OnServerEvent:Connect(function(player: Player)
	for _, aPlayer in playersAlive do
		if aPlayer == player then
			table.remove(playersAlive, table.find(playersAlive, player))
		end
	end
	for _, aPlayer in playersAlive do
		if aPlayer == player then
			table.remove(playersAlive, table.find(playersAlive, player))
		end
	end
	for _, aPlayer in playersAlive do
		if aPlayer == player then
			table.remove(playersAlive, table.find(playersAlive, player))
		end
	end
	print("playerWon!" .. #playersAlive .. " left")
	table.insert(winners, player)
	player.Character:WaitForChild("Humanoid").Health = 100
	if mapSelection == 1 then
		badgeService:AwardBadge(player.UserId, 472172441340484)
	else if mapSelection == 2 then
		badgeService:AwardBadge(player.UserId, 2032773616368873)
		end
	end
	if player:WaitForChild("validPlayer").Value == true then
		table.insert(validPlayers, player)
	end
	print(#winners)
end)

players.PlayerAdded:Connect(function(player)
	rs.Heartbeat:Wait()
	if player:WaitForChild("validPlayer").Value == true then
		table.insert(validPlayers, player)
	end
		
	task.spawn(function()
		while whileForever do
			player:WaitForChild("PlayerGui"):WaitForChild("gameUI").timeLabel.Text = "Game Starting in: " .. tostring(timeTillGame) .. " Seconds!"
			wait(1)
		end
	end)	
end)

players.PlayerRemoving:Connect(function(player: Player)
	for _, lPlayer in validPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(validPlayers, player))
		end
	end
	for _, lPlayer in unvalidPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(unvalidPlayers, player))
		end
	end
	for _, lPlayer in playersAlive do
		if lPlayer == player then
			table.remove(validPlayers, table.find(playersAlive, player))
		end
	end
	for _, lPlayer in validPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(validPlayers, player))
		end
	end
	for _, lPlayer in unvalidPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(unvalidPlayers, player))
		end
	end
	for _, lPlayer in playersAlive do
		if lPlayer == player then
			table.remove(validPlayers, table.find(playersAlive, player))
		end
	end
	for _, lPlayer in validPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(validPlayers, player))
		end
	end
	for _, lPlayer in unvalidPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(unvalidPlayers, player))
		end
	end
	for _, lPlayer in playersAlive do
		if lPlayer == player then
			table.remove(validPlayers, table.find(playersAlive, player))
		end
	end
	for _, lPlayer in validPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(validPlayers, player))
		end
	end
	for _, lPlayer in unvalidPlayers do
		if lPlayer == player then
			table.remove(validPlayers, table.find(unvalidPlayers, player))
		end
	end
	for _, lPlayer in playersAlive do
		if lPlayer == player then
			table.remove(validPlayers, table.find(playersAlive, player))
		end
	end
end)

game.ReplicatedStorage.Death.OnServerEvent:Connect(function(player: Player)
	for _, lPlayer in playersAlive do
		if lPlayer == player then
			table.remove(playersAlive, table.find(playersAlive, player))
		end
	end
	for _, lPlayer in playersAlive do
		if lPlayer == player then
			table.remove(playersAlive, table.find(playersAlive, player))
		end
	end
	for _, lPlayer in playersAlive do
		if lPlayer == player then
			table.remove(playersAlive, table.find(playersAlive, player))
		end
	end
	print("playerDied!" .. #playersAlive .. " left")
end)

rs.Heartbeat:Connect(function()
	if #validPlayers > 0 and innitiateGameTimer == false and gameStarted == false then
		innitiateGameTimer = true
	elseif #validPlayers == 0 and innitiateGameTimer == true and gameStarted == false then
		innitiateGameTimer = false
		timeTillGame = TTGBaseNum
	end

	if innitiateGameTimer == true and timerStarted == false and gameStarted == false then
		timerStarted = true
		local timer = task.spawn(function()
			while timeTillGame > 0 do
				if #validPlayers == 0 and innitiateGameTimer == true and gameStarted == false then
					innitiateGameTimer = false
					timerStarted = false
					timeTillGame = TTGBaseNum
					break
				end
				wait(1)
				timeTillGame = timeTillGame - 1
				if timeTillGame == 0 then
					break
				end
			end
		end)
	end
	
	if timeTillGame == 0 then
		if mapSelection == 1 then
			map = game.ServerStorage.Maps.retroslopMap:Clone()
			mapSelection = 2
		elseif mapSelection == 2 then
			map = game.ServerStorage.Maps.spaceMap:Clone()
			mapSelection = 1
		end
		map.Parent = workspace
		timeTillGame = TTGBaseNum
		gameStarted = true
		timerStarted = false
		innitiateGameTimer = false
		mainModule.StartGame(validPlayers, map)
	end
	
	if gameStarted == true and gameStartedCheck == false then
		gameStartedCheck = true
		for _, player in validPlayers do
			table.insert(playersAlive, player)
			table.remove(validPlayers, table.find(validPlayers, player))
		end
		while gameStarted == true do
			if #playersAlive == 0 then
				gameStarted = false gameStartedCheck = false
				mainModule.EndGame(winners, validPlayers, map)
			end
			wait()
		end
	end
end)
