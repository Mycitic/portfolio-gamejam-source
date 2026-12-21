local module = {}

local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

function module.PlaySong(song:Sound, volume:number)
	local ti = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	for i, v in SoundService:FindFirstChild("music"):GetChildren() do
		if v:IsA("Sound") then
			if v.Playing == true then
				local tween = TweenService:Create(v, ti, {Volume = 0})
				tween:Play()
				tween.Completed:Once(function()
					tween:Destroy()
					v:Stop()
					v.Volume = 0.5
				end)
			end
		end
	end
	task.wait(1)
	song.Volume = 0
	song:Play()
	local newTween = TweenService:Create(song, ti, {Volume = volume})
	
	newTween:Play()
	newTween.Completed:Connect(function()
		newTween:Destroy()
	end)
end

function module.StopAll()
	for i, v in SoundService:FindFirstChild("music"):GetChildren() do
		v:Stop()
	end
end


return module
