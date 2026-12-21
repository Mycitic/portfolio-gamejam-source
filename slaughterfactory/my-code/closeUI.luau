local uiToClose = script:FindFirstAncestorWhichIsA("ScreenGui")

script.Parent.MouseButton1Click:Connect(function()
	if uiToClose.Enabled == true then
		uiToClose.Enabled = false
	end
end)
