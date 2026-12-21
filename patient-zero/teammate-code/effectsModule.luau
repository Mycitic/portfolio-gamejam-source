local module = {}

local Debris = game:GetService("Debris")

function module.emitParticleCFrame(particle:Attachment, cf:CFrame, emission:number, rateMultiplier:number)
	if rateMultiplier == nil then
		rateMultiplier = 1
	end
	local newParticle = particle:Clone()
	newParticle.Parent = workspace
	newParticle.WorldCFrame = cf
	for i, particlen in newParticle:GetChildren() do
		if particlen:IsA("ParticleEmitter") then
			local rate = particlen.Rate
			particlen.Rate = 0
			particlen:Emit(rate * rateMultiplier)
		end
	end
	task.delay(1.5, function()
		newParticle:Destroy()
	end)
end

function module.emitParticlePart(particle:Attachment, partSize:Vector3, partPosition:Vector3, rateMultiplier:number)
	if rateMultiplier == nil then
		rateMultiplier = 1
	end
	local Part = Instance.new("Part")
	Part.Size = partSize
	Part.Parent = workspace
	Part.Transparency = 1
	Part.Anchored = true
	Part.CanCollide = false
	Part.CanQuery = false
	Part.Position = partPosition
	for i, effect in particle:GetChildren() do
		if effect:IsA("ParticleEmitter") then
			local new = effect:Clone()
			new.Parent = Part
			local rate = new.Rate
			new.Rate = 0
			new:Emit(rate * rateMultiplier)
		end
	end
	print(#Part:GetChildren())
	Debris:AddItem(Part, 2)
end

function module.emitParticleParent(particle:Attachment, parent:BasePart)
	local newParticle = particle:Clone()
	newParticle.Parent = parent
	for i, particlen in newParticle:GetChildren() do
		if particlen:IsA("ParticleEmitter") then
			local rate = particlen.Rate
			particlen.Rate = 0
			particlen:Emit(rate)
		end
	end
	task.delay(1.5, function()
		newParticle:Destroy()
	end)
end

return module
