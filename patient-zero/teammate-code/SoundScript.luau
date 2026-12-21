local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RaycastModule = require(ReplicatedStorage.ModulesRS.RaycastModule)

local character = script.Parent
local plr = game.Players:GetPlayerFromCharacter(character)
local humanoid:Humanoid = character:FindFirstChild("Humanoid")
local animator:Animator = humanoid:FindFirstChild("Animator")
local hrp = humanoid.RootPart

local changeStateEvent:RemoteEvent = character:FindFirstChild("ChangeStateEvent")

local function playSound(sound:Sound)
	for i, v in hrp:GetChildren() do
		if v:HasTag("baseSound") then
			v:Stop()
			v:Destroy()
		end
	end
	local sound2 = sound:Clone()
	sound2.Parent = hrp
	local pse = Instance.new("PitchShiftSoundEffect")
	pse.Parent = sound2
	pse.Octave = Random.new():NextNumber(0.9, 1.3)
	sound2:Play()
	
	sound2.Ended:Once(function()
		sound2:Destroy()
	end)
end

changeStateEvent.OnServerEvent:Connect(function(player, statename, boolean)
	if statename == "Leaping" and boolean == true then
		playSound(script:FindFirstChild("JumpScream"))
	elseif statename == "Dashing" and boolean == true then
		playSound(script:FindFirstChild("DashScream"))
	elseif statename == "Downslamming" and boolean == true then
		playSound(script:FindFirstChild("DownslamScream"))
	elseif statename == "Punching" and boolean == true then
		playSound(script:FindFirstChild("PunchGrowl"))
	end
end)

task.spawn(function()
	while humanoid.Health ~= 0 do
		local check = math.random(1, #script:FindFirstChild("Idles"):GetChildren())
		playSound(script:FindFirstChild("Idles"):GetChildren()[check])
		task.wait(math.random(3, 6))
	end
end)