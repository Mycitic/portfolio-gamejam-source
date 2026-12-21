local TweenService = game:GetService("TweenService")

local module = {}

local fade = script.Parent.Frame.Fade

function module.Fade(InTransitionTime:number, OutTransitionTime:number, opaqueTime:number)
	local fade2 = fade:Clone()
	fade2.Visible = true
	fade2.Parent = script.Parent:WaitForChild("Frame", 11)
	local info1 = TweenInfo.new(InTransitionTime, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	local info2 = TweenInfo.new(OutTransitionTime, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
	local InTween = TweenService:Create(fade2, info1, {BackgroundTransparency = 0})
	local OutTween = TweenService:Create(fade2, info2, {BackgroundTransparency = 1})
	
	InTween:Play()
	
	InTween.Completed:Once(function()
		InTween:Destroy()
		task.delay(opaqueTime, function()
			OutTween:Play()
		end)
	end)
	
	OutTween.Completed:Once(function()
		OutTween:Destroy()
		fade2:Destroy()
	end)
end

return module
