local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local dashEvent = script:FindFirstChild("Dash")
local hitEvent = script:FindFirstChild("Hit")
local endEvent = script:FindFirstChild("End")
local changeStateEvent:RemoteEvent = character:FindFirstChild("ChangeStateEvent")

script:FindFirstChild("Roll").OnServerEvent:Connect(function(plr)
	local roll = script:FindFirstChild("RollSound"):Clone()
	roll.Parent = hrp
	roll:Play()
	roll.Ended:Once(function()
		roll:Destroy()
	end)
end)