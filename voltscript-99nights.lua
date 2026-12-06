-- voltscript-99nights.lua — VOLT HUB для 99 Nights in the Forest (Roblox)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer

-- Очистка предыдущего экземпляра при повторном запуске
if getgenv and getgenv().Volt99NightsCleanup then
    pcall(getgenv().Volt99NightsCleanup)
end

-- Конфигурация функций
local Config = {
    EspEntities = true,
    EspItems = true,
    Fullbright = true,
    AutoCollect = false,
    CollectRadius = 35,
    KillAura = false,
    KillAuraRange = 16,
    NoClip = false,
    WalkSpeed = 24,
    JumpPower = 50
}

-- Сохраняем исходное освещение для отката Fullbright
local OrigLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient
}

-- Пресеты анимаций
local SwitchTween = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local WindowPopTween = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local WindowHideTween = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

local function getGuiParent()
    local ok, res = pcall(function()
        return gethui and gethui() or CoreGui
    end)
    if ok and res then
        local testOk = pcall(function()
            local f = Instance.new("Folder")
            f.Parent = res
            f:Destroy()
        end)
        if testOk then return res end
    end
    return localPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild("VoltHub99Nights")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VoltHub99Nights"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

-- Перетаскивание окна за шапку
local function makeFrameDraggable(dragHandle, targetFrame)
    local dragging = false
    local activeInput = nil
    local dragStart = nil
    local startPos = nil

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == activeInput and dragging then
            local delta = input.Position - dragStart
            targetFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- Плавающая кнопка-иконка с молнией при свёрнутом меню
local lightningButton = Instance.new("TextButton")
lightningButton.Name = "LightningIconButton"
lightningButton.Size = UDim2.new(0, 58, 0, 58)
lightningButton.Position = UDim2.new(0, 24, 0.5, -29)
lightningButton.BackgroundColor3 = Color3.fromRGB(20, 22, 34)
lightningButton.TextColor3 = Color3.fromRGB(255, 222, 48)
lightningButton.Text = "⚡"
lightningButton.TextSize = 30
lightningButton.Font = Enum.Font.GothamBlack
lightningButton.Visible = false
lightningButton.AutoButtonColor = false
lightningButton.Parent = screenGui

local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(1, 0)
iconCorner.Parent = lightningButton

local iconStroke = Instance.new("UIStroke")
iconStroke.Color = Color3.fromRGB(255, 215, 40)
iconStroke.Thickness = 2.4
iconStroke.Parent = lightningButton

local iconGradient = Instance.new("UIGradient")
iconGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(42, 46, 72)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 17, 26))
})
iconGradient.Rotation = 45
iconGradient.Parent = lightningButton

-- Главное окно хаба
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainHubFrame"
mainFrame.Size = UDim2.new(0, 360, 0, 430)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -215)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 25)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 18)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(255, 165, 55)
mainStroke.Thickness = 1.8
mainStroke.Transparency = 0.2
mainStroke.Parent = mainFrame

local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 25, 38)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(17, 19, 29)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 14, 21))
})
mainGradient.Rotation = 130
mainGradient.Parent = mainFrame

-- Шапка окна
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 46)
topBar.BackgroundColor3 = Color3.fromRGB(24, 27, 41)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 18)
topCorner.Parent = topBar

local topPatch = Instance.new("Frame")
topPatch.Size = UDim2.new(1, 0, 0, 18)
topPatch.Position = UDim2.new(0, 0, 1, -18)
topPatch.BackgroundColor3 = Color3.fromRGB(24, 27, 41)
topPatch.BorderSizePixel = 0
topPatch.Parent = topBar

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -135, 1, 0)
titleText.Position = UDim2.new(0, 14, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "⚡ VOLT • 99 NIGHTS"
titleText.TextColor3 = Color3.fromRGB(248, 250, 255)
titleText.TextSize = 15
titleText.Font = Enum.Font.GothamBlack
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = topBar

local statusBadge = Instance.new("TextLabel")
statusBadge.Name = "StatusBadge"
statusBadge.Size = UDim2.new(0, 82, 0, 24)
statusBadge.Position = UDim2.new(1, -126, 0.5, -12)
statusBadge.BackgroundColor3 = Color3.fromRGB(45, 38, 28)
statusBadge.Text = "FOREST"
statusBadge.TextColor3 = Color3.fromRGB(255, 185, 70)
statusBadge.TextSize = 11
statusBadge.Font = Enum.Font.GothamBlack
statusBadge.Parent = topBar

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(1, 0)
badgeCorner.Parent = statusBadge

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeButton"
minimizeBtn.Size = UDim2.new(0, 32, 0, 32)
minimizeBtn.Position = UDim2.new(1, -40, 0.5, -16)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(44, 49, 72)
minimizeBtn.TextColor3 = Color3.fromRGB(255, 222, 48)
minimizeBtn.Text = "⚡"
minimizeBtn.TextSize = 16
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = topBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 9)
minCorner.Parent = minimizeBtn

-- Панель вкладок-окошек
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, -20, 0, 36)
tabBar.Position = UDim2.new(0, 10, 0, 52)
tabBar.BackgroundColor3 = Color3.fromRGB(20, 23, 35)
tabBar.BorderSizePixel = 0
tabBar.Parent = mainFrame

local tabBarCorner = Instance.new("UICorner")
tabBarCorner.CornerRadius = UDim.new(0, 10)
tabBarCorner.Parent = tabBar

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabBar

local pagesContainer = Instance.new("Frame")
pagesContainer.Name = "PagesContainer"
pagesContainer.Size = UDim2.new(1, -20, 1, -98)
pagesContainer.Position = UDim2.new(0, 10, 0, 94)
pagesContainer.BackgroundTransparency = 1
pagesContainer.Parent = mainFrame

local pages = {}
local tabButtons = {}

local function createPageWindow(tabName)
    local page = Instance.new("ScrollingFrame")
    page.Name = tabName .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(255, 175, 65)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = pagesContainer

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    pages[tabName] = page
    return page
end

local function switchTabWindow(activeName)
    for name, page in pairs(pages) do
        page.Visible = (name == activeName)
    end
    for name, btn in pairs(tabButtons) do
        local isSelected = (name == activeName)
        TweenService:Create(btn, SwitchTween, {
            BackgroundColor3 = isSelected and Color3.fromRGB(235, 145, 45) or Color3.fromRGB(30, 34, 52),
            TextColor3 = isSelected and Color3.fromRGB(18, 18, 24) or Color3.fromRGB(170, 178, 210)
        }):Play()
    end
end

local function createTabButton(tabName, displayLabel, order)
    local btn = Instance.new("TextButton")
    btn.Name = tabName .. "TabBtn"
    btn.Size = UDim2.new(0, 78, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(30, 34, 52)
    btn.TextColor3 = Color3.fromRGB(170, 178, 210)
    btn.Text = displayLabel
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBlack
    btn.AutoButtonColor = false
    btn.LayoutOrder = order
    btn.Parent = tabBar

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn

    tabButtons[tabName] = btn
    createPageWindow(tabName)

    btn.MouseButton1Click:Connect(function()
        switchTabWindow(tabName)
    end)
end

-- Анимированный ползунок-переключатель
local function createAnimatedSwitch(parentPage, labelText, initialState, order, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = Color3.fromRGB(25, 29, 43)
    row.LayoutOrder = order
    row.Parent = parentPage

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 11)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color = Color3.fromRGB(52, 58, 86)
    rowStroke.Thickness = 1
    rowStroke.Transparency = 0.45
    rowStroke.Parent = row

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -78, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(236, 240, 255)
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(0, 52, 0, 26)
    track.Position = UDim2.new(1, -64, 0.5, -13)
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = row

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = track

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local state = initialState

    local function applyVisual(active, instant)
        local targetKnobPos = active and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        local targetTrackColor = active and Color3.fromRGB(0, 220, 130) or Color3.fromRGB(58, 64, 92)
        local targetStrokeColor = active and Color3.fromRGB(0, 220, 130) or Color3.fromRGB(52, 58, 86)

        if instant then
            knob.Position = targetKnobPos
            track.BackgroundColor3 = targetTrackColor
            rowStroke.Color = targetStrokeColor
        else
            TweenService:Create(knob, SwitchTween, { Position = targetKnobPos }):Play()
            TweenService:Create(track, SwitchTween, { BackgroundColor3 = targetTrackColor }):Play()
            TweenService:Create(rowStroke, SwitchTween, { Color = targetStrokeColor }):Play()
        end
    end

    applyVisual(state, true)

    track.MouseButton1Click:Connect(function()
        state = not state
        applyVisual(state, false)
        callback(state)
    end)
end

-- Анимированный числовой ползунок
local function createAnimatedSlider(parentPage, title, minVal, maxVal, defaultVal, order, onChanged)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 60)
    card.BackgroundColor3 = Color3.fromRGB(25, 29, 43)
    card.LayoutOrder = order
    card.Parent = parentPage

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 11)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(235, 155, 55)
    cardStroke.Thickness = 1
    cardStroke.Transparency = 0.5
    cardStroke.Parent = card

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -76, 0, 20)
    nameLbl.Position = UDim2.new(0, 12, 0, 6)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = title
    nameLbl.TextColor3 = Color3.fromRGB(236, 240, 255)
    nameLbl.TextSize = 13
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.Parent = card

    local numLbl = Instance.new("TextLabel")
    numLbl.Size = UDim2.new(0, 52, 0, 20)
    numLbl.Position = UDim2.new(1, -64, 0, 6)
    numLbl.BackgroundTransparency = 1
    numLbl.Text = tostring(defaultVal)
    numLbl.TextColor3 = Color3.fromRGB(255, 190, 85)
    numLbl.TextSize = 13
    numLbl.Font = Enum.Font.GothamBlack
    numLbl.TextXAlignment = Enum.TextXAlignment.Right
    numLbl.Parent = card

    local trackBtn = Instance.new("TextButton")
    trackBtn.Size = UDim2.new(1, -24, 0, 9)
    trackBtn.Position = UDim2.new(0, 12, 0, 38)
    trackBtn.BackgroundColor3 = Color3.fromRGB(46, 52, 76)
    trackBtn.Text = ""
    trackBtn.AutoButtonColor = false
    trackBtn.Parent = card

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = trackBtn

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(245, 160, 50)
    fill.BorderSizePixel = 0
    fill.Parent = trackBtn

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local thumb = Instance.new("Frame")
    thumb.Size = UDim2.new(0, 17, 0, 17)
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(0, 0, 0.5, 0)
    thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    thumb.Parent = trackBtn

    local thumbCorner = Instance.new("UICorner")
    thumbCorner.CornerRadius = UDim.new(1, 0)
    thumbCorner.Parent = thumb

    local function setRatio(ratio, instant)
        local clamped = math.clamp(ratio, 0, 1)
        local val = math.floor(minVal + (maxVal - minVal) * clamped + 0.5)
        numLbl.Text = tostring(val)

        local fillGoal = UDim2.new(clamped, 0, 1, 0)
        local thumbGoal = UDim2.new(clamped, 0, 0.5, 0)

        if instant then
            fill.Size = fillGoal
            thumb.Position = thumbGoal
        else
            TweenService:Create(fill, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Size = fillGoal }):Play()
            TweenService:Create(thumb, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Position = thumbGoal }):Play()
        end

        onChanged(val)
    end

    setRatio((defaultVal - minVal) / (maxVal - minVal), true)

    local draggingSlider = false

    local function applyPointer(input)
        local width = trackBtn.AbsoluteSize.X
        if width <= 0 then return end
        local relX = input.Position.X - trackBtn.AbsolutePosition.X
        setRatio(relX / width, false)
    end

    trackBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            TweenService:Create(thumb, SwitchTween, { Size = UDim2.new(0, 21, 0, 21) }):Play()
            applyPointer(input)

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    draggingSlider = false
                    TweenService:Create(thumb, SwitchTween, { Size = UDim2.new(0, 17, 0, 17) }):Play()
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            applyPointer(input)
        end
    end)
end

-- Кнопка действия
local function createActionButton(parentPage, text, accentColor, order, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(28, 32, 48)
    btn.TextColor3 = accentColor
    btn.Text = text
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.LayoutOrder = order
    btn.Parent = parentPage

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = accentColor
    stroke.Thickness = 1
    stroke.Transparency = 0.55
    stroke.Parent = btn

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = Color3.fromRGB(45, 52, 78) }):Play()
        task.delay(0.12, function()
            if btn and btn.Parent then
                TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(28, 32, 48) }):Play()
            end
        end)
        onClick()
    end)
end

-- Утилиты поиска объектов в 99 Nights in the Forest
local function getPartFromObject(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function teleportToCFrame(targetCFrame)
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root and targetCFrame then
        root.CFrame = targetCFrame + Vector3.new(0, 4, 0)
    end
end

-- Поиск костра / лагеря
local function teleportToCampfire()
    local keywords = { "campfire", "fire", "camp", "spawn", "safezone", "base" }
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local lower = string.lower(obj.Name)
        for _, kw in ipairs(keywords) do
            if string.find(lower, kw, 1, true) then
                local part = getPartFromObject(obj)
                if part then
                    teleportToCFrame(part.CFrame)
                    return
                end
            end
        end
    end
end

-- Телепорт к ближайшему ресурсу / сундуку
local function teleportToNearestLoot()
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local lootKeywords = { "chest", "scrap", "metal", "wood", "log", "coal", "fuel", "meat", "berry", "bandage", "medkit", "ammo", "gem", "diamond", "child", "kid" }
    local closestPart = nil
    local minDist = math.huge

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local part = obj.Parent and getPartFromObject(obj.Parent)
            if part and not part:IsDescendantOf(character) then
                local lower = string.lower(obj.Parent.Name .. " " .. obj.ObjectText .. " " .. obj.ActionText)
                for _, kw in ipairs(lootKeywords) do
                    if string.find(lower, kw, 1, true) then
                        local dist = (root.Position - part.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            closestPart = part
                        end
                        break
                    end
                end
            end
        end
    end

    if closestPart then
        teleportToCFrame(closestPart.CFrame)
    end
end

-- Очистка всех ESP при выключении
local function clearAllEsp()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == "Volt99Highlight" or obj.Name == "Volt99Tag" then
            obj:Destroy()
        end
    end
end

-- Создание вкладок-окошек
createTabButton("ESP", "ESP", 1)
createTabButton("FARM", "FARM", 2)
createTabButton("MOVE", "MOVE", 3)
createTabButton("TP", "TP", 4)

-- Вкладка 1: ESP и освещение
createAnimatedSwitch(pages.ESP, "ESP Монстров и Игроков", Config.EspEntities, 1, function(v)
    Config.EspEntities = v
    if not v and not Config.EspItems then clearAllEsp() end
end)
createAnimatedSwitch(pages.ESP, "ESP Сундуков и Лута", Config.EspItems, 2, function(v)
    Config.EspItems = v
    if not v and not Config.EspEntities then clearAllEsp() end
end)
createAnimatedSwitch(pages.ESP, "Fullbright (Светло ночью)", Config.Fullbright, 3, function(v)
    Config.Fullbright = v
    if not v then
        Lighting.Brightness = OrigLighting.Brightness
        Lighting.FogEnd = OrigLighting.FogEnd
        Lighting.GlobalShadows = OrigLighting.GlobalShadows
        Lighting.Ambient = OrigLighting.Ambient
    end
end)

-- Вкладка 2: FARM и защита
createAnimatedSwitch(pages.FARM, "Автосбор Ресурсов / Лута", Config.AutoCollect, 1, function(v)
    Config.AutoCollect = v
end)
createAnimatedSlider(pages.FARM, "Радиус автосбора", 10, 80, Config.CollectRadius, 2, function(val)
    Config.CollectRadius = val
end)
createAnimatedSwitch(pages.FARM, "Kill Aura (Против врагов)", Config.KillAura, 3, function(v)
    Config.KillAura = v
end)
createAnimatedSlider(pages.FARM, "Радиус Kill Aura", 8, 30, Config.KillAuraRange, 4, function(val)
    Config.KillAuraRange = val
end)

-- Вкладка 3: MOVE
createAnimatedSlider(pages.MOVE, "Скорость бега", 16, 80, Config.WalkSpeed, 1, function(val)
    Config.WalkSpeed = val
end)
createAnimatedSlider(pages.MOVE, "Высота прыжка", 50, 140, Config.JumpPower, 2, function(val)
    Config.JumpPower = val
end)
createAnimatedSwitch(pages.MOVE, "NoClip (Сквозь деревья/стены)", Config.NoClip, 3, function(v)
    Config.NoClip = v
    if not v and localPlayer.Character then
        for _, part in ipairs(localPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.CanCollide = true
            end
        end
    end
end)

-- Вкладка 4: TP
createActionButton(pages.TP, "🔥 Телепорт к Костру / Базе", Color3.fromRGB(255, 175, 65), 1, function()
    teleportToCampfire()
end)
createActionButton(pages.TP, "📦 Телепорт к Ближайшему Луту", Color3.fromRGB(80, 225, 145), 2, function()
    teleportToNearestLoot()
end)
createActionButton(pages.TP, "👥 Телепорт к Ближайшему Игроку", Color3.fromRGB(95, 165, 255), 3, function()
    local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local nearestRoot = nil
    local bestDist = math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= localPlayer and plr.Character then
            local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            if pRoot then
                local d = (myRoot.Position - pRoot.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    nearestRoot = pRoot
                end
            end
        end
    end
    if nearestRoot then
        teleportToCFrame(nearestRoot.CFrame)
    end
end)

switchTabWindow("ESP")

-- Сворачивание в кнопку-молнию и открытие только по клику
local animatingWindow = false
local savedCenterPos = UDim2.new(0.5, -180, 0.5, -215)
local savedHubSize = UDim2.new(0, 360, 0, 430)

local function openHubFromLightning()
    if animatingWindow or mainFrame.Visible then return end
    animatingWindow = true

    local hideIcon = TweenService:Create(lightningButton, SwitchTween, {
        Size = UDim2.new(0, 12, 0, 12)
    })
    hideIcon:Play()
    hideIcon.Completed:Connect(function()
        lightningButton.Visible = false
        lightningButton.Size = UDim2.new(0, 58, 0, 58)

        mainFrame.Size = UDim2.new(0, 58, 0, 58)
        mainFrame.Position = lightningButton.Position
        mainFrame.Visible = true

        local expand = TweenService:Create(mainFrame, WindowPopTween, {
            Size = savedHubSize,
            Position = savedCenterPos
        })
        expand:Play()
        expand.Completed:Connect(function()
            animatingWindow = false
        end)
    end)
end

minimizeBtn.MouseButton1Click:Connect(function()
    if animatingWindow or not mainFrame.Visible then return end
    animatingWindow = true

    local shrink = TweenService:Create(mainFrame, WindowHideTween, {
        Size = UDim2.new(0, 58, 0, 58),
        Position = lightningButton.Position
    })
    shrink:Play()
    shrink.Completed:Connect(function()
        mainFrame.Visible = false
        mainFrame.Size = savedHubSize
        mainFrame.Position = savedCenterPos

        lightningButton.Size = UDim2.new(0, 12, 0, 12)
        lightningButton.Visible = true
        local pop = TweenService:Create(lightningButton, WindowPopTween, {
            Size = UDim2.new(0, 58, 0, 58)
        })
        pop:Play()
        pop.Completed:Connect(function()
            animatingWindow = false
        end)
    end)
end)

do
    local btnDragging = false
    local btnMoved = false
    local btnInput = nil
    local btnStartPos = nil
    local btnFrameStart = nil

    lightningButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            btnDragging = true
            btnMoved = false
            btnInput = input
            btnStartPos = input.Position
            btnFrameStart = lightningButton.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    local wasDrag = btnMoved
                    btnDragging = false
                    btnInput = nil
                    if not wasDrag then
                        openHubFromLightning()
                    end
                end
            end)
        end
    end)

    lightningButton.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if btnDragging then
                btnInput = input
            end
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if btnDragging and input == btnInput then
            local delta = input.Position - btnStartPos
            if delta.Magnitude > 6 then
                btnMoved = true
            end
            lightningButton.Position = UDim2.new(
                btnFrameStart.X.Scale,
                btnFrameStart.X.Offset + delta.X,
                btnFrameStart.Y.Scale,
                btnFrameStart.Y.Offset + delta.Y
            )
        end
    end)
end

makeFrameDraggable(topBar, mainFrame)

-- Навешивание подсветки и тега на объект
local function attachEspMarker(targetObj, adorneePart, text, color)
    if not targetObj or not adorneePart then return end

    local hl = targetObj:FindFirstChild("Volt99Highlight")
    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = "Volt99Highlight"
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Parent = targetObj
    end
    hl.FillColor = color
    hl.OutlineColor = Color3.new(1, 1, 1)

    local tag = adorneePart:FindFirstChild("Volt99Tag")
    if not tag then
        tag = Instance.new("BillboardGui")
        tag.Name = "Volt99Tag"
        tag.Size = UDim2.new(0, 150, 0, 30)
        tag.StudsOffset = Vector3.new(0, 2.2, 0)
        tag.AlwaysOnTop = true
        tag.Parent = adorneePart

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Lbl"
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.TextStrokeTransparency = 0.25
        lbl.TextSize = 11
        lbl.Font = Enum.Font.GothamBlack
        lbl.Parent = tag
    end

    local lbl = tag:FindFirstChild("Lbl")
    if lbl then
        lbl.Text = text
        lbl.TextColor3 = color
    end
end

-- Сканирование монстров, игроков и ресурсов для ESP (раз в 0.6 сек)
local lastEspScan = 0
local function scanWorldEsp()
    if os.clock() - lastEspScan < 0.6 then return end
    lastEspScan = os.clock()

    local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    local playerChars = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            playerChars[plr.Character] = plr
        end
    end

    -- Игроки
    for char, plr in pairs(playerChars) do
        if plr ~= localPlayer then
            local head = char:FindFirstChild("Head")
            local root = char:FindFirstChild("HumanoidRootPart")
            if Config.EspEntities and head and root then
                local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
                attachEspMarker(char, head, string.format("%s • %dm", plr.DisplayName, dist), Color3.fromRGB(60, 210, 255))
            else
                local hl = char:FindFirstChild("Volt99Highlight")
                if hl then hl:Destroy() end
                if head and head:FindFirstChild("Volt99Tag") then head.Volt99Tag:Destroy() end
            end
        end
    end

    -- Монстры (NPC с Humanoid) и лут (ProximityPrompt)
    local itemKeywords = { "chest", "scrap", "metal", "wood", "log", "coal", "fuel", "meat", "berry", "bandage", "medkit", "ammo", "gem", "diamond", "child", "kid" }

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and not playerChars[obj] and obj:FindFirstChildOfClass("Humanoid") then
            local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
            if Config.EspEntities and root then
                local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
                attachEspMarker(obj, root, string.format("⚠ %s • %dm", obj.Name, dist), Color3.fromRGB(255, 55, 65))
            else
                local hl = obj:FindFirstChild("Volt99Highlight")
                if hl then hl:Destroy() end
                if root and root:FindFirstChild("Volt99Tag") then root.Volt99Tag:Destroy() end
            end
        elseif obj:IsA("ProximityPrompt") and obj.Parent then
            local targetModel = obj.Parent:IsA("Model") and obj.Parent or obj.Parent
            local part = getPartFromObject(targetModel)
            if part and not part:IsDescendantOf(localPlayer.Character or Workspace) then
                local lower = string.lower(targetModel.Name .. " " .. obj.ObjectText)
                local isLoot = false
                for _, kw in ipairs(itemKeywords) do
                    if string.find(lower, kw, 1, true) then
                        isLoot = true
                        break
                    end
                end
                if isLoot then
                    if Config.EspItems then
                        local dist = myRoot and math.floor((myRoot.Position - part.Position).Magnitude) or 0
                        attachEspMarker(targetModel, part, string.format("📦 %s • %dm", targetModel.Name, dist), Color3.fromRGB(85, 240, 140))
                    else
                        local hl = targetModel:FindFirstChild("Volt99Highlight")
                        if hl then hl:Destroy() end
                        if part:FindFirstChild("Volt99Tag") then part.Volt99Tag:Destroy() end
                    end
                end
            end
        end
    end
end

-- Автосбор ресурсов через ProximityPrompt в радиусе
local lastCollectTime = 0
local function updateAutoCollect()
    if not Config.AutoCollect or not fireproximityprompt then return end
    if os.clock() - lastCollectTime < 0.25 then return end

    local character = localPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled and obj.Parent then
            local part = getPartFromObject(obj.Parent)
            if part and not part:IsDescendantOf(character) then
                local dist = (myRoot.Position - part.Position).Magnitude
                if dist <= Config.CollectRadius then
                    pcall(function()
                        fireproximityprompt(obj)
                    end)
                    lastCollectTime = os.clock()
                    break
                end
            end
        end
    end
end

-- Kill Aura против враждебных NPC (не бьёт других игроков)
local lastAuraHit = 0
local function updateKillAura()
    if not Config.KillAura then return end
    if os.clock() - lastAuraHit < 0.18 then return end

    local character = localPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local playerChars = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then playerChars[plr.Character] = true end
    end

    local enemyNear = false
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and not playerChars[obj] then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
            if hum and hum.Health > 0 and root then
                if (myRoot.Position - root.Position).Magnitude <= Config.KillAuraRange then
                    enemyNear = true
                    break
                end
            end
        end
    end

    if not enemyNear then return end

    local backpack = localPlayer:FindFirstChildOfClass("Backpack")
    local tool = character:FindFirstChildOfClass("Tool") or (backpack and backpack:FindFirstChildOfClass("Tool"))
    if tool then
        if tool.Parent ~= character then tool.Parent = character end
        pcall(function()
            tool:Activate()
        end)
        lastAuraHit = os.clock()
    end
end

-- Физика персонажа и Fullbright
local function updatePhysicsAndLighting()
    if Config.Fullbright then
        Lighting.Brightness = 2.5
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(165, 165, 175)
    end

    local character = localPlayer.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        if humanoid.WalkSpeed ~= Config.WalkSpeed then
            humanoid.WalkSpeed = Config.WalkSpeed
        end
        if not humanoid.UseJumpPower then
            humanoid.UseJumpPower = true
        end
        if humanoid.JumpPower ~= Config.JumpPower then
            humanoid.JumpPower = Config.JumpPower
        end
    end

    if Config.NoClip then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end

local renderConn = RunService.RenderStepped:Connect(function()
    scanWorldEsp()
    updateAutoCollect()
    updateKillAura()
    updatePhysicsAndLighting()
end)

if getgenv then
    getgenv().Volt99NightsCleanup = function()
        if renderConn then renderConn:Disconnect() end
        clearAllEsp()
        if screenGui and screenGui.Parent then screenGui:Destroy() end
    end
end
