local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MusicModule = require(ReplicatedStorage.Modules.MusicModule)

local SoundService = game:GetService("SoundService")

local CurrentRooms = ReplicatedStorage.GameStats.CurrentRooms
local thyNumbers = ReplicatedStorage.GameStats.thyNumbers

CurrentRooms.Changed:Connect(function()
	if CurrentRooms.Value >= 2 and CurrentRooms.Value < 20 and CurrentRooms.Value ~= thyNumbers.UpgradeShopRoom.Value then
		if SoundService.music.pre20.Playing == false then
			MusicModule.PlaySong(SoundService.music.pre20, 0.35)
		end
	elseif CurrentRooms.Value > 20 and CurrentRooms.Value ~= thyNumbers.UpgradeShopRoom.Value then
		if SoundService.music.post20.Playing == false then
			MusicModule.PlaySong(SoundService.music.post20, 0.35)
		end
	elseif CurrentRooms.Value == thyNumbers.UpgradeShopRoom.Value then
		if SoundService.music.shop.Playing == false then
			MusicModule.PlaySong(SoundService.music.shop, 0.35)
		end
	end
end)