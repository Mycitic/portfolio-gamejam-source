local senemy = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FlickerLights = ReplicatedStorage.Events.RemoteEvents.FlickerLights

senemy.Name = "Engineline"
senemy.DeathTip = "hide in a sideroom when the lights flicker."
senemy.AppearsFrom = 3

function senemy.SpawnSenemy()
	FlickerLights:FireAllClients(7, 9)
	local engine = script:FindFirstChild("engine"):Clone()
	engine.Parent = workspace
	engine.EngineScript.Enabled = true
end

return senemy
