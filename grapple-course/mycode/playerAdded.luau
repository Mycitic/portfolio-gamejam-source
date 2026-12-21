local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local dss = game:GetService("DataStoreService")
local validPlayerDataStore = dss:GetDataStore("validStore")
local userIDs = {}
local tutorialModule = require(repStorage.tutoria)

players.PlayerAdded:Connect(function(player)
	table.insert(userIDs, player.UserId)
	local validPlayerValue = game.ReplicatedStorage:WaitForChild("validPlayer"):Clone()
	validPlayerValue.Parent = player
	--validPlayerValue.Value = validPlayerDataStore:GetAsync("validStore")
	validPlayerValue.Value = true
	print("blah blah blah" .. player.Name)
	local scripty = repStorage:FindFirstChild("Load"):FindFirstChild("parkourScript"):Clone()
	scripty.Parent = player.Character
	scripty.Enabled = true
	
	player.CharacterAdded:Connect(function(character)
		if player:WaitForChild("validPlayer").Value == false then
			tutorialModule.AdvanceTutorial(player, 1)
			character:PivotTo(workspace:WaitForChild("tutorialMap"):FindFirstChild("Model"):FindFirstChild("running1"):FindFirstChild("pivotPart1"):GetPivot())
			character:FindFirstChild("Humanoid"):SetAttribute("inTutorial", true)
		end
		repStorage.Events.Interfaces.fadeEffect:FireClient(player, 1, 2, 1, Color3.new(1, 1, 1))
		local ef = script:FindFirstChild("EffectsScript"):Clone()
		ef.Parent = character
		ef.Enabled = true

		local grapMod = script:FindFirstChild("grappleModule"):Clone()
		grapMod.Parent = character

		local did = script:FindFirstChild("dided"):Clone()
		did.Parent = character
		did.Enabled = true

		local grapScript = script:FindFirstChild("grappleScript"):Clone()
		grapScript.Parent = character
		grapScript.Enabled = true

		local parkourScript = script:FindFirstChild("parkourScriptChar"):Clone()
		parkourScript.Parent = character
		parkourScript.Enabled = true

		local fs = script:FindFirstChild("FootstepScript"):Clone()
		fs.Parent = character
		fs.Enabled = true
	end)
	
	task.delay(0.5, function()
		player:LoadCharacter()
	end)
end)

repStorage.Revive.OnServerEvent:Connect(function(p)
	task.delay(1, function()
		p:LoadCharacter()
		task.delay(0.05, function()
			repStorage.Events.Interfaces.fadeEffect:FireClient(p, 0.0001, 2, 1, Color3.new(1, 1, 1))
		end)
	end)
end)

repStorage.Death.OnServerEvent:Connect(function(pla)
	repStorage.stopNodedWall:FireClient(pla)
end)

repStorage.finishTutorial.OnServerEvent:Connect(function(player)
	player:WaitForChild("validPlayer").Value = validPlayerDataStore:SetAsync("validStore", true, userIDs)
end)