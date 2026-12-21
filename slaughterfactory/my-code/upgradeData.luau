local button = script.Parent
local shopFrame = game.Players.LocalPlayer.PlayerGui.shop.shopFrame

button.MouseButton1Click:Connect(function()
	if button.Active == true then
		local upgradeData = require(button.upgradeAssigned.Value)
		shopFrame.descFrame.descLabel.Text = upgradeData.UpgradeDescription
		shopFrame.descFrame.priceLabel.Text = upgradeData.Cost
		shopFrame.descFrame.upgradeSelected.Value = upgradeData.Instance
	end
end)

