local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local function ReplaceAudGit(githubUrl, soundName)
    if not isfile(soundName .. ".mp3") then
        writefile(soundName .. ".mp3", game:HttpGet(githubUrl))
    end
    return (getcustomasset or getsynasset)(soundName .. ".mp3")
end

local customSeekMusic = ReplaceAudGit(
    "https://github.com/Sosnen/Ping-s-Dumbass-projects-/blob/main/Here%20i%20come%20but%20WHAT%20THE%20FUCK.mp3?raw=true",
    "NewSeek"
)

-- 1. Swap Seek Music immediately when Seek spawns
ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function()
    task.wait(0.05)
    local realSeek = workspace:FindFirstChild("SeekMoving") or workspace:FindFirstChild("SeekMovingNewClone")
    if realSeek and realSeek:FindFirstChild("Ambience") then
        realSeek.Ambience.SoundId = customSeekMusic
        realSeek.Ambience.Volume = 2.2
    end
end)

-- 2. Attach Custom Corrupted Seek Rig ("seek2")
ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function()
    task.wait(3.5)
    local realSeek = workspace:FindFirstChild("SeekMoving") or workspace:FindFirstChild("SeekMovingNewClone")
    if not realSeek or workspace:FindFirstChild("seek2") then
        return
    end

    local realSeekRig = realSeek:FindFirstChild("SeekRig")
    local seekNew = game:GetObjects("rbxassetid://11664451634")[1]
    seekNew.Name = "seek2"

    for _, v in pairs(seekNew.Figure:GetChildren()) do
        if v:IsA("Sound") then
            v:Stop()
        end
    end

    if realSeekRig:FindFirstChild("Head") then
        if realSeekRig.Head:FindFirstChild("Eye") then realSeekRig.Head.Eye:Destroy() end
        if realSeekRig.Head:FindFirstChild("Black") then realSeekRig.Head.Black:Destroy() end
    end

    seekNew.Parent = workspace
    local seekRig = seekNew:FindFirstChild("SeekRig")
    seekRig:FindFirstChild("Root").Anchored = true

    -- Sync CFrame & hide original Seek parts every frame
    task.spawn(function()
        while RunService.Heartbeat:Wait() and realSeek and realSeek.Parent do
            if realSeekRig:FindFirstChild("Root") then
                seekRig.Root.CFrame = realSeekRig.Root.CFrame
            end
            realSeek.Figure.Footsteps:Stop()
            realSeek.Figure.FootstepsFar:Stop()

            for _, v in pairs(realSeekRig:GetChildren()) do
                if v:IsA("BasePart") then
                    v.Transparency = 1
                end
            end
        end
        seekNew:Destroy()
    end)

    -- Play Raise -> Run animations once when Ambience starts
    local sound = realSeek:FindFirstChild("Ambience")
    if sound and sound:IsA("Sound") then
        sound.Played:Once(function()
            local animController = seekRig:FindFirstChildOfClass("AnimationController")
            if animController then
                local raiseAnim = seekRig:FindFirstChild("AnimRaise")
                if raiseAnim and raiseAnim:IsA("Animation") then
                    animController:LoadAnimation(raiseAnim):Play()
                end

                task.wait(8.20)

                local runAnim = seekRig:FindFirstChild("AnimRun")
                if runAnim and runAnim:IsA("Animation") then
                    animController:LoadAnimation(runAnim):Play()
                end
            end
        end)
    end
end)
