local module = {}

local plr = game.Players.LocalPlayer

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerStatModule = require(ReplicatedStorage.Modules.PlayerStatModule)

local ServerStorage = game:GetService("ServerStorage")
local BindableEventsRep = ReplicatedStorage.Events["BindableEvents_Rep"]

function module.CreateHitbox(CF:CFrame, orFollow:BasePart, fromEnemy:Model, Shape:Enum, Size:Vector3, Parryable:boolean, ParryWindow:number, Damage:number)
	local char = plr.Character or plr.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart", 10)

	local states:Folder = char:WaitForChild("PlayerStates", 15)
	local parrying:BoolValue = states:WaitForChild("Parrying", 8)
	
	local blockBox = Instance.new("Part")
	blockBox.Parent = game.Workspace
	blockBox.Name = "hitbox"
	blockBox.Anchored = true
	blockBox:PivotTo(CF)
	blockBox.CanCollide = false
	blockBox.CanQuery = false
	blockBox.Size = Size
	blockBox.Transparency = 1
	blockBox.BrickColor = BrickColor.new("Really red")
	if orFollow then
		task.spawn(function()
			while blockBox ~= nil do
				blockBox.CFrame = orFollow.CFrame
				task.wait()
			end
		end)
	end
	task.delay(ParryWindow, function()
		blockBox:Destroy()
		blockBox = nil
	end)
	local params = OverlapParams.new()
	params.MaxParts = 5
	params.RespectCanCollide = true
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {char}
	
	local TABLE = {}
	
	while #TABLE == 0 and blockBox ~= nil do
		TABLE = workspace:GetPartsInPart(blockBox, params)
		print("me no table " .. #TABLE)
		task.wait()
	end
	
	if #TABLE > 0 then
		print("hit player!")
		if Parryable == true then
			local canParry = true
			game.SoundService:FindFirstChild("parryWindow"):Play()
			blockBox.BrickColor = BrickColor.new("Gold")
			
			task.delay(ParryWindow, function()
				canParry = false
			end)
			
			local function activate()
				BindableEventsRep:FindFirstChild("ParryEnemy"):Fire(fromEnemy)
				print("parried " ..fromEnemy.Name)
			end
			
			if canParry == true then
				if parrying.Value == true then
					activate()
				else
					task.delay(ParryWindow, function()
						if parrying.Value == false then
							PlayerStatModule.DecreaseHealth(Damage, fromEnemy)
						else
							activate()
						end
					end)
				end
			else
				PlayerStatModule.DecreaseHealth(Damage, fromEnemy)
			end
		else
			PlayerStatModule.DecreaseHealth(Damage, fromEnemy)
		end
	end
end

return module
