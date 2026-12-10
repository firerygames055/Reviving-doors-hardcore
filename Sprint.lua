local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local MainGame = require(PlayerGui.MainUI.Initiator.Main_Game)

-- 1. Build Stamina Bar UI (Exact Hardcore coordinates & colors)
local staminaGui = Instance.new("ScreenGui")
staminaGui.Name = "StaminaGui"
staminaGui.Enabled = true
staminaGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
staminaGui.Parent = PlayerGui

local sprintHolder = Instance.new("Frame")
sprintHolder.Name = "Sprint"
sprintHolder.AnchorPoint = Vector2.new(0, 1)
sprintHolder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sprintHolder.BackgroundTransparency = 1
sprintHolder.Position = UDim2.new(0.931555569, 0, 0.987179458, 0)
sprintHolder.Size = UDim2.new(0.0556001104, 0, 0.0756410286, 0)
sprintHolder.SizeConstraint = Enum.SizeConstraint.RelativeYY
sprintHolder.ZIndex = 1005
sprintHolder.Parent = staminaGui

local barBg = Instance.new("Frame")
barBg.Name = "Bar"
barBg.AnchorPoint = Vector2.new(0, 0.5)
barBg.BackgroundColor3 = Color3.fromRGB(56, 46, 39)
barBg.BackgroundTransparency = 0.7
barBg.Position = UDim2.new(-7.72600269, 0, 0.499999672, 0)
barBg.Size = UDim2.new(6.60599804, 0, 0.600000083, 0)
barBg.ZIndex = 0
barBg.Parent = sprintHolder

local barCorner = Instance.new("UICorner", barBg)
barCorner.CornerRadius = UDim.new(0.25, 0)

local barPadding = Instance.new("UIPadding", barBg)
barPadding.PaddingBottom = UDim.new(0, 4)
barPadding.PaddingLeft = UDim.new(0, 4)
barPadding.PaddingRight = UDim.new(0, 4)
barPadding.PaddingTop = UDim.new(0, 4)

local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.AnchorPoint = Vector2.new(0, 0.5)
barFill.BackgroundColor3 = Color3.fromRGB(213, 185, 158)
barFill.Position = UDim2.new(0, 0, 0.5, 0)
barFill.Size = UDim2.new(1, 0, 1, 0)
barFill.ZIndex = 2
barFill.Parent = barBg

local fillCorner = Instance.new("UICorner", barFill)
fillCorner.CornerRadius = UDim.new(0.25, 0)

-- 2. Exhaustion Vignette Overlay
local vignetteGui = Instance.new("ScreenGui")
vignetteGui.Name = "erm"
vignetteGui.IgnoreGuiInset = true
vignetteGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
vignetteGui.Parent = PlayerGui

local vignetteImage = Instance.new("ImageLabel")
vignetteImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
vignetteImage.BackgroundTransparency = 1
vignetteImage.Size = UDim2.new(1, 0, 0.998717964, 0)
vignetteImage.Image = "rbxassetid://190596490"
vignetteImage.ImageColor3 = Color3.fromRGB(0, 0, 0)
vignetteImage.ImageTransparency = 1
vignetteImage.Parent = vignetteGui

-- 3. Sprint State & Settings
local maxStamina = 100
local stamina = maxStamina
local drainRate = 5 -- Lower = faster drain (original: task.wait(drainRate / 100))
local isSprinting = false
local isExhausted = false

local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
hum:SetAttribute("SpeedBoost", 0)
hum.WalkSpeed = 12 -- Hardcore lowers base WalkSpeed from 15 to 12

-- Optional: Attach your breathing/heartbeat sprint loop sound here
local sprintSound = Instance.new("Sound", workspace)
sprintSound.Looped = true
sprintSound.Volume = 0.6

local function UpdateBar()
    barFill.Size = UDim2.new(math.clamp(stamina / maxStamina, 0, 1), 0, 1, 0)
end

local function TriggerExhaustion()
    isSprinting = false
    isExhausted = true
    sprintSound:Pause()
    hum:SetAttribute("SpeedBoost", 0)
    hum.WalkSpeed = 12

    MainGame.caption("You're exhausted.", true, 4)

    local gasp = Instance.new("Sound", workspace)
    gasp.SoundId = "rbxassetid://8258601891"
    gasp.Volume = 0.8
    gasp.PlayOnRemove = true
    gasp:Destroy()

    -- Flash black vignette & force full stamina recovery before sprinting again
    TweenService:Create(vignetteImage, TweenInfo.new(0.25), { ImageTransparency = 0 }):Play()
    task.wait(0.3)
    TweenService:Create(vignetteImage, TweenInfo.new(0.4), { ImageTransparency = 1 }):Play()

    while stamina < maxStamina do
        stamina = math.min(stamina + 1, maxStamina)
        hum.WalkSpeed = 12
        UpdateBar()
        task.wait(drainRate / 80)
    end

    isExhausted = false
end

local function SetSprinting(active)
    if active then
        if isExhausted or isSprinting then return end
        if MainGame.crouching or char:GetAttribute("Hiding") then return end

        isSprinting = true
        hum:SetAttribute("SpeedBoost", 4)
        if sprintSound.SoundId ~= "" then sprintSound:Play() end

        task.spawn(function()
            while isSprinting and stamina > 0 do
                if MainGame.crouching or char:GetAttribute("Hiding") then
                    SetSprinting(false)
                    break
                end

                stamina = math.max(stamina - 1, 0)
                hum.WalkSpeed = 21
                UpdateBar()
                task.wait(drainRate / 100)
            end

            if stamina <= 0 and isSprinting then
                TriggerExhaustion()
            end
        end)
    else
        if not isSprinting then return end
        isSprinting = false
        sprintSound:Pause()
        hum:SetAttribute("SpeedBoost", 0)
        hum.WalkSpeed = 12
        TweenService:Create(vignetteImage, TweenInfo.new(0.3), { ImageTransparency = 1 }):Play()

        -- Passive stamina regeneration
        task.spawn(function()
            while not isSprinting and not isExhausted and stamina < maxStamina do
                stamina = math.min(stamina + 1, maxStamina)
                UpdateBar()
                task.wait(drainRate / 50)
            end
        end)
    end
end

-- 4. PC Input (Hold Q to Sprint)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Q then
        SetSprinting(true)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Q then
        SetSprinting(false)
    end
end)

-- 5. Mobile Touch Button (Toggle Sprint)
if UserInputService.TouchEnabled then
    local touchBtn = Instance.new("TextButton", staminaGui)
    touchBtn.Name = "SprintButton"
    touchBtn.BackgroundTransparency = 0.5
    touchBtn.BackgroundColor3 = Color3.new(0, 0, 0)
    touchBtn.Position = UDim2.new(1, -200, 1, -250)
    touchBtn.Size = UDim2.new(0, 65, 0, 65)
    touchBtn.Text = "Sprint"
    touchBtn.TextColor3 = Color3.new(1, 1, 1)
    touchBtn.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Light)
    touchBtn.TextScaled = true

    local btnCorner = Instance.new("UICorner", touchBtn)
    btnCorner.CornerRadius = UDim.new(0, 50)

    local btnStroke = Instance.new("UIStroke", touchBtn)
    btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    btnStroke.Thickness = 2

    touchBtn.MouseButton1Click:Connect(function()
        SetSprinting(not isSprinting)
    end)
end
