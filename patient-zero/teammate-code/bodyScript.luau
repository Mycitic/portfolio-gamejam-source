local plr = game.Players.LocalPlayer
local runService = game:GetService("RunService")

local character:Model = plr.Character
local head:BasePart = character:FindFirstChild("Head")
local hrp:BasePart = character:FindFirstChild("HumanoidRootPart")
local torso:BasePart = character:FindFirstChild("Torso")
local hum:Humanoid = character:FindFirstChild("Humanoid")

plr.CharacterAdded:Connect(function()
	character = plr.Character
	head = character:FindFirstChild("Head")
	hrp = character:FindFirstChild("HumanoidRootPart")
	torso = character:FindFirstChild("Torso")
	hum = character:FindFirstChild("Humanoid")
end)

local cam = workspace.CurrentCamera

local function updateBodyView()
	local char = plr.Character
	for i, v in char:GetDescendants() do
		if v:IsA("BasePart") then
			if v:IsA("Accessory") == false then
				if v.Name ~= "Head" then
					v.LocalTransparencyModifier = 0
				end
			end
		end
	end
end

runService:BindToRenderStep("FollowHead", Enum.RenderPriority.Camera.Value - 1, function()
	for i, anim:AnimationTrack in hum:FindFirstChild("Animator"):GetPlayingAnimationTracks() do
		if anim.Priority == Enum.AnimationPriority.Action3 or Enum.AnimationPriority.Action2 or Enum.AnimationPriority.Action or Enum.AnimationPriority.Action4 then
				local offset = (hrp.CFrame * CFrame.new(0, 1.5, 1.25)):PointToObjectSpace(head.CFrame.Position)
				hum.CameraOffset = offset
		else
			hum.CameraOffset = Vector3.new(0, 0, 1.25)
		end
	end
end)

runService.RenderStepped:Connect(function()
	updateBodyView()
end)