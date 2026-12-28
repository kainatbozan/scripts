--[[
    LegitbotStyle UI Engine v2 (Rayfield API uyumlu, kendi kendine yeten)
    - Pencere kontrolleri: Küçült (—), Büyüt (▢), Kapat (✕)
    - Kapatınca eski GUI temizliği (Destroy)
    - Küçültünce küçük bir açma butonu oluşur
    - Animasyonlar (Tween)
    - Rayfield API uyumlu: CreateWindow, CreateTab, CreateSection, CreateToggle,
      CreateSlider, CreateDropdown, CreateButton, CreateLabel, CreateParagraph,
      CreateInput, CreateKeybind, CreateColorPicker, Notify, Flags
    - HİÇBİR HİLE FONKSİYONU YOKTUR. Sadece görsel arayüz ve callback değerleri.
]]

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

--==================================================================
-- TEMA
--==================================================================

local Theme = {
    Background      = Color3.fromRGB(23, 25, 31),
    Topbar          = Color3.fromRGB(27, 29, 36),
    Panel           = Color3.fromRGB(28, 31, 38),
    PanelAlt        = Color3.fromRGB(24, 26, 33),
    Element         = Color3.fromRGB(35, 38, 47),
    ElementHover    = Color3.fromRGB(44, 48, 58),
    Accent          = Color3.fromRGB(240, 78, 78),
    AccentHover     = Color3.fromRGB(255, 96, 96),
    Text            = Color3.fromRGB(224, 227, 234),
    Muted           = Color3.fromRGB(155, 161, 176),
    Stroke          = Color3.fromRGB(45, 48, 58),
    StrokeLight     = Color3.fromRGB(60, 64, 76),
    Track           = Color3.fromRGB(44, 48, 58),
    DotBlue         = Color3.fromRGB(78, 168, 240),
    DotGreen        = Color3.fromRGB(78, 240, 122),
    DotYellow       = Color3.fromRGB(240, 192, 78),
    DotRed          = Color3.fromRGB(240, 78, 78)
}

local FontRegular = Enum.Font.Gotham
local FontBold    = Enum.Font.GothamBold
local FontMedium  = Enum.Font.GothamMedium

--==================================================================
-- YARDIMCILAR
--==================================================================

local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    return obj
end

local function Corner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 6), Parent = parent })
end

local function Stroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color or Theme.Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

local function Padding(parent, all)
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, all),
        PaddingBottom = UDim.new(0, all),
        PaddingLeft = UDim.new(0, all),
        PaddingRight = UDim.new(0, all),
        Parent = parent
    })
end

local function Tween(obj, time, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function SafeParent(gui)
    if gethui then
        gui.Parent = gethui()
    elseif syn and syn.protect_gui then
        syn.protect_gui(gui)
        gui.Parent = CoreGui
    else
        gui.Parent = CoreGui
    end
end

--==================================================================
-- KÜTÜPHANE TABLOSU
--==================================================================

local LegitbotUI = {}
LegitbotUI.Flags = {}
LegitbotUI.Theme = Theme
LegitbotUI.Connections = {}

--==================================================================
-- BİLDİRİM SİSTEMİ
--==================================================================

local NotificationsHolder

local function EnsureNotifications(parent)
    if NotificationsHolder and NotificationsHolder.Parent then return end
    NotificationsHolder = Create("Frame", {
        Name = "Notifications",
        Size = UDim2.new(0, 320, 1, 0),
        Position = UDim2.new(1, -340, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = parent
    })
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 10),
        Parent = NotificationsHolder
    })
end

function LegitbotUI:Notify(settings)
    settings = settings or {}
    EnsureNotifications(self._screenGui)
    local duration = settings.Duration or 5

    local card = Create("Frame", {
        Name = "Notification",
        Size = UDim2.new(1, 0, 0, 78),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = NotificationsHolder
    })
    Corner(card, 8)
    Stroke(card, Theme.Stroke, 1, 1)

    Create("Frame", {
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = card
    })

    local title = Create("TextLabel", {
        Size = UDim2.new(1, -30, 0, 24),
        Position = UDim2.new(0, 16, 0, 10),
        BackgroundTransparency = 1,
        Text = settings.Title or "Bildirim",
        TextColor3 = Theme.Text,
        TextSize = 14,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        Parent = card
    })

    local desc = Create("TextLabel", {
        Size = UDim2.new(1, -30, 0, 30),
        Position = UDim2.new(0, 16, 0, 34),
        BackgroundTransparency = 1,
        Text = settings.Content or "",
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FontRegular,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextTransparency = 1,
        Parent = card
    })

    Tween(card, 0.35, { BackgroundTransparency = 0, Size = UDim2.new(1, 0, 0, 86) })
    Stroke(card, Theme.Stroke, 1, 0)
    Tween(title, 0.35, { TextTransparency = 0 })
    Tween(desc, 0.35, { TextTransparency = 0 })

    task.delay(duration, function()
        if not card.Parent then return end
        Tween(card, 0.35, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) })
        Tween(title, 0.3, { TextTransparency = 1 })
        Tween(desc, 0.3, { TextTransparency = 1 })
        task.wait(0.4)
        card:Destroy()
    end)
end

--==================================================================
-- TEMEL ELEMAN SINIFLARI
--==================================================================

local ElementBase = {}
ElementBase.__index = ElementBase

function ElementBase:SetVisible(v)
    if self.Root then self.Root.Visible = v end
end

function ElementBase:SetLayoutOrder(n)
    if self.Root then self.Root.LayoutOrder = n end
end

--==================================================================
-- TOGGLE
--==================================================================

local function CreateToggle(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "Toggle"
    self.CurrentValue = settings.CurrentValue or false
    self.Flag = settings.Flag

    local root = Create("Frame", {
        Name = settings.Name or "Toggle",
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = parent
    })
    self.Root = root

    Create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Toggle",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = root
    })

    local switch = Create("TextButton", {
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -38, 0.5, -10),
        BackgroundColor3 = Theme.Track,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = root
    })
    Corner(switch, 10)

    local knob = Create("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Parent = switch
    })
    Corner(knob, 7)

    local function refresh()
        if self.CurrentValue then
            Tween(switch, 0.2, { BackgroundColor3 = Theme.Accent })
            Tween(knob, 0.2, { Position = UDim2.new(1, -17, 0.5, -7) })
        else
            Tween(switch, 0.2, { BackgroundColor3 = Theme.Track })
            Tween(knob, 0.2, { Position = UDim2.new(0, 3, 0.5, -7) })
        end
    end
    refresh()

    switch.MouseButton1Click:Connect(function()
        self.CurrentValue = not self.CurrentValue
        refresh()
        if settings.Callback then pcall(settings.Callback, self.CurrentValue) end
        if self.Flag then LegitbotUI.Flags[self.Flag] = self end
    end)

    switch.MouseEnter:Connect(function()
        root.BackgroundColor3 = Theme.ElementHover
        Tween(root, 0.15, { BackgroundTransparency = 0 })
        Corner(root, 6)
    end)
    switch.MouseLeave:Connect(function()
        Tween(root, 0.15, { BackgroundTransparency = 1 })
    end)

    function self:Set(v)
        self.CurrentValue = v
        refresh()
        if settings.Callback then pcall(settings.Callback, v) end
    end

    if self.Flag then LegitbotUI.Flags[self.Flag] = self end
    return self
end

--==================================================================
-- SLIDER
--==================================================================

local function CreateSlider(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "Slider"
    self.Flag = settings.Flag

    local minV = settings.Range and settings.Range[1] or 0
    local maxV = settings.Range and settings.Range[2] or 100
    local inc = settings.Increment or 1
    self.Value = math.clamp(settings.CurrentValue or minV, minV, maxV)

    local root = Create("Frame", {
        Name = settings.Name or "Slider",
        Size = UDim2.new(1, -20, 0, 52),
        BackgroundTransparency = 1,
        Parent = parent
    })
    self.Root = root

    Create("TextLabel", {
        Size = UDim2.new(0.7, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = settings.Name or "Slider",
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = root
    })

    local valueLabel = Create("TextLabel", {
        Size = UDim2.new(0.3, 0, 0, 18),
        Position = UDim2.new(0.7, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(self.Value) .. (settings.Suffix or ""),
        TextColor3 = Theme.Muted,
        TextSize = 11,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = root
    })

    local track = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 28),
        BackgroundColor3 = Theme.Track,
        BorderSizePixel = 0,
        Parent = root
    })
    Corner(track, 3)

    local fill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = track
    })
    Corner(fill, 3)

    local function updateVisual()
        local alpha = (self.Value - minV) / math.max(1, (maxV - minV))
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        valueLabel.Text = tostring(self.Value) .. (settings.Suffix or "")
    end
    updateVisual()

    local dragging = false

    local function setFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local raw = minV + rel * (maxV - minV)
        local snapped = math.floor(raw / inc + 0.5) * inc
        snapped = math.clamp(snapped, minV, maxV)
        if snapped ~= self.Value then
            self.Value = snapped
            updateVisual()
            if settings.Callback then pcall(settings.Callback, self.Value) end
        end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    track.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            setFromX(input.Position.X)
        end
    end)

    function self:Set(v)
        self.Value = math.clamp(v, minV, maxV)
        updateVisual()
        if settings.Callback then pcall(settings.Callback, self.Value) end
    end

    if self.Flag then LegitbotUI.Flags[self.Flag] = self end
    return self
end

--==================================================================
-- DROPDOWN
--==================================================================

local function CreateDropdown(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "Dropdown"
    self.Flag = settings.Flag
    local options = settings.Options or {}
    self.CurrentOption = settings.CurrentOption or (options[1] and {options[1]} or {})

    local root = Create("Frame", {
        Name = settings.Name or "Dropdown",
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = parent
    })
    self.Root = root

    Create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Dropdown",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = root
    })

    local btn = Create("TextButton", {
        Size = UDim2.new(0, 120, 0, 24),
        Position = UDim2.new(1, -120, 0.5, -12),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = root
    })
    Corner(btn, 4)

    local btnText = Create("TextLabel", {
        Size = UDim2.new(1, -8, 1, 0),
        Position = UDim2.new(0, 4, 0, 0),
        BackgroundTransparency = 1,
        Text = self.CurrentOption[1] or "Select",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 11,
        Font = FontBold,
        Parent = btn
    })

    local list = Create("Frame", {
        Size = UDim2.new(0, 160, 0, 0),
        Position = UDim2.new(1, -160, 1, 4),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 20,
        ClipsDescendants = true,
        Parent = root
    })
    Corner(list, 6)
    Stroke(list, Theme.Stroke, 1, 0)

    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
        Parent = list
    })
    Padding(list, 4)

    local expanded = false

    local function refreshText()
        if #self.CurrentOption == 0 then
            btnText.Text = "None"
        elseif #self.CurrentOption == 1 then
            btnText.Text = self.CurrentOption[1]
        else
            btnText.Text = "Various"
        end
    end
    refreshText()

    local optionButtons = {}

    local function buildOptions()
        for _, b in ipairs(optionButtons) do b:Destroy() end
        optionButtons = {}

        for i, opt in ipairs(options) do
            local ob = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = Theme.Element,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = i,
                Parent = list
            })
            Corner(ob, 4)

            Create("TextLabel", {
                Size = UDim2.new(1, -8, 1, 0),
                Position = UDim2.new(0, 8, 0, 0),
                BackgroundTransparency = 1,
                Text = opt,
                TextColor3 = Theme.Text,
                TextSize = 11,
                Font = FontRegular,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ob
            })

            if table.find(self.CurrentOption, opt) then
                ob.BackgroundColor3 = Theme.ElementHover
            end

            ob.MouseEnter:Connect(function()
                Tween(ob, 0.12, { BackgroundColor3 = Theme.ElementHover })
            end)
            ob.MouseLeave:Connect(function()
                local selected = table.find(self.CurrentOption, opt)
                Tween(ob, 0.12, { BackgroundColor3 = selected and Theme.ElementHover or Theme.Element })
            end)

            ob.MouseButton1Click:Connect(function()
                if not settings.MultipleOptions then
                    table.clear(self.CurrentOption)
                    table.insert(self.CurrentOption, opt)
                else
                    local idx = table.find(self.CurrentOption, opt)
                    if idx then table.remove(self.CurrentOption, idx) else table.insert(self.CurrentOption, opt) end
                end
                refreshText()
                for _, child in ipairs(list:GetChildren()) do
                    if child:IsA("TextButton") then
                        local title = child:FindFirstChildOfClass("TextLabel")
                        if title then
                            local sel = table.find(self.CurrentOption, title.Text)
                            child.BackgroundColor3 = sel and Theme.ElementHover or Theme.Element
                        end
                    end
                end
                if settings.Callback then pcall(settings.Callback, self.CurrentOption) end

                if not settings.MultipleOptions then
                    expanded = false
                    Tween(list, 0.2, { Size = UDim2.new(0, 160, 0, 0) })
                    task.delay(0.2, function() list.Visible = false end)
                end
            end)

            table.insert(optionButtons, ob)
        end
    end

    btn.MouseButton1Click:Connect(function()
        expanded = not expanded
        if expanded then
            buildOptions()
            list.Visible = true
            list.Size = UDim2.new(0, 160, 0, 0)
            local targetHeight = (#options * 26) + 8
            Tween(list, 0.2, { Size = UDim2.new(0, 160, 0, targetHeight) })
        else
            Tween(list, 0.2, { Size = UDim2.new(0, 160, 0, 0) })
            task.delay(0.2, function() list.Visible = false end)
        end
    end)

    function self:Set(v)
        if typeof(v) == "string" then v = { v } end
        self.CurrentOption = v
        refreshText()
        if settings.Callback then pcall(settings.Callback, self.CurrentOption) end
    end

    if self.Flag then LegitbotUI.Flags[self.Flag] = self end
    return self
end

--==================================================================
-- BUTTON
--==================================================================

local function CreateButton(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "Button"

    local root = Create("TextButton", {
        Name = settings.Name or "Button",
        Size = UDim2.new(1, -20, 0, 34),
        BackgroundColor3 = Theme.Element,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = parent
    })
    Corner(root, 6)
    self.Root = root

    Create("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Button",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontBold,
        Parent = root
    })

    root.MouseEnter:Connect(function() Tween(root, 0.12, { BackgroundColor3 = Theme.ElementHover }) end)
    root.MouseLeave:Connect(function() Tween(root, 0.12, { BackgroundColor3 = Theme.Element }) end)

    root.MouseButton1Click:Connect(function()
        if settings.Callback then
            local ok, err = pcall(settings.Callback)
            if not ok then warn("[LegitbotUI] Button callback error: " .. tostring(err)) end
        end
    end)

    function self:Set(v) root.Title.Text = v end
    return self
end

--==================================================================
-- LABEL
--==================================================================

local function CreateLabel(parent, text)
    local self = setmetatable({}, ElementBase)
    self.Type = "Label"
    local root = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 24),
        BackgroundTransparency = 1,
        Text = text or "Label",
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = parent
    })
    self.Root = root
    function self:Set(v) root.Text = v end
    return self
end

--==================================================================
-- PARAGRAPH
--==================================================================

local function CreateParagraph(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "Paragraph"

    local root = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 64),
        BackgroundColor3 = Theme.PanelAlt,
        BorderSizePixel = 0,
        Parent = parent
    })
    Corner(root, 6)
    Stroke(root, Theme.Stroke, 1, 0)
    self.Root = root

    local title = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 10, 0, 8),
        BackgroundTransparency = 1,
        Text = settings.Title or "Title",
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = root
    })

    local content = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 10, 0, 28),
        BackgroundTransparency = 1,
        Text = settings.Content or "",
        TextColor3 = Theme.Muted,
        TextSize = 11,
        Font = FontRegular,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = root
    })

    function self:Set(t)
        title.Text = t.Title or title.Text
        content.Text = t.Content or content.Text
    end
    return self
end

--==================================================================
-- INPUT
--==================================================================

local function CreateInput(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "Input"

    local root = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = parent
    })
    self.Root = root

    Create("TextLabel", {
        Size = UDim2.new(0.55, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Input",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = root
    })

    local box = Create("TextBox", {
        Size = UDim2.new(0, 140, 0, 26),
        Position = UDim2.new(1, -140, 0.5, -13),
        BackgroundColor3 = Theme.Element,
        BorderSizePixel = 0,
        Text = "",
        PlaceholderText = settings.PlaceholderText or "Type...",
        PlaceholderColor3 = Theme.Muted,
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = FontRegular,
        ClearTextOnFocus = false,
        Parent = root
    })
    Corner(box, 6)
    Stroke(box, Theme.Stroke, 1, 0)

    box.FocusLost:Connect(function()
        if settings.Callback then pcall(settings.Callback, box.Text) end
        if settings.RemoveTextAfterFocusLost then box.Text = "" end
    end)

    function self:Set(v) box.Text = v end
    return self
end

--==================================================================
-- KEYBIND
--==================================================================

local function CreateKeybind(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "Keybind"
    self.Flag = settings.Flag
    self.CurrentKeybind = settings.CurrentKeybind or "None"

    local root = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = parent
    })
    self.Root = root

    Create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Keybind",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = root
    })

    local btn = Create("TextButton", {
        Size = UDim2.new(0, 90, 0, 24),
        Position = UDim2.new(1, -90, 0.5, -12),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Text = self.CurrentKeybind,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 11,
        Font = FontBold,
        AutoButtonColor = false,
        Parent = root
    })
    Corner(btn, 4)

    local listening = false

    btn.MouseButton1Click:Connect(function()
        listening = true
        btn.Text = "..."
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            local keyName = input.KeyCode.Name
            self.CurrentKeybind = keyName
            btn.Text = keyName
            listening = false
            if settings.Callback then pcall(settings.Callback, keyName) end
        elseif not listening and input.KeyCode.Name == self.CurrentKeybind then
            if settings.Callback then pcall(settings.Callback, self.CurrentKeybind) end
        end
    end)

    function self:Set(v)
        self.CurrentKeybind = v
        btn.Text = v
    end

    if self.Flag then LegitbotUI.Flags[self.Flag] = self end
    return self
end

--==================================================================
-- COLORPICKER (Basit)
--==================================================================

local function CreateColorPicker(parent, settings)
    local self = setmetatable({}, ElementBase)
    self.Type = "ColorPicker"
    self.Flag = settings.Flag
    self.Color = settings.Color or Color3.fromRGB(240, 78, 78)

    local root = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = parent
    })
    self.Root = root

    Create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Color",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = root
    })

    local preview = Create("Frame", {
        Size = UDim2.new(0, 40, 0, 22),
        Position = UDim2.new(1, -40, 0.5, -11),
        BackgroundColor3 = self.Color,
        BorderSizePixel = 0,
        Parent = root
    })
    Corner(preview, 4)
    Stroke(preview, Theme.Stroke, 1, 0)

    local hueValues = {0, 0.2, 0.4, 0.6, 0.8}
    local idx = 1

    local btn = Create("TextButton", {
        Size = UDim2.new(0, 40, 0, 22),
        Position = UDim2.new(1, -88, 0.5, -11),
        BackgroundColor3 = Theme.Element,
        Text = "Next",
        TextColor3 = Theme.Text,
        TextSize = 10,
        Font = FontBold,
        BorderSizePixel = 0,
        Parent = root
    })
    Corner(btn, 4)

    btn.MouseButton1Click:Connect(function()
        idx = idx % #hueValues + 1
        self.Color = Color3.fromHSV(hueValues[idx], 0.7, 0.9)
        preview.BackgroundColor3 = self.Color
        if settings.Callback then pcall(settings.Callback, self.Color) end
    end)

    function self:Set(c)
        self.Color = c
        preview.BackgroundColor3 = c
        if settings.Callback then pcall(settings.Callback, c) end
    end

    if self.Flag then LegitbotUI.Flags[self.Flag] = self end
    return self
end

--==================================================================
-- TAB / SAYFA
--==================================================================

local TabClass = {}
TabClass.__index = TabClass

function TabClass:CreateSection(name)
    local section = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 26),
        BackgroundTransparency = 1,
        Parent = self.Page
    })
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
        Parent = self.Page
    })

    local title = Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = name or "Section",
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = section
    })
    return { Set = function(_, v) title.Text = v end }
end

function TabClass:CreateToggle(settings) return CreateToggle(self.Page, settings) end
function TabClass:CreateSlider(settings) return CreateSlider(self.Page, settings) end
function TabClass:CreateDropdown(settings) return CreateDropdown(self.Page, settings) end
function TabClass:CreateButton(settings) return CreateButton(self.Page, settings) end
function TabClass:CreateLabel(text) return CreateLabel(self.Page, text) end
function TabClass:CreateParagraph(settings) return CreateParagraph(self.Page, settings) end
function TabClass:CreateInput(settings) return CreateInput(self.Page, settings) end
function TabClass:CreateKeybind(settings) return CreateKeybind(self.Page, settings) end
function TabClass:CreateColorPicker(settings) return CreateColorPicker(self.Page, settings) end

--==================================================================
-- WINDOW
--==================================================================

local WindowClass = {}
WindowClass.__index = WindowClass

function WindowClass:CreateTab(name, icon)
    local tabBtn = Create("TextButton", {
        Name = name,
        Size = UDim2.new(0, 92, 0, 30),
        BackgroundColor3 = Theme.Element,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = self.TabBar
    })
    Corner(tabBtn, 6)

    local tabTitle = Create("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = tabBtn
    })

    local page = Create("ScrollingFrame", {
        Name = name .. "Page",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        Parent = self.ContentHolder
    })

    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = page
    })
    Padding(page, 10)

    local tab = setmetatable({
        Name = name,
        Button = tabBtn,
        Title = tabTitle,
        Page = page,
        Window = self
    }, TabClass)

    table.insert(self.Tabs, tab)

    tabBtn.MouseButton1Click:Connect(function() self:SelectTab(tab) end)

    if #self.Tabs == 1 then
        self:SelectTab(tab)
    end

    return tab
end

function WindowClass:SelectTab(tab)
    if self.ActiveTab == tab then return end
    if self.ActiveTab then
        self.ActiveTab.Page.Visible = false
        Tween(self.ActiveTab.Button, 0.15, { BackgroundColor3 = Theme.Element })
        Tween(self.ActiveTab.Title, 0.15, { TextColor3 = Theme.Muted })
    end
    self.ActiveTab = tab
    tab.Page.Visible = true
    Tween(tab.Button, 0.15, { BackgroundColor3 = Theme.Accent })
    Tween(tab.Title, 0.15, { TextColor3 = Color3.fromRGB(255, 255, 255) })
end

--==================================================================
-- PENCERE KONTROLLERİ (— ▢ ✕) + KÜÇÜLTME + KAPATMA + TEMİZLİK
--==================================================================

local function AddWindowControls(self)
    local topbar = self.Topbar
    local root = self.Root

    -- Küçült butonu (—)
    local minBtn = Create("TextButton", {
        Name = "Minimize",
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(1, -96, 0.5, -12),
        BackgroundTransparency = 1,
        Text = "—",
        TextColor3 = Theme.Muted,
        TextSize = 18,
        Font = FontBold,
        AutoButtonColor = false,
        Parent = topbar
    })

    -- Büyüt butonu (▢)
    local maxBtn = Create("TextButton", {
        Name = "Maximize",
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(1, -66, 0.5, -12),
        BackgroundTransparency = 1,
        Text = "▢",
        TextColor3 = Theme.Muted,
        TextSize = 16,
        Font = FontBold,
        AutoButtonColor = false,
        Parent = topbar
    })

    -- Kapat butonu (✕)
    local closeBtn = Create("TextButton", {
        Name = "Close",
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(1, -36, 0.5, -12),
        BackgroundTransparency = 1,
        Text = "✕",
        TextColor3 = Theme.Muted,
        TextSize = 16,
        Font = FontBold,
        AutoButtonColor = false,
        Parent = topbar
    })

    -- Hover efektleri
    local function hover(btn)
        btn.MouseEnter:Connect(function()
            Tween(btn, 0.12, { TextColor3 = Theme.Text })
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, 0.12, { TextColor3 = Theme.Muted })
        end)
    end
    hover(minBtn); hover(maxBtn); hover(closeBtn)

    -- Küçültme durumu
    local minimized = false
    local miniButton

    -- Küçük açma butonu oluştur
    local function createMiniButton()
        if miniButton and miniButton.Parent then return end
        miniButton = Create("TextButton", {
            Name = "LegitbotMiniButton",
            Size = UDim2.new(0, 44, 0, 44),
            Position = UDim2.new(0, 20, 0.5, -22),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Text = "L",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 18,
            Font = FontBold,
            AutoButtonColor = false,
            Parent = self.ScreenGui
        })
        Corner(miniButton, 10)
        Stroke(miniButton, Theme.Stroke, 1, 0)

        -- Sürükleme
        local dragging = false
        local dragStart, startPos
        miniButton.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = input.Position
                startPos = miniButton.Position
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = input.Position - dragStart
                miniButton.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)

        -- Tıklayınca geri aç
        miniButton.MouseButton1Click:Connect(function()
            minimized = false
            self.Root.Visible = true
            self.Root.Size = UDim2.new(0, 860, 0, 0)
            Tween(self.Root, 0.35, { Size = UDim2.new(0, 860, 0, 520) })
            Tween(self.Root, 0.25, { BackgroundTransparency = 0 })
            if miniButton then
                miniButton:Destroy()
                miniButton = nil
            end
        end)
    end

    -- Küçültme işlemi
    minBtn.MouseButton1Click:Connect(function()
        if minimized then return end
        minimized = true
        Tween(self.Root, 0.25, { Size = UDim2.new(0, 860, 0, 0) })
        Tween(self.Root, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.3, function()
            if minimized then
                self.Root.Visible = false
                createMiniButton()
            end
        end)
    end)

    -- Büyütme / eski boyuta dönme
    local maximized = false
    maxBtn.MouseButton1Click:Connect(function()
        maximized = not maximized
        if maximized then
            Tween(self.Root, 0.25, { Size = UDim2.new(0, 1000, 0, 620) })
            self.Root.Position = UDim2.new(0.5, -500, 0.5, -310)
            maxBtn.Text = "▣"
        else
            Tween(self.Root, 0.25, { Size = UDim2.new(0, 860, 0, 520) })
            self.Root.Position = UDim2.new(0.5, -430, 0.5, -260)
            maxBtn.Text = "▢"
        end
    end)

    -- Kapatma + eski GUI temizliği
    closeBtn.MouseButton1Click:Connect(function()
        -- Küçük butonu da kaldır
        if miniButton then
            miniButton:Destroy()
            miniButton = nil
        end
        -- Kapatma animasyonu
        Tween(self.Root, 0.25, { Size = UDim2.new(0, 860, 0, 0) })
        Tween(self.Root, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.3, function()
            -- Eski GUI'leri temizle (aynı isimli ScreenGui'ler)
            for _, gui in ipairs(CoreGui:GetChildren()) do
                if gui.Name == "LegitbotUI" and gui ~= self.ScreenGui then
                    gui:Destroy()
                end
            end
            -- Kendini kapat
            if self.ScreenGui then
                self.ScreenGui:Destroy()
            end
        end)
    end)
end

--==================================================================
-- CREATE WINDOW
--==================================================================

function LegitbotUI:CreateWindow(settings)
    settings = settings or {}

    -- Eski GUI temizliği (aynı isimli varsa kaldır)
    for _, gui in ipairs(CoreGui:GetChildren()) do
        if gui.Name == "LegitbotUI" then
            gui:Destroy()
        end
    end

    local screenGui = Create("ScreenGui", {
        Name = "LegitbotUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    })
    SafeParent(screenGui)
    self._screenGui = screenGui

    local root = Create("Frame", {
        Name = "Main",
        Size = UDim2.new(0, 860, 0, 520),
        Position = UDim2.new(0.5, -430, 0.5, -260),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = screenGui
    })
    Corner(root, 12)
    Stroke(root, Theme.Stroke, 1, 0)

    local topbar = Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = Theme.Topbar,
        BorderSizePixel = 0,
        Parent = root
    })
    Corner(topbar, 12)

    Create("TextLabel", {
        Size = UDim2.new(0, 160, 0, 20),
        Position = UDim2.new(0, 16, 0, 10),
        BackgroundTransparency = 1,
        Text = settings.Name or "Legitbot",
        TextColor3 = Theme.Text,
        TextSize = 14,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = topbar
    })

    local tabBar = Create("Frame", {
        Name = "TabBar",
        Size = UDim2.new(0, 600, 0, 30),
        Position = UDim2.new(0, 150, 0.5, -15),
        BackgroundTransparency = 1,
        Parent = topbar
    })
    Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        Parent = tabBar
    })

    local content = Create("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -24, 1, -70),
        Position = UDim2.new(0, 12, 0, 60),
        BackgroundTransparency = 1,
        Parent = root
    })

    local leftPanel = Create("Frame", {
        Name = "LeftPanel",
        Size = UDim2.new(0.5, -6, 1, 0),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = content
    })
    Corner(leftPanel, 8)
    Stroke(leftPanel, Theme.Stroke, 1, 0)

    local rightPanel = Create("Frame", {
        Name = "RightPanel",
        Size = UDim2.new(0.5, -6, 1, 0),
        Position = UDim2.new(0.5, 6, 0, 0),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = content
    })
    Corner(rightPanel, 8)
    Stroke(rightPanel, Theme.Stroke, 1, 0)

    local leftScroller = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = leftPanel
    })

    local rightScroller = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = rightPanel
    })

    -- Sağ panel (Hitbox Selection)
    local function buildRightPanel()
        Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 22),
            Position = UDim2.new(0, 10, 0, 10),
            BackgroundTransparency = 1,
            Text = "Hitbox Selection",
            TextColor3 = Theme.Text,
            TextSize = 13,
            Font = FontBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = rightPanel
        })
        Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 16),
            Position = UDim2.new(0, 10, 0, 34),
            BackgroundTransparency = 1,
            Text = "Order of hitboxes the aimbot will choose.",
            TextColor3 = Theme.Muted,
            TextSize = 10,
            Font = FontRegular,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = rightPanel
        })
        local listItems = {
            { name = "Ignore", color = Theme.DotBlue },
            { name = "Fourth", color = Theme.DotBlue },
            { name = "Third", color = Theme.DotGreen },
            { name = "Second", color = Theme.DotYellow },
            { name = "First", color = Theme.DotRed }
        }
        local y = 56
        for _, item in ipairs(listItems) do
            Create("Frame", {
                Size = UDim2.new(0, 8, 0, 8),
                Position = UDim2.new(0, 14, 0, y + 4),
                BackgroundColor3 = item.color,
                BorderSizePixel = 0,
                Parent = rightPanel
            })
            Create("TextLabel", {
                Size = UDim2.new(0, 120, 0, 16),
                Position = UDim2.new(0, 28, 0, y),
                BackgroundTransparency = 1,
                Text = item.name,
                TextColor3 = Theme.Text,
                TextSize = 11,
                Font = FontRegular,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = rightPanel
            })
            y = y + 18
        end
        local charBox = Create("Frame", {
            Size = UDim2.new(0, 150, 0, 180),
            Position = UDim2.new(0.5, -75, 0, 56),
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            Parent = rightPanel
        })
        Corner(charBox, 8)
        Stroke(charBox, Theme.Stroke, 1, 0)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "[Karakter Silueti]",
            TextColor3 = Theme.Muted,
            TextSize = 11,
            Font = FontRegular,
            Parent = charBox
        })
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = rightScroller
        })
        Padding(rightScroller, 10)

        CreateSlider(rightScroller, {
            Name = "Hitbox Advance Multiplier",
            Range = {0, 5},
            Increment = 0.1,
            CurrentValue = 1.5,
            Flag = "HitboxAdvanceMultiplier",
            Callback = function(v) end
        })
        CreateSlider(rightScroller, {
            Name = "Min Damage",
            Range = {0, 100},
            Increment = 1,
            CurrentValue = 100,
            Flag = "MinDamage",
            Callback = function(v) end
        })
        CreateToggle(rightScroller, {
            Name = "Nearest To Crosshair",
            CurrentValue = true,
            Flag = "NearestToCrosshair",
            Callback = function(v) end
        })
    end
    buildRightPanel()

    -- Sürükleme (topbar üzerinden)
    local dragging = false
    local dragStart, startPos
    topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = root.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    local window = setmetatable({
        Root = root,
        ScreenGui = screenGui,
        Topbar = topbar,
        TabBar = tabBar,
        Tabs = {},
        ActiveTab = nil,
        ContentHolder = leftScroller,
        RightPanel = rightPanel,
        RightScroller = rightScroller,
        Visible = true,
        Settings = settings
    }, WindowClass)

    -- Pencere kontrollerini ekle
    AddWindowControls(window)

    -- Açılış animasyonu
    root.Size = UDim2.new(0, 860, 0, 0)
    Tween(root, 0.4, { Size = UDim2.new(0, 860, 0, 520) })

    return window
end

--==================================================================
-- DIŞA AKTARIM
--==================================================================

return LegitbotUI
