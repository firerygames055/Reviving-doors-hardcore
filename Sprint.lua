local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local MainGame = require(PlayerGui.MainUI.Initiator.Main_Game)

-- 1. Build Stamina Bar UI (Smaller & anchored cleanly to the bottom-right corner)
local staminaGui = Instance.new("ScreenGui")
staminaGui.Name = "StaminaGui"
staminaGui.Enabled = true
staminaGui.IgnoreGuiInset = true
staminaGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
staminaGui.Parent = PlayerGui

local sprintHolder = Instance.new("Frame")
sprintHolder.Name = "Sprint"
sprintHolder.AnchorPoint = Vector2.new(1, 1)
sprintHolder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sprintHolder.BackgroundTransparency = 1
sprintHolder.Position = UDim2.new(1, -15, 1, -1)
sprintHolder.Size = UDim2.new(0, 180, 0, 18)
sprintHolder.ZIndex = 1005
sprintHolder.Parent = staminaGui

local barBg = Instance.new("Frame")
barBg.Name = "Bar"
barBg.AnchorPoint = Vector2.new(0.5, 0.5)
barBg.BackgroundColor3 = Color3.fromRGB(56, 46, 39)
barBg.BackgroundTransparency = 0.7
barBg.Position = UDim2.new(0.5, 0, 0.5, 0)
barBg.Size = UDim2.new(1, 0, 1, 0)
barBg.ZIndex = 0
barBg.Parent = sprintHolder

local barCorner = Instance.new("UICorner", barBg)
barCorner.CornerRadius = UDim.new(0.3, 0)

local barPadding = Instance.new("UIPadding", barBg)
barPadding.PaddingBottom = UDim.new(0, 3)
barPadding.PaddingLeft = UDim.new(0, 3)
barPadding.PaddingRight = UDim.new(0, 3)
barPadding.PaddingTop = UDim.new(0, 3)

local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.AnchorPoint = Vector2.new(0, 0.5)
barFill.BackgroundColor3 = Color3.fromRGB(213, 185, 158)
barFill.Position = UDim2.new(0, 0, 0.5, 0)
barFill.Size = UDim2.new(1, 0, 1, 0)
barFill.ZIndex = 2
barFill.Parent = barBg

local fillCorner = Instance.new("UICorner", barFill)
fillCorner.CornerRadius = UDim.new(0.3, 0)

-- 2. Exhaustion Vignette Overlay
local vignetteGui = Instance.new("ScreenGui")
vignetteGui.Name = "erm"
vignetteGui.IgnoreGuiInset = true
vignetteGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
vignetteGui.Parent = PlayerGui

local vignetteImage = Instance.new("ImageLabel")
vignetteImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
vignetteImage.BackgroundTransparency = 1
vignetteImage.Size = UDim2.new(1, 0, 1, 0)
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

-- 5. Mobile Touch Button (Auto-aligned cleanly to the left of the Crouch button)
if UserInputService.TouchEnabled then
    local touchBtn = Instance.new("ImageButton")
    touchBtn.Name = "SprintButton"
    touchBtn.AnchorPoint = Vector2.new(1, 1)
    touchBtn.BackgroundColor3 = Color3.fromRGB(25, 20, 18)
    touchBtn.BackgroundTransparency = 0.45
    touchBtn.Position = UDim2.new(1, -245, 1, -45)
    touchBtn.Size = UDim2.new(0, 75, 0, 75)
    touchBtn.ZIndex = 1010
    touchBtn.ScaleType = Enum.ScaleType.Fit
    touchBtn.Parent = staminaGui

    -- Auto-align next to DOORS' actual mobile Crouch button if found
    task.spawn(function()
        local mainUI = PlayerGui:FindFirstChild("MainUI")
        local crouchBtn = mainUI and mainUI:FindFirstChild("Crouch", true)
        if crouchBtn and crouchBtn:IsA("GuiObject") then
            local absPos = crouchBtn.AbsolutePosition
            local absSize = crouchBtn.AbsoluteSize
            if absSize.X > 0 then
                local btnSize = math.floor(absSize.X * 0.72)
                touchBtn.AnchorPoint = Vector2.new(1, 0.5)
                touchBtn.Size = UDim2.new(0, btnSize, 0, btnSize)
                touchBtn.Position = UDim2.new(0, absPos.X - 18, 0, absPos.Y + (absSize.Y / 2))
            end
        end
    end)

    -- Extract the actual Texture Image ID from your Decal ID
    local ok, objs = pcall(function()
        return game:GetObjects("rbxassetid://83639703718560")
    end)
    if ok and objs and objs[1] and objs[1]:IsA("Decal") then
        touchBtn.Image = objs[1].Texture
        objs[1]:Destroy()
    else
        touchBtn.Image = "rbxthumb://type=Asset&id=83639703718560&w=420&h=420"
    end

    local btnPadding = Instance.new("UIPadding", touchBtn)
    btnPadding.PaddingTop = UDim.new(0.14, 0)
    btnPadding.PaddingBottom = UDim.new(0.14, 0)
    btnPadding.PaddingLeft = UDim.new(0.14, 0)
    btnPadding.PaddingRight = UDim.new(0.14, 0)

    local btnCorner = Instance.new("UICorner", touchBtn)
    btnCorner.CornerRadius = UDim.new(1, 0)

    local btnStroke = Instance.new("UIStroke", touchBtn)
    btnStroke.Color = Color3.fromRGB(213, 185, 158)
    btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    btnStroke.Thickness = 2

    touchBtn.MouseButton1Click:Connect(function()
        SetSprinting(not isSprinting)
    end)
end
