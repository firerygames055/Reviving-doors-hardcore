local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- 1. Helper function to download and load the custom Seek music from GitHub
local function getGitSoundId(url, soundName)
	local fileName = "customObject_Sound_" .. tostring(soundName) .. ".mp3"
	
	if not isfile(fileName) then
		writefile(fileName, game:HttpGet(url))
	end
	
	local getAsset = getcustomasset or getsynasset
	if getAsset then
		return getAsset(fileName)
	end
	return ""
end

local newSeekMusicId = getGitSoundId(
	"https://github.com/Kotyara19k-Doorsspawner/Ping-s-Dumbass-projects-/raw/refs/heads/main/Here%20i%20come%20but%20WHAT%20THE%20FUCK.mp3",
	"NewSeek"
)

-- 2. Replace Seek's chase music when it spawns
workspace.DescendantAdded:Connect(function(descendant)
	if descendant:IsA("Sound") and descendant.Name == "SeekMusic" then
		if descendant.Parent and descendant.Parent.Name == "SeekMovingNewClone" then
			descendant.Volume = 2.2
			if newSeekMusicId ~= "" then
				descendant.SoundId = newSeekMusicId
			end
		end
	end
end)

-- 3. Replace Seek's model and sync animations during the chase
ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function()
	task.wait(3.5)
	
	local originalSeek = workspace:FindFirstChild("SeekMovingNewClone")
	if not originalSeek then return end
	
	-- Prevent applying the custom model twice to the same Seek
	if originalSeek:GetAttribute("CustomSeekApplied") then return end
	originalSeek:SetAttribute("CustomSeekApplied", true)

	local origSeekRig = originalSeek:FindFirstChild("SeekRig")
	if not origSeekRig then return end

	-- Load the custom Seek model
	local customSeekObjects = game:GetObjects("rbxassetid://11664451634")
	local customSeek = customSeekObjects[1]
	if not customSeek then return end

	customSeek.Name = "seek2"

	-- Stop default sounds inside the custom model initially
	if customSeek:FindFirstChild("Figure") then
		for _, child in ipairs(customSeek.Figure:GetChildren()) do
			if child:IsA("Sound") then
				child:Stop()
			end
		end
	end

	-- Hide the original Seek's eyes/head details and body parts
	if origSeekRig:FindFirstChild("Head") then
		if origSeekRig.Head:FindFirstChild("Eye") then origSeekRig.Head.Eye:Destroy() end
		if origSeekRig.Head:FindFirstChild("Black") then origSeekRig.Head.Black:Destroy() end
	end

	customSeek.Parent = workspace
	local customSeekRig = customSeek:FindFirstChild("SeekRig")
	local customRoot = customSeekRig and customSeekRig:FindFirstChild("Root")
	if customRoot then
		customRoot.Anchored = true
	end

	-- Sync custom Seek's position to the original Seek and keep original invisible
	local syncConnection
	syncConnection = RunService.Heartbeat:Connect(function()
		if not originalSeek or not originalSeek.Parent or not customSeek or not customSeek.Parent then
			if customSeek then customSeek:Destroy() end
			if syncConnection then syncConnection:Disconnect() end
			return
		end

		local origRoot = origSeekRig:FindFirstChild("Root")
		if origRoot and customRoot then
			customRoot.CFrame = origRoot.CFrame
		end

		if customSeek:FindFirstChild("Figure") then
			if customSeek.Figure:FindFirstChild("Footsteps") then customSeek.Figure.Footsteps:Stop() end
			if customSeek.Figure:FindFirstChild("FootstepsFar") then customSeek.Figure.FootstepsFar:Stop() end
		end

		for _, part in ipairs(origSeekRig:GetChildren()) do
			if part:IsA("BasePart") then
				part.Transparency = 1
			end
		end
	end)

	-- Wait for the chase flag to trigger animations and footsteps
	local mainGame = require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game)
	while originalSeek and originalSeek.Parent do
		task.wait()
		if mainGame.chase then
			task.spawn(function()
				task.wait(7)
				if customSeek and customSeek:FindFirstChild("Figure") then
					local fig = customSeek.Figure
					if fig:FindFirstChild("FootstepsFar") then fig.FootstepsFar:Play() end
					if fig:FindFirstChild("Footsteps") then fig.Footsteps:Play() end
					if fig:FindFirstChild("Splashing") then fig.Splashing:Play() end
					if fig:FindFirstChild("Splashing Far") then fig["Splashing Far"]:Play() end
				end
			end)

			local animController = customSeekRig and customSeekRig:FindFirstChild("AnimationController")
			if animController then
				local animRaise = animController:LoadAnimation(customSeekRig.AnimRaise)
				animRaise:Play()
				animRaise.Stopped:Wait()

				local animRun = animController:LoadAnimation(customSeekRig.AnimRun)
				animRun:Play()
			end
			break
		end
	end
end)
