local ServerScriptService = game:GetService("ServerScriptService")
local generationScript = ServerScriptService.generationScript

local UPG = generationScript.GuaranteedRooms:WaitForChild("15")

UPG:GetPropertyChangedSignal("Name"):Connect(function()
	script.Parent:FindFirstChild("UpgradeShopRoom").Value = tonumber(UPG.Name)
end)