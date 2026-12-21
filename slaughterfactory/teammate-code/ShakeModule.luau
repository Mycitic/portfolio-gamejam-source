local module = {}

function module.Shake(player:Player, intensity:number, speed:number, shakeTime:number)
	task.spawn(function()
		local char = player.Character
		local hum:Humanoid = char:FindFirstChild("Humanoid")
		
		print("shaking " .. player.Name)

		local ogOffset = hum.CameraOffset
		hum.CameraOffset = Vector3.new(0,0,0)

		local ticker = os.clock()
		repeat
			hum.CameraOffset = ogOffset + Vector3.new(
				Random.new():NextNumber(-intensity, intensity),
				Random.new():NextNumber(-intensity, intensity),
				Random.new():NextNumber(-intensity, intensity)
			)
			print(ticker)
			task.wait(speed)
		until (os.clock() - ticker) >= shakeTime
		print("finished")
		hum.CameraOffset = ogOffset
	end)
end

return module
