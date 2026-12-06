-- MM2 VOLT HUB X10000 PRO — Вкладки-окошки, Kill Aura и фикс драга кнопки молнии
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer

-- Конфигурация функций
local Config = {
    EspEnabled = true,
    TagsEnabled = true,
    KillAura = false,
    KillAuraRange = 14,
    AutoPickupGun = true,
    NoClip = false,
    WalkSpeed = 24,
    JumpPower = 50
}

-- Настройки анимаций
local SwitchTween = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local WindowPopTween = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local WindowHideTween = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

-- Удаление старого GUI перед созданием нового
local oldGui = CoreGui:FindFirstChild("Mm2VoltHubPro")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Mm2VoltHubPro"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function mountGui(gui)
    local ok = pcall(function()
        gui.Parent = CoreGui
    end)
    if not ok then
        gui.Parent = localPlayer:WaitForChild("PlayerGui")
    end
end
mountGui(screenGui)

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

-- Кнопка с молнией: перетаскивается без открытия, открывает меню только по чистому клику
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

-- Главное окно
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainHubFrame"
mainFrame.Size = UDim2.new(0, 355, 0, 420)
mainFrame.Position = UDim2.new(0.5, -177, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 25)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 18)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(115, 125, 255)
mainStroke.Thickness = 1.8
mainStroke.Transparency = 0.2
mainStroke.Parent = mainFrame

local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 29, 44)),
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
titleText.Size = UDim2.new(1, -126, 1, 0)
titleText.Position = UDim2.new(0, 14, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "⚡ MM2 VOLT PRO"
titleText.TextColor3 = Color3.fromRGB(248, 250, 255)
titleText.TextSize = 15
titleText.Font = Enum.Font.GothamBlack
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = topBar

local roleStatusBadge = Instance.new("TextLabel")
roleStatusBadge.Name = "RoleBadge"
roleStatusBadge.Size = UDim2.new(0, 74, 0, 24)
roleStatusBadge.Position = UDim2.new(1, -118, 0.5, -12)
roleStatusBadge.BackgroundColor3 = Color3.fromRGB(38, 43, 64)
roleStatusBadge.Text = "LOBBY"
roleStatusBadge.TextColor3 = Color3.fromRGB(210, 220, 255)
roleStatusBadge.TextSize = 11
roleStatusBadge.Font = Enum.Font.GothamBlack
roleStatusBadge.Parent = topBar

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(1, 0)
badgeCorner.Parent = roleStatusBadge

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

-- Панель кнопок-окошек (вкладок)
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

-- Контейнер для отдельного окошка-вкладки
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
    page.ScrollBarImageColor3 = Color3.fromRGB(115, 125, 255)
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
        local targetBg = isSelected and Color3.fromRGB(95, 110, 255) or Color3.fromRGB(30, 34, 52)
        local targetText = isSelected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(170, 178, 210)
        TweenService:Create(btn, SwitchTween, {
            BackgroundColor3 = targetBg,
            TextColor3 = targetText
        }):Play()
    end
end

local function createTabButton(tabName, displayLabel, order)
    local btn = Instance.new("TextButton")
    btn.Name = tabName .. "TabBtn"
    btn.Size = UDim2.new(0, 76, 0, 28)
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

-- Анимированный ползунок-переключатель внутри выбранного окошка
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

-- Анимированный числовой ползунок внутри выбранного окошка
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
    cardStroke.Color = Color3.fromRGB(95, 110, 255)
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
    numLbl.TextColor3 = Color3.fromRGB(130, 155, 255)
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
    fill.BackgroundColor3 = Color3.fromRGB(115, 135, 255)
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

-- Кнопка действия внутри окошка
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

-- Логика ролей MM2 и телепортации
local function getPlayerRole(player)
    local backpack = player:FindFirstChildOfClass("Backpack")
    local character = player.Character

    local function hasTool(container, toolName)
        if not container then return false end
        return container:FindFirstChild(toolName) ~= nil
    end

    if hasTool(backpack, "Knife") or hasTool(character, "Knife") then
        return "Murderer", Color3.fromRGB(255, 40, 55)
    elseif hasTool(backpack, "Gun") or hasTool(character, "Gun") then
        return "Sheriff", Color3.fromRGB(45, 135, 255)
    end

    return "Innocent", Color3.fromRGB(35, 225, 110)
end

local function teleportToCFrame(targetCFrame)
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root and targetCFrame then
        root.CFrame = targetCFrame + Vector3.new(0, 3, 0)
    end
end

local function teleportToRole(targetRole)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= localPlayer then
            local role = getPlayerRole(plr)
            local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if role == targetRole and root then
                teleportToCFrame(root.CFrame)
                return
            end
        end
    end
end

local function teleportToGunDrop()
    local gunDrop = Workspace:FindFirstChild("GunDrop", true)
    if gunDrop and gunDrop:IsA("BasePart") then
        teleportToCFrame(gunDrop.CFrame)
    end
end

-- Создание отдельных окошек-вкладок и наполнение функциями
createTabButton("ESP", "ESP", 1)
createTabButton("COMBAT", "COMBAT", 2)
createTabButton("MOVE", "MOVE", 3)
createTabButton("TP", "TP", 4)

-- Окошко 1: ESP
createAnimatedSwitch(pages.ESP, "ESP Подсветка Ролей", Config.EspEnabled, 1, function(v)
    Config.EspEnabled = v
end)
createAnimatedSwitch(pages.ESP, "Теги Игроков и Дистанция", Config.TagsEnabled, 2, function(v)
    Config.TagsEnabled = v
end)

-- Окошко 2: COMBAT (Kill Aura и автоподбор револьвера)
createAnimatedSwitch(pages.COMBAT, "Kill Aura (Автоатака)", Config.KillAura, 1, function(v)
    Config.KillAura = v
end)
createAnimatedSlider(pages.COMBAT, "Радиус Kill Aura", 6, 30, Config.KillAuraRange, 2, function(val)
    Config.KillAuraRange = val
end)
createAnimatedSwitch(pages.COMBAT, "Автоподбор GunDrop", Config.AutoPickupGun, 3, function(v)
    Config.AutoPickupGun = v
end)

-- Окошко 3: MOVE (Скорость, прыжок, NoClip)
createAnimatedSlider(pages.MOVE, "Скорость бега", 16, 75, Config.WalkSpeed, 1, function(val)
    Config.WalkSpeed = val
end)
createAnimatedSlider(pages.MOVE, "Высота прыжка", 50, 140, Config.JumpPower, 2, function(val)
    Config.JumpPower = val
end)
createAnimatedSwitch(pages.MOVE, "NoClip (Сквозь стены)", Config.NoClip, 3, function(v)
    Config.NoClip = v
end)

-- Окошко 4: TP (Телепорты)
createActionButton(pages.TP, "🔪 Телепорт к Murderer", Color3.fromRGB(255, 85, 95), 1, function()
    teleportToRole("Murderer")
end)
createActionButton(pages.TP, "🔫 Телепорт к Sheriff", Color3.fromRGB(90, 165, 255), 2, function()
    teleportToRole("Sheriff")
end)
createActionButton(pages.TP, "⚡ Телепорт к GunDrop", Color3.fromRGB(255, 220, 65), 3, function()
    teleportToGunDrop()
end)

switchTabWindow("ESP")

-- Открытие / сворачивание меню и защита кнопки молнии от срабатывания при драге
local animatingWindow = false
local savedCenterPos = UDim2.new(0.5, -177, 0.5, -210)
local savedHubSize = UDim2.new(0, 355, 0, 420)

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

-- Отдельная обработка перетаскивания и клика по кнопке молнии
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

-- Kill Aura: автоэкипировка и активация ножа/оружия по ближайшей цели в радиусе
local lastAuraAttack = 0
local function updateKillAura()
    if not Config.KillAura then return end
    if os.clock() - lastAuraAttack < 0.15 then return end

    local character = localPlayer.Character
    local myRoot = character and character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local targetInRange = false
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= localPlayer then
            local tRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local tHum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                local dist = (myRoot.Position - tRoot.Position).Magnitude
                if dist <= Config.KillAuraRange then
                    targetInRange = true
                    break
                end
            end
        end
    end

    if not targetInRange then return end

    local backpack = localPlayer:FindFirstChildOfClass("Backpack")
    local tool = character:FindFirstChildOfClass("Tool") or (backpack and backpack:FindFirstChildOfClass("Tool"))
    if tool then
        if tool.Parent ~= character then
            tool.Parent = character
        end
        pcall(function()
            tool:Activate()
        end)
        lastAuraAttack = os.clock()
    end
end

-- Обновление ESP и BillboardGui тегов
local function updatePlayerVisuals(player)
    if player == localPlayer then return end
    local character = player.Character
    local head = character and character:FindFirstChild("Head")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not head then return end

    local roleName, roleColor = getPlayerRole(player)
    local highlight = character:FindFirstChild("VoltRoleHighlight")
    local billboard = head:FindFirstChild("VoltPlayerTag")

    if Config.EspEnabled then
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "VoltRoleHighlight"
            highlight.FillTransparency = 0.45
            highlight.OutlineTransparency = 0
            highlight.Parent = character
        end
        highlight.FillColor = roleColor
        highlight.OutlineColor = Color3.new(1, 1, 1)
    elseif highlight then
        highlight:Destroy()
    end

    if Config.TagsEnabled then
        if not billboard then
            billboard = Instance.new("BillboardGui")
            billboard.Name = "VoltPlayerTag"
            billboard.Size = UDim2.new(0, 160, 0, 36)
            billboard.StudsOffset = Vector3.new(0, 2.4, 0)
            billboard.AlwaysOnTop = true
            billboard.Parent = head

            local tagLbl = Instance.new("TextLabel")
            tagLbl.Name = "TagLabel"
            tagLbl.Size = UDim2.new(1, 0, 1, 0)
            tagLbl.BackgroundTransparency = 1
            tagLbl.TextStrokeTransparency = 0.25
            tagLbl.TextSize = 12
            tagLbl.Font = Enum.Font.GothamBlack
            tagLbl.Parent = billboard
        end

        local tagLbl = billboard:FindFirstChild("TagLabel")
        local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
        local dist = (myRoot and root) and math.floor((myRoot.Position - root.Position).Magnitude) or 0
        if tagLbl then
            tagLbl.Text = string.format("%s [%s] • %dm", player.DisplayName, roleName, dist)
            tagLbl.TextColor3 = roleColor
        end
    elseif billboard then
        billboard:Destroy()
    end
end

-- Автоподбор упавшего оружия
local function handleAutoPickup()
    if not Config.AutoPickupGun then return end
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local gunDrop = Workspace:FindFirstChild("GunDrop", true)
    if not root or not gunDrop or not gunDrop:IsA("BasePart") then return end

    if firetouchinterest then
        firetouchinterest(root, gunDrop, 0)
        firetouchinterest(root, gunDrop, 1)
    end
end

-- Бейдж роли в шапке
local function updateOwnRoleBadge()
    local myRole, myColor = getPlayerRole(localPlayer)
    roleStatusBadge.Text = string.upper(myRole)
    roleStatusBadge.TextColor3 = myColor
end

-- Физика персонажа
local function updateCharacterPhysics()
    local character = localPlayer.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = Config.WalkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Config.JumpPower
    end

    if Config.NoClip then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do
        updatePlayerVisuals(plr)
    end
    updateKillAura()
    handleAutoPickup()
    updateOwnRoleBadge()
    updateCharacterPhysics()
end)

Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then
        local hl = plr.Character:FindFirstChild("VoltRoleHighlight")
        if hl then hl:Destroy() end
    end
end)
