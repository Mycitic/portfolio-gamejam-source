local enemy = script.Parent
local debounce = false

local function  onTouch(hit)

	local model =  hit:FindFirstAncestorWhichIsA("Model")

	if model and model:FindFirstChild("Humanoid") then
		--warn("im touching youuu")
		if game.Players:GetPlayerFromCharacter(model) then
			--warn("im touching youuu 2")
			if debounce == false then
				debounce = true
				local currentHP = hit:FindFirstAncestorWhichIsA("Model"):FindFirstChild("hp").CurrentHP
				currentHP.Value = currentHP.Value - 10
				task.wait(0.5)
				debounce = false
			end
		end
	end
end

for _, part:Part in enemy:GetChildren() do
	if part:IsA("Part") then
		part.Touched:Connect(onTouch)
	end
end
