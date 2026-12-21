task.wait(0.32)


local player : Player
local runService = game:GetService("RunService")

for _, plr in game.Players:GetPlayers() do
	player = plr
end

script.Parent.PrimaryPart:SetNetworkOwner(nil)

while wait(0.05) do
	script.Parent.Humanoid:MoveTo(player.Character.HumanoidRootPart.Position, player.Character.HumanoidRootPart)
end



