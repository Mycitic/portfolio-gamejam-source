local players = game:GetService("Players")
local playerCount = 0
local gameStarted = false
local roundMod = require(game.ServerStorage.modules.roundModule)
local timerStarted = false
local teams = game:GetService("Teams")
local badgeService = game:GetService("BadgeService")

local Teams = game:GetService("Teams")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = ReplicatedStorage.Events
local remoteEvents = ReplicatedStorage.remoteEvents
local music = ReplicatedStorage.music

players.PlayerAdded:Connect(function(plr:Player)
	badgeService:AwardBadgeAsync(plr.UserId, 4063022380975118)
	plr.CharacterAdded:Once(function(character: Model)
		game.ReplicatedStorage.remoteEvents.playSong:FireClient(plr, game.ReplicatedStorage.music.lobby)
		print(plr.Name .. " JOINED THE GAME BLUD!!!!")
		plr.Team = teams.lobby
		playerCount = #players:GetChildren()
		if timerStarted == false and gameStarted == false then
			roundMod.checkPlayerCount()
		end
		if playerCount <= 1 then
			timerStarted = false
		end
		--[[if gameStarted == false and playerCount >= 2 and timerStarted == false then
			timerStarted = true
			roundMod.startTimer(16, players)
		elseif playerCount <= 1 and gameStarted == false then
			roundMod.resetTimer(game.Players)
			timerStarted = false
		end
		if gameStarted == true and playerCount >= 1 then
			--this doesnt do anything i jus put it here jus incase i need it
		end]]
	end)
end)

players.PlayerRemoving:Connect(function(player:Player, exitReason:Enum.PlayerExitReason)
	playerCount = #players:GetChildren()
	if gameStarted == false then
		roundMod.checkPlayerCount()
	end
	--[[if gameStarted == false and playerCount <= 1 then
		roundMod.resetTimer(game.Players)
		timerStarted = false
	end]]
	if playerCount <= 1 then
		timerStarted = false
	end
	if gameStarted == true and playerCount <= 1 then
		roundMod.endRound()
		gameStarted = false
	end
end)

game.ReplicatedStorage.remoteEvents.gameStarted.Event:Connect(function()
	gameStarted = true
end)

game.ReplicatedStorage.remoteEvents.gameEnded.Event:Connect(function()
	gameStarted = false
end)

game.ReplicatedStorage.remoteEvents.enoughPlayers.Event:Connect(function()
	timerStarted = true
end)

Teams.survivor.PlayerRemoved:Connect(function()
	if gameStarted == true and #Teams.survivor:GetPlayers() == 1 then
		Events:FindFirstChild("LmsActive").Value = true
		remoteEvents.playSong:FireAllClients(music:FindFirstChild("placeholderLMS"))
		remoteEvents.stopSong:FireAllClients(music:FindFirstChild("placeholderAmbience"))
	end
end)