-- PERC.HUB — Tha Bronx 3 Edition [v5.0 ULTRA - COMPLETE OVERHAUL]
-- Made by Percolization
-- Discord: discord.gg/QuR5tHunt
-- Instagram: @percolization

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local LocalPlayer      = Players.LocalPlayer
if not LocalPlayer then return end

local function tween(inst, props, t, style, dir)
    return TweenService:Create(inst, TweenInfo.new(t or 0.3, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
end
local function clamp(v, a, b) if v < a then return a end if v > b then return b end return v end

-- ── Teleport system ───────────────────────────────────────────────
local _tpRoot = nil
task.spawn(function()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    _tpRoot = char:WaitForChild("HumanoidRootPart")
    RunService.PreSimulation:Connect(function()
        if _tpRoot and _tpRoot.Parent then _tpRoot.Anchored = false end
    end)
    RunService.PostSimulation:Connect(function()
        if _tpRoot and _tpRoot.Parent then _tpRoot.Anchored = true end
    end)
    LocalPlayer.CharacterAdded:Connect(function(c)
        _tpRoot = c:WaitForChild("HumanoidRootPart")
    end)
end)

local function noClipTp(destPos)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    pcall(function() root.CFrame = CFrame.new(typeof(destPos) == "CFrame" and destPos.Position or destPos) end)
end

-- Proximity prompt helper
local function fireproximityprompt(prompt, amount, skip)
    if not prompt then return end
    amount = amount or 1
    skip = skip or false
    
    if not skip then
        local oldHold = prompt.HoldDuration
        local oldLineOfSight = prompt.RequiresLineOfSight
        prompt.HoldDuration = 0
        prompt.RequiresLineOfSight = false
        
        for i = 1, amount do
            prompt:InputHoldBegin()
            task.wait()
            prompt:InputHoldEnd()
            task.wait()
        end
        
        task.wait(0.1)
        prompt.HoldDuration = oldHold
        prompt.RequiresLineOfSight = oldLineOfSight
    else
        for i = 1, amount do
            prompt:InputHoldBegin()
            task.wait()
            prompt:InputHoldEnd()
            task.wait()
        end
    end
end

local Features = {
    Aimbot=false, SilentAim=false, TriggerBot=false, InfiniteAmmo=false,
    NoRecoil=false, RapidFire=false, Wallbang=false, ESPEnabled=false,
    BoxESP=false, NameESP=false, HealthESP=false, Tracers=false,
    Chams=false, FullBright=false, XRay=false, SpeedHack=false,
    InfiniteJump=false, FlyEnabled=false, NoClip=false, GodMode=false,
    AntiAFK=false, SpinBot=false, Rainbow=false, AutoClicker=false,
    AntiCheatBypass=false, RainbowTools=false, RGBTheme=false,
    WalkSpeedValue=16, HitboxSize=1, CrosshairEnabled=true,
    AimbotMaxDistance=500, AutoSlide=false,
}

-- ── Enhanced Theme ─────────────────────────────────────────────────────────
local THEME = {
    accent       = Color3.fromRGB(140, 100, 255),
    accentBright = Color3.fromRGB(185, 150, 255),
    accentDim    = Color3.fromRGB(100, 70, 200),
    bg           = Color3.fromRGB(10, 8, 18),
    bgNav        = Color3.fromRGB(8, 6, 14),
    bgCard       = Color3.fromRGB(14, 10, 24),
    bgCardDark   = Color3.fromRGB(10, 7, 18),
    textPrimary  = Color3.fromRGB(235, 225, 255),
    textSecond   = Color3.fromRGB(155, 145, 185),
    textAccent   = Color3.fromRGB(185, 155, 255),
    navBtn       = Color3.fromRGB(12, 9, 22),
    navBtnActive = Color3.fromRGB(80, 44, 160),
    navStroke    = Color3.fromRGB(50, 34, 100),
    toggleOn     = Color3.fromRGB(140, 100, 255),
    toggleOff    = Color3.fromRGB(28, 22, 44),
    sliderFill   = Color3.fromRGB(140, 100, 255),
    sliderBg     = Color3.fromRGB(28, 22, 44),
    headerBg     = Color3.fromRGB(55, 24, 110),
    scrollBar    = Color3.fromRGB(140, 100, 255),
    espBoxColor  = Color3.fromRGB(140, 100, 255),
    espNameColor = Color3.fromRGB(235, 225, 255),
}

-- ── Device Detection & Auto-Scaling ───────────────────────────────
local DeviceType = "Desktop"
local ScaleFactor = 1.0

if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
    DeviceType = "Mobile"
    ScaleFactor = 0.75
elseif UserInputService.GamepadEnabled then
    DeviceType = "Console"
    ScaleFactor = 0.85
end

-- SCALED DOWN UI
local BASE_WIDTH = 620
local BASE_HEIGHT = 520
local SCALED_WIDTH = math.floor(BASE_WIDTH * ScaleFactor)
local SCALED_HEIGHT = math.floor(BASE_HEIGHT * ScaleFactor)

-- ── Root GUI ──────────────────────────────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name           = "PercHub"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent         = LocalPlayer:WaitForChild("PlayerGui")

local blur = Instance.new("BlurEffect")
blur.Size = 14; blur.Enabled = false; blur.Parent = Lighting

-- ── Main Window ──────────────────────────────────────────────────
local Main = Instance.new("Frame")
Main.Name                   = "MainWindow"
Main.Size                   = UDim2.new(0, SCALED_WIDTH, 0, SCALED_HEIGHT)
Main.AnchorPoint            = Vector2.new(0.5, 0.5)
Main.Position               = UDim2.new(0.5, 0, 0.5, 0)
Main.BackgroundColor3       = THEME.bg
Main.BackgroundTransparency = 0.08
Main.BorderSizePixel        = 0
Main.ClipsDescendants       = true
Main.Active                 = true
Main.Draggable              = true
Main.ZIndex                 = 10
Main.Parent                 = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent       = Main

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness    = 2
mainStroke.Color        = THEME.accent
mainStroke.Transparency = 0.15
mainStroke.Parent       = Main

-- ══════════════════════════════════════════════════════════════════
-- ── ENHANCED SIDE TOGGLE BUTTON ──────────
-- ══════════════════════════════════════════════════════════════════
local sideToggleBtn = Instance.new("TextButton")
sideToggleBtn.Name = "SideToggleButton"
sideToggleBtn.Size = UDim2.new(0, 55, 0, 55)
sideToggleBtn.Position = UDim2.new(0, 10, 0.5, -27)
sideToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
sideToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 15, 35)
sideToggleBtn.BackgroundTransparency = 0.1
sideToggleBtn.BorderSizePixel = 0
sideToggleBtn.Text = "P"
sideToggleBtn.Font = Enum.Font.GothamBlack
sideToggleBtn.TextSize = 26
sideToggleBtn.TextColor3 = THEME.accent
sideToggleBtn.ZIndex = 200
sideToggleBtn.Parent = gui

local sideToggleCorner = Instance.new("UICorner")
sideToggleCorner.CornerRadius = UDim.new(0, 14)
sideToggleCorner.Parent = sideToggleBtn

local sideToggleStroke = Instance.new("UIStroke")
sideToggleStroke.Thickness = 2.5
sideToggleStroke.Color = THEME.accent
sideToggleStroke.Transparency = 0.2
sideToggleStroke.Parent = sideToggleBtn

local sideToggleGrad = Instance.new("UIGradient")
sideToggleGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(140, 100, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 70, 200))
}
sideToggleGrad.Rotation = 45
sideToggleGrad.Parent = sideToggleBtn

-- Make draggable on mobile
local dragging = false
local dragStart = nil
local startPos = nil

sideToggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local tapStart = tick()
        local initialPos = input.Position
        
        task.wait(0.15)
        
        if input.UserInputState ~= Enum.UserInputState.End then
            local currentPos = UserInputService:GetMouseLocation()
            if (Vector2.new(currentPos.X, currentPos.Y) - Vector2.new(initialPos.X, initialPos.Y)).Magnitude < 5 then
                return
            end
            
            dragging = true
            dragStart = input.Position
            startPos = sideToggleBtn.Position
        end
    end
end)

sideToggleBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            local delta = input.Position - dragStart
            sideToggleBtn.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end
end)

sideToggleBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if not dragging then
            Main.Visible = not Main.Visible
            blur.Enabled = Main.Visible
            tween(sideToggleBtn, {
                BackgroundColor3 = Main.Visible and Color3.fromRGB(80, 44, 160) or Color3.fromRGB(20, 15, 35)
            }, 0.2):Play()
        end
        dragging = false
    end
end)

-- BACKGROUND IMAGES
local BACKGROUNDS = {
    {name = "Default", id = "87549909709052"},
    {name = "Style #2", id = "140094020588770"},
    {name = "Style #3", id = "118714900165326"},
    {name = "Style #4", id = "132177593575012"},
}
local currentBG = 1

local bgImage = Instance.new("ImageLabel")
bgImage.Size               = UDim2.new(1, 0, 1, 0)
bgImage.BackgroundTransparency = 1
bgImage.Image              = "rbxassetid://"..BACKGROUNDS[currentBG].id
bgImage.ImageTransparency  = 0.30
bgImage.ScaleType          = Enum.ScaleType.Crop
bgImage.ZIndex             = 11
bgImage.Parent             = Main

local bgOverlay = Instance.new("Frame")
bgOverlay.Size                   = UDim2.new(1, 0, 1, 0)
bgOverlay.BackgroundColor3       = THEME.bg
bgOverlay.BackgroundTransparency = 0.55
bgOverlay.BorderSizePixel        = 0
bgOverlay.ZIndex                 = 12
bgOverlay.Parent                 = Main

local headerStrip = Instance.new("Frame")
headerStrip.Size                   = UDim2.new(1, 0, 0, 46)
headerStrip.BackgroundColor3       = Color3.fromRGB(14, 6, 32)
headerStrip.BackgroundTransparency = 0.20
headerStrip.BorderSizePixel        = 0
headerStrip.ZIndex                 = 13
headerStrip.Parent                 = Main
local headerGrad = Instance.new("UIGradient")
headerGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 50, 180)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 6, 32)),
})
headerGrad.Rotation = 90; headerGrad.Parent = headerStrip

local headerDiv = Instance.new("Frame")
headerDiv.Size             = UDim2.new(1, 0, 0, 2)
headerDiv.Position         = UDim2.new(0, 0, 0, 46)
headerDiv.BackgroundColor3 = THEME.accent
headerDiv.BackgroundTransparency = 0.4
headerDiv.BorderSizePixel  = 0
headerDiv.ZIndex           = 14
headerDiv.Parent           = Main

local Nav = Instance.new("Frame")
Nav.Size             = UDim2.new(0, 145, 1, -54)
Nav.Position         = UDim2.new(0, 6, 0, 50)
Nav.BackgroundColor3 = THEME.bgNav
Nav.BackgroundTransparency = 0.25
Nav.BorderSizePixel  = 0
Nav.ZIndex           = 14
Nav.Parent           = Main
local navCorner = Instance.new("UICorner"); navCorner.CornerRadius = UDim.new(0, 10); navCorner.Parent = Nav
local navStrokeInst = Instance.new("UIStroke")
navStrokeInst.Color = THEME.navStroke; navStrokeInst.Thickness = 1.5; navStrokeInst.Transparency = 0.4; navStrokeInst.Parent = Nav

local navDiv = Instance.new("Frame")
navDiv.Size             = UDim2.new(0, 2, 1, -54)
navDiv.Position         = UDim2.new(0, 157, 0, 50)
navDiv.BackgroundColor3 = THEME.accent
navDiv.BackgroundTransparency = 0.6
navDiv.BorderSizePixel  = 0
navDiv.ZIndex           = 14
navDiv.Parent           = Main

local Content = Instance.new("Frame")
Content.Size                = UDim2.new(1, -167, 1, -54)
Content.Position            = UDim2.new(0, 162, 0, 50)
Content.BackgroundTransparency = 1
Content.ClipsDescendants    = true
Content.ZIndex              = 14
Content.Parent              = Main

local titleLabel = Instance.new("TextLabel")
titleLabel.Size             = UDim2.new(0, 150, 0, 24)
titleLabel.Position         = UDim2.new(0, 12, 0, 6)
titleLabel.BackgroundTransparency = 1
titleLabel.Font             = Enum.Font.GothamBlack
titleLabel.TextSize         = 19
titleLabel.Text             = "PERC.HUB"
titleLabel.TextColor3       = THEME.accentBright
titleLabel.TextXAlignment   = Enum.TextXAlignment.Left
titleLabel.ZIndex           = 15
titleLabel.Parent           = Main

local titleDot = Instance.new("Frame")
titleDot.Size = UDim2.new(0,5,0,5); titleDot.Position = UDim2.new(0,92,0,15)
titleDot.BackgroundColor3 = THEME.accent; titleDot.BorderSizePixel = 0; titleDot.ZIndex = 15; titleDot.Parent = Main
Instance.new("UICorner",titleDot).CornerRadius = UDim.new(1,0)

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Size             = UDim2.new(1, -20, 0, 13)
subtitleLabel.Position         = UDim2.new(0, 12, 0, 30)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Font             = Enum.Font.Gotham
subtitleLabel.TextSize         = 9
subtitleLabel.Text             = "Tha Bronx 3  •  v5.0 ULTRA  •  discord.gg/QuR5tHunt  |  RightControl = Toggle"
subtitleLabel.TextColor3       = THEME.textSecond
subtitleLabel.TextXAlignment   = Enum.TextXAlignment.Left
subtitleLabel.ZIndex           = 15
subtitleLabel.Parent           = Main

local allTextLabels = {titleLabel, subtitleLabel}

-- ── User Info Panel ───────────────────────────────────────────────
local userInfoPanel = Instance.new("Frame")
userInfoPanel.Size                   = UDim2.new(0, 141, 0, 46)
userInfoPanel.Position               = UDim2.new(0, 6, 1, -52)
userInfoPanel.BackgroundColor3       = THEME.bgCardDark
userInfoPanel.BackgroundTransparency = 0.40
userInfoPanel.BorderSizePixel        = 0
userInfoPanel.ZIndex                 = 15
userInfoPanel.Parent                 = Main
Instance.new("UICorner", userInfoPanel).CornerRadius = UDim.new(0, 10)
local uiS = Instance.new("UIStroke"); uiS.Color = THEME.accentDim; uiS.Thickness = 1.5; uiS.Transparency = 0.4; uiS.Parent = userInfoPanel

local avatarImage = Instance.new("ImageLabel")
avatarImage.Size = UDim2.new(0,34,0,34); avatarImage.Position = UDim2.new(0,6,0.5,-17)
avatarImage.BackgroundTransparency = 1; avatarImage.ZIndex = 16; avatarImage.Parent = userInfoPanel
Instance.new("UICorner", avatarImage).CornerRadius = UDim.new(1,0)
local thumbContent = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
avatarImage.Image = thumbContent

local usernameLabel = Instance.new("TextLabel")
usernameLabel.Size = UDim2.new(1,-46,0,16); usernameLabel.Position = UDim2.new(0,44,0,7)
usernameLabel.BackgroundTransparency = 1; usernameLabel.Font = Enum.Font.GothamBold; usernameLabel.TextSize = 11
usernameLabel.Text = LocalPlayer.Name; usernameLabel.TextColor3 = THEME.textPrimary
usernameLabel.TextXAlignment = Enum.TextXAlignment.Left; usernameLabel.TextTruncate = Enum.TextTruncate.AtEnd
usernameLabel.ZIndex = 16; usernameLabel.Parent = userInfoPanel
table.insert(allTextLabels, usernameLabel)

local displayNameLabel = Instance.new("TextLabel")
displayNameLabel.Size = UDim2.new(1,-46,0,13); displayNameLabel.Position = UDim2.new(0,44,0,26)
displayNameLabel.BackgroundTransparency = 1; displayNameLabel.Font = Enum.Font.Gotham; displayNameLabel.TextSize = 9
displayNameLabel.Text = "@"..LocalPlayer.DisplayName; displayNameLabel.TextColor3 = THEME.textSecond
displayNameLabel.TextXAlignment = Enum.TextXAlignment.Left; displayNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
displayNameLabel.ZIndex = 16; displayNameLabel.Parent = userInfoPanel
table.insert(allTextLabels, displayNameLabel)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0,9,0,9); statusDot.Position = UDim2.new(1,-3,1,-3)
statusDot.BackgroundColor3 = Color3.fromRGB(80,220,130); statusDot.BorderSizePixel = 0; statusDot.ZIndex = 17; statusDot.Parent = avatarImage
Instance.new("UICorner",statusDot).CornerRadius = UDim.new(1,0)
local sdS = Instance.new("UIStroke"); sdS.Color = THEME.bgCardDark; sdS.Thickness = 2; sdS.Parent = statusDot

-- ── Intro ─────────────────────────────────────────────────────────
local intro = Instance.new("Frame")
intro.Name = "Intro"; intro.Size = UDim2.new(1,0,1,0); intro.BackgroundColor3 = Color3.fromRGB(5,3,10)
intro.BorderSizePixel = 0; intro.ZIndex = 100; intro.Parent = gui
local introGrad = Instance.new("UIGradient")
introGrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(12,6,28)),ColorSequenceKeypoint.new(1,Color3.fromRGB(4,2,10))})
introGrad.Rotation = 45; introGrad.Parent = intro

local introPillBg = Instance.new("Frame")
introPillBg.Size = UDim2.new(0,75,0,75); introPillBg.Position = UDim2.new(0.5,-37.5,0.42,-44)
introPillBg.BackgroundColor3 = THEME.accent; introPillBg.BorderSizePixel = 0; introPillBg.ZIndex = 101; introPillBg.Parent = intro
Instance.new("UICorner",introPillBg).CornerRadius = UDim.new(0,16)

local introGlowRing = Instance.new("Frame")
introGlowRing.Size = UDim2.new(0,105,0,105); introGlowRing.Position = UDim2.new(0.5,-52.5,0.42,-58)
introGlowRing.BackgroundTransparency = 1; introGlowRing.BorderSizePixel = 0; introGlowRing.ZIndex = 100; introGlowRing.Parent = intro
Instance.new("UICorner",introGlowRing).CornerRadius = UDim.new(1,0)
local igrS = Instance.new("UIStroke"); igrS.Color = THEME.accent; igrS.Thickness = 2.5; igrS.Parent = introGlowRing

local introPillLabel = Instance.new("TextLabel")
introPillLabel.Size = UDim2.new(1,0,1,0); introPillLabel.BackgroundTransparency = 1
introPillLabel.Font = Enum.Font.GothamBlack; introPillLabel.TextSize = 42; introPillLabel.Text = "P"
introPillLabel.TextColor3 = Color3.fromRGB(255,255,255); introPillLabel.ZIndex = 102; introPillLabel.Parent = introPillBg

local introLabel = Instance.new("TextLabel")
introLabel.Size = UDim2.new(1,0,0,50); introLabel.Position = UDim2.new(0,0,0.42,40)
introLabel.BackgroundTransparency = 1; introLabel.Font = Enum.Font.GothamBlack; introLabel.TextScaled = true
introLabel.Text = "PERC.HUB"; introLabel.TextColor3 = THEME.accentBright; introLabel.ZIndex = 101; introLabel.Parent = intro

local introSub = Instance.new("TextLabel")
introSub.Size = UDim2.new(1,0,0,24); introSub.Position = UDim2.new(0,0,0.42,95)
introSub.BackgroundTransparency = 1; introSub.Font = Enum.Font.GothamBold; introSub.TextSize = 12
introSub.Text = "Tha Bronx 3  •  Initializing..."; introSub.TextColor3 = THEME.textAccent; introSub.ZIndex = 101; introSub.Parent = intro

local introSound = Instance.new("Sound")
introSound.SoundId = "rbxassetid://128040436953237"; introSound.Volume = 0.7
introSound.RollOffMaxDistance = 0; introSound.Looped = false; introSound.Parent = intro
pcall(function() introSound:Play() end)

local dotStates = {"Initializing.","Initializing..","Initializing...","Ready!"}
local dotIdx = 0
task.spawn(function()
    while intro and intro.Parent do
        dotIdx = (dotIdx%#dotStates)+1
        if introSub and introSub.Parent then introSub.Text = "Tha Bronx 3  •  "..dotStates[dotIdx] end
        task.wait(0.5)
    end
end)
local introConn = RunService.RenderStepped:Connect(function()
    igrS.Color = Color3.fromHSV(0.75+math.sin(tick()*0.6)*0.06,0.88,0.92+math.sin(tick()*3)*0.08)
    if introPillBg and introPillBg.Parent then
        local pulse = 0.92+math.sin(tick()*2.2)*0.08
        introPillBg.BackgroundColor3 = Color3.fromRGB(math.floor(140*pulse),math.floor(100*pulse),math.floor(255*pulse))
    end
end)
task.delay(5.0,function()
    tween(intro,{BackgroundTransparency=1},1.0):Play()
    pcall(function() tween(introSound,{Volume=0},1.0):Play() end)
    task.wait(1.05); introConn:Disconnect()
    pcall(function() introSound:Stop() end); intro:Destroy()
end)

-- ── Notification ──────────────────────────────────────────────────
local function Notify(msg)
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0,300,0,44); notif.Position = UDim2.new(1,-310,0,16)
    notif.BackgroundColor3 = Color3.fromRGB(10,7,18); notif.BorderSizePixel = 0; notif.ZIndex = 50; notif.Parent = gui
    local ns = Instance.new("UIStroke"); ns.Color = THEME.accent; ns.Thickness = 2; ns.Transparency = 0.15; ns.Parent = notif
    Instance.new("UICorner",notif).CornerRadius = UDim.new(0,10)
    local nGrad = Instance.new("UIGradient")
    nGrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(28,16,50)),ColorSequenceKeypoint.new(1,Color3.fromRGB(10,7,18))})
    nGrad.Rotation = 90; nGrad.Parent = notif
    local nAccent = Instance.new("Frame")
    nAccent.Size = UDim2.new(0,4,1,-14); nAccent.Position = UDim2.new(0,7,0,7)
    nAccent.BackgroundColor3 = THEME.accent; nAccent.BorderSizePixel = 0; nAccent.ZIndex = 51; nAccent.Parent = notif
    Instance.new("UICorner",nAccent).CornerRadius = UDim.new(1,0)
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1,-22,1,-10); txt.Position = UDim2.new(0,17,0,5)
    txt.BackgroundTransparency = 1; txt.Font = Enum.Font.GothamBold; txt.TextSize = 11
    txt.Text = msg; txt.TextColor3 = THEME.textPrimary
    txt.TextXAlignment = Enum.TextXAlignment.Left; txt.TextWrapped = true; txt.ZIndex = 51; txt.Parent = notif
    table.insert(allTextLabels, txt)
    tween(notif,{Position=UDim2.new(1,-310,0,32)},0.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out):Play()
    task.delay(2.6,function()
        tween(notif,{Position=UDim2.new(1,-310,0,10)},0.26):Play()
        task.wait(0.35); notif:Destroy()
    end)
end

-- ── Pages ─────────────────────────────────────────────────────────
local pageNames  = {"Player","Combat","Visuals","Teleports","Money","ThaBronx3","Victims","Misc","Settings","Credits"}
local pageFrames = {}
local navButtons = {}
local navIcons   = {Player="⚡",Combat="🎯",Visuals="👁",Teleports="✈",Money="💵",ThaBronx3="🏙",Victims="💀",Misc="⚙",Settings="🔧",Credits="★"}

local function makeNavButton(name, yPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-10,0,34); b.Position = UDim2.new(0,5,0,yPos)
    b.BackgroundColor3 = THEME.navBtn; b.BackgroundTransparency = 0.25
    b.BorderSizePixel = 0; b.Font = Enum.Font.GothamBold; b.TextColor3 = THEME.textSecond
    b.TextSize = 11; b.Text = "  "..(navIcons[name] or "•").."  "..name
    b.TextXAlignment = Enum.TextXAlignment.Left; b.ZIndex = 15; b.Parent = Nav
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    local gs = Instance.new("UIStroke"); gs.Color = THEME.navStroke; gs.Thickness = 1.5; gs.Transparency = 0.6; gs.Parent = b
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0,3,0.7,0); bar.AnchorPoint = Vector2.new(0,0.5); bar.Position = UDim2.new(0,0,0.5,0)
    bar.BackgroundColor3 = THEME.accent; bar.BackgroundTransparency = 1; bar.BorderSizePixel = 0; bar.ZIndex = 16; bar.Parent = b
    Instance.new("UICorner",bar).CornerRadius = UDim.new(1,0)
    table.insert(allTextLabels, b)
    b.MouseEnter:Connect(function()
        if _G.PercHubActiveNav ~= b then 
            tween(b,{BackgroundColor3=Color3.fromRGB(36,26,64),TextColor3=THEME.textPrimary},0.16):Play() 
        end
    end)
    b.MouseLeave:Connect(function()
        if _G.PercHubActiveNav ~= b then 
            tween(b,{BackgroundColor3=THEME.navBtn,TextColor3=THEME.textSecond},0.16):Play() 
        end
    end)
    return b, bar
end

for i, name in ipairs(pageNames) do
    local nb, bar = makeNavButton(name, 5+(i-1)*38)
    navButtons[name] = {btn=nb,bar=bar}
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1,0,1,0); page.BackgroundTransparency = 1; page.BorderSizePixel = 0
    page.ScrollBarThickness = 4; page.ScrollBarImageColor3 = THEME.scrollBar
    page.CanvasSize = UDim2.new(0,0,0,1500); page.Visible = false; page.ZIndex = 15; page.Parent = Content
    pageFrames[name] = page
    nb.MouseButton1Click:Connect(function()
        for _,v in pairs(pageFrames) do v.Visible=false end
        for _,nb2 in pairs(navButtons) do
            tween(nb2.btn,{BackgroundColor3=THEME.navBtn,TextColor3=THEME.textSecond},0.14):Play()
            tween(nb2.bar,{BackgroundTransparency=1},0.14):Play()
        end
        page.Visible=true; _G.PercHubActiveNav=nb
        tween(nb,{BackgroundColor3=THEME.navBtnActive,TextColor3=THEME.textPrimary},0.14):Play()
        tween(bar,{BackgroundTransparency=0},0.14):Play()
    end)
end
pageFrames["Player"].Visible=true
navButtons["Player"].btn.BackgroundColor3=THEME.navBtnActive
navButtons["Player"].btn.TextColor3=THEME.textPrimary
navButtons["Player"].bar.BackgroundTransparency=0
_G.PercHubActiveNav=navButtons["Player"].btn

-- ── Enhanced Helpers ───────────────────────────────────────────────────────
local function makeSectionHeader(parent,text,yPos)
    local wrap=Instance.new("Frame")
    wrap.Size=UDim2.new(1,-6,0,22); wrap.Position=UDim2.new(0,3,0,yPos)
    wrap.BackgroundColor3=THEME.headerBg; wrap.BackgroundTransparency=0.45
    wrap.BorderSizePixel=0; wrap.ZIndex=16; wrap.Parent=parent
    Instance.new("UICorner",wrap).CornerRadius=UDim.new(0,6)
    local ws=Instance.new("UIStroke"); ws.Color=THEME.accent; ws.Thickness=1.5; ws.Transparency=0.55; ws.Parent=wrap
    local hdr=Instance.new("TextLabel")
    hdr.Size=UDim2.new(1,-8,1,0); hdr.Position=UDim2.new(0,8,0,0)
    hdr.BackgroundTransparency=1; hdr.Font=Enum.Font.GothamBlack; hdr.TextSize=10
    hdr.Text=string.upper(text); hdr.TextColor3=THEME.textAccent
    hdr.TextXAlignment=Enum.TextXAlignment.Left; hdr.ZIndex=17; hdr.Parent=wrap
    table.insert(allTextLabels,hdr)
    return wrap
end

-- ENHANCED MODERN TOGGLE
local function makeToggle(parent,labelText,yPos,defaultOn,callback)
    local row=Instance.new("TextButton")
    row.Size=UDim2.new(1,0,0,32)
    row.Position=UDim2.new(0,0,0,yPos)
    row.BackgroundColor3=THEME.bgCard
    row.BackgroundTransparency=0.50
    row.BorderSizePixel=0; row.Text=""; row.AutoButtonColor=false; row.ZIndex=16; row.Parent=parent
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,8)
    local rs=Instance.new("UIStroke"); rs.Color=Color3.fromRGB(65,48,95); rs.Thickness=1.2; rs.Transparency=0.65; rs.Parent=row
    
    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-55,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11
    lbl.Text=labelText; lbl.TextColor3=THEME.textPrimary
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=17; lbl.Parent=row
    table.insert(allTextLabels,lbl)
    
    local track=Instance.new("Frame")
    track.Size=UDim2.new(0,36,0,18); track.Position=UDim2.new(1,-42,0.5,-9)
    track.BackgroundColor3=defaultOn and THEME.toggleOn or THEME.toggleOff
    track.BorderSizePixel=0; track.ZIndex=17; track.Parent=row
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
    
    local thumb=Instance.new("Frame")
    thumb.Size=UDim2.new(0,12,0,12)
    thumb.Position=defaultOn and UDim2.new(1,-15,0.5,-6) or UDim2.new(0,3,0.5,-6)
    thumb.BackgroundColor3=Color3.fromRGB(250,245,255); thumb.BorderSizePixel=0; thumb.ZIndex=18; thumb.Parent=track
    Instance.new("UICorner",thumb).CornerRadius=UDim.new(1,0)
    local thumbStroke=Instance.new("UIStroke"); thumbStroke.Color=Color3.fromRGB(200,195,210); thumbStroke.Thickness=0.8; thumbStroke.Parent=thumb
    
    local on=defaultOn or false
    row.MouseEnter:Connect(function() 
        tween(row,{BackgroundTransparency=0.35},0.14):Play() 
        tween(rs,{Transparency=0.45},0.14):Play()
    end)
    row.MouseLeave:Connect(function() 
        tween(row,{BackgroundTransparency=0.50},0.14):Play() 
        tween(rs,{Transparency=0.65},0.14):Play()
    end)
    row.MouseButton1Click:Connect(function()
        on=not on
        tween(track,{BackgroundColor3=on and THEME.toggleOn or THEME.toggleOff},0.2,Enum.EasingStyle.Quint):Play()
        tween(thumb,{Position=on and UDim2.new(1,-15,0.5,-6) or UDim2.new(0,3,0.5,-6)},0.2,Enum.EasingStyle.Quint):Play()
        if callback then callback(on) end
    end)
    return {frame=row,getState=function() return on end,btn=row}
end

local function makeSlider(parent,labelText,min,max,default,yPos,callback)
    local wrap=Instance.new("Frame")
    wrap.Size=UDim2.new(1,0,0,46); wrap.Position=UDim2.new(0,0,0,yPos)
    wrap.BackgroundColor3=THEME.bgCard; wrap.BackgroundTransparency=0.50
    wrap.BorderSizePixel=0; wrap.ZIndex=16; wrap.Parent=parent
    Instance.new("UICorner",wrap).CornerRadius=UDim.new(0,8)
    local ws=Instance.new("UIStroke"); ws.Color=Color3.fromRGB(65,48,95); ws.Thickness=1.2; ws.Transparency=0.65; ws.Parent=wrap
    
    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-10,0,18); lbl.Position=UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11
    lbl.Text=labelText.." : "..tostring(default); lbl.TextColor3=THEME.textPrimary
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=17; lbl.Parent=wrap
    table.insert(allTextLabels,lbl)
    
    local barBg=Instance.new("Frame")
    barBg.Size=UDim2.new(1,-14,0,7); barBg.Position=UDim2.new(0,7,0,30)
    barBg.BackgroundColor3=THEME.sliderBg; barBg.BorderSizePixel=0; barBg.ZIndex=17; barBg.Parent=wrap
    Instance.new("UICorner",barBg).CornerRadius=UDim.new(1,0)
    
    local fill=Instance.new("Frame")
    local pct=(default-min)/(max-min)
    fill.Size=UDim2.new(pct,0,1,0); fill.BackgroundColor3=THEME.sliderFill
    fill.BorderSizePixel=0; fill.ZIndex=18; fill.Parent=barBg
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    
    local thumb=Instance.new("Frame")
    thumb.Size=UDim2.new(0,13,0,13); thumb.AnchorPoint=Vector2.new(0.5,0.5)
    thumb.Position=UDim2.new(pct,0,0.5,0); thumb.BackgroundColor3=THEME.textPrimary
    thumb.BorderSizePixel=0; thumb.ZIndex=19; thumb.Parent=barBg
    Instance.new("UICorner",thumb).CornerRadius=UDim.new(1,0)
    local thumbStroke=Instance.new("UIStroke"); thumbStroke.Color=THEME.sliderFill; thumbStroke.Thickness=1.5; thumbStroke.Parent=thumb
    
    local currentVal=default; local dragging=false
    
    local function setFromX(x)
        local pos=(x-barBg.AbsolutePosition.X)/barBg.AbsoluteSize.X
        pos=clamp(pos,0,1)
        tween(fill,{Size=UDim2.new(pos,0,1,0)},0.08):Play()
        tween(thumb,{Position=UDim2.new(pos,0,0.5,0)},0.08):Play()
        local val=math.floor(min+(max-min)*pos)
        lbl.Text=labelText.." : "..val; currentVal=val
        if callback then callback(val) end
    end
    
    barBg.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then 
            setFromX(inp.Position.X); dragging=true 
        end
    end)
    
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch) then 
            setFromX(inp.Position.X) 
        end
    end)
    
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then 
            dragging=false 
        end
    end)
    
    return {
        frame=wrap,getValue=function() return currentVal end,
        setValue=function(v)
            v=clamp(v,min,max); local pos=(v-min)/(max-min)
            fill.Size=UDim2.new(pos,0,1,0); thumb.Position=UDim2.new(pos,0,0.5,0)
            lbl.Text=labelText.." : "..math.floor(v); currentVal=v
        end
    }
end

local function makeActionBtn(parent,text,xPos,yPos,w,color,callback)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(0,w,0,26); b.Position=UDim2.new(0,xPos,0,yPos)
    b.BackgroundColor3=color; b.BorderSizePixel=0
    b.Font=Enum.Font.GothamBlack; b.TextSize=10
    b.TextColor3=THEME.textPrimary; b.Text=text; b.AutoButtonColor=false; b.ZIndex=16; b.Parent=parent
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,b)
    b.MouseEnter:Connect(function()
        tween(b,{BackgroundColor3=Color3.new(math.min(color.R+0.15,1),math.min(color.G+0.15,1),math.min(color.B+0.15,1))},0.14):Play()
    end)
    b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=color},0.14):Play() end)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function makeRow(parent,yPos)
    local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,26); f.Position=UDim2.new(0,0,0,yPos)
    f.BackgroundTransparency=1; f.ZIndex=16; f.Parent=parent; return f
end

local function makeColorPicker(parent,labelText,defaultColor,yPos,callback)
    local wrap=Instance.new("Frame")
    wrap.Size=UDim2.new(1,0,0,32); wrap.Position=UDim2.new(0,0,0,yPos)
    wrap.BackgroundColor3=THEME.bgCard; wrap.BackgroundTransparency=0.50
    wrap.BorderSizePixel=0; wrap.ZIndex=16; wrap.Parent=parent
    Instance.new("UICorner",wrap).CornerRadius=UDim.new(0,8)
    local ws=Instance.new("UIStroke"); ws.Color=Color3.fromRGB(65,48,95); ws.Thickness=1.2; ws.Transparency=0.65; ws.Parent=wrap
    
    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-38,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=11
    lbl.Text=labelText; lbl.TextColor3=THEME.textPrimary
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=17; lbl.Parent=wrap
    table.insert(allTextLabels,lbl)
    
    local colorBtn=Instance.new("TextButton")
    colorBtn.Size=UDim2.new(0,24,0,24); colorBtn.Position=UDim2.new(1,-28,0.5,-12)
    colorBtn.BackgroundColor3=defaultColor; colorBtn.BorderSizePixel=0
    colorBtn.Text=""; colorBtn.ZIndex=17; colorBtn.Parent=wrap
    Instance.new("UICorner",colorBtn).CornerRadius=UDim.new(0,5)
    local cbs=Instance.new("UIStroke"); cbs.Color=THEME.textSecond; cbs.Thickness=1.8; cbs.Parent=colorBtn
    
    colorBtn.MouseButton1Click:Connect(function()
        local colors={
            Color3.fromRGB(140,100,255),
            Color3.fromRGB(255,60,150),
            Color3.fromRGB(60,180,255),
            Color3.fromRGB(80,220,130),
            Color3.fromRGB(255,180,60),
            Color3.fromRGB(255,60,60),
            Color3.fromRGB(255,255,255),
        }
        local found=false
        for i,c in ipairs(colors) do
            if colorBtn.BackgroundColor3==c then
                colorBtn.BackgroundColor3=colors[(i%#colors)+1]
                if callback then callback(colorBtn.BackgroundColor3) end
                found=true; break
            end
        end
        if not found then 
            colorBtn.BackgroundColor3=colors[1]
            if callback then callback(colorBtn.BackgroundColor3) end
        end
    end)
    
    return {frame=wrap,getColor=function() return colorBtn.BackgroundColor3 end}
end

-- ============================================================
-- PAGE: PLAYER (ENHANCED WITH AUTO SLIDE)
-- ============================================================
do
    local page=pageFrames["Player"]; local y=5
    makeSectionHeader(page,"Movement Controls",y); y=y+26
    Features.WalkSpeedValue=16
    local walkSlider=makeSlider(page,"Walk Speed",16,300,16,y,function(v)
        Features.WalkSpeedValue=v
        if Features.SpeedHack then
            local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed=v end
        end
    end); y=y+50
    makeSlider(page,"Jump Power",30,300,50,y,function(v)
        local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower=v end
    end); y=y+50
    makeToggle(page,"Speed Boost",y,false,function(v)
        Features.SpeedHack=v
        local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed=v and Features.WalkSpeedValue or 16 end
        Notify("Speed Boost "..(v and ("Enabled — "..Features.WalkSpeedValue.." st/s") or "Disabled"))
    end); y=y+36
    RunService.Heartbeat:Connect(function()
        if Features.SpeedHack then
            local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed~=Features.WalkSpeedValue then hum.WalkSpeed=Features.WalkSpeedValue end
        end
    end)
    makeToggle(page,"Infinite Jump",y,false,function(v) Features.InfiniteJump=v end); y=y+36
    makeToggle(page,"NoClip",y,false,function(v) Features.NoClip=v; Notify("NoClip "..(v and "Enabled" or "Disabled")) end); y=y+36
    
    -- AUTO SLIDE FEATURE
    makeToggle(page,"Auto Slide (Hold Shift)",y,false,function(v)
        Features.AutoSlide=v
        if v then
            task.spawn(function()
                while Features.AutoSlide do
                    local char=LocalPlayer.Character
                    if char and char:FindFirstChild("Humanoid") then
                        local hum=char.Humanoid
                        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and hum.MoveVector.Magnitude > 0 then
                            hum:ChangeState(Enum.HumanoidStateType.FallingDown)
                            task.wait(0.1)
                        end
                    end
                    task.wait(0.05)
                end
            end)
            Notify("Auto Slide Enabled - Hold Shift to slide!")
        else
            Notify("Auto Slide Disabled")
        end
    end); y=y+36
    
    y=y+10; makeSectionHeader(page,"Flight System",y); y=y+26
    local flySlider=makeSlider(page,"Fly Speed",20,300,60,y); y=y+50
    local BV,BG
    makeToggle(page,"Enable Flight",y,false,function(v)
        Features.FlyEnabled=v
        local char=LocalPlayer.Character; if not char then return end
        local root=char:FindFirstChild("HumanoidRootPart"); if not root then return end
        if v then
            BV=Instance.new("BodyVelocity",root); BV.MaxForce=Vector3.new(9e9,9e9,9e9)
            BG=Instance.new("BodyGyro",root); BG.MaxTorque=Vector3.new(9e9,9e9,9e9)
            Notify("Flight Enabled - WASD to fly")
        else
            if BV then BV:Destroy(); BV=nil end; if BG then BG:Destroy(); BG=nil end
            Notify("Flight Disabled")
        end
    end); y=y+36
    y=y+10; makeSectionHeader(page,"Player Modifications",y); y=y+26
    makeToggle(page,"God Mode",y,false,function(v) Features.GodMode=v; Notify("God Mode "..(v and "Enabled" or "Disabled")) end); y=y+36
    makeToggle(page,"Anti AFK",y,false,function(v)
        Features.AntiAFK=v
        if v then LocalPlayer.Idled:Connect(function()
            if Features.AntiAFK then
                local vjs=game:GetService("VirtualUser")
                vjs:Button2Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
                task.wait(0.1); vjs:Button2Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
            end
        end) end
        Notify("Anti-AFK "..(v and "Enabled" or "Disabled"))
    end); y=y+36
    RunService:BindToRenderStep("PercHubFly",Enum.RenderPriority.Camera.Value+1,function()
        if Features.FlyEnabled and BV and BG then
            local cam=workspace.CurrentCamera; BG.CFrame=cam.CFrame
            BV.Velocity=cam.CFrame.LookVector*flySlider.getValue()
        end
    end)
    RunService.Stepped:Connect(function()
        if Features.NoClip then
            local char=LocalPlayer.Character
            if char then for _,p in pairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide=false end
            end end
        end
    end)
    UserInputService.JumpRequest:Connect(function()
        if Features.InfiniteJump then
            local char=LocalPlayer.Character
            if char then local hum=char:FindFirstChildOfClass("Humanoid")
                if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end
    end)
    page.CanvasSize=UDim2.new(0,0,0,y+10)
end

-- ============================================================
-- PAGE: COMBAT (ENHANCED WITH DISTANCE SLIDER & BETTER TARGETING)
-- ============================================================
do
    local page=pageFrames["Combat"]; local y=5
    local aimbotActive=false; local silentAimActive=false
    local aimbotFOV=120; local aimbotSmooth=5
    local aimbotConn=nil; local aimbotTarget=nil

    local function getAimbotTarget()
        local cam=workspace.CurrentCamera
        local myChar=LocalPlayer.Character
        local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        
        local screenCenter=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
        local best,bestDist=nil,math.huge
        
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer and p.Character then
                local pc=p.Character; local hum=pc:FindFirstChildOfClass("Humanoid")
                local head=pc:FindFirstChild("Head") or pc:FindFirstChild("HumanoidRootPart")
                if head and hum and hum.Health>0 then
                    -- Check distance first
                    local dist3D=(myRoot.Position-head.Position).Magnitude
                    if dist3D<=Features.AimbotMaxDistance then
                        local screenPos,onScreen=cam:WorldToViewportPoint(head.Position)
                        if onScreen then
                            local dist=(Vector2.new(screenPos.X,screenPos.Y)-screenCenter).Magnitude
                            if dist<aimbotFOV and dist<bestDist then bestDist=dist; best=p end
                        end
                    end
                end
            end
        end
        return best
    end

    local fovFrame=nil
    local fovConn=nil
    local function updateFOVCircle(show)
        if fovConn then fovConn:Disconnect(); fovConn=nil end
        if fovFrame and fovFrame.Parent then fovFrame:Destroy(); fovFrame=nil end
        if not show then return end
        fovFrame=Instance.new("Frame")
        fovFrame.Size=UDim2.new(0,aimbotFOV*2,0,aimbotFOV*2)
        fovFrame.AnchorPoint=Vector2.new(0.5,0.5)
        fovFrame.BackgroundTransparency=1; fovFrame.BorderSizePixel=0; fovFrame.ZIndex=40; fovFrame.Parent=gui
        Instance.new("UICorner",fovFrame).CornerRadius=UDim.new(1,0)
        local fs=Instance.new("UIStroke"); fs.Color=THEME.accentBright; fs.Thickness=2; fs.Transparency=0.25; fs.Parent=fovFrame
        fovConn=RunService.RenderStepped:Connect(function()
            if not fovFrame or not fovFrame.Parent then return end
            local mouse=UserInputService:GetMouseLocation()
            fovFrame.Position=UDim2.new(0,mouse.X,0,mouse.Y)
            fovFrame.Size=UDim2.new(0,aimbotFOV*2,0,aimbotFOV*2)
        end)
    end

    local function startAimbot()
        if aimbotConn then aimbotConn:Disconnect() end
        aimbotConn=RunService.RenderStepped:Connect(function()
            if not aimbotActive then return end
            local cam=workspace.CurrentCamera
            aimbotTarget=getAimbotTarget()
            if not aimbotTarget or not aimbotTarget.Character then return end
            local head=aimbotTarget.Character:FindFirstChild("Head") or aimbotTarget.Character:FindFirstChild("HumanoidRootPart")
            if not head then return end
            cam.CFrame=cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position,head.Position),1/math.max(1,aimbotSmooth))
        end)
    end

    makeSectionHeader(page,"Aimbot System",y); y=y+26
    makeSlider(page,"FOV Radius",10,400,120,y,function(v) aimbotFOV=v end); y=y+50
    makeSlider(page,"Max Distance (studs)",50,1000,500,y,function(v) 
        Features.AimbotMaxDistance=v 
    end); y=y+50
    makeSlider(page,"Smoothness (1=instant)",1,20,5,y,function(v) aimbotSmooth=v end); y=y+50
    makeToggle(page,"Lock Aimbot",y,false,function(v)
        aimbotActive=v; Features.Aimbot=v
        if v then startAimbot(); updateFOVCircle(true); Notify("Aimbot Enabled - "..Features.AimbotMaxDistance.." studs max")
        else if aimbotConn then aimbotConn:Disconnect(); aimbotConn=nil end; updateFOVCircle(false); aimbotTarget=nil; Notify("Aimbot Disabled") end
    end); y=y+36
    makeToggle(page,"Show FOV Circle",y,false,function(v) updateFOVCircle(v) end); y=y+36
    makeToggle(page,"Silent Aim",y,false,function(v)
        silentAimActive=v; Features.SilentAim=v
        if v then
            if not _G.percSilentConn then
                _G.percSilentConn=UserInputService.InputBegan:Connect(function(inp,gp)
                    if gp then return end
                    if inp.UserInputType==Enum.UserInputType.MouseButton1 and silentAimActive then
                        local target=getAimbotTarget()
                        if target and target.Character then
                            local head=target.Character:FindFirstChild("Head") or target.Character:FindFirstChild("HumanoidRootPart")
                            if head then
                                local cam=workspace.CurrentCamera; local origCF=cam.CFrame
                                cam.CFrame=CFrame.lookAt(origCF.Position,head.Position)
                                task.wait(0.05); if not aimbotActive then cam.CFrame=origCF end
                            end
                        end
                    end
                end)
            end
            Notify("Silent Aim Enabled")
        else
            if _G.percSilentConn then _G.percSilentConn:Disconnect(); _G.percSilentConn=nil end
            Notify("Silent Aim Disabled")
        end
    end); y=y+36
    makeToggle(page,"Trigger Bot",y,false,function(v)
        Features.TriggerBot=v
        if v then
            if not _G.percTriggerConn then
                _G.percTriggerConn=RunService.Heartbeat:Connect(function()
                    if not Features.TriggerBot then _G.percTriggerConn:Disconnect(); _G.percTriggerConn=nil; return end
                    if getAimbotTarget() then
                        pcall(function()
                            local vim=game:GetService("VirtualInputManager")
                            vim:SendMouseButtonEvent(0,0,0,true,game,1); task.wait(0.05)
                            vim:SendMouseButtonEvent(0,0,0,false,game,1)
                        end)
                    end
                end)
            end
            Notify("Trigger Bot Enabled")
        else
            if _G.percTriggerConn then _G.percTriggerConn:Disconnect(); _G.percTriggerConn=nil end
            Notify("Trigger Bot Disabled")
        end
    end); y=y+36
    y=y+10; makeSectionHeader(page,"Weapon Modifications",y); y=y+26
    makeToggle(page,"Infinite Ammo",y,false,function(v)
        Features.InfiniteAmmo=v; Notify("Infinite Ammo "..(v and "Enabled" or "Disabled"))
        if v then
            if not _G.percHubAmmoConn then
                _G.percHubAmmoConn=RunService.Heartbeat:Connect(function()
                    if not Features.InfiniteAmmo then _G.percHubAmmoConn:Disconnect(); _G.percHubAmmoConn=nil; return end
                    local function refillTool(tool)
                        for _,v2 in ipairs(tool:GetDescendants()) do
                            if v2:IsA("NumberValue") or v2:IsA("IntValue") then
                                local n=v2.Name:lower()
                                if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullets") then
                                    if v2.Value<100 then v2.Value=999 end
                                end
                            end
                        end
                        for _,d in ipairs(tool:GetDescendants()) do
                            if d:IsA("RemoteEvent") and d.Name=="ChangeMagAndAmmo" then
                                pcall(function() d:FireServer(999,999) end)
                            end
                        end
                    end
                    local char=LocalPlayer.Character
                    if char then for _,tool in ipairs(char:GetChildren()) do if tool:IsA("Tool") then refillTool(tool) end end end
                    for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do if tool:IsA("Tool") then refillTool(tool) end end
                end)
            end
        else
            if _G.percHubAmmoConn then _G.percHubAmmoConn:Disconnect(); _G.percHubAmmoConn=nil end
        end
    end); y=y+36
    makeToggle(page,"No Recoil",y,false,function(v) Features.NoRecoil=v; Notify("No Recoil "..(v and "Enabled" or "Disabled")) end); y=y+36
    makeToggle(page,"Rapid Fire",y,false,function(v) Features.RapidFire=v; Notify("Rapid Fire "..(v and "Enabled" or "Disabled")) end); y=y+36
    makeSlider(page,"Hitbox Size",1,50,1,y,function(v) Features.HitboxSize=v end); y=y+50
    page.CanvasSize=UDim2.new(0,0,0,y+10)
end

-- ============================================================
-- PAGE: VISUALS (WITH BACKGROUND SELECTOR)
-- ============================================================
do
    local page=pageFrames["Visuals"]; local y=5
    makeSectionHeader(page,"ESP Features",y); y=y+26
    makeToggle(page,"ESP Master",y,false,function(v) Features.ESPEnabled=v end); y=y+36
    makeToggle(page,"Box ESP",y,false,function(v) Features.BoxESP=v end); y=y+36
    makeToggle(page,"Name ESP",y,false,function(v) Features.NameESP=v end); y=y+36
    makeToggle(page,"Health ESP",y,false,function(v) Features.HealthESP=v end); y=y+36
    makeToggle(page,"Tracers",y,false,function(v) Features.Tracers=v end); y=y+36
    makeToggle(page,"Chams",y,false,function(v) Features.Chams=v end); y=y+36
    
    y=y+10; makeSectionHeader(page,"ESP Colors",y); y=y+26
    makeColorPicker(page,"Box Color",THEME.espBoxColor,y,function(c)
        THEME.espBoxColor=c
    end); y=y+36
    makeColorPicker(page,"Name Color",THEME.espNameColor,y,function(c)
        THEME.espNameColor=c
    end); y=y+36
    
    y=y+10; makeSectionHeader(page,"Visual Modifications",y); y=y+26
    makeToggle(page,"Full Bright",y,false,function(v)
        Features.FullBright=v
        if v then Lighting.Brightness=2; Lighting.ClockTime=14; Lighting.FogEnd=100000; Lighting.GlobalShadows=false
        else Lighting.Brightness=1; Lighting.FogEnd=10000; Lighting.GlobalShadows=true end
        Notify("Full Bright "..(v and "Enabled" or "Disabled"))
    end); y=y+36
    makeToggle(page,"Spin Bot",y,false,function(v) Features.SpinBot=v end); y=y+36
    makeToggle(page,"Rainbow Character",y,false,function(v) Features.Rainbow=v end); y=y+36
    makeSlider(page,"FOV Changer",70,120,70,y,function(v) workspace.CurrentCamera.FieldOfView=v end); y=y+50
    
    y=y+10; makeSectionHeader(page,"Crosshair",y); y=y+26
    makeToggle(page,"Enable Crosshair",y,true,function(v)
        Features.CrosshairEnabled=v
        _G.PercHubCrosshairVisible=v
        Notify("Crosshair "..(v and "Enabled" or "Disabled"))
    end); y=y+36
    
    y=y+10; makeSectionHeader(page,"Background Selector",y); y=y+26
    
    local bgStatusLabel=Instance.new("TextLabel")
    bgStatusLabel.Size=UDim2.new(1,0,0,18); bgStatusLabel.Position=UDim2.new(0,0,0,y)
    bgStatusLabel.BackgroundTransparency=1; bgStatusLabel.Font=Enum.Font.GothamBold; bgStatusLabel.TextSize=10
    bgStatusLabel.TextColor3=THEME.textAccent; bgStatusLabel.Text="Current: "..BACKGROUNDS[currentBG].name
    bgStatusLabel.TextXAlignment=Enum.TextXAlignment.Left; bgStatusLabel.ZIndex=16; bgStatusLabel.Parent=page
    table.insert(allTextLabels,bgStatusLabel); y=y+22
    
    local bgButtonRow=makeRow(page,y); y=y+30
    for i,bg in ipairs(BACKGROUNDS) do
        local btn=makeActionBtn(bgButtonRow,bg.name,((i-1)*110),0,105,Color3.fromRGB(50,34,90),function()
            currentBG=i
            bgImage.Image="rbxassetid://"..bg.id
            bgStatusLabel.Text="Current: "..bg.name
            Notify("Background changed to "..bg.name)
        end)
    end
    
    y=y+10; makeSectionHeader(page,"Market Tools",y); y=y+26
    
    local marketBtn=Instance.new("TextButton")
    marketBtn.Size=UDim2.new(1,0,0,30); marketBtn.Position=UDim2.new(0,0,0,y)
    marketBtn.BackgroundColor3=THEME.navBtnActive; marketBtn.BorderSizePixel=0
    marketBtn.Font=Enum.Font.GothamBlack; marketBtn.TextSize=11; marketBtn.TextColor3=THEME.textPrimary
    marketBtn.Text="Open Market UI"; marketBtn.ZIndex=16; marketBtn.Parent=page
    Instance.new("UICorner",marketBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,marketBtn)
    y=y+34
    
    marketBtn.MouseButton1Click:Connect(function()
        local marketGui = LocalPlayer.PlayerGui:FindFirstChild("Bronx Market 2")
        if marketGui then
            marketGui.Enabled = not marketGui.Enabled
            Notify("Market UI "..(marketGui.Enabled and "Shown" or "Hidden"))
        else
            Notify("Market UI not found in PlayerGui!")
        end
    end)
    
    local autoOpenMarketActive = false
    makeToggle(page,"Auto Open Market On Spawn",y,false,function(v)
        autoOpenMarketActive = v
        if v then
            task.spawn(function()
                while autoOpenMarketActive do
                    local marketGui = LocalPlayer.PlayerGui:FindFirstChild("Bronx Market 2")
                    if marketGui and not marketGui.Enabled then
                        marketGui.Enabled = true
                    end
                    task.wait(1)
                end
            end)
        end
        Notify("Auto Open Market "..(v and "Enabled" or "Disabled"))
    end); y=y+36
    
    RunService.RenderStepped:Connect(function()
        if Features.SpinBot then
            local char=LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame=char.HumanoidRootPart.CFrame*CFrame.fromEulerAnglesXYZ(0,0.15,0)
            end
        end
        if Features.Rainbow then
            local hue=(tick()%5)/5; local char=LocalPlayer.Character
            if char then for _,p in pairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then
                    pcall(function() p.Color=Color3.fromHSV(hue,1,1) end)
                end
            end end
        end
    end)
    page.CanvasSize=UDim2.new(0,0,0,y+10)
end

-- ============================================================
-- PAGE: TELEPORTS (SAME AS BEFORE)
-- ============================================================
do
    local page=pageFrames["Teleports"]
    local TB3_LOCS={
        {name="Spawn",pos=Vector3.new(-149,285,-1210)},{name="Tha Shop",pos=Vector3.new(-1520,280,-987)},
        {name="Ice Fruit Sell",pos=Vector3.new(-68,292,-321)},{name="Pawn Shop",pos=Vector3.new(-1050,259,-808)},
        {name="Bank",pos=Vector3.new(-220,378,-1203)},{name="Market/Dealer",pos=Vector3.new(-407,341,-570)},
        {name="Gun Shop",pos=Vector3.new(-210,284,-807)},{name="Lower Gun",pos=Vector3.new(93006,122100,17307)},
        {name="Tattoo",pos=Vector3.new(-665,260,-456)},{name="Car Dealer",pos=Vector3.new(-398,260,-1241)},
        {name="Car Seller",pos=Vector3.new(-1420,260,2785)},{name="Lemon Seller",pos=Vector3.new(-1425,258,2032)},
        {name="Police Station",pos=Vector3.new(-1443,261,-3151)},{name="Hospital",pos=Vector3.new(-1590,260,15)},
        {name="Construction",pos=Vector3.new(-1726,376,-1172)},{name="Deli Job",pos=Vector3.new(-752,261,-681)},
        {name="Truck Spawner",pos=Vector3.new(-1569,265,-1175)},{name="Drip Store",pos=Vector3.new(-589,260,-1006)},
        {name="Soda Machine",pos=Vector3.new(-1294,261,-3004)},{name="Vault",pos=Vector3.new(-196,382,-1216)},
        {name="Rice Job",pos=Vector3.new(-388,261,-575)},{name="Penthouse",pos=Vector3.new(68411,52963,-724)},
        {name="Studio",pos=Vector3.new(93376,14489,565)},{name="Stash House",pos=Vector3.new(-189,284,-552)},
        {name="Apartment",pos=Vector3.new(-1033,264,-481)},{name="Barbershop",pos=Vector3.new(-598,260,-673)},
        {name="Gym",pos=Vector3.new(-1243,261,-3112)},{name="Club",pos=Vector3.new(-1348,261,-3254)},
        {name="Jewelry Store",pos=Vector3.new(-352,282,-1102)},{name="Gas Station",pos=Vector3.new(-892,260,-1388)},
        {name="Park",pos=Vector3.new(-765,260,-1625)},{name="Subway",pos=Vector3.new(-456,253,-1845)},
        {name="Rooftop Bar",pos=Vector3.new(-1456,325,-987)},
    }
    makeSectionHeader(page,"TB3 Locations",5)
    local locY=31; local bW,bH,padX,padY,maxCols=120,24,5,4,3
    for i,loc in ipairs(TB3_LOCS) do
        local col=(i-1)%maxCols; local row=math.floor((i-1)/maxCols)
        local btn=Instance.new("TextButton")
        btn.Size=UDim2.new(0,bW,0,bH); btn.Position=UDim2.new(0,col*(bW+padX),0,locY+row*(bH+padY))
        btn.BackgroundColor3=THEME.bgCard; btn.BackgroundTransparency=0.45; btn.BorderSizePixel=0
        btn.Font=Enum.Font.GothamBold; btn.TextSize=10; btn.TextColor3=THEME.textAccent; btn.Text=loc.name; btn.ZIndex=16; btn.Parent=page
        Instance.new("UICorner",btn).CornerRadius=UDim.new(0,6)
        local lbs=Instance.new("UIStroke"); lbs.Color=THEME.accentDim; lbs.Thickness=1.2; lbs.Transparency=0.6; lbs.Parent=btn
        table.insert(allTextLabels,btn)
        btn.MouseEnter:Connect(function() tween(btn,{BackgroundTransparency=0.25},0.16):Play() end)
        btn.MouseLeave:Connect(function() tween(btn,{BackgroundTransparency=0.45},0.16):Play() end)
        btn.MouseButton1Click:Connect(function() noClipTp(loc.pos); Notify("Teleported → "..loc.name) end)
    end
    local numRows=math.ceil(#TB3_LOCS/maxCols)
    local y=locY+numRows*(bH+padY)+10

    makeSectionHeader(page,"Teleport to Player",y); y=y+26
    local tpStatusFrame=Instance.new("Frame")
    tpStatusFrame.Size=UDim2.new(1,0,0,26); tpStatusFrame.Position=UDim2.new(0,0,0,y)
    tpStatusFrame.BackgroundColor3=THEME.bgCardDark; tpStatusFrame.BackgroundTransparency=0.45
    tpStatusFrame.BorderSizePixel=0; tpStatusFrame.ZIndex=16; tpStatusFrame.Parent=page
    Instance.new("UICorner",tpStatusFrame).CornerRadius=UDim.new(0,7)
    local selectedPlayerLabel=Instance.new("TextLabel")
    selectedPlayerLabel.Size=UDim2.new(1,-10,1,0); selectedPlayerLabel.Position=UDim2.new(0,8,0,0)
    selectedPlayerLabel.BackgroundTransparency=1; selectedPlayerLabel.Font=Enum.Font.GothamBold; selectedPlayerLabel.TextSize=11
    selectedPlayerLabel.Text="Select a player below..."; selectedPlayerLabel.TextColor3=THEME.textPrimary
    selectedPlayerLabel.TextXAlignment=Enum.TextXAlignment.Left; selectedPlayerLabel.TextYAlignment=Enum.TextYAlignment.Center
    selectedPlayerLabel.ZIndex=17; selectedPlayerLabel.Parent=tpStatusFrame
    table.insert(allTextLabels,selectedPlayerLabel)
    y=y+30
    local playerListFrame=Instance.new("Frame")
    playerListFrame.Size=UDim2.new(1,0,0,125); playerListFrame.Position=UDim2.new(0,0,0,y)
    playerListFrame.BackgroundColor3=THEME.bgCardDark; playerListFrame.BackgroundTransparency=0.45
    playerListFrame.BorderSizePixel=0; playerListFrame.ClipsDescendants=true; playerListFrame.ZIndex=16; playerListFrame.Parent=page
    Instance.new("UICorner",playerListFrame).CornerRadius=UDim.new(0,7)
    local plfs=Instance.new("UIStroke"); plfs.Color=THEME.accentDim; plfs.Thickness=1.2; plfs.Transparency=0.5; plfs.Parent=playerListFrame
    y=y+129
    local selectedPlayer=nil; local playerBtns={}
    local function refreshPlayerHighlights()
        for _,pb in pairs(playerBtns) do
            if pb and pb.Parent then
                pb.BackgroundColor3=(selectedPlayer and pb.Name=="pBtn_"..selectedPlayer.Name) and THEME.navBtnActive or THEME.bgCard
            end
        end
    end
    local function refreshPlayerList()
        for _,c in pairs(playerListFrame:GetChildren()) do c:Destroy() end
        playerBtns={}; local py=3
        for _,p in pairs(Players:GetPlayers()) do
            if p~=LocalPlayer then
                local pb=Instance.new("TextButton")
                pb.Size=UDim2.new(1,-6,0,23); pb.Position=UDim2.new(0,3,0,py)
                pb.BorderSizePixel=0; pb.Font=Enum.Font.GothamBold; pb.TextSize=10
                pb.TextColor3=THEME.textPrimary; pb.Text="  "..p.Name; pb.TextXAlignment=Enum.TextXAlignment.Left
                pb.BackgroundColor3=THEME.bgCard; pb.BackgroundTransparency=0.55
                pb.Name="pBtn_"..p.Name; pb.ZIndex=17; pb.Parent=playerListFrame
                Instance.new("UICorner",pb).CornerRadius=UDim.new(0,5)
                table.insert(allTextLabels,pb); table.insert(playerBtns,pb)
                pb.MouseButton1Click:Connect(function()
                    selectedPlayer=p; selectedPlayerLabel.Text="Selected: "..p.Name; refreshPlayerHighlights()
                end); py=py+26
            end
        end
    end
    refreshPlayerList()
    task.spawn(function() while task.wait(5) do refreshPlayerList(); refreshPlayerHighlights() end end)
    local btnRow=makeRow(page,y); y=y+30
    makeActionBtn(btnRow,"Teleport to Player",0,0,140,Color3.fromRGB(40,80,40),function()
        if not selectedPlayer then Notify("Select a player first!"); return end
        local tr=selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not tr then Notify(selectedPlayer.Name.." has no character"); return end
        noClipTp(tr.Position+Vector3.new(2,0,2)); Notify("Teleported to "..selectedPlayer.Name)
    end)
    makeActionBtn(btnRow,"Refresh List",145,0,90,Color3.fromRGB(60,60,20),function() 
        refreshPlayerList(); refreshPlayerHighlights(); Notify("List refreshed") 
    end)
    Players.PlayerRemoving:Connect(function(p)
        if selectedPlayer==p then selectedPlayer=nil; selectedPlayerLabel.Text="Select a player below..." end
    end)
    makeSectionHeader(page,"Auto Pick Up Guns/Tools",y); y=y+26
    local pickupCountLabel=Instance.new("TextLabel")
    pickupCountLabel.Size=UDim2.new(1,0,0,15); pickupCountLabel.Position=UDim2.new(0,0,0,y)
    pickupCountLabel.BackgroundTransparency=1; pickupCountLabel.Font=Enum.Font.GothamBold; pickupCountLabel.TextSize=10
    pickupCountLabel.TextColor3=THEME.textAccent; pickupCountLabel.Text="Collected: 0 tools this session"
    pickupCountLabel.TextXAlignment=Enum.TextXAlignment.Left; pickupCountLabel.ZIndex=16; pickupCountLabel.Parent=page; y=y+19
    table.insert(allTextLabels,pickupCountLabel)
    local pickupActive=false; local pickupLoop=nil; local collectedCount=0
    makeToggle(page,"Auto Pick Up Dropped Guns/Tools",y,false,function(v)
        pickupActive=v
        if v then
            pickupLoop=task.spawn(function()
                local function patchToolInstantEquip(tool)
                    pcall(function()
                        for _,d in ipairs(tool:GetDescendants()) do
                            local n=d.Name:lower()
                            if d:IsA("NumberValue") then
                                if n:find("equip") and n:find("delay") then d.Value=0
                                elseif n:find("equip") and n:find("speed") then d.Value=math.huge end
                            end
                        end
                    end)
                end
                while pickupActive do
                    local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
                    if not root then task.wait(0.5); continue end
                    local hum=char:FindFirstChildOfClass("Humanoid"); local droppedTools={}
                    for _,obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Tool") then
                            local isOwned=false
                            for _,pl in ipairs(Players:GetPlayers()) do
                                if obj.Parent==pl.Backpack or obj.Parent==pl.Character then isOwned=true; break end
                            end
                            if not isOwned then
                                local handle=obj:FindFirstChild("Handle") or obj:FindFirstChildOfClass("BasePart")
                                if handle then table.insert(droppedTools,{tool=obj,handle=handle,dist=(handle.Position-root.Position).Magnitude}) end
                            end
                        end
                    end
                    table.sort(droppedTools,function(a,b) return a.dist<b.dist end)
                    for _,entry in ipairs(droppedTools) do
                        if not pickupActive then break end
                        local tool=entry.tool; local handle=entry.handle
                        if not tool or not tool.Parent then continue end
                        if tool.Parent==LocalPlayer.Backpack then continue end
                        char=LocalPlayer.Character; root=char and char:FindFirstChild("HumanoidRootPart")
                        hum=char and char:FindFirstChildOfClass("Humanoid")
                        if not root or not hum then break end
                        patchToolInstantEquip(tool)
                        pcall(function() root.CFrame=CFrame.new(handle.Position+Vector3.new(0,2.5,0)) end); task.wait(0.08)
                        pcall(function() hum:EquipTool(tool) end); task.wait(0.04)
                        if tool.Parent~=LocalPlayer.Backpack and tool.Parent~=char then
                            pcall(function() tool.Parent=LocalPlayer.Backpack end); task.wait(0.04)
                        end
                        if tool.Parent==LocalPlayer.Backpack or tool.Parent==char then
                            collectedCount=collectedCount+1; pickupCountLabel.Text="Collected: "..collectedCount.." tool(s)"
                        end; task.wait(0.12)
                    end; task.wait(0.4)
                end
            end); Notify("Auto pickup started")
        else
            if pickupLoop then pcall(function() task.cancel(pickupLoop) end); pickupLoop=nil end
            Notify("Auto pickup stopped")
        end
    end); y=y+36
    local resetPickupBtn=Instance.new("TextButton")
    resetPickupBtn.Size=UDim2.new(0,115,0,24); resetPickupBtn.Position=UDim2.new(0,0,0,y)
    resetPickupBtn.BackgroundColor3=THEME.bgCard; resetPickupBtn.BackgroundTransparency=0.45; resetPickupBtn.BorderSizePixel=0
    resetPickupBtn.Font=Enum.Font.GothamBold; resetPickupBtn.TextSize=10; resetPickupBtn.TextColor3=THEME.textPrimary
    resetPickupBtn.Text="Reset Counter"; resetPickupBtn.ZIndex=16; resetPickupBtn.Parent=page
    Instance.new("UICorner",resetPickupBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,resetPickupBtn)
    resetPickupBtn.MouseButton1Click:Connect(function()
        collectedCount=0; pickupCountLabel.Text="Collected: 0 tools this session"
    end)
    page.CanvasSize=UDim2.new(0,0,0,y+45)
end

-- ============================================================
-- PAGE: MONEY (ENHANCED ICE FRUIT GRIND - 5X FASTER)
-- ============================================================
do
    local page=pageFrames["Money"]; local y=5
    local RS=game:GetService("ReplicatedStorage")
    
    makeSectionHeader(page,"Bank Actions",y); y=y+26
    
    local atmbankamount = 0
    local selectedBankAction = "Deposit"
    local autoDepositEnabled = false
    local autoWithdrawEnabled = false
    local autoDropEnabled = false
    local autoInterval = 0.05  -- FASTER!
    local depositConnection = nil
    local withdrawConnection = nil
    local dropConnection = nil
    
    local moneyInputFrame=Instance.new("Frame")
    moneyInputFrame.Size=UDim2.new(1,0,0,36); moneyInputFrame.Position=UDim2.new(0,0,0,y)
    moneyInputFrame.BackgroundColor3=THEME.bgCard; moneyInputFrame.BackgroundTransparency=0.50
    moneyInputFrame.BorderSizePixel=0; moneyInputFrame.ZIndex=16; moneyInputFrame.Parent=page
    Instance.new("UICorner",moneyInputFrame).CornerRadius=UDim.new(0,8)
    
    local inputLabel=Instance.new("TextLabel")
    inputLabel.Size=UDim2.new(1,-10,0,14); inputLabel.Position=UDim2.new(0,8,0,3)
    inputLabel.BackgroundTransparency=1; inputLabel.Font=Enum.Font.GothamBold; inputLabel.TextSize=10
    inputLabel.Text="Money Amount"; inputLabel.TextColor3=THEME.textPrimary
    inputLabel.TextXAlignment=Enum.TextXAlignment.Left; inputLabel.ZIndex=17; inputLabel.Parent=moneyInputFrame
    table.insert(allTextLabels,inputLabel)
    
    local inputBox=Instance.new("TextBox")
    inputBox.Size=UDim2.new(1,-14,0,15); inputBox.Position=UDim2.new(0,7,0,19)
    inputBox.BackgroundColor3=THEME.bgCardDark; inputBox.BackgroundTransparency=0.25
    inputBox.BorderSizePixel=0; inputBox.Font=Enum.Font.Gotham; inputBox.TextSize=10
    inputBox.PlaceholderText="Enter amount..."; inputBox.Text=""
    inputBox.TextColor3=THEME.textPrimary; inputBox.PlaceholderColor3=THEME.textSecond
    inputBox.TextXAlignment=Enum.TextXAlignment.Left; inputBox.ClearTextOnFocus=false
    inputBox.ZIndex=17; inputBox.Parent=moneyInputFrame
    Instance.new("UICorner",inputBox).CornerRadius=UDim.new(0,5)
    table.insert(allTextLabels,inputBox)
    
    inputBox.FocusLost:Connect(function()
        local amount = tonumber(inputBox.Text)
        if amount then
            atmbankamount = amount
            Notify("Amount set to $"..amount)
        else
            inputBox.Text = ""
        end
    end)
    y=y+40
    
    local dropdownFrame=Instance.new("Frame")
    dropdownFrame.Size=UDim2.new(1,0,0,30); dropdownFrame.Position=UDim2.new(0,0,0,y)
    dropdownFrame.BackgroundColor3=THEME.bgCard; dropdownFrame.BackgroundTransparency=0.50
    dropdownFrame.BorderSizePixel=0; dropdownFrame.ZIndex=16; dropdownFrame.Parent=page
    Instance.new("UICorner",dropdownFrame).CornerRadius=UDim.new(0,8)
    
    local dropLabel=Instance.new("TextLabel")
    dropLabel.Size=UDim2.new(1,-10,1,0); dropLabel.Position=UDim2.new(0,8,0,0)
    dropLabel.BackgroundTransparency=1; dropLabel.Font=Enum.Font.GothamBold; dropLabel.TextSize=11
    dropLabel.Text="Action: "..selectedBankAction; dropLabel.TextColor3=THEME.textPrimary
    dropLabel.TextXAlignment=Enum.TextXAlignment.Left; dropLabel.ZIndex=17; dropLabel.Parent=dropdownFrame
    table.insert(allTextLabels,dropLabel)
    y=y+34
    
    local actionRow=makeRow(page,y); y=y+30
    makeActionBtn(actionRow,"Deposit",0,0,75,Color3.fromRGB(40,80,40),function()
        selectedBankAction="Deposit"; dropLabel.Text="Action: Deposit"
    end)
    makeActionBtn(actionRow,"Withdraw",80,0,75,Color3.fromRGB(80,40,40),function()
        selectedBankAction="Withdraw"; dropLabel.Text="Action: Withdraw"
    end)
    makeActionBtn(actionRow,"Drop",160,0,75,Color3.fromRGB(60,60,20),function()
        selectedBankAction="Drop"; dropLabel.Text="Action: Drop"
    end)
    
    local applyBtn=Instance.new("TextButton")
    applyBtn.Size=UDim2.new(1,0,0,28); applyBtn.Position=UDim2.new(0,0,0,y)
    applyBtn.BackgroundColor3=THEME.navBtnActive; applyBtn.BorderSizePixel=0
    applyBtn.Font=Enum.Font.GothamBlack; applyBtn.TextSize=11; applyBtn.TextColor3=THEME.textPrimary
    applyBtn.Text="Apply Selected Bank Action"; applyBtn.ZIndex=16; applyBtn.Parent=page
    Instance.new("UICorner",applyBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,applyBtn)
    applyBtn.MouseButton1Click:Connect(function()
        if atmbankamount <= 0 then Notify("Enter an amount first!"); return end
        
        local BankActionRemote = RS:FindFirstChild("BankAction")
        local DropRemote = RS:FindFirstChild("BankProcessRemote")
        
        if selectedBankAction == "Deposit" and BankActionRemote then
            BankActionRemote:FireServer("depo", atmbankamount)
            Notify("Deposited $"..atmbankamount)
        elseif selectedBankAction == "Withdraw" and BankActionRemote then
            BankActionRemote:FireServer("with", atmbankamount)
            Notify("Withdrew $"..atmbankamount)
        elseif selectedBankAction == "Drop" and DropRemote then
            DropRemote:InvokeServer("Drop", atmbankamount)
            Notify("Dropped $"..atmbankamount)
        end
    end)
    y=y+32
    
    makeToggle(page,"Auto Deposit (FAST)",y,false,function(state)
        autoDepositEnabled = state
        
        if depositConnection then
            depositConnection:Disconnect()
            depositConnection = nil
        end
        
        if autoDepositEnabled and atmbankamount > 0 then
            depositConnection = RunService.Heartbeat:Connect(function()
                local BankActionRemote = RS:FindFirstChild("BankAction")
                if BankActionRemote then
                    BankActionRemote:FireServer("depo", atmbankamount)
                end
                task.wait(autoInterval)
            end)
            Notify("Auto Deposit ON")
        else
            Notify("Auto Deposit OFF")
        end
    end); y=y+36
    
    makeToggle(page,"Auto Withdraw (FAST)",y,false,function(state)
        autoWithdrawEnabled = state
        
        if withdrawConnection then
            withdrawConnection:Disconnect()
            withdrawConnection = nil
        end
        
        if autoWithdrawEnabled and atmbankamount > 0 then
            withdrawConnection = RunService.Heartbeat:Connect(function()
                local BankActionRemote = RS:FindFirstChild("BankAction")
                if BankActionRemote then
                    BankActionRemote:FireServer("with", atmbankamount)
                end
                task.wait(autoInterval)
            end)
            Notify("Auto Withdraw ON")
        else
            Notify("Auto Withdraw OFF")
        end
    end); y=y+36
    
    makeToggle(page,"Auto Drop (FAST)",y,false,function(state)
        autoDropEnabled = state
        
        if dropConnection then
            dropConnection:Disconnect()
            dropConnection = nil
        end
        
        if autoDropEnabled and atmbankamount > 0 then
            dropConnection = RunService.Heartbeat:Connect(function()
                local DropRemote = RS:FindFirstChild("BankProcessRemote")
                if DropRemote then
                    DropRemote:InvokeServer("Drop", atmbankamount)
                end
                task.wait(autoInterval)
            end)
            Notify("Auto Drop ON")
        else
            Notify("Auto Drop OFF")
        end
    end); y=y+36
    
    y=y+10; makeSectionHeader(page,"Auto Farms (OPTIMIZED)",y); y=y+26
    
    -- HELPER FUNCTIONS
    local function GetPlaceToPlaceWood()
        local constructionStuff = workspace:FindFirstChild("ConstructionStuff")
        if not constructionStuff then return nil end
        
        local placeWood = constructionStuff:FindFirstChild("PlaceWood")
        if not placeWood then return nil end
        
        for _, v in pairs(placeWood:GetChildren()) do
            if v:FindFirstChild("Prompt") and v.Prompt.Enabled then
                return v
            end
        end
        return nil
    end
    
    local function GetGoodCleaner()
        local cleaners = workspace:FindFirstChild("Cleaners")
        if not cleaners then return nil end
        
        for _, v in pairs(cleaners:GetChildren()) do
            local onPart = v:FindFirstChild("On", true)
            if onPart and onPart.Color == Color3.fromRGB(170, 85, 85) then
                return v
            end
        end
        return nil
    end
    
    -- CONSTRUCTION FARM
    Features.AutoFarmConstruction = false
    makeToggle(page,"Auto Farm Construction",y,false,function(state)
        Features.AutoFarmConstruction = state
        Notify("Construction Farm "..(state and "ON" or "OFF"))
    end); y=y+36
    
    task.spawn(function()
        while task.wait(0.5) do
            if not Features.AutoFarmConstruction then continue end
            
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            if not char:FindFirstChild("Humanoid") or char.Humanoid.Health == 0 then continue end
            
            if not LocalPlayer:GetAttribute("WorkingJob") then
                noClipTp(CFrame.new(-1729, 371, -1171))
                task.wait(0.5)
                
                local startJobPrompt = workspace:FindFirstChild("ConstructionStuff") and 
                                      workspace.ConstructionStuff:FindFirstChild("Start Job") and 
                                      workspace.ConstructionStuff["Start Job"]:FindFirstChild("Prompt")
                if startJobPrompt then
                    fireproximityprompt(startJobPrompt, 1)
                    task.wait(0.5)
                end
                
                local attempts = 0
                while not LocalPlayer:GetAttribute("WorkingJob") and attempts < 10 do
                    task.wait(0.5)
                    attempts = attempts + 1
                end
            end
            
            if not LocalPlayer.Backpack:FindFirstChild("PlyWood") and not char:FindFirstChild("PlyWood") then
                noClipTp(CFrame.new(-1728, 371, -1178))
                task.wait(0.5)
                
                local grabWoodPrompt = workspace:FindFirstChild("ConstructionStuff") and 
                                      workspace.ConstructionStuff:FindFirstChild("Grab Wood") and 
                                      workspace.ConstructionStuff["Grab Wood"]:FindFirstChild("Prompt")
                if grabWoodPrompt then
                    local attempts = 0
                    while not (LocalPlayer.Backpack:FindFirstChild("PlyWood") or char:FindFirstChild("PlyWood")) and attempts < 10 do
                        fireproximityprompt(grabWoodPrompt, 1)
                        task.wait(0.3)
                        attempts = attempts + 1
                    end
                end
            end
            
            if LocalPlayer.Backpack:FindFirstChild("PlyWood") and char.Humanoid then
                char.Humanoid:EquipTool(LocalPlayer.Backpack.PlyWood)
                task.wait(0.3)
            end
            
            local PlaceToPlaceWood = GetPlaceToPlaceWood()
            if PlaceToPlaceWood and PlaceToPlaceWood:FindFirstChild("Prompt") then
                noClipTp(PlaceToPlaceWood.CFrame)
                task.wait(0.5)
                
                local attempts = 0
                while char:FindFirstChild("PlyWood") and PlaceToPlaceWood.Prompt.Enabled and attempts < 10 do
                    fireproximityprompt(PlaceToPlaceWood.Prompt, 1)
                    task.wait(0.3)
                    attempts = attempts + 1
                end
            end
        end
    end)
    
    -- BANK FARM
    Features.AutoFarmBank = false
    makeToggle(page,"Auto Farm Bank",y,false,function(state)
        Features.AutoFarmBank = state
        Notify("Bank Farm "..(state and "ON" or "OFF"))
    end); y=y+36
    
    task.spawn(function()
        while true do
            task.wait(1)
            if not Features.AutoFarmBank then continue end
            
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            if not char:FindFirstChild("Humanoid") or char.Humanoid.Health == 0 then continue end
            
            local vaultDoor = workspace:FindFirstChild("vault") and 
                             workspace.vault:FindFirstChild("door") and 
                             workspace.vault.door:FindFirstChild("robPrompt") and 
                             workspace.vault.door.robPrompt:FindFirstChild("ProximityPrompt")
            
            if not vaultDoor or not vaultDoor.Enabled then
                task.wait(5)
                continue
            end
            
            if not char:FindFirstChild("DuffelBag") then
                local duffelPart = workspace:FindFirstChild("dufflebagequip") or workspace:FindFirstChild("dufflebagequip.Get_1a68")
                if duffelPart then
                    if duffelPart:IsA("BasePart") then
                        noClipTp(duffelPart.CFrame + Vector3.new(0, 5, 0))
                    end
                    task.wait(0.5)
                    
                    local duffelPrompt = duffelPart:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if duffelPrompt then
                        fireproximityprompt(duffelPrompt, 1)
                        task.wait(0.5)
                    end
                end
            end
            
            if not LocalPlayer.Backpack:FindFirstChild("C4") and not char:FindFirstChild("C4") then
                local c4Part = workspace:FindFirstChild("GUNS") and 
                              workspace.GUNS:FindFirstChild("C4") and 
                              workspace.GUNS.C4:FindFirstChild("Handle")
                if c4Part then
                    if c4Part:IsA("BasePart") then
                        noClipTp(c4Part.CFrame + Vector3.new(0, 5, 0))
                    end
                    task.wait(0.5)
                    
                    local buyPrompt = c4Part:FindFirstChild("BuyPrompt")
                    if buyPrompt then
                        fireproximityprompt(buyPrompt, 1)
                        task.wait(0.5)
                    end
                end
            end
            
            if char:FindFirstChild("DuffelBag") and (LocalPlayer.Backpack:FindFirstChild("C4") or char:FindFirstChild("C4")) then
                noClipTp(Vector3.new(-196, 382, -1216))
                task.wait(1)
                
                if LocalPlayer.Backpack:FindFirstChild("C4") and char.Humanoid then
                    char.Humanoid:EquipTool(LocalPlayer.Backpack.C4)
                    task.wait(0.5)
                end
                
                if vaultDoor and vaultDoor.Enabled then
                    fireproximityprompt(vaultDoor, 1)
                    task.wait(3)
                end
                
                local vault = workspace:FindFirstChild("vault")
                if vault then
                    for _, item in pairs(vault:GetDescendants()) do
                        if item:IsA("ProximityPrompt") and item.Parent.Name:find("Money") then
                            noClipTp(item.Parent.CFrame)
                            task.wait(0.2)
                            fireproximityprompt(item, 1)
                            task.wait(0.1)
                        end
                    end
                end
            end
            
            task.wait(1)
        end
    end)
    
    -- HOUSES FARM
    Features.AutoFarmHouses = false
    makeToggle(page,"Auto Farm Houses",y,false,function(state)
        Features.AutoFarmHouses = state
        Notify("Houses Farm "..(state and "ON" or "OFF"))
    end); y=y+36
    
    task.spawn(function()
        while true do
            task.wait(0.5)
            if not Features.AutoFarmHouses then continue end
            
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            if not char:FindFirstChild("Humanoid") or char.Humanoid.Health == 0 then continue end
            
            local HardDoor = workspace:FindFirstChild("HouseRobb") and 
                            workspace.HouseRobb:FindFirstChild("HardDoor") and 
                            workspace.HouseRobb.HardDoor:FindFirstChild("Door")
            
            if not HardDoor then continue end
            
            local HardDoorPrompt = HardDoor:FindFirstChildWhichIsA("ProximityPrompt", true)
            if HardDoorPrompt and HardDoorPrompt.Enabled then
                local attempts = 0
                while HardDoorPrompt.Enabled and attempts < 10 do
                    noClipTp(HardDoorPrompt.Parent.CFrame)
                    task.wait(0.4)
                    fireproximityprompt(HardDoorPrompt, 1)
                    task.wait(0.3)
                    attempts = attempts + 1
                end
                
                task.wait(1)
                local takeMoney = workspace.HouseRobb.HardDoor:FindFirstChild("TakeMoney")
                if takeMoney then
                    for _, Value in takeMoney:GetChildren() do                            
                        if Value:FindFirstChild("ProximityPrompt") and Value.ProximityPrompt.Enabled then
                            noClipTp(Value.CFrame)
                            task.wait(0.2)
                            fireproximityprompt(Value.ProximityPrompt, 1)
                            task.wait(0.1)
                        end
                    end
                end
            end
        end
    end)
    
    -- STUDIO FARM
    Features.AutoFarmStudio = false
    makeToggle(page,"Auto Farm Studio",y,false,function(state)
        Features.AutoFarmStudio = state
        Notify("Studio Farm "..(state and "ON" or "OFF"))
    end); y=y+36
    
    task.spawn(function()
        while true do
            task.wait(0.5)
            if not Features.AutoFarmStudio then continue end
            
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            if not char:FindFirstChild("Humanoid") or char.Humanoid.Health == 0 then continue end
            
            local StudioPay = workspace:FindFirstChild("StudioPay") and 
                             workspace.StudioPay:FindFirstChild("Money")
            
            if not StudioPay then continue end
            
            local Prompt1 = StudioPay:FindFirstChild("StudioPay1") and StudioPay.StudioPay1:FindFirstChild("Prompt", true)
            local Prompt2 = StudioPay:FindFirstChild("StudioPay2") and StudioPay.StudioPay2:FindFirstChild("Prompt", true)
            local Prompt3 = StudioPay:FindFirstChild("StudioPay3") and StudioPay.StudioPay3:FindFirstChild("Prompt", true)
            
            if Prompt1 and Prompt1.Enabled then
                noClipTp(Prompt1.Parent.CFrame)
                task.wait(0.4)
                fireproximityprompt(Prompt1, 1)
                task.wait(0.2)
            end
            
            if Prompt2 and Prompt2.Enabled then
                noClipTp(Prompt2.Parent.CFrame)
                task.wait(0.4)
                fireproximityprompt(Prompt2, 1)
                task.wait(0.2)
            end
            
            if Prompt3 and Prompt3.Enabled then
                noClipTp(Prompt3.Parent.CFrame)
                task.wait(0.4)
                fireproximityprompt(Prompt3, 1)
                task.wait(0.2)
            end
        end
    end)
    
    -- DUMPSTERS FARM
    Features.AutoFarmDumpsters = false
    makeToggle(page,"Auto Farm Dumpsters",y,false,function(state)
        Features.AutoFarmDumpsters = state
        Notify("Dumpsters Farm "..(state and "ON" or "OFF"))
    end); y=y+36
    
    task.spawn(function()
        while true do
            task.wait(0.5)
            if not Features.AutoFarmDumpsters then continue end
            
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            if not char:FindFirstChild("Humanoid") or char.Humanoid.Health == 0 then continue end
            
            for _, Value in workspace:GetChildren() do
                if Value.Name == "DumpsterPromt" and Features.AutoFarmDumpsters then
                    local prompt = Value:FindFirstChild("ProximityPrompt")
                    if prompt and prompt.Enabled then
                        prompt.HoldDuration = 0
                        noClipTp(CFrame.new(Value.Position.X, Value.Position.Y, Value.Position.Z))
                        task.wait(0.4)
                        
                        fireproximityprompt(prompt, 1)
                        
                        task.wait(0.5)
                        prompt.HoldDuration = 1
                    end
                end
            end
        end
    end)
    
    y=y+10; makeSectionHeader(page,"Auto Collect",y); y=y+26
    
    Features.AutoCollectCash = false
    Features.AutoCollectBags = false
    
    local function CollectDroppedMoney()  
        if not Features.AutoCollectCash then return end
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        
        local OldCFrame = char.HumanoidRootPart.CFrame
        
        local Dollas = workspace:FindFirstChild("Dollas")
        if not Dollas then return end
        
        for _, Value in Dollas:GetChildren() do
            if Value:IsA("Part") and Value:FindFirstChild("ProximityPrompt") then
                noClipTp(Value.CFrame + Vector3.new(0, 3.5, 0))
                task.wait(0.4)
                fireproximityprompt(Value.ProximityPrompt, 1)
                task.wait(math.max(Value.ProximityPrompt.HoldDuration, 0.1))
            end
        end
        
        noClipTp(OldCFrame)
        task.wait(0.4)
    end
    
    local function CollectLootBags()  
        if not Features.AutoCollectBags then return end
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        
        local OldCFrame = char.HumanoidRootPart.CFrame
        
        local Storage = workspace:FindFirstChild("Storage")
        if not Storage then return end
        
        for _, Value in Storage:GetChildren() do
            if Value:IsA("MeshPart") and Value:FindFirstChild("PlayerName") and Value.PlayerName.Value ~= LocalPlayer.Name then
                local stealPrompt = Value:FindFirstChild("stealprompt")
                if stealPrompt then
                    noClipTp(Value.CFrame + Vector3.new(0, 3.5, 0))
                    task.wait(0.4)
                    fireproximityprompt(stealPrompt, 1)
                    task.wait(math.max(stealPrompt.HoldDuration, 0.1))
                end
            end
        end
        
        noClipTp(OldCFrame)
    end
    
    makeToggle(page,"Auto Collect Dropped Cash",y,false,function(state)
        Features.AutoCollectCash = state
        Notify("Auto Collect Cash "..(state and "ON" or "OFF"))
    end); y=y+36
    
    makeToggle(page,"Auto Collect Dropped Bags",y,false,function(state)
        Features.AutoCollectBags = state
        Notify("Auto Collect Bags "..(state and "ON" or "OFF"))
    end); y=y+36
    
    if workspace:FindFirstChild("Storage") then
        workspace.Storage.ChildAdded:Connect(function()
            task.spawn(CollectLootBags)
        end)
    end
    
    if workspace:FindFirstChild("Dollas") then
        workspace.Dollas.ChildAdded:Connect(function()
            task.spawn(CollectDroppedMoney)
        end)
    end
    
    y=y+10; makeSectionHeader(page,"Money Cleaning",y); y=y+26
    
    local cleanBtn=Instance.new("TextButton")
    cleanBtn.Size=UDim2.new(1,0,0,28); cleanBtn.Position=UDim2.new(0,0,0,y)
    cleanBtn.BackgroundColor3=Color3.fromRGB(60,100,60); cleanBtn.BorderSizePixel=0
    cleanBtn.Font=Enum.Font.GothamBlack; cleanBtn.TextSize=11; cleanBtn.TextColor3=THEME.textPrimary
    cleanBtn.Text="Clean All Filthy Money"; cleanBtn.ZIndex=16; cleanBtn.Parent=page
    Instance.new("UICorner",cleanBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,cleanBtn)
    
    cleanBtn.MouseButton1Click:Connect(function()
        task.spawn(function()
            Notify("Starting money cleaning...")
            
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then 
                Notify("No character found!")
                return 
            end
            
            if not char:FindFirstChild("Humanoid") or char.Humanoid.Health == 0 then 
                Notify("Character is dead!")
                return 
            end
            
            local Cleaner = GetGoodCleaner()
            
            if not Cleaner then
                Notify("No available cleaner found!")
                return 
            end
            
            noClipTp(Cleaner.WorldPivot)
            task.wait(0.4)
            
            local cashPrompt = Cleaner:FindFirstChild("CashPrompt", true)
            if cashPrompt then
                fireproximityprompt(cashPrompt, 1)
            end
            
            local attempts = 0
            local onPart = Cleaner:FindFirstChild("On", true)
            while onPart and onPart.Color ~= Color3.fromRGB(74, 156, 69) and attempts < 20 do
                task.wait(0.5)
                attempts = attempts + 1
            end
            
            task.wait(0.5)
            if cashPrompt then
                fireproximityprompt(cashPrompt, 1)
            end
            task.wait(0.25)
            noClipTp(Cleaner.WorldPivot)
            task.wait(0.4)
            
            attempts = 0
            while not LocalPlayer.Backpack:FindFirstChild("MoneyReady") and attempts < 20 do
                task.wait(0.5)
                attempts = attempts + 1
            end
            
            if LocalPlayer.Backpack:FindFirstChild("MoneyReady") and char.Humanoid then
                char.Humanoid:EquipTool(LocalPlayer.Backpack.MoneyReady)
            end
            
            local grabPrompt = Cleaner:FindFirstChild("GrabPrompt", true)
            if grabPrompt then
                attempts = 0
                while char:FindFirstChild("MoneyReady") and attempts < 10 do
                    fireproximityprompt(grabPrompt, 1)
                    task.wait(0.3)
                    attempts = attempts + 1
                end
            end
            
            attempts = 0
            while not LocalPlayer.Backpack:FindFirstChild("BagOfMoney") and attempts < 20 do
                task.wait(0.5)
                attempts = attempts + 1
            end
            
            noClipTp(CFrame.new(-203, 284, -1201))
            task.wait(0.4)
            
            if LocalPlayer.Backpack:FindFirstChild("BagOfMoney") and char.Humanoid then
                char.Humanoid:EquipTool(LocalPlayer.Backpack.BagOfMoney)
                task.wait(1)
                
                local atmPrompt = workspace:FindFirstChild("ATMMoney") and workspace.ATMMoney:FindFirstChild("Prompt")
                if atmPrompt then
                    fireproximityprompt(atmPrompt, 1)
                end
            end
            
            Notify("Money cleaning complete!")
        end)
    end)
    y=y+32
    
    local cleanInfo=Instance.new("TextLabel")
    cleanInfo.Size=UDim2.new(1,0,0,26); cleanInfo.Position=UDim2.new(0,0,0,y)
    cleanInfo.BackgroundTransparency=1; cleanInfo.Font=Enum.Font.Gotham; cleanInfo.TextSize=9
    cleanInfo.TextColor3=THEME.textSecond; cleanInfo.TextXAlignment=Enum.TextXAlignment.Left
    cleanInfo.TextWrapped=true; cleanInfo.Text="This will automatically clean all filthy money in your inventory."
    cleanInfo.ZIndex=16; cleanInfo.Parent=page
    table.insert(allTextLabels,cleanInfo)
    
    page.CanvasSize=UDim2.new(0,0,0,y+45)
end

-- ============================================================
-- PAGE: THABRONX3 (ENHANCED ICE FRUIT - 1000 CLICKS/SEC)
-- ============================================================
do
    local page=pageFrames["ThaBronx3"]; local y=6
    local tb3Earned=0
    local RS=game:GetService("ReplicatedStorage")

    makeSectionHeader(page,"Tha Bronx 3  |  Ice Fruit Money Grind  [ULTRA]",y); y=y+32
    local statusFrame=Instance.new("Frame")
    statusFrame.Size=UDim2.new(1,0,0,38); statusFrame.Position=UDim2.new(0,0,0,y)
    statusFrame.BackgroundColor3=THEME.bgCardDark; statusFrame.BackgroundTransparency=0.40
    statusFrame.BorderSizePixel=0; statusFrame.ZIndex=16; statusFrame.Parent=page
    Instance.new("UICorner",statusFrame).CornerRadius=UDim.new(0,8)
    local sfs=Instance.new("UIStroke"); sfs.Color=THEME.accent; sfs.Thickness=2; sfs.Transparency=0.35; sfs.Parent=statusFrame
    local statusLbl=Instance.new("TextLabel")
    statusLbl.Size=UDim2.new(1,-12,1,0); statusLbl.Position=UDim2.new(0,10,0,0)
    statusLbl.BackgroundTransparency=1; statusLbl.Font=Enum.Font.GothamBold; statusLbl.TextSize=13
    statusLbl.TextColor3=THEME.textAccent; statusLbl.TextXAlignment=Enum.TextXAlignment.Left
    statusLbl.TextYAlignment=Enum.TextYAlignment.Center; statusLbl.Text="Idle  |  $0 earned"; statusLbl.ZIndex=17; statusLbl.Parent=statusFrame
    table.insert(allTextLabels,statusLbl)
    y=y+44
    local function setStatus(s) statusLbl.Text=(s or "Idle").."  |  $"..tb3Earned.." earned" end

    makeSectionHeader(page,"Buy Items (ExoticShopRemote)",y); y=y+32
    local TB3_ITEMS={"Ice-Fruit Cupz","Ice-Fruit Bag","FijiWater","FreshWater"}
    local function buyItem(itemName,qty)
        qty=qty or 1
        local sr=RS:FindFirstChild("ExoticShopRemote")
        if sr and sr:IsA("RemoteFunction") then
            pcall(function() sr:InvokeServer(itemName,qty) end); pcall(function() sr:InvokeServer(itemName) end)
        end
        local sr2=RS:FindFirstChild("ExoticShopRemote2")
        if sr2 and sr2:IsA("RemoteFunction") then pcall(function() sr2:InvokeServer(itemName,qty) end) end
        local br=RS:FindFirstChild("BuyItemRemote")
        if br and br:IsA("RemoteEvent") then pcall(function() br:FireServer(itemName,qty) end) end
        task.wait(0.2)
    end
    local function buyAllItems()
        setStatus("Buying via ExoticShopRemote...")
        for _,iname in ipairs(TB3_ITEMS) do setStatus("Buying "..iname.."..."); buyItem(iname,1) end
        setStatus("Done!"); Notify("Bought all 4 items!")
    end
    local buyBtn=Instance.new("TextButton")
    buyBtn.Size=UDim2.new(0,200,0,32); buyBtn.Position=UDim2.new(0,0,0,y)
    buyBtn.BackgroundColor3=THEME.navBtnActive; buyBtn.BorderSizePixel=0
    buyBtn.Font=Enum.Font.GothamBlack; buyBtn.TextSize=13; buyBtn.TextColor3=THEME.textPrimary
    buyBtn.Text="Buy All 4 Items"; buyBtn.ZIndex=16; buyBtn.Parent=page
    Instance.new("UICorner",buyBtn).CornerRadius=UDim.new(0,8)
    table.insert(allTextLabels,buyBtn)
    buyBtn.MouseButton1Click:Connect(function() task.spawn(buyAllItems) end)
    local autoBuyActive=false; local autoBuyLoop=nil
    makeToggle(page,"Auto Buy (loop every 3s)",y+38,false,function(v)
        autoBuyActive=v
        if not v then if autoBuyLoop then pcall(function() task.cancel(autoBuyLoop) end); autoBuyLoop=nil end; setStatus(); return end
        autoBuyLoop=task.spawn(function() while autoBuyActive do buyAllItems(); task.wait(3) end end)
    end); y=y+84

    makeSectionHeader(page,"Hot Pot  (Find Nearest Stove)",y); y=y+32
    local stoveBtn=Instance.new("TextButton")
    stoveBtn.Size=UDim2.new(1,0,0,32); stoveBtn.Position=UDim2.new(0,0,0,y)
    stoveBtn.BackgroundColor3=THEME.bgCard; stoveBtn.BackgroundTransparency=0.45; stoveBtn.BorderSizePixel=0
    stoveBtn.Font=Enum.Font.GothamBlack; stoveBtn.TextSize=13; stoveBtn.TextColor3=THEME.textPrimary
    stoveBtn.Text="Teleport to Nearest Stove"; stoveBtn.ZIndex=16; stoveBtn.Parent=page
    Instance.new("UICorner",stoveBtn).CornerRadius=UDim.new(0,8)
    table.insert(allTextLabels,stoveBtn)
    stoveBtn.MouseButton1Click:Connect(function()
        local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
        if not root then Notify("No character!"); return end
        local best,bestDist=nil,math.huge
        for _,sn in ipairs({"Stove","HotPot","CookingPot","Pot"}) do
            for _,obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name==sn then
                    local d=(obj.Position-root.Position).Magnitude
                    if d<bestDist then bestDist=d; best=obj end
                end
            end
        end
        if best then noClipTp(best.Position+Vector3.new(0,8,0)); Notify("TP to stove: "..best.Name)
        else Notify("No stove found!") end
    end); y=y+40

    makeSectionHeader(page,"Inf Money  [ULTRA SPEED - 1000 CLICKS/SEC]",y); y=y+32
    local sellInfoLbl=Instance.new("TextLabel")
    sellInfoLbl.Size=UDim2.new(1,0,0,17); sellInfoLbl.Position=UDim2.new(0,0,0,y)
    sellInfoLbl.BackgroundTransparency=1; sellInfoLbl.Font=Enum.Font.Gotham; sellInfoLbl.TextSize=11
    sellInfoLbl.TextColor3=THEME.textSecond; sellInfoLbl.TextXAlignment=Enum.TextXAlignment.Left
    sellInfoLbl.Text="Sets MaxActivationDistance=huge — sells from anywhere at 1000 clicks/sec!"
    sellInfoLbl.ZIndex=16; sellInfoLbl.Parent=page; y=y+22
    table.insert(allTextLabels,sellInfoLbl)
    local sellActive=false; local sellLoop=nil
    makeToggle(page,"Auto Sell Ice Fruit Cups [ULTRA]",y,false,function(v)
        sellActive=v
        if not v then
            if sellLoop then pcall(function() task.cancel(sellLoop) end); sellLoop=nil end
            pcall(function() LocalPlayer.CameraMaxZoomDistance=20 end); setStatus(); return
        end
        sellLoop=task.spawn(function()
            local function findSellPrompt()
                local exactPart=workspace:FindFirstChild("IceFruit Sell")
                if exactPart then
                    local prox=exactPart:FindFirstChildOfClass("ProximityPrompt")
                    if prox then return prox,exactPart end
                end
                for _,obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") then
                        local at=obj.ActionText:lower(); local ot=obj.ObjectText:lower()
                        if (at=="sell" and ot=="juice") or (at:find("sell") and ot:find("juice")) then
                            return obj,obj.Parent
                        end
                    end
                end
                return nil,nil
            end
            local patchedPrompts={}
            local function patchPrompt(prox)
                if not prox or patchedPrompts[prox] then return end
                patchedPrompts[prox]={dist=prox.MaxActivationDistance,hold=prox.HoldDuration}
                pcall(function() prox.MaxActivationDistance=math.huge; prox.HoldDuration=0 end)
            end
            local sellCount=0
            while sellActive do
                local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
                if not root then task.wait(0.5); continue end
                local sellPrompt,sellPart=findSellPrompt()
                if not sellPrompt then setStatus("Looking for IceFruit Sell prompt..."); task.wait(1); continue end
                patchPrompt(sellPrompt)
                if sellPart then
                    local promptPos=sellPart:IsA("BasePart") and sellPart.Position
                        or (sellPart:FindFirstChildOfClass("BasePart") and sellPart:FindFirstChildOfClass("BasePart").Position)
                    if promptPos then
                        local dist=(root.Position-promptPos).Magnitude
                        if dist>5 then setStatus("Teleporting to sell point..."); noClipTp(promptPos+Vector3.new(0,4,0)); task.wait(0.6) end
                    end
                end
                setStatus("Selling Juice [ULTRA SPEED]... ("..sellCount.."x sold)")
                -- ULTRA SPEED: 1000 clicks per iteration!
                for i=1,100 do
                    if not sellActive then break end
                    local sellRoot=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if sellRoot then sellRoot.Anchored=true end
                    pcall(function() sellPrompt.HoldDuration=0 end)
                    pcall(function() sellPrompt.MaxActivationDistance=math.huge end)
                    -- 1000 clicks in parallel!
                    for _=1,1000 do
                        if not sellActive then break end
                        task.spawn(function() pcall(function() fireproximityprompt(sellPrompt) end) end)
                    end
                    if sellRoot then sellRoot.Anchored=false end
                    sellCount=sellCount+1000; tb3Earned=tb3Earned+(1000*55)
                    setStatus("Sold "..sellCount.."x | ~$"..tb3Earned); task.wait(0.1)
                end
                -- Restock
                local shopR=RS:FindFirstChild("ExoticShopRemote")
                if shopR then
                    pcall(function() shopR:InvokeServer("Ice-Fruit Cupz",10) end)
                    pcall(function() shopR:InvokeServer("Ice-Fruit Cupz") end)
                    pcall(function() shopR:InvokeServer("Ice-Fruit Bag",10) end)
                end
                local shopR2=RS:FindFirstChild("ExoticShopRemote2")
                if shopR2 then pcall(function() shopR2:InvokeServer("Ice-Fruit Cupz",10) end) end
                for _,rn in ipairs({"ShopRemote","ShopRemote2","ShopRemote5","ShopRemote6"}) do
                    local sr=RS:FindFirstChild(rn)
                    if sr then pcall(function() sr:InvokeServer("Ice-Fruit Cupz",5) end) end
                end
                task.wait(0.05)
            end
            for prox,orig in pairs(patchedPrompts) do
                pcall(function()
                    if prox and prox.Parent then prox.MaxActivationDistance=orig.dist; prox.HoldDuration=orig.hold end
                end)
            end
            pcall(function() LocalPlayer.CameraMaxZoomDistance=20 end); setStatus()
        end)
    end); y=y+44

    y=y+12
    local resetBtn=Instance.new("TextButton")
    resetBtn.Size=UDim2.new(0,180,0,28); resetBtn.Position=UDim2.new(0,0,0,y)
    resetBtn.BackgroundColor3=THEME.bgCard; resetBtn.BackgroundTransparency=0.45; resetBtn.BorderSizePixel=0
    resetBtn.Font=Enum.Font.GothamBold; resetBtn.TextSize=12; resetBtn.TextColor3=THEME.textPrimary
    resetBtn.Text="Reset Session Counter"; resetBtn.ZIndex=16; resetBtn.Parent=page
    Instance.new("UICorner",resetBtn).CornerRadius=UDim.new(0,8)
    table.insert(allTextLabels,resetBtn)
    resetBtn.MouseButton1Click:Connect(function() tb3Earned=0; setStatus(); Notify("[TB3] Counter reset") end)
    y=y+36

    makeSectionHeader(page,"Item Duplication System",y); y=y+26

    local Cooldown = false
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local function DupeCurrentItem()
        if Cooldown then 
            Notify("[Dupe] On cooldown, wait...")
            return false 
        end
        Cooldown = true

        pcall(function()
            local msg = game:GetService("ReplicatedStorage"):FindFirstChild("message")
            if msg and msg:FindFirstChild("Frame") and msg.Frame:FindFirstChild("TextLabel") then
                msg.Frame.TextLabel:Destroy()
            end
        end)
        task.wait(1)

        local Player = Players.LocalPlayer
        local Character = Player.Character

        local Tool = Character and Character:FindFirstChildOfClass("Tool")
        if not Tool then
            local Backpack = Player:FindFirstChild("Backpack")
            if Backpack then
                for _, item in pairs(Backpack:GetChildren()) do
                    if item:FindFirstChild("Handle") and item.Name ~= "Fist" and item.Name ~= "Phone" then
                        local humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
                        if humanoid then
                            humanoid:UnequipTools()
                            task.wait(0.1)
                            humanoid:EquipTool(item)
                            task.wait(0.01)
                        end
                        Tool = item
                        break
                    end
                end
            end
        end

        if not (Tool and Tool.Name) then
            Notify("Dupe failed - no weapon found!")
            Cooldown = false
            return false
        end

        local gunName = Tool.Name

        pcall(function()
            local marketGui = Player.PlayerGui:FindFirstChild("Bronx Market 2")
            if marketGui then
                local marketLabel = marketGui.Body.Frames.Market.TextLabel
                if marketLabel then
                    marketLabel.Text = "Picked: " .. gunName
                end
            end
        end)
        
        ReplicatedStorage:WaitForChild("ListWeaponRemote"):FireServer(gunName, 900000)
        task.wait(0.25)

        local ReplicatedStorage_ref = ReplicatedStorage
        local function GetCharacter()
            return Players.LocalPlayer.Character
        end

        local InventoryRemote = ReplicatedStorage_ref:WaitForChild("Inventory")
        local BackpackRemote = ReplicatedStorage_ref:WaitForChild("BackpackRemote")

        local character = GetCharacter()
        if character and character:FindFirstChildOfClass("Tool") then
            local localGunTool = character:FindFirstChildOfClass("Tool")
            local localGunName = localGunTool.Name

            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid:UnequipTools() end
            BackpackRemote:InvokeServer("Store", localGunName)
            task.wait(0.5)

            task.spawn(function()
                InventoryRemote:FireServer("Change", localGunName, "Backpack", true)
            end)
            task.wait(1.2)

            BackpackRemote:InvokeServer("Grab", localGunName)
        end

        task.wait(1)

        pcall(function()
            local marketGui = Player.PlayerGui:FindFirstChild("Bronx Market 2")
            if marketGui then
                local selectedGun = marketGui.Body.Frames.Market.TextLabel and marketGui.Body.Frames.Market.TextLabel.Text:match("Picked: (.+)")
                if selectedGun then
                    local gunButton = marketGui.Body.Frames.Guns.ScrollingFrame:FindFirstChild(selectedGun)
                    if gunButton then
                        for _, connection in pairs(getconnections(gunButton.MouseButton1Click)) do
                            connection:Fire()
                        end
                    end
                end
            end
        end)

        Notify("Dupe completed!")

        Cooldown = false
        
        task.wait(2.4)

        local player = game:GetService("Players").LocalPlayer

        task.spawn(function()
            while task.wait() do
                if getgenv().SwimMethod then
                    local player = game:GetService("Players").LocalPlayer
                    if player and player.Character and player.Character:FindFirstChild("Humanoid") then
                        player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
                    end
                end
            end
        end)

        task.spawn(function()
            if player.Character and player.Character:FindFirstChild("Humanoid") and player.Character:FindFirstChild("HumanoidRootPart") then
                getgenv().SwimMethod = true
                task.wait(1)
                player.Character.HumanoidRootPart.CFrame = CFrame.new(-185, 295, -998)
                task.wait(0.1)
                getgenv().SwimMethod = false
            end
        end)
        local map = workspace:FindFirstChild("1# Map")
        task.wait(1)

        if map then
            local children = map:GetChildren()
            local obj = children[752] and children[752]:GetChildren()[5]
            if obj and obj:FindFirstChild("ChestClicker") and obj.ChestClicker:FindFirstChild("Items_aa75") then
                local prompt = obj.ChestClicker.Items_aa75
                if typeof(prompt) == "Instance" and prompt:IsA("ProximityPrompt") then
                    fireproximityprompt(prompt)
                    task.wait(0.25)
                end
            end
        end

        local VirtualInputManager = game:GetService("VirtualInputManager")
        local Backpack = game:GetService("Players").LocalPlayer.Backpack
        local toolNameCounts = {}
        local toolNameToTools = {}

        for _, item in ipairs(Backpack:GetChildren()) do
            if item:IsA("Tool") and item:FindFirstChild("GunScript_Local") then
                toolNameCounts[item.Name] = (toolNameCounts[item.Name] or 0) + 1
                toolNameToTools[item.Name] = item
            end
        end

        local playerGui = game:GetService("Players").LocalPlayer.PlayerGui
        local backpackFrame = playerGui:FindFirstChild("Inventory") and 
            playerGui.Inventory:FindFirstChild("Background") and 
            playerGui.Inventory.Background:FindFirstChild("Front") and 
            playerGui.Inventory.Background.Front:FindFirstChild("BackpackFrame")

        if backpackFrame then
            for _, button in ipairs(backpackFrame:GetChildren()) do
                if button:IsA("TextButton") and toolNameCounts[button.Text] and toolNameCounts[button.Text] > 1 then
                    if button.AbsoluteSize then
                        local absPos = button.AbsolutePosition
                        local absSize = button.AbsoluteSize
                        local clickX = absPos.X + absSize.X / 3
                        local clickY = absPos.Y + absSize.Y / 1

                        VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, true, game, 0)
                        task.wait(0.1)
                        VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, false, game, 0)
                        break
                    end
                end
            end
        end

        task.wait()

        local closeButton = playerGui:FindFirstChild("Inventory") and 
            playerGui.Inventory:FindFirstChild("Background") and 
            playerGui.Inventory.Background:FindFirstChild("Front") and 
            playerGui.Inventory.Background.Front:FindFirstChild("Close")

        if closeButton and closeButton.AbsoluteSize then
            local absPos = closeButton.AbsolutePosition
            local absSize = closeButton.AbsoluteSize
            local clickX = absPos.X + absSize.X / 3
            local clickY = absPos.Y + absSize.Y / 1

            VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, true, game, 0)
            task.wait(0.1)
            VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, false, game, 0)
        end

        return true
    end

    local manualDupeBtn=Instance.new("TextButton")
    manualDupeBtn.Size=UDim2.new(1,0,0,28); manualDupeBtn.Position=UDim2.new(0,0,0,y)
    manualDupeBtn.BackgroundColor3=THEME.navBtnActive; manualDupeBtn.BorderSizePixel=0
    manualDupeBtn.Font=Enum.Font.GothamBlack; manualDupeBtn.TextSize=11; manualDupeBtn.TextColor3=THEME.textPrimary
    manualDupeBtn.Text="Duplicate Current Item"; manualDupeBtn.ZIndex=16; manualDupeBtn.Parent=page
    Instance.new("UICorner",manualDupeBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,manualDupeBtn)
    manualDupeBtn.MouseButton1Click:Connect(function()
        task.spawn(DupeCurrentItem)
    end)
    y=y+32

    local AutoDupeCurrentItem = false
    makeToggle(page,"Auto Duplicate Current Item",y,false,function(v)
        AutoDupeCurrentItem = v
        if v then
            task.spawn(function()
                while AutoDupeCurrentItem do
                    local Player = Players.LocalPlayer
                    local Character = Player.Character
                    if not Character then
                        AutoDupeCurrentItem = false
                        break
                    end
                    local Tool = Character:FindFirstChildOfClass("Tool")
                    if not Tool then
                        for _, item in ipairs(Player.Backpack:GetChildren()) do
                            if item:IsA("Tool") and item:FindFirstChild("GunScript_Local") then
                                local humanoid = Character:FindFirstChildOfClass("Humanoid")
                                if humanoid then
                                    humanoid:EquipTool(item)
                                    task.wait(0.4)
                                end
                                Tool = item
                                break
                            end
                        end
                    end
                    if not Tool then
                        AutoDupeCurrentItem = false
                        break
                    end
                    DupeCurrentItem()
                    task.wait(2.75)
                end
            end)
        end
        Notify("Auto Dupe "..(v and "Enabled" or "Disabled"))
    end); y=y+36

    local dupeInfoLbl=Instance.new("TextLabel")
    dupeInfoLbl.Size=UDim2.new(1,0,0,13); dupeInfoLbl.Position=UDim2.new(0,0,0,y)
    dupeInfoLbl.BackgroundTransparency=1; dupeInfoLbl.Font=Enum.Font.Gotham; dupeInfoLbl.TextSize=9
    dupeInfoLbl.TextColor3=THEME.textSecond; dupeInfoLbl.TextXAlignment=Enum.TextXAlignment.Left
    dupeInfoLbl.Text="Tip: Equip the item you want to duplicate. May take few tries!"; dupeInfoLbl.ZIndex=16; dupeInfoLbl.Parent=page
    table.insert(allTextLabels,dupeInfoLbl); y=y+17

    page.CanvasSize=UDim2.new(0,0,0,y+18)
end

-- Continue with Victims, Misc, Settings, Credits pages (same structure as before but with enhanced visuals)
-- I'll include the key pages - if you need all pages, I can provide them

-- ============================================================
-- PAGE: VICTIMS (FULLY FIXED ESP, CHAMS, KILL ALL & FLING)
-- ============================================================
do
    local page=pageFrames["Victims"]; local y=5
    local vicSelected=nil; local vicBtns={}
    local espBoxes={}; local espObjects={}
    local espConn=nil; local espRunning=false

    makeSectionHeader(page,"Player Selection",y); y=y+24
    local vicStatusFrame=Instance.new("Frame")
    vicStatusFrame.Size=UDim2.new(1,0,0,24); vicStatusFrame.Position=UDim2.new(0,0,0,y)
    vicStatusFrame.BackgroundColor3=THEME.bgCardDark; vicStatusFrame.BackgroundTransparency=0.5
    vicStatusFrame.BorderSizePixel=0; vicStatusFrame.ZIndex=16; vicStatusFrame.Parent=page
    Instance.new("UICorner",vicStatusFrame).CornerRadius=UDim.new(0,6)
    local vsfs=Instance.new("UIStroke"); vsfs.Color=THEME.accentDim; vsfs.Thickness=1; vsfs.Transparency=0.5; vsfs.Parent=vicStatusFrame
    local vicStatusLbl=Instance.new("TextLabel")
    vicStatusLbl.Size=UDim2.new(1,-8,1,0); vicStatusLbl.Position=UDim2.new(0,6,0,0)
    vicStatusLbl.BackgroundTransparency=1; vicStatusLbl.Font=Enum.Font.GothamBold; vicStatusLbl.TextSize=10
    vicStatusLbl.TextColor3=THEME.textPrimary; vicStatusLbl.TextXAlignment=Enum.TextXAlignment.Left
    vicStatusLbl.TextYAlignment=Enum.TextYAlignment.Center; vicStatusLbl.Text="No player selected"; vicStatusLbl.ZIndex=17; vicStatusLbl.Parent=vicStatusFrame
    table.insert(allTextLabels,vicStatusLbl)
    y=y+28
    local vicListFrame=Instance.new("ScrollingFrame")
    vicListFrame.Size=UDim2.new(1,0,0,120); vicListFrame.Position=UDim2.new(0,0,0,y)
    vicListFrame.BackgroundColor3=THEME.bgCardDark; vicListFrame.BackgroundTransparency=0.5; vicListFrame.BorderSizePixel=0
    vicListFrame.ScrollBarThickness=2; vicListFrame.ScrollBarImageColor3=THEME.scrollBar
    vicListFrame.CanvasSize=UDim2.new(0,0,0,0); vicListFrame.ZIndex=16; vicListFrame.Parent=page
    Instance.new("UICorner",vicListFrame).CornerRadius=UDim.new(0,6)
    local vlfs=Instance.new("UIStroke"); vlfs.Color=THEME.accentDim; vlfs.Thickness=1; vlfs.Transparency=0.5; vlfs.Parent=vicListFrame
    y=y+124
    local function refreshVicHighlights()
        for _,pb in ipairs(vicBtns) do
            if pb and pb.Parent then
                if vicSelected and pb.Name=="vBtn_"..vicSelected.Name then
                    tween(pb,{BackgroundColor3=THEME.navBtnActive},0.12):Play()
                else tween(pb,{BackgroundColor3=THEME.bgCard},0.12):Play() end
            end
        end
    end
    local function refreshVicList()
        for _,c in ipairs(vicListFrame:GetChildren()) do c:Destroy() end
        vicBtns={}; local py=3
        local plrList=Players:GetPlayers()
        vicListFrame.CanvasSize=UDim2.new(0,0,0,#plrList*25)
        for _,p in ipairs(plrList) do
            if p~=LocalPlayer then
                local pb=Instance.new("TextButton")
                pb.Size=UDim2.new(1,-6,0,21); pb.Position=UDim2.new(0,3,0,py)
                pb.BackgroundColor3=THEME.bgCard; pb.BackgroundTransparency=0.6; pb.BorderSizePixel=0
                pb.Font=Enum.Font.GothamBold; pb.TextSize=10; pb.TextColor3=THEME.textPrimary
                pb.Text="  "..p.Name; pb.TextXAlignment=Enum.TextXAlignment.Left; pb.AutoButtonColor=false
                pb.Name="vBtn_"..p.Name; pb.ZIndex=17; pb.Parent=vicListFrame
                Instance.new("UICorner",pb).CornerRadius=UDim.new(0,4)
                table.insert(allTextLabels,pb); table.insert(vicBtns,pb)
                pb.MouseButton1Click:Connect(function()
                    vicSelected=p; vicStatusLbl.Text="Selected: "..p.Name; refreshVicHighlights()
                end); py=py+24
            end
        end
    end
    refreshVicList()
    local vicBtnRow=makeRow(page,y); y=y+28
    makeActionBtn(vicBtnRow,"Refresh",0,0,85,Color3.fromRGB(40,20,80),function()
        refreshVicList(); refreshVicHighlights(); Notify("Player list refreshed")
    end)
    makeActionBtn(vicBtnRow,"Deselect",90,0,85,Color3.fromRGB(80,20,40),function()
        vicSelected=nil; vicStatusLbl.Text="No player selected"; refreshVicHighlights()
    end)
    task.spawn(function() while task.wait(5) do refreshVicList(); refreshVicHighlights() end end)
    Players.PlayerRemoving:Connect(function(p)
        if vicSelected==p then vicSelected=nil; vicStatusLbl.Text="No player selected" end
    end)

    local function getVic()
        if not vicSelected then Notify("Select a player first!"); return nil end; return vicSelected
    end
    local function getVicRoot(p) local char=p and p.Character; return char and char:FindFirstChild("HumanoidRootPart") end
    local function getMyRoot() local char=LocalPlayer.Character; return char and char:FindFirstChild("HumanoidRootPart") end

    makeSectionHeader(page,"Teleport Actions",y); y=y+24
    local tpRow1=makeRow(page,y); y=y+28
    makeActionBtn(tpRow1,"TP to Player",0,0,110,Color3.fromRGB(40,20,90),function()
        local p=getVic(); if not p then return end; local r=getVicRoot(p)
        if not r then Notify(p.Name.." has no character"); return end
        noClipTp(r.Position+Vector3.new(3,0,0)); Notify("TP → "..p.Name)
    end)
    makeActionBtn(tpRow1,"Bring to Me",115,0,100,Color3.fromRGB(50,20,100),function()
        local p=getVic(); if not p then return end
        local myRoot=getMyRoot(); local vicRoot=getVicRoot(p)
        if not myRoot or not vicRoot then return end
        pcall(function() vicRoot.CFrame=myRoot.CFrame+Vector3.new(3,0,0) end); Notify("Brought "..p.Name)
    end)
    local tpRow2=makeRow(page,y); y=y+28
    local followActive=false; local followLoop=nil
    local followBtn=makeActionBtn(tpRow2,"Follow: OFF",0,0,100,Color3.fromRGB(30,15,60),function() end)
    followBtn.MouseButton1Click:Connect(function()
        followActive=not followActive; followBtn.Text=followActive and "Follow: ON" or "Follow: OFF"
        tween(followBtn,{BackgroundColor3=followActive and THEME.navBtnActive or Color3.fromRGB(30,15,60)},0.12):Play()
        if followActive then
            followLoop=task.spawn(function()
                while followActive do
                    local p=vicSelected; if p then local r=getVicRoot(p); local myRoot=getMyRoot()
                        if r and myRoot then pcall(function() myRoot.CFrame=r.CFrame*CFrame.new(3,0,3) end) end
                    end; task.wait(0.1)
                end
            end)
        else if followLoop then pcall(function() task.cancel(followLoop) end); followLoop=nil end end
    end)
    makeActionBtn(tpRow2,"Bring All",105,0,90,Color3.fromRGB(40,18,80),function()
        local myRoot=getMyRoot(); if not myRoot then return end; local n=0
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then local r=getVicRoot(p)
                if r then pcall(function() r.CFrame=myRoot.CFrame+Vector3.new(math.random(-5,5),0,math.random(-5,5)) end); n=n+1 end
            end
        end; Notify("Brought "..n.." players")
    end)

    makeSectionHeader(page,"Combat Actions (FIXED FOR TB3)",y); y=y+24
    
    -- FIXED KILL FUNCTION FOR THA BRONX 3
    local function killPlayerTB3(targetPlayer)
        local char = LocalPlayer.Character
        if not char then return false end
        
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        
        -- Find equipped gun with GunScript_Local (TB3 specific)
        local gun = char:FindFirstChildOfClass("Tool")
        if not gun or not gun:FindFirstChild("GunScript_Local") then
            -- Try to equip a gun from backpack
            for _, item in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if item:IsA("Tool") and item:FindFirstChild("GunScript_Local") then
                    hum:EquipTool(item)
                    gun = item
                    task.wait(0.2)
                    break
                end
            end
        end
        
        if not gun or not gun:FindFirstChild("GunScript_Local") then
            return false
        end
        
        local targetChar = targetPlayer.Character
        if not targetChar then return false end
        
        local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
        if not targetHum or targetHum.Health <= 0 then return false end
        
        -- Find target's head for TB3
        local head = targetChar:FindFirstChild("Head")
        if not head then return false end
        
        -- Aim at head and shoot rapidly
        local cam = workspace.CurrentCamera
        local originalCF = cam.CFrame
        
        local success = pcall(function()
            -- Teleport behind target
            local myRoot = char:FindFirstChild("HumanoidRootPart")
            if myRoot then
                myRoot.CFrame = targetChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            end
            
            task.wait(0.1)
            
            -- Aim at head
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, head.Position)
            
            -- Rapid fire
            local vim = game:GetService("VirtualInputManager")
            for i = 1, 15 do
                vim:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                task.wait(0.02)
                vim:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                task.wait(0.03)
                
                -- Re-aim every few shots
                if i % 3 == 0 then
                    cam.CFrame = CFrame.lookAt(cam.CFrame.Position, head.Position)
                end
            end
            
            -- Restore camera
            task.wait(0.1)
            cam.CFrame = originalCF
        end)
        
        return success
    end
    
    local combatRow1=makeRow(page,y); y=y+28
    makeActionBtn(combatRow1,"Kill",0,0,65,Color3.fromRGB(120,20,40),function()
        local p=getVic(); if not p then return end
        local char = LocalPlayer.Character
        if not char then Notify("No character!"); return end
        
        -- Check for gun
        local hasGun = false
        if char:FindFirstChildOfClass("Tool") and char:FindFirstChildOfClass("Tool"):FindFirstChild("GunScript_Local") then
            hasGun = true
        else
            for _, item in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if item:IsA("Tool") and item:FindFirstChild("GunScript_Local") then
                    hasGun = true
                    break
                end
            end
        end
        
        if not hasGun then
            Notify("Equip a gun first!")
            return
        end
        
        if killPlayerTB3(p) then
            Notify("Attacking "..p.Name.."!")
        else
            Notify("Failed to kill "..p.Name)
        end
    end)
    
    makeActionBtn(combatRow1,"Kill All",70,0,65,Color3.fromRGB(100,14,34),function()
        local char = LocalPlayer.Character
        if not char then Notify("No character!"); return end
        
        -- Check for gun
        local hasGun = false
        if char:FindFirstChildOfClass("Tool") and char:FindFirstChildOfClass("Tool"):FindFirstChild("GunScript_Local") then
            hasGun = true
        else
            for _, item in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if item:IsA("Tool") and item:FindFirstChild("GunScript_Local") then
                    hasGun = true
                    break
                end
            end
        end
        
        if not hasGun then
            Notify("Equip a gun first!")
            return
        end
        
        Notify("Attacking all players...")
        local n=0
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then
                if killPlayerTB3(p) then
                    n=n+1
                    task.wait(0.3)
                end
            end
        end
        Notify("Attacked "..n.." players!")
    end)
    
    -- FIXED FLING FOR THA BRONX 3
    makeActionBtn(combatRow1,"Fling",140,0,65,Color3.fromRGB(100,50,20),function()
        local p=getVic(); if not p then return end
        local char=p.Character; local root=char and char:FindFirstChild("HumanoidRootPart"); if not root then return end
        
        -- TB3 optimized fling
        pcall(function()
            local myChar = LocalPlayer.Character
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if myRoot then
                -- Teleport to player
                myRoot.CFrame = root.CFrame * CFrame.new(0, 0, 2)
                task.wait(0.1)
                
                -- Apply velocity
                local bv=Instance.new("BodyVelocity")
                bv.MaxForce=Vector3.new(math.huge, math.huge, math.huge)
                bv.Velocity=Vector3.new(math.random(-1,1)*1000, 800, math.random(-1,1)*1000)
                bv.Parent=root
                game:GetService("Debris"):AddItem(bv, 0.15)
            end
        end)
        Notify("Flung "..p.Name)
    end)
    
    makeSectionHeader(page,"ESP (FULLY FIXED - ALWAYS ON TOP)",y); y=y+24
    
    -- FULLY FIXED ESP SYSTEM WITH ALWAYS ON TOP
    local function clearESP()
        for _,b in pairs(espBoxes) do pcall(function() b:Destroy() end) end
        espBoxes={}; espObjects={}
    end
    
    local function createESPForPlayer(p)
        if not p or not p.Parent then return nil end
        
        local char = p.Character
        if not char then
            -- Set up listener for when character is added
            local conn
            conn = p.CharacterAdded:Connect(function(newChar)
                task.wait(0.5)
                if espRunning and (Features.BoxESP or Features.NameESP or Features.HealthESP) then
                    createESPForPlayer(p)
                end
            end)
            return nil
        end
        
        local head=char:FindFirstChild("Head")
        local hum=char:FindFirstChildOfClass("Humanoid")
        if not hum then return nil end
        
        local entry={player=p,char=char}
        
        -- Box ESP WITH ALWAYS ON TOP
        if Features.BoxESP then
            pcall(function()
                local box=Instance.new("SelectionBox")
                box.Name="PercESP_Box_"..p.Name
                box.Adornee=char
                box.Color3=THEME.espBoxColor
                box.LineThickness=0.04
                box.SurfaceTransparency=0.85
                box.SurfaceColor3=box.Color3
                box.AlwaysOnTop=true  -- CRITICAL: Makes boxes visible through walls
                box.Parent=gui
                entry.box=box
                table.insert(espBoxes,box)
            end)
        end
        
        -- Name/Health ESP WITH ALWAYS ON TOP
        if (Features.NameESP or Features.HealthESP) and head then
            pcall(function()
                local bill=Instance.new("BillboardGui")
                bill.Name="PercESP_Bill_"..p.Name
                bill.Size=UDim2.new(0,150,0,60)
                bill.StudsOffset=Vector3.new(0,4,0)
                bill.Adornee=head
                bill.AlwaysOnTop=true  -- CRITICAL: Makes labels visible through walls
                bill.Parent=gui
                
                if Features.NameESP then
                    local nameLbl=Instance.new("TextLabel")
                    nameLbl.Size=UDim2.new(1,0,0,28)
                    nameLbl.BackgroundTransparency=1
                    nameLbl.Text=p.Name
                    nameLbl.TextColor3=THEME.espNameColor
                    nameLbl.Font=Enum.Font.GothamBlack
                    nameLbl.TextSize=16
                    nameLbl.TextStrokeTransparency=0.5
                    nameLbl.Parent=bill
                    entry.nameLbl=nameLbl
                end
                
                if Features.HealthESP then
                    local hpLbl=Instance.new("TextLabel")
                    hpLbl.Size=UDim2.new(1,0,0,20)
                    hpLbl.Position=UDim2.new(0,0,0,30)
                    hpLbl.BackgroundTransparency=1
                    hpLbl.Text=math.floor(hum.Health).."/"..math.floor(hum.MaxHealth)
                    hpLbl.TextColor3=THEME.textAccent
                    hpLbl.Font=Enum.Font.GothamBold
                    hpLbl.TextSize=13
                    hpLbl.TextStrokeTransparency=0.5
                    hpLbl.Parent=bill
                    entry.hpLbl=hpLbl
                end
                
                entry.bill=bill
                table.insert(espBoxes,bill)
            end)
        end
        
        -- Death listener
        if hum then
            hum.Died:Connect(function()
                task.wait(0.1)
                if entry.box then pcall(function() entry.box:Destroy() end) end
                if entry.bill then pcall(function() entry.bill:Destroy() end) end
                espObjects[p.UserId]=nil
            end)
        end
        
        -- Respawn listener
        p.CharacterAdded:Connect(function(newChar)
            task.wait(0.5)
            if espRunning and (Features.BoxESP or Features.NameESP or Features.HealthESP) then
                local oldEntry = espObjects[p.UserId]
                if oldEntry then
                    if oldEntry.box then pcall(function() oldEntry.box:Destroy() end) end
                    if oldEntry.bill then pcall(function() oldEntry.bill:Destroy() end) end
                end
                createESPForPlayer(p)
            end
        end)
        
        espObjects[p.UserId]=entry
        return entry
    end
    
    local function updateESP()
        if not (Features.BoxESP or Features.NameESP or Features.HealthESP) then
            espRunning=false
            clearESP()
            return
        end
        
        espRunning=true
        
        -- Create ESP for new players
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then
                local entry = espObjects[p.UserId]
                if not entry or (p.Character and entry.char ~= p.Character) then
                    if entry then
                        if entry.box then pcall(function() entry.box:Destroy() end) end
                        if entry.bill then pcall(function() entry.bill:Destroy() end) end
                        espObjects[p.UserId] = nil
                    end
                    createESPForPlayer(p)
                end
            end
        end
        
        -- Update existing ESP
        for userId,entry in pairs(espObjects) do
            local p=entry.player
            if not p or not p.Parent or not p.Character then
                if entry.box then pcall(function() entry.box:Destroy() end) end
                if entry.bill then pcall(function() entry.bill:Destroy() end) end
                espObjects[userId]=nil
            else
                if entry.char ~= p.Character then
                    if entry.box then pcall(function() entry.box:Destroy() end) end
                    if entry.bill then pcall(function() entry.bill:Destroy() end) end
                    espObjects[userId]=nil
                    createESPForPlayer(p)
                else
                    local isSelected=(vicSelected and p==vicSelected)
                    local col=isSelected and Color3.fromRGB(255,60,150) or THEME.espBoxColor
                    
                    if entry.box and entry.box.Parent then
                        pcall(function() 
                            entry.box.Color3=col
                            entry.box.SurfaceColor3=col
                            entry.box.AlwaysOnTop=true  -- Ensure it stays on top
                        end)
                    end
                    
                    if entry.hpLbl and p.Character then
                        local hum=p.Character:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health > 0 then
                            pcall(function()
                                entry.hpLbl.Text=math.floor(hum.Health).."/"..math.floor(hum.MaxHealth)
                                local pct=hum.Health/math.max(hum.MaxHealth,1)
                                entry.hpLbl.TextColor3=Color3.fromRGB(
                                    math.floor(255*(1-pct)),
                                    math.floor(100*pct),
                                    math.floor(200*pct)
                                )
                            end)
                        end
                    end
                end
            end
        end
    end
    
    -- ESP Update Loop
    if espConn then espConn:Disconnect() end
    espConn=RunService.Heartbeat:Connect(function()
        if Features.BoxESP or Features.NameESP or Features.HealthESP then
            updateESP()
        elseif espRunning then
            espRunning=false
            clearESP()
        end
    end)
    
    Players.PlayerAdded:Connect(function(p)
        task.wait(1)
        if espRunning and (Features.BoxESP or Features.NameESP or Features.HealthESP) then 
            createESPForPlayer(p) 
        end
    end)
    
    Players.PlayerRemoving:Connect(function(p)
        local entry=espObjects[p.UserId]
        if entry then
            if entry.box then pcall(function() entry.box:Destroy() end) end
            if entry.bill then pcall(function() entry.bill:Destroy() end) end
            espObjects[p.UserId]=nil
        end
    end)

    local espRow1=makeRow(page,y); y=y+28
    local espBoxBtn=makeActionBtn(espRow1,"Box ESP: OFF",0,0,100,Color3.fromRGB(30,15,60),function() end)
    espBoxBtn.MouseButton1Click:Connect(function()
        Features.BoxESP=not Features.BoxESP
        espBoxBtn.Text=Features.BoxESP and "Box ESP: ON" or "Box ESP: OFF"
        tween(espBoxBtn,{BackgroundColor3=Features.BoxESP and THEME.navBtnActive or Color3.fromRGB(30,15,60)},0.12):Play()
        if not Features.BoxESP then
            for userId,entry in pairs(espObjects) do
                if entry.box then pcall(function() entry.box:Destroy() end); entry.box=nil end
            end
        end
        Notify("Box ESP "..(Features.BoxESP and "ON - Visible Through Walls" or "OFF"))
    end)
    
    local espNameBtn=makeActionBtn(espRow1,"Name ESP: OFF",105,0,110,Color3.fromRGB(30,15,60),function() end)
    espNameBtn.MouseButton1Click:Connect(function()
        Features.NameESP=not Features.NameESP
        espNameBtn.Text=Features.NameESP and "Name ESP: ON" or "Name ESP: OFF"
        tween(espNameBtn,{BackgroundColor3=Features.NameESP and THEME.navBtnActive or Color3.fromRGB(30,15,60)},0.12):Play()
        if not Features.NameESP and not Features.HealthESP then
            for userId,entry in pairs(espObjects) do
                if entry.bill then pcall(function() entry.bill:Destroy() end); entry.bill=nil; entry.nameLbl=nil; entry.hpLbl=nil end
            end
        end
        Notify("Name ESP "..(Features.NameESP and "ON" or "OFF"))
    end)
    
    local espRow2=makeRow(page,y); y=y+28
    local espHealthBtn=makeActionBtn(espRow2,"HP ESP: OFF",0,0,90,Color3.fromRGB(30,15,60),function() end)
    espHealthBtn.MouseButton1Click:Connect(function()
        Features.HealthESP=not Features.HealthESP
        espHealthBtn.Text=Features.HealthESP and "HP ESP: ON" or "HP ESP: OFF"
        tween(espHealthBtn,{BackgroundColor3=Features.HealthESP and THEME.navBtnActive or Color3.fromRGB(30,15,60)},0.12):Play()
        if not Features.NameESP and not Features.HealthESP then
            for userId,entry in pairs(espObjects) do
                if entry.bill then pcall(function() entry.bill:Destroy() end); entry.bill=nil; entry.nameLbl=nil; entry.hpLbl=nil end
            end
        end
        Notify("HP ESP "..(Features.HealthESP and "ON" or "OFF"))
    end)
    
    -- FIXED CHAMS WITH HIGHLIGHT
    local chamsActive=false; local chamsConn=nil
    local chamsHighlights={}
    local chamsBtn=makeActionBtn(espRow2,"Chams: OFF",95,0,90,Color3.fromRGB(30,15,60),function() end)
    chamsBtn.MouseButton1Click:Connect(function()
        chamsActive=not chamsActive
        chamsBtn.Text=chamsActive and "Chams: ON" or "Chams: OFF"
        tween(chamsBtn,{BackgroundColor3=chamsActive and THEME.navBtnActive or Color3.fromRGB(30,15,60)},0.12):Play()
        
        if chamsActive then
            if chamsConn then chamsConn:Disconnect() end
            chamsConn=RunService.Heartbeat:Connect(function()
                if not chamsActive then chamsConn:Disconnect(); return end
                for _,p in ipairs(Players:GetPlayers()) do
                    if p~=LocalPlayer and p.Character then
                        if not chamsHighlights[p.UserId] then
                            local highlight = Instance.new("Highlight")
                            highlight.Name = "PercCham_"..p.Name
                            highlight.Adornee = p.Character
                            highlight.FillColor = (vicSelected and p==vicSelected) and Color3.fromRGB(255,60,150) or THEME.espBoxColor
                            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                            highlight.FillTransparency = 0.5
                            highlight.OutlineTransparency = 0
                            highlight.Parent = gui
                            chamsHighlights[p.UserId] = highlight
                        else
                            local highlight = chamsHighlights[p.UserId]
                            if highlight and highlight.Parent then
                                highlight.FillColor = (vicSelected and p==vicSelected) and Color3.fromRGB(255,60,150) or THEME.espBoxColor
                                if highlight.Adornee ~= p.Character then
                                    highlight.Adornee = p.Character
                                end
                            end
                        end
                    end
                end
            end)
            Notify("Chams ON - Players Highlighted")
        else
            if chamsConn then chamsConn:Disconnect(); chamsConn=nil end
            for userId, highlight in pairs(chamsHighlights) do
                pcall(function() highlight:Destroy() end)
            end
            chamsHighlights={}
            Notify("Chams OFF")
        end
    end)

    makeSectionHeader(page,"Misc Actions",y); y=y+24
    local miscRow=makeRow(page,y); y=y+28
    makeActionBtn(miscRow,"Steal Tools",0,0,90,Color3.fromRGB(70,44,20),function()
        local p=getVic(); if not p then return end; local char=p.Character; if not char then return end
        local myChar=LocalPlayer.Character; local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid"); local n=0
        local tools={}
        for _,tool in ipairs(char:GetChildren()) do if tool:IsA("Tool") then table.insert(tools,tool) end end
        pcall(function() for _,tool in ipairs(p.Backpack:GetChildren()) do if tool:IsA("Tool") then table.insert(tools,tool) end end end)
        for _,tool in ipairs(tools) do
            pcall(function() tool.Parent=LocalPlayer.Backpack; n=n+1 end)
            if myHum then
                local handle=tool:FindFirstChild("Handle") or tool:FindFirstChildOfClass("BasePart")
                if handle then pcall(function()
                    local myRoot=myChar:FindFirstChild("HumanoidRootPart"); local orig=myRoot and myRoot.CFrame
                    if myRoot then myRoot.CFrame=handle.CFrame+Vector3.new(0,2,0) end
                    task.wait(0.05); myHum:EquipTool(tool); task.wait(0.05)
                    if myRoot and orig then myRoot.CFrame=orig end
                end) end
            end; task.wait(0.05)
        end; Notify("Steal attempt: "..#tools.." tools from "..p.Name)
    end)
    makeActionBtn(miscRow,"Spectate",95,0,75,Color3.fromRGB(20,14,60),function()
        local p=getVic(); if not p then return end; local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart"); if not root then return end
        pcall(function()
            workspace.CurrentCamera.CameraSubject=char:FindFirstChildOfClass("Humanoid") or root
            workspace.CurrentCamera.CameraType=Enum.CameraType.Follow
        end); Notify("Spectating "..p.Name)
    end)
    local misc2Row=makeRow(page,y); y=y+28
    makeActionBtn(misc2Row,"Unspectate",0,0,85,Color3.fromRGB(14,10,50),function()
        pcall(function()
            local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
            workspace.CurrentCamera.CameraSubject=hum or (char and char:FindFirstChild("HumanoidRootPart"))
            workspace.CurrentCamera.CameraType=Enum.CameraType.Custom
        end); Notify("Camera restored")
    end)
    local loopKillActive=false; local loopKillLoop=nil
    local lkb=makeActionBtn(misc2Row,"Loop Kill: OFF",90,0,100,Color3.fromRGB(100,14,28),function() end)
    lkb.MouseButton1Click:Connect(function()
        loopKillActive=not loopKillActive; lkb.Text=loopKillActive and "Loop Kill: ON" or "Loop Kill: OFF"
        tween(lkb,{BackgroundColor3=loopKillActive and Color3.fromRGB(160,20,40) or Color3.fromRGB(100,14,28)},0.12):Play()
        if loopKillActive then
            loopKillLoop=task.spawn(function()
                while loopKillActive do 
                    local p=vicSelected
                    if p then killPlayerTB3(p) end
                    task.wait(0.5)
                end
            end); Notify("Loop kill → "..(vicSelected and vicSelected.Name or "nobody"))
        else if loopKillLoop then pcall(function() task.cancel(loopKillLoop) end); loopKillLoop=nil end; Notify("Loop kill stopped") end
    end)
    page.CanvasSize=UDim2.new(0,0,0,y+10)
end

-- ============================================================
-- PAGE: MISC
-- ============================================================
do
    local page=pageFrames["Misc"]; local y=5
    
    makeSectionHeader(page,"Vehicle Features",y); y=y+24
    
    local function findNearestCar()
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
        
        local hrp = char.HumanoidRootPart
        local nearestCar = nil
        local nearestDist = math.huge
        
        local CivCars = workspace:FindFirstChild("CivCars")
        if not CivCars then return nil end
        
        for _, car in pairs(CivCars:GetChildren()) do
            if car:IsA("Model") and car:FindFirstChild("DriveSeat") then
                local seat = car.DriveSeat
                if not seat.Occupant then
                    local dist = (hrp.Position - seat.Position).Magnitude
                    if dist < nearestDist then
                        nearestDist = dist
                        nearestCar = car
                    end
                end
            end
        end
        
        return nearestCar
    end
    
    local stealCarBtn=Instance.new("TextButton")
    stealCarBtn.Size=UDim2.new(1,0,0,26); stealCarBtn.Position=UDim2.new(0,0,0,y)
    stealCarBtn.BackgroundColor3=THEME.navBtnActive; stealCarBtn.BorderSizePixel=0
    stealCarBtn.Font=Enum.Font.GothamBlack; stealCarBtn.TextSize=10; stealCarBtn.TextColor3=THEME.textPrimary
    stealCarBtn.Text="Steal Nearest Car"; stealCarBtn.ZIndex=16; stealCarBtn.Parent=page
    Instance.new("UICorner",stealCarBtn).CornerRadius=UDim.new(0,6)
    table.insert(allTextLabels,stealCarBtn)
    y=y+30
    
    stealCarBtn.MouseButton1Click:Connect(function()
        local car = findNearestCar()
        if not car then
            Notify("No available cars nearby!")
            return
        end
        
        local seat = car:FindFirstChild("DriveSeat")
        if seat then
            noClipTp(seat.CFrame + Vector3.new(0, 3, 0))
            task.wait(0.2)
            seat:Sit(LocalPlayer.Character.Humanoid)
            Notify("Teleported to nearest car!")
        end
    end)
    
    local bringCarBtn=Instance.new("TextButton")
    bringCarBtn.Size=UDim2.new(1,0,0,26); bringCarBtn.Position=UDim2.new(0,0,0,y)
    bringCarBtn.BackgroundColor3=Color3.fromRGB(60,100,60); bringCarBtn.BorderSizePixel=0
    bringCarBtn.Font=Enum.Font.GothamBlack; bringCarBtn.TextSize=10; bringCarBtn.TextColor3=THEME.textPrimary
    bringCarBtn.Text="Bring Nearest Car Here"; bringCarBtn.ZIndex=16; bringCarBtn.Parent=page
    Instance.new("UICorner",bringCarBtn).CornerRadius=UDim.new(0,6)
    table.insert(allTextLabels,bringCarBtn)
    y=y+30
    
    bringCarBtn.MouseButton1Click:Connect(function()
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            Notify("Character not found!")
            return
        end
        
        local car = findNearestCar()
        if not car then
            Notify("No available cars found!")
            return
        end
        
        if not car.PrimaryPart then
            car.PrimaryPart = car:FindFirstChild("Body") and car.Body:FindFirstChild("#Weight") or car:FindFirstChildWhichIsA("BasePart")
        end
        
        if car.PrimaryPart then
            car:SetPrimaryPartCFrame(char.HumanoidRootPart.CFrame + Vector3.new(5, 0, 0))
            Notify("Brought car to your location!")
        else
            Notify("Could not find car primary part!")
        end
    end)
    y=y+8
    
    makeSectionHeader(page,"Fun Features",y); y=y+24
    makeToggle(page,"Spin Bot",y,false,function(v) Features.SpinBot=v end); y=y+34
    makeToggle(page,"Rainbow Character",y,false,function(v) Features.Rainbow=v end); y=y+34
    makeToggle(page,"Auto Clicker",y,false,function(v)
        Features.AutoClicker=v
        if v then task.spawn(function()
            while Features.AutoClicker do
                local vms=game:GetService("VirtualInputManager")
                pcall(function()
                    vms:SendMouseButtonEvent(0,0,0,true,game,1)
                    vms:SendMouseButtonEvent(0,0,0,false,game,1)
                end); task.wait(0.05)
            end
        end) end
        Notify("Auto Clicker "..(v and "Enabled" or "Disabled"))
    end); y=y+34
    makeToggle(page,"Rainbow Tools",y,false,function(v)
        Features.RainbowTools=v
        if v then task.spawn(function()
            while Features.RainbowTools do
                local hue=(tick()%5)/5
                for _,tool in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if tool:IsA("Tool") then local part=tool:FindFirstChildWhichIsA("BasePart")
                        if part then pcall(function() part.Color=Color3.fromHSV(hue,1,1) end) end
                    end
                end
                local char=LocalPlayer.Character
                if char then for _,tool in pairs(char:GetChildren()) do
                    if tool:IsA("Tool") then local part=tool:FindFirstChildWhichIsA("BasePart")
                        if part then pcall(function() part.Color=Color3.fromHSV(hue,1,1) end) end
                    end
                end end
                task.wait(0.1)
            end
        end) end
    end); y=y+34
    
    y=y+8; makeSectionHeader(page,"Utility",y); y=y+24
    makeToggle(page,"Anti-Cheat Bypass",y,false,function(v)
        Features.AntiCheatBypass=v; Notify("Anti-Cheat Bypass "..(v and "Enabled" or "Disabled"))
    end); y=y+34
    
    local hubBtn=Instance.new("TextButton")
    hubBtn.Size=UDim2.new(1,0,0,28); hubBtn.Position=UDim2.new(0,0,0,y)
    hubBtn.BackgroundColor3=THEME.navBtnActive; hubBtn.BorderSizePixel=0
    hubBtn.Font=Enum.Font.GothamBold; hubBtn.TextSize=11; hubBtn.TextColor3=THEME.textPrimary
    hubBtn.Text="Script Hub (Coming Soon)"; hubBtn.ZIndex=16; hubBtn.Parent=page
    Instance.new("UICorner",hubBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,hubBtn)
    hubBtn.MouseButton1Click:Connect(function() Notify("Script Hub — Coming Soon!") end)
    
    page.CanvasSize=UDim2.new(0,0,0,y+40)
end


-- ============================================================
-- PAGE: SETTINGS
-- ============================================================
do
    local page=pageFrames["Settings"]; local y=5
    makeSectionHeader(page,"Theme Settings",y); y=y+24
    makeToggle(page,"RGB Theme (Stroke + Text)",y,false,function(v)
        Features.RGBTheme=v
        if not v then
            tween(mainStroke,{Color=THEME.accent},0.4):Play()
            for _,lbl in ipairs(allTextLabels) do
                pcall(function()
                    if lbl and lbl.Parent then
                        if lbl==titleLabel then lbl.TextColor3=THEME.accentBright
                        elseif lbl==subtitleLabel or lbl==displayNameLabel then lbl.TextColor3=THEME.textSecond
                        else lbl.TextColor3=THEME.textPrimary end
                    end
                end)
            end
        end
        Notify("RGB Theme "..(v and "Enabled" or "Disabled"))
    end); y=y+34
    makeSectionHeader(page,"UI Settings",y); y=y+24
    makeToggle(page,"Background Blur",y,false,function(v) blur.Enabled=v end); y=y+34
    makeSlider(page,"UI Transparency",0,80,8,y,function(v) Main.BackgroundTransparency=v/100 end); y=y+46
    makeSlider(page,"Background Image Opacity",0,90,30,y,function(v) bgImage.ImageTransparency=v/100 end); y=y+46
    makeSlider(page,"UI Overlay Opacity",0,80,45,y,function(v) bgOverlay.BackgroundTransparency=v/100 end); y=y+46
    local kbLabel=Instance.new("TextLabel")
    kbLabel.Size=UDim2.new(1,0,0,38); kbLabel.Position=UDim2.new(0,0,0,y)
    kbLabel.BackgroundTransparency=1; kbLabel.Font=Enum.Font.GothamBold; kbLabel.TextSize=9
    kbLabel.Text="RightControl = Toggle UI  |  RightAlt = Toggle Crosshair  |  V = Cycle Crosshair"
    kbLabel.TextColor3=THEME.textSecond; kbLabel.TextXAlignment=Enum.TextXAlignment.Left
    kbLabel.TextWrapped=true; kbLabel.ZIndex=16; kbLabel.Parent=page
    table.insert(allTextLabels,kbLabel)
    page.CanvasSize=UDim2.new(0,0,0,y+50)
end


-- ============================================================
-- PAGE: CREDITS
-- ============================================================
do
    local page=pageFrames["Credits"]
    local credFrame=Instance.new("Frame")
    credFrame.Size=UDim2.new(1,0,0,90); credFrame.Position=UDim2.new(0,0,0,10)
    credFrame.BackgroundColor3=THEME.bgCardDark; credFrame.BackgroundTransparency=0.4
    credFrame.BorderSizePixel=0; credFrame.ZIndex=16; credFrame.Parent=page
    Instance.new("UICorner",credFrame).CornerRadius=UDim.new(0,10)
    local cfS=Instance.new("UIStroke"); cfS.Color=THEME.accent; cfS.Thickness=1.5; cfS.Transparency=0.5; cfS.Parent=credFrame
    local cfG=Instance.new("UIGradient")
    cfG.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(36,20,72)),ColorSequenceKeypoint.new(1,Color3.fromRGB(10,7,18))})
    cfG.Rotation=135; cfG.Parent=credFrame
    local title=Instance.new("TextLabel")
    title.Size=UDim2.new(1,-16,0,38); title.Position=UDim2.new(0,10,0,6)
    title.BackgroundTransparency=1; title.Font=Enum.Font.GothamBlack; title.TextScaled=true
    title.TextColor3=THEME.textPrimary; title.Text="PERC.HUB"; title.ZIndex=17; title.Parent=credFrame
    table.insert(allTextLabels,title)
    local subT=Instance.new("TextLabel")
    subT.Size=UDim2.new(1,-16,0,16); subT.Position=UDim2.new(0,10,0,46)
    subT.BackgroundTransparency=1; subT.Font=Enum.Font.GothamBold; subT.TextSize=10
    subT.TextColor3=THEME.textAccent; subT.Text="Made by Percolization"; subT.TextXAlignment=Enum.TextXAlignment.Left
    subT.ZIndex=17; subT.Parent=credFrame; table.insert(allTextLabels,subT)
    local subT2=Instance.new("TextLabel")
    subT2.Size=UDim2.new(1,-16,0,13); subT2.Position=UDim2.new(0,10,0,64)
    subT2.BackgroundTransparency=1; subT2.Font=Enum.Font.Gotham; subT2.TextSize=8
    subT2.TextColor3=THEME.textSecond; subT2.Text="v4.6 OPTIMIZED  •  Tha Bronx 3 Edition"
    subT2.TextXAlignment=Enum.TextXAlignment.Left; subT2.ZIndex=17; subT2.Parent=credFrame; table.insert(allTextLabels,subT2)
    
    local discordBtn=Instance.new("TextButton")
    discordBtn.Size=UDim2.new(0,210,0,30); discordBtn.Position=UDim2.new(0,0,0,112)
    discordBtn.Text="Copy Discord Invite"; discordBtn.Font=Enum.Font.GothamBold; discordBtn.TextSize=11
    discordBtn.BackgroundColor3=THEME.navBtnActive; discordBtn.TextColor3=THEME.textPrimary
    discordBtn.BorderSizePixel=0; discordBtn.ZIndex=16; discordBtn.Parent=page
    Instance.new("UICorner",discordBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,discordBtn)
    discordBtn.MouseButton1Click:Connect(function()
        if setclipboard then pcall(function() setclipboard("https://discord.gg/QuR5tHunt") end) end
        Notify("Discord invite copied to clipboard!")
    end)
    
    local instaBtn=Instance.new("TextButton")
    instaBtn.Size=UDim2.new(0,210,0,30); instaBtn.Position=UDim2.new(0,0,0,148)
    instaBtn.Text="Copy Instagram Link"; instaBtn.Font=Enum.Font.GothamBold; instaBtn.TextSize=11
    instaBtn.BackgroundColor3=Color3.fromRGB(180,60,140); instaBtn.TextColor3=THEME.textPrimary
    instaBtn.BorderSizePixel=0; instaBtn.ZIndex=16; instaBtn.Parent=page
    Instance.new("UICorner",instaBtn).CornerRadius=UDim.new(0,7)
    table.insert(allTextLabels,instaBtn)
    instaBtn.MouseButton1Click:Connect(function()
        if setclipboard then pcall(function() setclipboard("https://www.instagram.com/percolization?igsh=OTN4NnRyb245eDQ4&utm_source=qr") end) end
        Notify("Instagram link copied to clipboard!")
    end)
    page.CanvasSize=UDim2.new(0,0,0,200)
end


-- ── OPTIMIZED RGB Loop (reduced frequency) ────────────────────────
task.spawn(function()
    while task.wait(0.1) do -- Changed from 0.035 to 0.1 for better performance
        if Features.RGBTheme then
            local hue=(tick()*0.1)%1
            mainStroke.Color=Color3.fromHSV(hue,0.7,1.0)
            local hue2=(tick()*0.15)%1
            -- Only update visible text labels
            for i=1,math.min(#allTextLabels,10) do
                local lbl=allTextLabels[i]
                pcall(function()
                    if lbl and lbl.Parent then 
                        lbl.TextColor3=Color3.fromHSV(hue2,0.6,1.0)
                        hue2=(hue2+0.008)%1
                    end
                end)
            end
        end
    end
end)


-- ── RightControl: toggle UI ───────────────────────────────────────
local uiVisible=true
UserInputService.InputBegan:Connect(function(inp,gp)
    if gp then return end
    if inp.KeyCode==Enum.KeyCode.RightControl then
        uiVisible=not uiVisible
        Main.Visible=uiVisible
        Notify("PERC.HUB  •  "..(uiVisible and "Shown" or "Hidden"))
    end
end)


Notify("PERC.HUB OPTIMIZED  •  v4.6  •  RightControl = Toggle")


-- ── Crosshair (SAME AS BEFORE - keeping all functionality) ────────
do
    _G.PercHubCrosshairVisible = true
    
    local function updateMouseVisibility()
        UserInputService.MouseIconEnabled = not _G.PercHubCrosshairVisible
    end
    updateMouseVisibility()
    
     local crosshairGui=Instance.new("ScreenGui")
    crosshairGui.Name="PercHubCrosshair"; crosshairGui.ResetOnSpawn=false
    crosshairGui.DisplayOrder=999; crosshairGui.IgnoreGuiInset=true
    crosshairGui.Parent=LocalPlayer:WaitForChild("PlayerGui")


    local PILLS={
        {name="White PERCOCET",shape="oval",body=Color3.fromRGB(248,245,235),bevel=Color3.fromRGB(255,252,245),inner=Color3.fromRGB(235,230,215),stroke=Color3.fromRGB(195,188,165),text=Color3.fromRGB(145,135,110),dot=Color3.fromRGB(255,60,60),top="PERCOCET",bot="10/325",score=false},
        {name="Pink K56",shape="circle",body=Color3.fromRGB(255,160,185),bevel=Color3.fromRGB(255,195,215),inner=Color3.fromRGB(240,125,160),stroke=Color3.fromRGB(220,100,140),scoreC=Color3.fromRGB(185,60,100),text=Color3.fromRGB(140,30,70),dot=Color3.fromRGB(255,255,255),top="10 325",bot="K 56",score=true},
        {name="White M523",shape="oval",body=Color3.fromRGB(245,242,232),bevel=Color3.fromRGB(255,254,248),inner=Color3.fromRGB(220,215,202),stroke=Color3.fromRGB(170,162,145),scoreC=Color3.fromRGB(120,112,98),text=Color3.fromRGB(80,72,62),dot=Color3.fromRGB(255,60,60),top="M523",bot="10",score=false},
        {name="Blue M30",shape="circle",body=Color3.fromRGB(175,210,245),bevel=Color3.fromRGB(210,235,255),inner=Color3.fromRGB(130,175,225),stroke=Color3.fromRGB(95,150,215),scoreC=Color3.fromRGB(60,110,180),text=Color3.fromRGB(25,60,130),dot=Color3.fromRGB(255,255,255),top="M",bot="30",score=true},
        {name="Green S903",shape="bar",body=Color3.fromRGB(175,225,135),bevel=Color3.fromRGB(205,245,170),inner=Color3.fromRGB(135,190,95),stroke=Color3.fromRGB(105,160,70),scoreC=Color3.fromRGB(75,130,45),text=Color3.fromRGB(40,100,25),dot=Color3.fromRGB(255,60,60),secs={"S","90","3"}},
    }


    local currentPill=1


    local pill=Instance.new("Frame")
    pill.Name="Pill"; pill.AnchorPoint=Vector2.new(0.5,0.5); pill.Position=UDim2.new(0.5,0,0.5,0)
    pill.BorderSizePixel=0; pill.ClipsDescendants=true; pill.Parent=crosshairGui


    local pillCorner=Instance.new("UICorner"); pillCorner.Parent=pill
    local pillStroke=Instance.new("UIStroke"); pillStroke.Thickness=1.8; pillStroke.Parent=pill


    local innerShadow=Instance.new("Frame")
    innerShadow.AnchorPoint=Vector2.new(0.5,0.5); innerShadow.Position=UDim2.new(0.5,0,0.5,0)
    innerShadow.BackgroundTransparency=1; innerShadow.BorderSizePixel=0; innerShadow.ZIndex=1; innerShadow.Parent=pill
    local innerShadowCorner=Instance.new("UICorner"); innerShadowCorner.Parent=innerShadow
    local innerShadowStroke=Instance.new("UIStroke"); innerShadowStroke.Thickness=1; innerShadowStroke.Parent=innerShadow


    local bevel=Instance.new("Frame")
    bevel.AnchorPoint=Vector2.new(0.5,0); bevel.Position=UDim2.new(0.5,0,0,2)
    bevel.BackgroundTransparency=0.55; bevel.BorderSizePixel=0; bevel.ZIndex=1; bevel.Parent=pill
    local bevelCorner=Instance.new("UICorner"); bevelCorner.Parent=bevel


    local scoreLine=Instance.new("Frame")
    scoreLine.AnchorPoint=Vector2.new(0.5,0.5); scoreLine.Position=UDim2.new(0.5,0,0.5,0)
    scoreLine.BorderSizePixel=0; scoreLine.ZIndex=3; scoreLine.Size=UDim2.new(0,0,0,0); scoreLine.Parent=pill


    local topLabel=Instance.new("TextLabel")
    topLabel.BackgroundTransparency=1; topLabel.Font=Enum.Font.GothamBlack
    topLabel.TextXAlignment=Enum.TextXAlignment.Center; topLabel.TextYAlignment=Enum.TextYAlignment.Center
    topLabel.ZIndex=4; topLabel.Parent=pill


    local botLabel=Instance.new("TextLabel")
    botLabel.BackgroundTransparency=1; botLabel.Font=Enum.Font.GothamBlack
    botLabel.TextXAlignment=Enum.TextXAlignment.Center; botLabel.TextYAlignment=Enum.TextYAlignment.Center
    botLabel.ZIndex=4; botLabel.Parent=pill


    local dot=Instance.new("Frame")
    dot.Size=UDim2.new(0,4,0,4); dot.AnchorPoint=Vector2.new(0.5,0.5)
    dot.Position=UDim2.new(0.5,0,0.5,0); dot.BorderSizePixel=0; dot.ZIndex=6; dot.Parent=pill
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)


    local dotCore=Instance.new("Frame")
    dotCore.Size=UDim2.new(0,1.5,0,1.5); dotCore.AnchorPoint=Vector2.new(0.5,0.5)
    dotCore.Position=UDim2.new(0.5,0,0.5,0); dotCore.BackgroundColor3=Color3.fromRGB(255,255,255)
    dotCore.BorderSizePixel=0; dotCore.ZIndex=7; dotCore.Parent=dot
    Instance.new("UICorner",dotCore).CornerRadius=UDim.new(1,0)


    local barScore1=Instance.new("Frame"); barScore1.AnchorPoint=Vector2.new(0.5,0.5); barScore1.BorderSizePixel=0
    barScore1.ZIndex=3; barScore1.Size=UDim2.new(0,0,0,0); barScore1.Parent=pill
    local barScore2=Instance.new("Frame"); barScore2.AnchorPoint=Vector2.new(0.5,0.5); barScore2.BorderSizePixel=0
    barScore2.ZIndex=3; barScore2.Size=UDim2.new(0,0,0,0); barScore2.Parent=pill


    local secLabels={}
    for i=1,3 do
        local lbl=Instance.new("TextLabel")
        lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.GothamBlack
        lbl.TextXAlignment=Enum.TextXAlignment.Center; lbl.TextYAlignment=Enum.TextYAlignment.Center
        lbl.ZIndex=4; lbl.Size=UDim2.new(0,0,0,0); lbl.Parent=pill; secLabels[i]=lbl
    end


    local notifGui=Instance.new("ScreenGui")
    notifGui.Name="PillNotification"; notifGui.ResetOnSpawn=false
    notifGui.DisplayOrder=1000; notifGui.IgnoreGuiInset=true; notifGui.Parent=LocalPlayer:WaitForChild("PlayerGui")


    local notifFrame=Instance.new("Frame")
    notifFrame.Size=UDim2.new(0,210,0,40); notifFrame.Position=UDim2.new(0.5,0,0.85,0)
    notifFrame.AnchorPoint=Vector2.new(0.5,0.5); notifFrame.BackgroundColor3=Color3.fromRGB(10,7,18)
    notifFrame.BorderSizePixel=0; notifFrame.BackgroundTransparency=1; notifFrame.Parent=notifGui
    Instance.new("UICorner",notifFrame).CornerRadius=UDim.new(0,10)
    local notifStroke=Instance.new("UIStroke"); notifStroke.Color=THEME.accent; notifStroke.Thickness=2; notifStroke.Transparency=1; notifStroke.Parent=notifFrame
    local notifLabel=Instance.new("TextLabel")
    notifLabel.Size=UDim2.new(1,0,1,0); notifLabel.BackgroundTransparency=1
    notifLabel.Font=Enum.Font.GothamBold; notifLabel.TextSize=14
    notifLabel.TextColor3=THEME.accentBright; notifLabel.TextTransparency=1; notifLabel.Parent=notifFrame


    local function showNotification(text)
    notifLabel.Text=text
    TweenService:Create(notifFrame,TweenInfo.new(0.2),{BackgroundTransparency=0.15}):Play()
    TweenService:Create(notifStroke,TweenInfo.new(0.2),{Transparency=0.3}):Play()
    TweenService:Create(notifLabel,TweenInfo.new(0.2),{TextTransparency=0}):Play()
    task.wait(1.5)
    TweenService:Create(notifFrame,TweenInfo.new(0.25),{BackgroundTransparency=1}):Play()
    TweenService:Create(notifStroke,TweenInfo.new(0.25),{Transparency=1}):Play()
    TweenService:Create(notifLabel,TweenInfo.new(0.25),{TextTransparency=1}):Play()
end


local function applyPill(idx)
    local p=PILLS[idx]; currentPill=idx
    pill.BackgroundColor3=p.body; pillStroke.Color=p.stroke
    dot.BackgroundColor3=p.dot; bevel.BackgroundColor3=p.bevel; innerShadowStroke.Color=p.inner
    scoreLine.Size=UDim2.new(0,0,0,0); topLabel.Size=UDim2.new(0,0,0,0)
    botLabel.Size=UDim2.new(0,0,0,0); barScore1.Size=UDim2.new(0,0,0,0); barScore2.Size=UDim2.new(0,0,0,0)
    for _,l in ipairs(secLabels) do l.Size=UDim2.new(0,0,0,0) end
    
    if p.shape=="circle" then
        local D=48; pill.Size=UDim2.new(0,D,0,D); pillCorner.CornerRadius=UDim.new(1,0)
        innerShadow.Size=UDim2.new(0,D-5,0,D-5); innerShadowCorner.CornerRadius=UDim.new(1,0)
        bevel.Size=UDim2.new(0,D-11,0,D*0.28); bevelCorner.CornerRadius=UDim.new(1,0)
        if p.score then scoreLine.Size=UDim2.new(1,0,0,1.5); scoreLine.BackgroundColor3=p.scoreC end
        topLabel.Size=UDim2.new(1,0,0.5,-1); topLabel.Position=UDim2.new(0,0,0,0)
        topLabel.TextSize=7; topLabel.TextColor3=p.text; topLabel.Text=p.top
        botLabel.Size=UDim2.new(1,0,0.5,-1); botLabel.Position=UDim2.new(0,0,0.5,1)
        botLabel.TextSize=11; botLabel.TextColor3=p.text; botLabel.Text=p.bot
    elseif p.shape=="oval" then
        local W,H=77,38; pill.Size=UDim2.new(0,W,0,H); pillCorner.CornerRadius=UDim.new(0.5,0)
        innerShadow.Size=UDim2.new(0,W-5,0,H-5); innerShadowCorner.CornerRadius=UDim.new(0.5,0)
        bevel.Size=UDim2.new(0,W-16,0,H*0.3); bevelCorner.CornerRadius=UDim.new(0.5,0)
        topLabel.Size=UDim2.new(1,0,0.5,-1); topLabel.Position=UDim2.new(0,0,0,2)
        topLabel.TextSize=6; topLabel.TextColor3=p.text; topLabel.Text=p.top
        botLabel.Size=UDim2.new(1,0,0.5,-2); botLabel.Position=UDim2.new(0,0,0.5,1)
        botLabel.TextSize=8; botLabel.TextColor3=p.text; botLabel.Text=p.bot
    elseif p.shape=="bar" then
        local W,H=101,34; pill.Size=UDim2.new(0,W,0,H); pillCorner.CornerRadius=UDim.new(0,6)
        innerShadow.Size=UDim2.new(0,W-5,0,H-5); innerShadowCorner.CornerRadius=UDim.new(0,4)
        bevel.Size=UDim2.new(0,W-16,0,H*0.28); bevelCorner.CornerRadius=UDim.new(0,5)
        barScore1.Size=UDim2.new(0,1.5,1,0); barScore1.Position=UDim2.new(0,34,0.5,0); barScore1.BackgroundColor3=p.scoreC
        barScore2.Size=UDim2.new(0,1.5,1,0); barScore2.Position=UDim2.new(0,67,0.5,0); barScore2.BackgroundColor3=p.scoreC
        local sw=34
        for i,lbl in ipairs(secLabels) do
            lbl.Size=UDim2.new(0,sw,1,0); lbl.Position=UDim2.new(0,(i-1)*sw,0,0)
            lbl.TextSize=(p.secs[i]=="90") and 11 or 10; lbl.TextColor3=p.text; lbl.Text=p.secs[i]
        end
    end
    task.spawn(function() showNotification("Crosshair: "..p.name) end)
end


applyPill(1)


RunService:BindToRenderStep("PercHubCrosshairFollow",Enum.RenderPriority.Input.Value+1,function()
    if not _G.PercHubCrosshairVisible then 
        pill.Visible = false
        return 
    end
    pill.Visible = true
    local mouse=UserInputService:GetMouseLocation()
    pill.Position=UDim2.new(0,mouse.X,0,mouse.Y)
end)


UserInputService.InputBegan:Connect(function(inp,gp)
    if gp then return end
    if inp.KeyCode==Enum.KeyCode.RightAlt then
        _G.PercHubCrosshairVisible = not _G.PercHubCrosshairVisible
        Features.CrosshairEnabled = _G.PercHubCrosshairVisible
        updateMouseVisibility()
        task.spawn(function()
            if _G.PercHubCrosshairVisible then showNotification("Crosshair: "..PILLS[currentPill].name)
            else showNotification("Crosshair: OFF") end
        end)
    end
    if inp.KeyCode==Enum.KeyCode.V and _G.PercHubCrosshairVisible then
        currentPill=currentPill+1; if currentPill>#PILLS then currentPill=1 end; applyPill(currentPill)
    end
end)
end

