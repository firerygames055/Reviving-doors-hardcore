--- wait command
task.wait(9.5)
--- then start the sound
task.spawn(function()
		local rawUrl = "https://github.com/thelostw3r/ScriptsForMyModes/raw/refs/heads/main/FrostySound.mp3"
	local fileName = "frostbite_has_spawned_and_is_freezing_the_room.mp3"
	
	-- Download the raw audio bytes from GitHub and save locally
	local audioData = game:HttpGet(rawUrl)
	writefile(fileName, audioData)
	
	-- Create a Sound instance and play it using the custom asset path
	local sound = Instance.new("Sound")
	sound.SoundId = getcustomasset(fileName)
	sound.Volume = 6
	sound.Parent = workspace
	
	sound:Play()
	end)
--- wait for room to change
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
--- immedietly stop the audio
task.spawn(function()
local targetId = getcustomasset("frostbite_has_spawned_and_is_freezing_the_room.mp3")

for _, obj in ipairs(workspace:GetDescendants()) do
    if obj:IsA("Sound") and obj.SoundId == targetId then
        obj:Stop()
        obj.Volume = 0
        obj:Destroy()
    end
end
end)
