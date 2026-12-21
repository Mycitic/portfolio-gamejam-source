task.wait(1)
local character = script.Parent
local states = character:FindFirstChild("States")

local changeStateEvent:RemoteEvent = character:FindFirstChild("ChangeStateEvent")

changeStateEvent.OnServerEvent:Connect(function(plr, stateName:string, boolean:boolean)
	for i, state:BoolValue in states:GetChildren() do
		if state.Name == stateName then
			state.Value = boolean
		end
	end
end)