local player = game.Players.LocalPlayer
local char = script.Parent
local replicatedStorage = game:GetService("ReplicatedStorage")
local userInputService = game:GetService("UserInputService")
local modules = replicatedStorage:FindFirstChild("Modules")
local interfaceModules = modules:FindFirstChild("Interfaces")
local tweenService = game:GetService("TweenService")

local soundService = game:GetService("SoundService")

local MODULE = require(interfaceModules.InterfaceEffects)

local key = Enum.UserInputType.MouseButton1
local grappleModule = require(script.Parent:WaitForChild("grappleModule", 4))
-- binds --
task.wait(2)
grappleModule.loadHook(player, replicatedStorage.Hooks.handle)

userInputService.InputBegan:Connect(function(inp, gameprocessed)
	if gameprocessed then return end
	if inp.UserInputType == key then
		grappleModule.shootHook()
	end
end)

userInputService.InputEnded:Connect(function(inp, gameprocessed)
	if gameprocessed then return end
	if inp.UserInputType == key then
		grappleModule.repelHook()
	end
end)