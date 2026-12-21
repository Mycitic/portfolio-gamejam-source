local module = {}

function module.SpawnParticle(Particle:ParticleEmitter, Amount:number, Position:Vector3)
	local attachment = Instance.new("Attachment")
	attachment.WorldPosition = Position
	attachment.Parent = workspace
	local spawnParticle = Particle:Clone()
	spawnParticle.Parent = attachment
	spawnParticle:Emit(Amount)
	task.delay(0.3, function()
		attachment:Destroy()
	end)
end

return module

