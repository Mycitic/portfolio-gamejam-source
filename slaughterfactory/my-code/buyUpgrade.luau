local button = script.Parent

button.MouseButton1Click:Connect(function()
	if button.Parent.upgradeSelected then
		local upgradeSelect = require(button.Parent.upgradeSelected.Value)
		if upgradeSelect.Bought == false then
			if game.ReplicatedStorage.GameStats.BitsAmount.Value > upgradeSelect.Cost then
				game.ReplicatedStorage.Events.RemoteEvents.spendMoney:FireServer(upgradeSelect.Cost)
				--game.ReplicatedStorage.GameStats.BitsAmount.Value -= upgradeSelect.Cost
				upgradeSelect.WhenBought()
				local upgradeList = button.Parent.Parent.upgradeList
				local buttonToDeactivate = upgradeSelect.Instance.Name
				local buttonToSLAUGHTER = upgradeList:FindFirstChild(buttonToDeactivate)
				buttonToSLAUGHTER.lock.Visible = true
				buttonToSLAUGHTER.lock.TextLabel.Visible = true
				buttonToSLAUGHTER.lock.TextLabel.Text = "Bought" -- :3
				buttonToSLAUGHTER.lock.TextLabel.TextStrokeColor3 = Color3.new(0.684382, 1, 0.741299)
				buttonToSLAUGHTER.Active = false
			end
		end
	end
end)
