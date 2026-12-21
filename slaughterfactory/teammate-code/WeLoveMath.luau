local module = {}

function module.IncreaseByPercentage(x:number, y:number)
	return x * (1 + (y / 100))
end

function module.GetWeight(fromTable)
	local weight = 0
	print(#fromTable)
	for i, chance in fromTable do
		weight += chance:GetAttribute("Weight")
	end
	local rannum = math.random(1, weight)
	weight = 0
	for get, chance in fromTable do
		weight += chance:GetAttribute("Weight")
		if weight >= rannum then
			print("got " .. fromTable[get].Name)
			return fromTable[get]
		end
	end
end

return module
