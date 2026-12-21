local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local BitsAmount = ReplicatedStorage.GameStats.BitsAmount

local TI = TweenInfo.new(0.25, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local og_size = script.Parent.Size

local increaseTween = TweenService:Create(script.Parent, TI, {Size = og_size})

BitsAmount.Changed:Connect(function(val)
	task.wait(0.5)
	script.Parent.Text = BitsAmount.Value
	script:FindFirstChild("get"):Play()
	local x = script.Parent.Size.X.Scale * 1.5
	local y = script.Parent.Size.Y.Scale * 1.5
	script.Parent.Size = UDim2.fromScale(x, y)
	increaseTween:Play()
end)