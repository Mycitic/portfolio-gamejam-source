local module = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)
local Debris = game:GetService("Debris")

function module.CreateInfectionPool(CF:CFrame, Size:Vector3, InfectAmount:number, InfectInterval:number, Lifetime:number)
	local pool = script:FindFirstChild("InfectionPool"):Clone()
	pool.Parent = workspace
	local infScript = pool:FindFirstChild("InfectionPool")
	pool:PivotTo(CF)
	pool.CanCollide = false
	pool.CanQuery = false
	pool.CFrame = pool.CFrame * CFrame.Angles(math.rad(0), math.rad(0), math.rad(90))
	infScript.Size.Value = Size
	infScript.Lifetime.Value = Lifetime
	infScript.Interval.Value = InfectInterval
	infScript.Infection.Value = InfectAmount
	
	infScript.Enabled = true
end

function module.CreateInfectionExplosion(Position:Vector3, Size:Vector3, InfectAmount:number, exclude:Model)
	local explosion = script:FindFirstChild("ExplosionPart"):Clone()
	explosion.Parent = workspace
	explosion.Position = Position
	Debris:AddItem(explosion, 1)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {exclude}
	local returned = RaycastModule.HitboxSphere(Position, Size, params)
	
	if returned ~= 0 then
		for i, char:Model in returned do
			if char:GetAttribute("Team") == "Survivor" then
				char:SetAttribute("InfectionLevel", char:GetAttribute("InfectionLevel") + InfectAmount)
			end
		end
	end
end

return module
