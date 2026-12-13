local players = game:GetService("Players")
local lighting = game:GetService("Lighting")
local replicatedStorage = game:GetService("ReplicatedStorage")
local workspaceService = game:GetService("Workspace")

local localPlayer = players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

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
			warn("[Environment] Failed to download audio: " .. tostring(url))
			return nil
		end
	end
	local assetFunc = getcustomasset or getsynasset
	return assetFunc and assetFunc(fullName) or nil
end

-- Preload Custom Location Music
local darkDepthsMusic = getGitSoundID(
	"https://github.com/Kotyara19k-Doorsspawner/Ping-s-Dumbass-projects-/raw/refs/heads/main/Dark-Depths_Entrance.mp3",
	"dork"
) or "rbxassetid://1837449237"

local infirmaryMusic = getGitSoundID(
	"https://github.com/Kotyara19k-Doorsspawner/Ping-s-Dumbass-projects-/raw/refs/heads/main/Ambience_Infirmary_Entrence.mp3",
	"infermy"
) or "rbxassetid://1835274270"

-- 2. Location Title & Music Handler (Library, Dark Depths, Infirmary, Courtyard, Lonely Garden, Power Station)
local laTheGarden = replicatedStorage:WaitForChild("Sounds"):FindFirstChild("LA_The Garden")

local function preloadLocationSound(locationName, soundId)
	if not soundId or not laTheGarden then return end
	local soundName = "LA_" .. locationName
	if not replicatedStorage.Sounds:FindFirstChild(soundName) then
		local soundClone = laTheGarden:Clone()
		soundClone.SoundId = soundId
		soundClone.Name = soundName
		soundClone.Parent = replicatedStorage.Sounds
	end
end

local function showLocationTitle(locationName, soundId)
	preloadLocationSound(locationName, soundId)

	local mainUI = playerGui:FindFirstChild("MainUI")
	if not mainUI then return end

	local initiator = mainUI:FindFirstChild("Initiator")
	local moduleScript = initiator and (initiator:FindFirstChild("Main_Game") or initiator:FindFirstChild("Main_Lobby"))
	if moduleScript then
		local reminder = moduleScript:FindFirstChild("Reminder")
		if reminder then
			reminder.Enabled = true
		end
		local ok, gameModule = pcall(require, moduleScript)
		if ok and gameModule and gameModule.titlelocation then
			gameModule.titlelocation(locationName)
		end
	end
end

-- 3. Lighting & Light Fixture Modes (Separated: Standard New Lighting vs. The Dark Depths Lighting)
local isDarkDepths = false
local customLightStandModel = nil
pcall(function()
	local objs = game:GetObjects("rbxassetid://12543866876")
	customLightStandModel = objs and objs[1]
end)

local function applyStandardHardcoreLighting()
	lighting.FogColor = Color3.fromRGB(0, 0, 0)
	lighting.FogStart = 5
	lighting.FogEnd = 800
end

local function applyDarkDepthsLighting()
	lighting.FogColor = Color3.fromRGB(0, 0, 0)
	lighting.FogStart = 10
	lighting.FogEnd = 10000000
end

-- Apply initial Standard Hardcore Lighting (Doors 0 - 52)
applyStandardHardcoreLighting()

-- Replace BulbZap sound & low-health music pitch from original Hardcore
task.spawn(function()
	while task.wait(0.5) do
		local bulbZap = replicatedStorage.Sounds:FindFirstChild("BulbZap")
		if bulbZap then
			bulbZap.SoundId = "rbxassetid://4398878054"
		end
	end
end)

pcall(function()
	local blueMusic = playerGui.MainUI.Initiator.Main_Game.Health.Music.Blue
	blueMusic.SoundId = "rbxassetid://10472612727"
	blueMusic.Pitch = 0.55
end)

-- 4. Room Light Fixture & Chandelier Updater
local function updateRoomStyle(room, mode)
	if not room then return end
	local assets = room:FindFirstChild("Assets")
	if not assets then return end

	if mode == "Chandelier" or isDarkDepths then
		for _, desc in pairs(assets:GetDescendants()) do
			if desc.Name == "Chandelier" then
				desc:Destroy()
			end
		end
	end

	local fixtures = assets:FindFirstChild("Light_Fixtures")
	if not fixtures then return end

	-- In The Dark Depths (Door 53+), destroy standard light stands; before Door 51, swap to custom light stands
	local currentDoor = replicatedStorage.GameData.LatestRoom.Value
	for _, fixture in pairs(fixtures:GetDescendants()) do
		if fixture.Name == "LightStand" then
			if currentDoor < 51 and not isDarkDepths and customLightStandModel then
				local clone = customLightStandModel:Clone()
				clone.Parent = fixtures

				local lightFixture = clone:FindFirstChild("LightFixture")
				local pointLight = lightFixture and lightFixture:FindFirstChild("PointLight")
				if pointLight then
					local function syncLightEffects()
						local enabled = pointLight.Enabled
						local neon = lightFixture:FindFirstChild("Neon")
						if neon then
							local attachm = neon:FindFirstChild("atachm")
							local goodEffect = attachm and attachm:FindFirstChild("Ok you cannot tell me this isnt good")
							if goodEffect then goodEffect.Enabled = enabled end

							local brightSh = neon:FindFirstChild("Bright sh idfk")
							local brightEmitter = brightSh and brightSh:FindFirstChildOfClass("ParticleEmitter")
							if brightEmitter then brightEmitter.Enabled = enabled end
						end
						local dust = lightFixture:FindFirstChild("Dust")
						local dustEmitter = dust and dust:FindFirstChildOfClass("ParticleEmitter")
						if dustEmitter then dustEmitter.Enabled = enabled end
					end

					pointLight:GetPropertyChangedSignal("Enabled"):Connect(syncLightEffects)
					syncLightEffects()
				end

				clone:PivotTo(fixture:GetPivot())
				fixture:Destroy()
			else
				fixture:Destroy()
			end
		end
	end
end

-- 5. Dark Room Ambience Override (Only active in The Dark Depths, Door 53+)
if workspaceService:FindFirstChild("Ambience_Dark") then
	workspaceService.Ambience_Dark.Played:Connect(function()
		local currentRoomNum = replicatedStorage.GameData.LatestRoom.Value
		if currentRoomNum < 53 and not isDarkDepths then
			return
		end

		isDarkDepths = true
		task.wait(0.01)

		local latestRoom = workspaceService.CurrentRooms:FindFirstChild(tostring(currentRoomNum))
		local assets = latestRoom and latestRoom:FindFirstChild("Assets")
		local fixtures = assets and assets:FindFirstChild("Light_Fixtures")
		if fixtures then
			fixtures:Destroy()
		end

		workspaceService.Ambience_Dark:Stop()
		applyDarkDepthsLighting()
	end)
end

-- 6. Room Progression Listener (Triggers Location Titles & Switches Lighting at Door 53)
local shownInfirmary = false
local shownCourtyard = false

local function onRoomChanged(roomNum)
	local room = workspaceService.CurrentRooms:FindFirstChild(tostring(roomNum))
	if not room then return end

	-- Switch to "The Dark Depths" lighting & destroy chandeliers starting at Door 53
	if roomNum == 53 then
		isDarkDepths = true
		applyDarkDepthsLighting()
		showLocationTitle("The Dark Depths", darkDepthsMusic)
	elseif roomNum > 52 or isDarkDepths then
		updateRoomStyle(room, "Chandelier")
	else
		applyStandardHardcoreLighting()
	end

	-- Location Titles for Special Rooms
	if roomNum == 49 then
		showLocationTitle("The Library", "rbxassetid://1835274270")
	elseif roomNum > 64 and roomNum < 80 and not shownInfirmary then
		local assets = room:FindFirstChild("Assets")
		if assets and assets:FindFirstChild("Bed_Infirmary") then
			shownInfirmary = true
			showLocationTitle("The Infirmary", infirmaryMusic)
		end
	elseif roomNum > 80 and roomNum < 99 and not shownCourtyard then
		local assets = room:FindFirstChild("Assets")
		if assets and assets:FindFirstChild("Garden_LanternUnique") then
			shownCourtyard = true
			showLocationTitle("The CourtYard", "rbxassetid://7132953277")
		end
	elseif roomNum == 90 then
		showLocationTitle("The Lonely Garden", "rbxassetid://1847269119")
	elseif roomNum == 100 then
		showLocationTitle("The Abandoned Power Station", "rbxassetid://1837449237")
	end

	-- Apply room light fixture style
	updateRoomStyle(room)
end

-- Initialize on the current room & listen for every new door opened
local initialRoomNum = replicatedStorage.GameData.LatestRoom.Value
if initialRoomNum >= 53 then
	isDarkDepths = true
	applyDarkDepthsLighting()
else
	applyStandardHardcoreLighting()
end
updateRoomStyle(workspaceService.CurrentRooms:FindFirstChild(tostring(initialRoomNum)))

replicatedStorage.GameData.LatestRoom.Changed:Connect(onRoomChanged)
