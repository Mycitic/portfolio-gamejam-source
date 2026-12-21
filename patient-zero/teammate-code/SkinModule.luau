local module = {}

function module.EquipSkin(Player:Player, Skin:Folder)
	local equippedSkin:ObjectValue = Player:WaitForChild("EquippedSkin", 10)
	equippedSkin.Value = Skin
end

return module
