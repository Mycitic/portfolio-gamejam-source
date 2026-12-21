local module = {}

local ss = game:GetService("SoundService")
local tutMusic = ss:FindFirstChild("Music"):FindFirstChild("tutorialThemes")
local repstorage = game:GetService("ReplicatedStorage")
local modules = repstorage.Modules
local interfaceEffects = require(modules.Interfaces.InterfaceEffects)
local musicEffects = require(modules.Interfaces.MusicEffects)

function module.AdvanceTutorial(player:Player, toAdvancement:number)
	local char = player.Character
	local tutorialAdv = char:GetAttribute("tutorialAdvancement")
	
	local tuts = {}
	
	for i, v in tutMusic:GetChildren() do
		if v:IsA("Sound") then
			table.insert(tuts, tonumber(v.Name), v)
			print(#tuts)
		end
	end
	
	if toAdvancement ~= 14 then
		musicEffects.PlayMusic(tuts[tutorialAdv], 0.3, 0.3, 1, true)
	else
		musicEffects.PlayMusic(ss.Music:FindFirstChild("stopMus"), 0.05, 0.05, 0.1, false)
	end
	char:SetAttribute("tutorialAdvancement", toAdvancement)
end

return module
