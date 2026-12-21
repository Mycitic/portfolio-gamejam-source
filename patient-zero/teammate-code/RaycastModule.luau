local module = {}

local debris = game:GetService("Debris")

-- this will only attempt to return players.
function module.HitboxBlockcast(Part:BasePart, Size:Vector3, Direction:Vector3, Distance:number, Params:RaycastParams, Visualize:boolean)
	local cast = workspace:Blockcast(Part.CFrame, Size, Direction * Distance, Params)
	if cast then
		--print("hit")
		--print(cast.Instance:GetFullName())
		
		if Visualize == true then
			local create = Instance.new("Part")
			create.Size = Size
			create.CanQuery = false
			create.Anchored = true
			create.CanCollide = false
			create.Transparency = 0.23
			create.Color = Color3.fromRGB(0,0,0)
			create.Parent = workspace
			create.Position = Part.Position + Direction * cast.Distance
			create.Orientation = Part.Orientation
			task.delay(1, function()
				create:Destroy()
			end)
		end
		
		if cast.Instance.Parent:FindFirstChild("HumanoidRootPart") then
			print("got " .. cast.Instance:GetFullName() .. " " .. cast.Instance.Parent:GetFullName())
			print("yippie!")
			return cast.Instance.Parent, cast.Position
		else
			print("got " .. cast.Instance:GetFullName())
			print("nuh uh")
			return nil
		end
	end
end

function module.HitboxRaycast(Position:Vector3, Direction:Vector3, Distance:number, Params:RaycastParams, Visualize:boolean)
	local cast = workspace:Raycast(Position, Direction * Distance, Params)
	if cast then
		--print("hit")
		--print(cast.Instance:GetFullName())

		if cast.Instance.Parent:FindFirstChild("HumanoidRootPart") then
			print("got " .. cast.Instance:GetFullName())
			print("yippie!")
			return cast.Instance.Parent, cast.Position
		else
			print("got " .. cast.Instance:GetFullName())
			return nil
		end
	end
end

function module.HitboxSphere(Position:Vector3, Size:Vector3, Params:OverlapParams)
	local returns = {}
	local hitbox = Instance.new("Part")
	hitbox.Parent = workspace
	hitbox.Position = Position
	hitbox.Size = Size
	hitbox.Shape = Enum.PartType.Ball
	hitbox.CanCollide = false
	hitbox.CanQuery = false
	hitbox.Transparency = 1
	hitbox.Anchored = true
	
	local PARTS = workspace:GetPartsInPart(hitbox, Params)
	if #PARTS ~= 0 then
		for i, v in PARTS do
			if v.Parent:FindFirstChild("HumanoidRootPart") then
				print(v:GetFullName())
				table.insert(returns, v.Parent)
			end
		end
	end
	
	debris:AddItem(hitbox, 2)
	
	if #returns ~= 0 then
		return returns
	else
		return 0
	end
end


return module
