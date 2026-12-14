-- ============================================================
-- SPRINT DISPATCHER — PC script vs Mobile script (verbatim)
-- ============================================================
local UserInputService = game:GetService("UserInputService")

-- Mobile only when touch is present AND no keyboard.
-- Hybrid devices (touch + keyboard) go to PC so Q still works.
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

if IS_MOBILE then
    -- ========================================================
    -- MOBILE SPRINT (verbatim)
    -- ========================================================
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
    local drainRate = 5
    local isSprinting = false
    local isExhausted = false

    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    hum:SetAttribute("SpeedBoost", 0)
    hum.WalkSpeed = 12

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

            task.spawn(function()
                while not isSprinting and not isExhausted and stamina < maxStamina do
                    stamina = math.min(stamina + 1, maxStamina)
                    UpdateBar()
                    task.wait(drainRate / 50)
                end
            end)
        end
    end

    -- 4. PC Input (Hold Q to Sprint) — kept verbatim; harmless on mobile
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

    -- 5. Mobile Touch Button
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

else
    -- ========================================================
    -- PC SPRINT (verbatim)
    -- ========================================================
    local Players            = game:GetService("Players")
    local UserInputService   = game:GetService("UserInputService")
    local TweenService       = game:GetService("TweenService")
    local ReplicatedStorage  = game:GetService("ReplicatedStorage")

    local LocalPlayer = Players.LocalPlayer
    local playerGui   = LocalPlayer:WaitForChild("PlayerGui")

    local SPRINT_KEY        = Enum.KeyCode.Q
    local STAMINA_MAX       = 100
    local DRAIN_RATE        = 7 / 100
    local REGEN_RATE        = 7 / 50
    local EXHAUST_REGEN     = 7 / 50
    local SPRINT_SPEED      = 20
    local WALK_SPEED        = 12
    local CROUCH_SPEED      = 8
    local CHASE_SPEED       = 22
    local CHASE_CROUCH      = 15

    local isSprinting = false
    local exhausted   = false
    local stamina     = STAMINA_MAX

    local staminaGui = Instance.new("ScreenGui")
    staminaGui.Name            = "StaminaGui"
    staminaGui.ResetOnSpawn    = false
    staminaGui.Enabled         = true
    staminaGui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
    staminaGui.Parent          = playerGui

    local sprint = Instance.new("Frame")
    sprint.Name                  = "Sprint"
    sprint.Parent                = staminaGui
    sprint.AnchorPoint           = Vector2.new(0, 1)
    sprint.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
    sprint.BackgroundTransparency = 1
    sprint.Position              = UDim2.new(0.931555569, 0, 0.987179458, 0)
    sprint.Size                  = UDim2.new(0.0556001104, 0, 0.0756410286, 0)
    sprint.SizeConstraint        = Enum.SizeConstraint.RelativeYY
    sprint.ZIndex                = 1005

    local imageLabel = Instance.new("ImageLabel")
    imageLabel.Parent                = sprint
    imageLabel.BackgroundColor3      = Color3.fromRGB(255, 222, 189)
    imageLabel.Size                  = UDim2.new(1, 0, 1, 0)
    imageLabel.SizeConstraint        = Enum.SizeConstraint.RelativeYY
    imageLabel.Visible               = false
    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(1, 0)
    uiCorner.Parent = imageLabel

    local uiPadding = Instance.new("UIPadding")
    uiPadding.Parent        = sprint
    uiPadding.PaddingBottom = UDim.new(0.300000012, -5)
    uiPadding.PaddingLeft   = UDim.new(0.0199999996, 0)
    uiPadding.PaddingRight  = UDim.new(0.0500000007, -15)
    uiPadding.PaddingTop    = UDim.new(0.300000012, -5)

    local bar = Instance.new("Frame")
    bar.Name                  = "Bar"
    bar.Parent                = sprint
    bar.AnchorPoint           = Vector2.new(0, 0.5)
    bar.BackgroundColor3      = Color3.fromRGB(56, 46, 39)
    bar.BackgroundTransparency = 0.7
    bar.Position              = UDim2.new(-2.72600269, 0, 0.499999672, 0)
    bar.Size                  = UDim2.new(3.60599804, 0, 0.600000083, 0)
    bar.ZIndex                = 0

    local uiCorner2 = Instance.new("UICorner")
    uiCorner2.CornerRadius = UDim.new(0.25, 0)
    uiCorner2.Parent = bar

    local uiPadding2 = Instance.new("UIPadding")
    uiPadding2.Parent        = bar
    uiPadding2.PaddingBottom = UDim.new(0, 4)
    uiPadding2.PaddingLeft   = UDim.new(0, 4)
    uiPadding2.PaddingRight  = UDim.new(0, 4)
    uiPadding2.PaddingTop    = UDim.new(0, 4)

    local fill = Instance.new("Frame")
    fill.Name             = "Fill"
    fill.Parent           = bar
    fill.AnchorPoint      = Vector2.new(0, 0.5)
    fill.BackgroundColor3 = Color3.fromRGB(213, 185, 158)
    fill.Position         = UDim2.new(0, 0, 0.5, 0)
    fill.Size             = UDim2.new(1, 0, 1, 0)
    fill.ZIndex           = 2

    local uiCorner3 = Instance.new("UICorner")
    uiCorner3.CornerRadius = UDim.new(0.25, 0)
    uiCorner3.Parent = fill

    local erm = Instance.new("ScreenGui")
    erm.IgnoreGuiInset = true
    erm.Name           = "erm"
    erm.Parent         = playerGui
    erm.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local vignette = Instance.new("ImageLabel")
    vignette.Parent                = erm
    vignette.BackgroundColor3      = Color3.fromRGB(255, 255, 255)
    vignette.BackgroundTransparency = 1
    vignette.Size                  = UDim2.new(1, 0, 0.998717964, 0)
    vignette.Image                 = "rbxassetid://190596490"
    vignette.ImageColor3           = Color3.fromRGB(0, 0, 0)
    vignette.ImageTransparency     = 1

    local function playVignette()
        vignette.ImageTransparency = 1
        TweenService:Create(vignette, TweenInfo.new(12), { ImageTransparency = 0 }):Play()
    end

    local function fadeVignette()
        TweenService:Create(vignette, TweenInfo.new(1), { ImageTransparency = 1 }):Play()
    end

    local character, humanoid

    local function bindCharacter(char)
        character = char
        humanoid  = char:WaitForChild("Humanoid")
        humanoid.WalkSpeed = WALK_SPEED
        humanoid:SetAttribute("SpeedBoost", 0)
    end

    if LocalPlayer.Character then
        bindCharacter(LocalPlayer.Character)
    end
    LocalPlayer.CharacterAdded:Connect(bindCharacter)

    local MainGame = {}
    local ok, mod = pcall(function()
        return require(LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game)
    end)
    if ok and type(mod) == "table" then
        MainGame = mod
    end

    if hookmetamethod and newcclosure then
        local oldNewIndex
        oldNewIndex = hookmetamethod(game, "__newindex", newcclosure(function(self, key, value)
            if key == "WalkSpeed" then
                if MainGame.chase then
                    value = MainGame.crouching and CHASE_CROUCH or CHASE_SPEED
                elseif MainGame.crouching then
                    value = CROUCH_SPEED
                else
                    value = isSprinting and SPRINT_SPEED or WALK_SPEED
                end
            end
            return oldNewIndex(self, key, value)
        end))
    end

    local function updateBar()
        fill.Size = UDim2.new(stamina / STAMINA_MAX, 0, 1, 0)
    end

    local function setSprinting(state)
        isSprinting = state
        if humanoid then
            humanoid:SetAttribute("SpeedBoost", state and 4 or 0)
            if not state then
                humanoid.WalkSpeed = WALK_SPEED
            end
        end
    end

    local function exhaust()
        exhausted = true
        setSprinting(false)
        fadeVignette()

        if firesignal and ReplicatedStorage:FindFirstChild("RemotesFolder") then
            pcall(function()
                firesignal(ReplicatedStorage.RemotesFolder.Caption.OnClientEvent, "You're exhausted.")
            end)
        end

        local snd = Instance.new("Sound", workspace)
        snd.SoundId      = "rbxassetid://8258601891"
        snd.Volume       = 0.8
        snd.PlayOnRemove = true
        snd:Destroy()

        TweenService:Create(vignette, TweenInfo.new(0.3), { ImageTransparency = 0 }):Play()
        task.wait(0.3)
        TweenService:Create(vignette, TweenInfo.new(10), { ImageTransparency = 1 }):Play()

        for m = 1, STAMINA_MAX do
            stamina = m
            updateBar()
            task.wait(EXHAUST_REGEN)
        end

        exhausted = false
    end

    local function startSprintLoop()
        if exhausted then return end
        setSprinting(true)
        playVignette()

        while UserInputService:IsKeyDown(SPRINT_KEY) and stamina > 0 and isSprinting do
            stamina = math.max(stamina - 1, 0)
            updateBar()
            task.wait(DRAIN_RATE)
        end

        setSprinting(false)
        fadeVignette()

        if stamina <= 0 then
            exhaust()
        else
            task.spawn(function()
                while not UserInputService:IsKeyDown(SPRINT_KEY) and stamina < STAMINA_MAX do
                    stamina = math.min(stamina + 1, STAMINA_MAX)
                    updateBar()
                    task.wait(REGEN_RATE)
                end
            end)
        end
    end

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == SPRINT_KEY and not exhausted and not isSprinting then
            if MainGame.crouching then return end
            task.spawn(startSprintLoop)
        end
    end)

    local vitaminsBusy = false

    local function onCharacterChildAdded(child)
        if child.Name ~= "Vitamins" then return end
        local conn
        conn = child.Activated:Connect(function()
            if vitaminsBusy then return end
            vitaminsBusy = true
            if humanoid then
                humanoid.Health = humanoid.Health + 30
            end
            stamina = STAMINA_MAX
            updateBar()
            task.delay(10, function() vitaminsBusy = false end)
        end)
        child.Unequipped:Connect(function()
            if conn then conn:Disconnect() end
        end)
    end

    if character then
        character.ChildAdded:Connect(onCharacterChildAdded)
    end
    LocalPlayer.CharacterAdded:Connect(function(char)
        char.ChildAdded:Connect(onCharacterChildAdded)
    end)

    stamina = STAMINA_MAX
    updateBar()
    if humanoid then
        humanoid:SetAttribute("SpeedBoost", 0)
        humanoid.WalkSpeed = WALK_SPEED
    end

    print("[SprintBar] loaded — hold Q to sprint")
end
