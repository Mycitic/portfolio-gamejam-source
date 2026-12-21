local module = {}

local plr = game.Players.LocalPlayer

function module.DecreaseHealth(amount:number, source)
	local char = plr.Character or plr.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart", 10)

	local hp:LocalScript = char:WaitForChild("hp", 15)
	
	hp:WaitForChild("CurrentHP").Value -= amount
	hp:WaitForChild("LastDamage").Value = source:WaitForChild("originalEnemy", 5).Value
end

function module.IncreaseHealth(amount:number)
	local char = plr.Character or plr.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart", 10)

	local hp:LocalScript = char:WaitForChild("hp", 15)
	
	hp:WaitForChild("CurrentHP").Value += amount
end

return module
