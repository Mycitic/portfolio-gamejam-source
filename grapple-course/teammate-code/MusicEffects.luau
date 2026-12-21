local module = {}

local ts = game:GetService("TweenService")
local ss = game:GetService("SoundService")

function module.PlayMusic(song:Sound, fadeIn:number, fadeOut:number, volume:number, looped:boolean)
	local tiIn = TweenInfo.new(fadeIn, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
	local tiOut = TweenInfo.new(fadeOut, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
	local t = nil
	
	if looped == nil then
		looped = true
	end
	if fadeIn == nil then
		fadeIn = 2
	end
	if fadeOut == nil then
		fadeOut = 1
	end
	if volume == nil then
		volume = 1
	end
	
	for i, v in ss.Music:GetDescendants() do
		if v:IsA("Sound") then
			if v:HasTag("Music") then
				if v.IsPlaying == true then
					local oldVol = v.Volume
					local t = ts:Create(v, tiOut, {Volume = 0})
					t:Play()
					t.Completed:Connect(function()
						v.Volume = oldVol
						v:Stop()
					end)
				end
			end
		end
	end
	task.delay(fadeOut, function()
		song.Volume = 0
		song:Play()
		local tween = ts:Create(song, tiIn, {Volume = volume})
		tween:Play()
		if looped == true then
			song.Ended:Connect(function()
				song:Play()
			end)
		end
	end)
end

return module
