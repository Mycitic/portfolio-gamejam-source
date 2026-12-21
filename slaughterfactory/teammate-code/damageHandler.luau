local ServerStorage = game:GetService("ServerStorage")
local EnemyKilled = ServerStorage.BindableEvents.EnemyKilled

game.ReplicatedStorage.Events.RemoteEvents.attackEvent.OnServerEvent:Connect(function(player, hitObj:BasePart, damage, swingType, camVector)
	
	local hum:Humanoid = hitObj.Parent:WaitForChild("Humanoid")
	if hum.Health > 0 then
		local oldHP = hum.Health
		hum.HealthChanged:Once(function(HP)
			if HP == 0 then
				EnemyKilled:Fire(hitObj.Parent, hitObj.Parent:WaitForChild("originalEnemy").Value)
			end
		end)
		hitObj:FindFirstAncestorWhichIsA("Model"):WaitForChild("Humanoid").Health = hitObj.Parent:WaitForChild("Humanoid").Health - damage
		if swingType == 2 then
			task.wait(0.1)
			local lookVector = camVector
			local humanoid:Humanoid = hitObj:FindFirstAncestorWhichIsA("Model").Humanoid
			humanoid.PlatformStand = true
			humanoid:ChangeState(Enum.HumanoidStateType.Ragdoll)
			hitObj.Parent.PrimaryPart:ApplyImpulse(Vector3.new(lookVector.X, lookVector.Y, lookVector.Z) * hitObj.Parent.PrimaryPart.AssemblyMass * Vector3.new(50, 15, 0))
			for _, part in hitObj.Parent:GetChildren() do
				if part:IsA("Part") then
					part:ApplyImpulse(Vector3.new(lookVector.X, lookVector.Y, lookVector.Z) * hitObj.Parent.PrimaryPart.AssemblyMass * Vector3.new(50, 15, 0))
				end
			end
		end
	end
end)
