local replicatedStorage = game:GetService("ReplicatedStorage")
local workspaceService = game:GetService("Workspace")

-- 1. Custom GitHub Audio Loader
local function getGitSoundID(url, fileName)
	local fullName = "customObject_Sound_" .. tostring(fileName) .. ".mp3"
	if not isfile(fullName) then
		local ok, data = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and data then
			writefile(fullName, data)
		else
			warn("[Figure Music] Failed to download audio: " .. tostring(url))
			return nil
		end
	end
	local assetFunc = getcustomasset or getsynasset
	return assetFunc and assetFunc(fullName) or nil
end

-- 2. Preload Ping's Custom Figure Music Tracks
local figureAmbienceId = getGitSoundID(
	"https://github.com/Kotyara19k-Doorsspawner/Ping-s-Dumbass-projects-/raw/refs/heads/main/Figure%20Ambience.mp3",
	"NewFigure"
)
local figureStartId = getGitSoundID(
	"https://github.com/Kotyara19k-Doorsspawner/Ping-s-Dumbass-projects-/raw/refs/heads/main/Figure%20Start.mp3",
	"NewFigureStart"
)
local figureEndId = getGitSoundID(
	"https://github.com/Kotyara19k-Doorsspawner/Ping-s-Dumbass-projects-/raw/refs/heads/main/Figure%20End.mp3",
	"NewFigureEnd"
)

-- 3. Apply Custom Sounds to Door 50's FigureSetup
local function applyFigureMusic()
	local room50 = workspaceService.CurrentRooms:FindFirstChild("50")
	if not room50 then return end

	local figureSetup = room50:WaitForChild("FigureSetup", 10)
	if not figureSetup then return end

	if figureAmbienceId and figureSetup:FindFirstChild("Ambience") then
		figureSetup.Ambience.SoundId = figureAmbienceId
	end
	if figureStartId and figureSetup:FindFirstChild("AmbienceStart") then
		figureSetup.AmbienceStart.SoundId = figureStartId
	end
	if figureEndId and figureSetup:FindFirstChild("AmbienceEnd") then
		figureSetup.AmbienceEnd.SoundId = figureEndId
	end
end

-- Check immediately if Room 50 is already loaded, and listen for Room 49 -> 50 transition
if workspaceService.CurrentRooms:FindFirstChild("50") then
	task.spawn(applyFigureMusic)
end

replicatedStorage.GameData.LatestRoom.Changed:Connect(function(roomNum)
	if roomNum == 49 or roomNum == 50 then
		task.spawn(applyFigureMusic)
	end
end)
