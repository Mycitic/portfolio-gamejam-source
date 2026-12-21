local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FlickerLights = ReplicatedStorage.Events.RemoteEvents.FlickerLights
local Rooms = workspace._GeneratedRooms

local flicksersound = FlickerLights:FindFirstChild("flicker")

local function lightFlicker(neon:BasePart, amount:number)
	local currentAmt = 0
	local ogcolor = neon.Color
	local lighttable = {}
	for i, light in neon:GetDescendants() do
		if light:IsA("Light") then
			if light.Enabled == true then
				table.insert(lighttable, light)
			end
		end
	end
	repeat
		for i, v in lighttable do
			if v:IsA("Light") then
				v.Enabled = false
			end
		end
		
		neon.Color = Color3.fromRGB(0,0,0)
		
		local sound = flicksersound:Clone()
		sound.Parent = neon
		sound:Play()
		sound.Stopped:Once(function()
			sound:Destroy()
		end)
		
		wait(Random.new():NextNumber(0.075, 0.15))
		
		for i, v in lighttable do
			if v:IsA("Light") then
				v.Enabled = true
			end
		end

		neon.Color = ogcolor

		local sound = flicksersound:Clone()
		sound.Parent = neon
		sound:Play()
		sound.PlaybackSpeed = Random.new():NextNumber(1.1, 1.2)
		sound.Stopped:Once(function()
			sound:Destroy()
		end)
		currentAmt += 1
		
		wait(Random.new():NextNumber(0.075, 0.15))
		
	until currentAmt >= amount
	
	for i, v in lighttable do
		if v:IsA("Light") then
			v.Enabled = true
		end
	end

	neon.Color = ogcolor
end

FlickerLights.OnClientEvent:Connect(function(intensity:number)
	for i, light in Rooms:GetDescendants() do
		if light:IsA("BasePart") then
			if light.Name == "Neon" then
				
				task.spawn(function() --...i didnt feel like...... doing all that extra stuff....
					lightFlicker(light, intensity)
				end)
			end
		end
	end
end)