local runService = game:GetService("RunService")
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hum:Humanoid = character:WaitForChild("Humanoid", 15)
local animator = hum:WaitForChild("Animator", 15)
local camera = workspace.CurrentCamera
local uis = game:GetService("UserInputService")
local turn = 0
local starterGui = game:GetService("StarterGui")
local head = character:FindFirstChild("Head")
local hrp = character:FindFirstChild("HumanoidRootPart")
--starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)

local HRP = character:WaitForChild("HumanoidRootPart", 25)

local function lerp(a, b, t)
	return a + (b - a) * t
end

local cameraSpeed = 15
local cameraSens = 0.85
local cameralReleaseSpeed = 0.5

local zero = Vector2.zero
local targetX, targetY = 0, 0
local rad = 180/math.pi

--uis.MouseDeltaSensitivity = 0.01

local mouse = player:GetMouse()

---- smooth camera ----


--runService.RenderStepped:Connect(function()
--	camera.CameraSubject = character:FindFirstChild("Head")
--	camera.CFrame = character:FindFirstChild("Head").CFrame * mouse
--	--if animator:GetAttribute("PlayingAnimation") == true then
--	--	camera.CameraType = Enum.CameraType.Scriptable
--	--	camera.CameraSubject = character:FindFirstChild("Head")
--	--	camera.CFrame = character:FindFirstChild("Head").CFrame
--	--	character:WaitForChild("Head", 7).Transparency = 1
--	--else
--	--	camera.CameraType = Enum.CameraType.Custom
--	--	camera.CameraSubject = character:FindFirstChild("Humanoid")
--	--	character:WaitForChild("Head", 7).Transparency = 0
--	--end
--end)


---- smooth camera ----

--runService:BindToRenderStep("smooth", Enum.RenderPriority.Camera.Value - 1, function(deltaTime)
--	local delta = uis:GetMouseDelta() * cameraSens * 100
--	targetX -= delta.X
--	targetY = math.clamp(targetY - delta.Y, -89, 89)
--	zero = lerp(zero, Vector2.new(targetX, targetY), deltaTime*cameraSpeed)
--	camera.CFrame = CFrame.fromOrientation(zero.Y/rad, zero.X/rad, 0)
--end)
--mouse.Button2Up:Connect(function()
--	local new = lerp(zero, Vector2.new(targetX, targetY), cameralReleaseSpeed)
--	targetX = new.X
--	targetY = new.Y
--end)


------ camera bobbing ----

local amount = 12
local momentum = 10
local _2momentum = 1
runService.RenderStepped:Connect(function()
	if hum.MoveDirection.Magnitude > 0 then
		local amt2 = 10.5
		local shake = math.sin(tick() * momentum) / amt2
		camera.CFrame *= CFrame.Angles(math.rad(shake * _2momentum), math.rad(shake * _2momentum), 0)
	end
end)