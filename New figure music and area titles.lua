local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local MainGame = require(PlayerGui.MainUI.Initiator.Main_Game)

-- Helper: Download GitHub MP3s via custom asset loader
local function GetGitSoundID(githubUrl, soundName)
    local fileName = "customObject_Sound_" .. tostring(soundName) .. ".mp3"
    if not isfile(fileName) then
        writefile(fileName, game:HttpGet(githubUrl))
    end
    return (getcustomasset or getsynasset)(fileName)
end

-- 1. Load Custom Area & Figure Audio (v26 - v31)
local infirmarySound = GetGitSoundID(
    "https://github.com",
    "infermy"
)
local darkDepthsSound = GetGitSoundID(
    "https://github.com",
    "dork"
)
local figureAmbience = GetGitSoundID(
    "https://github.com",
    "NewFigure"
)
local figureEnd = GetGitSoundID(
    "https://github.com",
    "NewFigureEnd"
)
local figureStart = GetGitSoundID(
    "https://github.com",
    "NewFigureStart"
)

-- 2. Figure Music Replacer (v112 - v113)
workspace.DescendantAdded:Connect(function(obj)
    if obj and obj.Parent and obj:IsA("Sound") then
        if obj.Parent.Name == "FigureSetup" then
            if obj.Name == "Ambience" then
                obj.SoundId = figureAmbience
            elseif obj.Name == "AmbienceEnd" then
                obj.SoundId = figureEnd
            elseif obj.Name == "AmbienceStart" then
                obj.SoundId = figureStart
            end
        end
    end
end)

-- 3. Area Title & Ambience Controller (v50, v70)
local function PreloadAreaSound(areaName, soundId)
    local soundsFolder = ReplicatedStorage:FindFirstChild("Sounds")
    if not soundsFolder then return end

    local existing = soundsFolder:FindFirstChild("LA_" .. areaName)
    if existing then
        existing.SoundId = soundId
    else
        local template = soundsFolder:FindFirstChild("LA_The Garden")
        if template then
            local newSound = template:Clone()
            newSound.Name = "LA_" .. areaName
            newSound.SoundId = soundId
            newSound.Parent = soundsFolder
        end
    end
end

local function ShowAreaTitle(areaName, soundId)
    PreloadAreaSound(areaName, soundId)

    if game.PlaceId == 6839171747 then -- Hotel / Main Game
        PlayerGui.MainUI.Initiator.Main_Game.Reminder.Enabled = true
        MainGame.titlelocation(areaName)
    elseif game.PlaceId == 6516141723 then -- Lobby
        PlayerGui.MainUI.Initiator.Main_Lobby.Reminder.Enabled = true
        require(PlayerGui.MainUI.Initiator.Main_Lobby).titlelocation(areaName)
    end
end

local infirmaryShown = false
local courtyardShown = false

ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function(roomNum)
    local room = workspace.CurrentRooms:FindFirstChild(tostring(roomNum))
    local assets = room and room:FindFirstChild("Assets")

    if roomNum == 49 then
        ShowAreaTitle("The Library", "rbxassetid://1835274270")
    elseif roomNum == 53 then
        ShowAreaTitle("The Dark Depths", darkDepthsSound)
    elseif roomNum > 64 and roomNum < 80 and not infirmaryShown then
        if assets and assets:FindFirstChild("Bed_Infirmary") then
            infirmaryShown = true
            ShowAreaTitle("The Infirmary", infirmarySound)
        end
    elseif roomNum > 80 and roomNum < 99 and not courtyardShown then
        if assets and assets:FindFirstChild("Garden_LanternUnique") then
            courtyardShown = true
            ShowAreaTitle("The CourtYard", "rbxassetid://7132953277")
        end
    elseif roomNum == 90 then
        ShowAreaTitle("The Lonely Garden", "rbxassetid://1847269119")
    elseif roomNum == 100 then
        ShowAreaTitle("The Abandoned Power Station", "rbxassetid://1837449237")
    end
end)

-- 4. Custom Paintings Replacer (v129 - v135)
-- Format: { "rbxassetid://IMAGE_ID", "Painting Title" }
local customPaintings = {
    { "rbxassetid://12272255258", "The Endless Hallway" },
    { "rbxassetid://1882220622", "Always Watching" },
    { "rbxassetid://10914800940", "He Comes Back" },
    { "rbxassetid://12635832722", "Freeze" },
}

ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function(roomNum)
    task.wait(0.1)
    local room = workspace.CurrentRooms:FindFirstChild(tostring(roomNum))
    local assets = room and room:FindFirstChild("Assets")
    if not assets then return end

    for _, item in pairs(assets:GetChildren()) do
        if item.Name:find("Painting") then
            local canvas = item:FindFirstChild("Canvas")
            if canvas then
                local chosen = customPaintings[math.random(1, #customPaintings)]

                -- Replace original ProximityPrompt with custom caption prompt
                local oldPrompt = item:FindFirstChild("InteractPrompt")
                if oldPrompt then
                    local fakePrompt = oldPrompt:Clone()
                    fakePrompt.Name = "fakeInteract"
                    fakePrompt.Parent = item
                    oldPrompt:Destroy()

                    fakePrompt.Triggered:Connect(function()
                        MainGame.caption('This painting is titled "' .. chosen[2] .. '"', true, 4)
                    end)
                end

                -- Swap painting texture on SurfaceGui
                local surfaceGui = canvas:FindFirstChildOfClass("SurfaceGui")
                local imgLabel = surfaceGui and surfaceGui:FindFirstChildOfClass("ImageLabel")
                if imgLabel then
                    imgLabel.Image = chosen[1]
                end
            end
        end
    end
end)
