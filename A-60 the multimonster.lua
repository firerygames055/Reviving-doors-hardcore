--- Assigners
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Helpers
local function makeSound(url, name)
    if not isfile(name .. ".mp3") then
        writefile(name .. ".mp3", game:HttpGet(url))
    end
    local sound = Instance.new("Sound")
    sound.SoundId = (getcustomasset or getsynasset)(name .. ".mp3")
    return sound
end

local function deathMessage(hints, cause)
    task.spawn(function()
        for _ = 1, 50 do
            task.wait()
            ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = cause
            firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, hints, "Blue")
        end
    end)
end

local function createBadge(title, description, reason, badgeId)
    getgenv().Title = title
    getgenv().Description = description
    getgenv().Reason = reason
    getgenv().BadgeId = badgeId
    getgenv().Category = 10
end

-- Randomized A-60 jumpscare
local function playA60Jumpscare()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "A60JumpscareGui"
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 999999
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local scareFace = Instance.new("ImageLabel")
    scareFace.Name = "JumpscareEnd"
    scareFace.BackgroundTransparency = 1
    scareFace.Position = UDim2.new(0.468, 0, 0.455, 0)
    scareFace.Size = UDim2.new(0.064, 0, 0.088, 0)
    scareFace.Image = "rbxassetid://0"
    scareFace.ImageColor3 = Color3.fromRGB(255, 0, 4)
    scareFace.Parent = screenGui

    local fullFrame = Instance.new("ImageLabel")
    fullFrame.Name = "Full"
    fullFrame.BackgroundTransparency = 1
    fullFrame.Position = UDim2.new(-0.061, 0, -0.224, 0)
    fullFrame.Size = UDim2.new(1.122, 0, 1.447, 0)
    fullFrame.Image = "http://www.roblox.com/asset/?id=11151804223"
    fullFrame.ImageTransparency = 1
    fullFrame.Parent = screenGui

    local camShaker = require(ReplicatedStorage.CameraShaker).new(
        Enum.RenderPriority.Camera.Value,
        function(cf)
            Camera.CFrame = Camera.CFrame * cf
        end
    )
    camShaker:Start()

    local a60Model = workspace:FindFirstChild("A-60")
    local rushNew = a60Model and a60Model:FindFirstChild("RushNew")

    local a60Scare = nil
    if rushNew then
        a60Scare = rushNew:Clone()
        a60Scare.Name = "A-60_SCARE"
        a60Scare.Parent = Camera

        for _, d in pairs(a60Scare:GetDescendants()) do
            if d:IsA("Sound") then d:Destroy() end
        end

        task.spawn(function()
            while a60Scare.Parent do
                local ids = a60Scare:FindFirstChild("IMAGEIDS")
                if ids then
                    local children = ids:GetChildren()
                    if #children > 0 then
                        local pick = children[math.random(1, #children)]
                        local main = a60Scare:FindFirstChild("Main")
                        local face = main and main:FindFirstChild("Face")
                        if face and pick:IsA("ImageLabel") then
                            face.Texture = pick.Image
                        end
                    end
                end
                task.wait(Random.new():NextNumber(0, 0.02))
            end
        end)

        local closeOffset = Vector3.new(0, -1.2, -5)
        task.spawn(function()
            local keepClose = true
            while keepClose and a60Scare.Parent do
                RunService.RenderStepped:Wait()
                a60Scare.CFrame = a60Scare.CFrame:Lerp(
                    Camera.CFrame * CFrame.new(closeOffset), 0.8
                )
            end
            TweenService:Create(a60Scare, TweenInfo.new(1), {
                CFrame = Camera.CFrame * CFrame.new(Vector3.new(0, -1.2, 45)),
            }):Play()
        end)
    end

    local scream = makeSound(
        "https://github.com/Kotyara19k-Doorsspawner/Random-files/blob/main/A60JumpscareOld.mp3?raw=true",
        "asixtyScareOmg"
    )
    scream.Parent = workspace
    scream.Volume = 6
    scream:Play()

    camShaker:ShakeOnce(25, 25, 0, 4, 90, 60)

    local cc = Instance.new("ColorCorrectionEffect", Lighting)
    TweenService:Create(cc, TweenInfo.new(0.5), {
        Brightness = 0.2,
        Contrast = 0.2,
        Saturation = -0.2,
        TintColor = Color3.fromRGB(255, 0, 4),
    }):Play()

    task.wait(0.5)

    if a60Scare then
        local main = a60Scare:FindFirstChild("Main")
        local face = main and main:FindFirstChild("Face")
        if face then
            scareFace.Image = face.Texture
        end
    end

    TweenService:Create(scareFace, TweenInfo.new(0.5), {
        Size = fullFrame.Size,
        Position = fullFrame.Position,
        Rotation = math.random(-20, 20),
    }):Play()

    TweenService:Create(cc, TweenInfo.new(10), {
        Brightness = 0,
        Contrast = 0,
        Saturation = 0,
        TintColor = Color3.fromRGB(255, 255, 255),
    }):Play()

    replicatesignal(LocalPlayer.Kill)
    deathMessage({
        "You died to an enitity designated as A-60",
        "It can appear at any moment, a loud scream will anounce its presence",
        "When you hear it spawn you must stay out of its reach as soon as possible",
        "It knows exactly where you are so hiding in different places will not work..",
    }, "A-60")

    task.wait(0.5)
    TweenService:Create(scareFace, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()
    if a60Scare then Debris:AddItem(a60Scare, 1) end
    Debris:AddItem(screenGui, 2)
end

-- Entity creation + callbacks
local function createA60()
    local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

    local entity = Spawner:Create({
        Entity = {
            Name = "A-60",
            Asset = "rbxassetid://12797548771",
            HeightOffset = 0.5
        },
        Movement = {
            Speed = 250,
            Delay = 3,
            Reversed = true
        },
        Damage = {
            Enabled = false,
            Range = 100,
            Amount = 125,
            IgnoreHiding = false,
            DeathDelay = 0
        },
        Rebounding = {
            Enabled = true,
            Type = "Ambush",
            Min = 3,
            Max = 5,
            Delay = 1
        },
        Lights = {
            Flicker = { Enabled = false, Duration = 4 },
            Shatter = false,
            Repair = false
        },
        Earthquake = { Enabled = false },
        CameraShake = {
            Enabled = true,
            Range = 50,
            Values = {30, 30, 0.1, 1}
        },
        Crucifixion = {
            Type = "Curious",
            Enabled = true,
            Range = 40,
            Resist = false,
            Break = true
        },
        Death = {
            Type = "Guiding",
            Hints = {
                "You died to an entity designated as A-60",
                "It can appear at any moment, a loud scream will announce its presence",
                "When you hear it spawn you must stay out of its reach as soon as possible",
                "It knows exactly where you are so hiding in different places will not work.."
            },
            Cause = "A-60"
        },
        Jumpscare = {
            Enabled = false,
            Image1 = "rbxassetid://11394048190",
            Image2 = "rbxassetid://11395251069",
            Shake = true,
            Sound1 = {10483790459, {Volume = 0.5}},
            Sound2 = {10483837590, {Volume = 0.5}},
            Flashing = { true, Color3.fromRGB(255, 0, 0) },
            Tease = { true, Min = 1, Max = 3 }
        }
    })

    print("[A60] Entity created:", entity ~= nil)

    local alive = true  

    entity.Debug.OnSpawned = function()
        local rushNew = workspace:FindFirstChild("A-60"):FindFirstChild("RushNew")
        print("[A60] spawned, RushNew:", rushNew.Name)

        local killed = false
        local function checkHit(character, range)
            if killed then return end

            local origin = rushNew.Position
            local dir = (character.HumanoidRootPart.Position - origin).unit
            local hit = workspace:FindPartOnRay(Ray.new(origin, dir * range), rushNew)

            if hit and hit:IsDescendantOf(character) then
                killed = true

                if workspace:FindFirstChild("SeekMovingNewClone") then
                    return
                end

                for _, d in pairs(rushNew:GetDescendants()) do
                    if d:IsA("Sound") then d:Destroy() end
                end

                task.spawn(playA60Jumpscare)
                return true
            end
            return false
        end

        task.spawn(function()
            while alive do
                task.wait(0.5)
                local char = LocalPlayer.Character
                if char and not char:GetAttribute("Hiding") then
                    checkHit(char, 50)
                end
            end
        end)

        task.spawn(function()
            rushNew.Static:Play()
            rushNew.Static.Pitch = 1.6

            while alive and RunService.Heartbeat:Wait() do
                local ids = rushNew.IMAGEIDS:GetChildren()
                local pick = ids[math.random(1, #ids)]
                rushNew.Main.Face.Texture = pick.Image
                task.wait(Random.new():NextNumber(0, 0.07))
            end
        end)
    end

    entity.Debug.OnDespawned = function()
        alive = false
        local despawnSound = Instance.new("Sound")
        despawnSound.SoundId = "rbxassetid://7757472223"
        despawnSound.Pitch = 0.1
        despawnSound.Volume = 10
        despawnSound.Parent = workspace
        despawnSound:Play()
        Debris:AddItem(despawnSound, 25)

        task.spawn(function()
            while despawnSound.Playing do
                task.wait(0.5)
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
                if hum and hum.Health == 0 then
                    despawnSound:Destroy()
                end
            end
        end)

        local despawnTint = Instance.new("ColorCorrectionEffect", Lighting)
        despawnTint.Name = "Despawn"
        despawnTint.TintColor = Color3.fromRGB(255, 0, 4)
        despawnTint.Saturation = -0.7
        despawnTint.Contrast = 0.2
        TweenService:Create(despawnTint, TweenInfo.new(15), {
            TintColor = Color3.fromRGB(255, 255, 255),
            Saturation = 0,
            Contrast = 0,
        }):Play()
        Debris:AddItem(despawnTint, 40)
        TweenService:Create(despawnSound, TweenInfo.new(23), { Volume = 0 }):Play()

        local camShaker = require(ReplicatedStorage.CameraShaker).new(
            Enum.RenderPriority.Camera.Value,
            function(cf)
                Camera.CFrame = Camera.CFrame * cf
            end
        )
        camShaker:Start()
        camShaker:ShakeOnce(5, 45, 0.1, 20, 2, 20)

        if getgenv().death ~= true then
            createBadge(
                "A nostalgic fight...",
                "Might Come back...",
                "Encounter and survive the rare Entity called A-60",
                110592293391287
            )
        end
    end

    entity.Debug.OnStartMoving = function()
        print("Entity has started moving")
    end

    Spawner:Run(entity)
end

-- Run A-60
createA60()
end
end)
