local character = script.Parent
local animTrack = character.Humanoid.Animator:LoadAnimation(character.walk)

animTrack.Looped = true
animTrack:Play(1, 1, 1.5)



