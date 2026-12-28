--==================================================================
-- SADE RAYFIELD UYUMLU GUI (Hile yazısı yok, sadece boş menü)
-- Rayfield API'siyle uyumludur: CreateWindow, CreateTab, CreateButton...
--==================================================================

local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")

-- Tema
local Theme = {
    Background   = Color3.fromRGB(23, 25, 31),
    Topbar       = Color3.fromRGB(27, 29, 36),
    Panel        = Color3.fromRGB(28, 31, 38),
    Element      = Color3.fromRGB(35, 38, 47),
    ElementHover = Color3.fromRGB(44, 48, 58),
    Accent       = Color3.fromRGB(240, 78, 78),
    Text         = Color3.fromRGB(224, 227, 234),
    Muted        = Color3.fromRGB(155, 161, 176),
    Stroke       = Color3.fromRGB(45, 48, 58),
    Track        = Color3.fromRGB(44, 48, 58),
}

local FontRegular = Enum.Font.Gotham
local FontBold    = Enum.Font.GothamBold

local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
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
        Parent = parent
    })
end

local function Tween(obj, time, props)
    local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function SafeParent(gui)
    if gethui then gui.Parent = gethui()
    elseif syn and syn.protect_gui then syn.protect_gui(gui); gui.Parent = CoreGui
    else gui.Parent = CoreGui end
end

-- Eski GUI temizliği
for _, gui in ipairs(CoreGui:GetChildren()) do
    if gui.Name == "SadeRayfieldGUI" then gui:Destroy() end
end

--==================================================================
-- ANA PENCERE
--==================================================================

local ScreenGui = Create("ScreenGui", {
    Name = "SadeRayfieldGUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true
})
SafeParent(ScreenGui)

local Root = Create("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 700, 0, 440),
    Position = UDim2.new(0.5, -350, 0.5, -220),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Parent = ScreenGui
})
Corner(Root, 12)
Stroke(Root, Theme.Stroke, 1, 0)

Root.Size = UDim2.new(0, 700, 0, 0)
Tween(Root, 0.35, { Size = UDim2.new(0, 700, 0, 440) })

-- Üst bar
local Topbar = Create("Frame", {
    Name = "Topbar",
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundColor3 = Theme.Topbar,
    BorderSizePixel = 0,
    Parent = Root
})
Corner(Topbar, 12)

local Title = Create("TextLabel", {
    Size = UDim2.new(0, 220, 0, 22),
    Position = UDim2.new(0, 16, 0, 15),
    BackgroundTransparency = 1,
    Text = "Benim Menüm",
    TextColor3 = Theme.Text,
    TextSize = 15,
    Font = FontBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = Topbar
})

-- Sekme barı
local TabBar = Create("Frame", {
    Name = "TabBar",
    Size = UDim2.new(0, 400, 0, 30),
    Position = UDim2.new(0, 160, 0.5, -15),
    BackgroundTransparency = 1,
    Parent = Topbar
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 8),
    Parent = TabBar
})

-- Kontroller
local minBtn = Create("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -96, 0.5, -12), BackgroundTransparency = 1, Text = "—", TextColor3 = Theme.Muted, TextSize = 18, Font = FontBold, AutoButtonColor = false, Parent = Topbar })
local maxBtn = Create("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -66, 0.5, -12), BackgroundTransparency = 1, Text = "▢", TextColor3 = Theme.Muted, TextSize = 16, Font = FontBold, AutoButtonColor = false, Parent = Topbar })
local closeBtn = Create("TextButton", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(1, -36, 0.5, -12), BackgroundTransparency = 1, Text = "✕", TextColor3 = Theme.Muted, TextSize = 16, Font = FontBold, AutoButtonColor = false, Parent = Topbar })

local function hover(btn)
    btn.MouseEnter:Connect(function() Tween(btn, 0.12, { TextColor3 = Theme.Text }) end)
    btn.MouseLeave:Connect(function() Tween(btn, 0.12, { TextColor3 = Theme.Muted }) end)
end
hover(minBtn); hover(maxBtn); hover(closeBtn)

-- İçerik
local Content = Create("Frame", {
    Size = UDim2.new(1, -24, 1, -68),
    Position = UDim2.new(0, 12, 0, 60),
    BackgroundTransparency = 1,
    Parent = Root
})

local MainPanel = Create("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Parent = Content
})
Corner(MainPanel, 8)
Stroke(MainPanel, Theme.Stroke, 1, 0)

local Scroller = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Parent = MainPanel
})
Create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 8),
    Parent = Scroller
})
Create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10),
    Parent = Scroller
})

-- Sürükleme
local dragging, dragStart, startPos
Topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Root.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- Küçültme
local minimized = false
local miniBtn

local function createMini()
    if miniBtn and miniBtn.Parent then return end
    miniBtn = Create("TextButton", {
        Size = UDim2.new(0, 46, 0, 46),
        Position = UDim2.new(0, 20, 0.5, -23),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Text = "M",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 18,
        Font = FontBold,
        AutoButtonColor = false,
        Parent = ScreenGui
    })
    Corner(miniBtn, 10)
    Stroke(miniBtn, Theme.Stroke, 1, 0)

    local mdragging, mdragStart, mstartPos
    miniBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            mdragging = true
            mdragStart = input.Position
            mstartPos = miniBtn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if mdragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - mdragStart
            miniBtn.Position = UDim2.new(mstartPos.X.Scale, mstartPos.X.Offset + delta.X, mstartPos.Y.Scale, mstartPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then mdragging = false end
    end)

    miniBtn.MouseButton1Click:Connect(function()
        minimized = false
        Root.Visible = true
        Tween(Root, 0.3, { Size = UDim2.new(0, 700, 0, 440) })
        if miniBtn then miniBtn:Destroy(); miniBtn = nil end
    end)
end

minBtn.MouseButton1Click:Connect(function()
    if minimized then return end
    minimized = true
    Tween(Root, 0.25, { Size = UDim2.new(0, 700, 0, 0) })
    task.delay(0.3, function()
        if minimized then
            Root.Visible = false
            createMini()
        end
    end)
end)

-- Büyütme
local maximized = false
maxBtn.MouseButton1Click:Connect(function()
    maximized = not maximized
    if maximized then
        Tween(Root, 0.25, { Size = UDim2.new(0, 920, 0, 540) })
        Root.Position = UDim2.new(0.5, -460, 0.5, -270)
        maxBtn.Text = "▣"
    else
        Tween(Root, 0.25, { Size = UDim2.new(0, 700, 0, 440) })
        Root.Position = UDim2.new(0.5, -350, 0.5, -220)
        maxBtn.Text = "▢"
    end
end)

-- Kapatma
closeBtn.MouseButton1Click:Connect(function()
    if miniBtn then miniBtn:Destroy(); miniBtn = nil end
    Tween(Root, 0.25, { Size = UDim2.new(0, 700, 0, 0) })
    task.delay(0.3, function() ScreenGui:Destroy() end)
end)

--==================================================================
-- RAYFIELD UYUMLU SINIFLAR
--==================================================================

local Tabs = {}
local ActiveTab

local function SelectTab(tab)
    if ActiveTab == tab then return end
    if ActiveTab then
        ActiveTab.Page.Visible = false
        Tween(ActiveTab.Button, 0.15, { BackgroundColor3 = Theme.Element })
        Tween(ActiveTab.Title, 0.15, { TextColor3 = Theme.Muted })
    end
    ActiveTab = tab
    tab.Page.Visible = true
    Tween(tab.Button, 0.15, { BackgroundColor3 = Theme.Accent })
    Tween(tab.Title, 0.15, { TextColor3 = Color3.fromRGB(255, 255, 255) })
end

local TabClass = {}
TabClass.__index = TabClass

function TabClass:CreateSection(name)
    local section = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 24),
        BackgroundTransparency = 1,
        Text = name or "Section",
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = self.Page
    })
    return { Set = function(_, v) section.Text = v end }
end

function TabClass:CreateButton(settings)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundColor3 = Theme.Element,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = self.Page
    })
    Corner(btn, 6)
    Create("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Button",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = btn
    })
    btn.MouseEnter:Connect(function() Tween(btn, 0.12, { BackgroundColor3 = Theme.ElementHover }) end)
    btn.MouseLeave:Connect(function() Tween(btn, 0.12, { BackgroundColor3 = Theme.Element }) end)
    btn.MouseButton1Click:Connect(function()
        if settings.Callback then pcall(settings.Callback) end
    end)
    return { Set = function(_, v) end }
end

function TabClass:CreateToggle(settings)
    local state = settings.CurrentValue or false
    local row = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = self.Page
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Toggle",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
    })
    local switch = Create("TextButton", {
        Size = UDim2.new(0, 38, 0, 20),
        Position = UDim2.new(1, -38, 0.5, -10),
        BackgroundColor3 = state and Theme.Accent or Theme.Track,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = row
    })
    Corner(switch, 10)
    local knob = Create("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Parent = switch
    })
    Corner(knob, 7)
    local function refresh()
        if state then
            Tween(switch, 0.2, { BackgroundColor3 = Theme.Accent })
            Tween(knob, 0.2, { Position = UDim2.new(1, -17, 0.5, -7) })
        else
            Tween(switch, 0.2, { BackgroundColor3 = Theme.Track })
            Tween(knob, 0.2, { Position = UDim2.new(0, 3, 0.5, -7) })
        end
    end
    switch.MouseButton1Click:Connect(function()
        state = not state
        refresh()
        if settings.Callback then pcall(settings.Callback, state) end
    end)
    return { Set = function(_, v) state = v; refresh() end }
end

function TabClass:CreateSlider(settings)
    local minV = settings.Range and settings.Range[1] or 0
    local maxV = settings.Range and settings.Range[2] or 100
    local value = settings.CurrentValue or minV
    local row = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 52),
        BackgroundTransparency = 1,
        Parent = self.Page
    })
    Create("TextLabel", {
        Size = UDim2.new(0.7, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = settings.Name or "Slider",
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
    })
    local valueLabel = Create("TextLabel", {
        Size = UDim2.new(0.3, 0, 0, 18),
        Position = UDim2.new(0.7, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value) .. (settings.Suffix or ""),
        TextColor3 = Theme.Muted,
        TextSize = 11,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = row
    })
    local track = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 28),
        BackgroundColor3 = Theme.Track,
        BorderSizePixel = 0,
        Parent = row
    })
    Corner(track, 3)
    local fill = Create("Frame", {
        Size = UDim2.new((value - minV) / math.max(1, maxV - minV), 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = track
    })
    Corner(fill, 3)
    local draggingSlider = false
    local function setFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local newValue = math.floor(minV + rel * (maxV - minV) + 0.5)
        if newValue ~= value then
            value = newValue
            fill.Size = UDim2.new(rel, 0, 1, 0)
            valueLabel.Text = tostring(value) .. (settings.Suffix or "")
            if settings.Callback then pcall(settings.Callback, value) end
        end
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSlider = true
            setFromX(input.Position.X)
        end
    end)
    track.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then draggingSlider = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
            setFromX(input.Position.X)
        end
    end)
    return { Set = function(_, v) value = v; fill.Size = UDim2.new((v - minV) / math.max(1, maxV - minV), 0, 1, 0); valueLabel.Text = tostring(v) .. (settings.Suffix or "") end }
end

function TabClass:CreateLabel(text)
    return Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 24),
        BackgroundTransparency = 1,
        Text = text or "Label",
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = self.Page
    })
end

function TabClass:CreateParagraph(settings)
    local root = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 64),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Parent = self.Page
    })
    Corner(root, 6)
    Stroke(root, Theme.Stroke, 1, 0)
    Create("TextLabel", {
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
    Create("TextLabel", {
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
    return { Set = function(_, t) end }
end

function TabClass:CreateKeybind(settings)
    local row = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = self.Page
    })
    Create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Keybind",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
    })
    local btn = Create("TextButton", {
        Size = UDim2.new(0, 90, 0, 24),
        Position = UDim2.new(1, -90, 0.5, -12),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Text = settings.CurrentKeybind or "None",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 11,
        Font = FontBold,
        AutoButtonColor = false,
        Parent = row
    })
    Corner(btn, 4)
    return { Set = function(_, v) btn.Text = v end }
end

function TabClass:CreateInput(settings)
    local row = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = self.Page
    })
    Create("TextLabel", {
        Size = UDim2.new(0.55, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Input",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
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
        Parent = row
    })
    Corner(box, 6)
    Stroke(box, Theme.Stroke, 1, 0)
    box.FocusLost:Connect(function()
        if settings.Callback then pcall(settings.Callback, box.Text) end
    end)
    return { Set = function(_, v) box.Text = v end }
end

function TabClass:CreateDropdown(settings)
    local row = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = self.Page
    })
    Create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Dropdown",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
    })
    local btn = Create("TextButton", {
        Size = UDim2.new(0, 120, 0, 24),
        Position = UDim2.new(1, -120, 0.5, -12),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Text = (settings.CurrentOption and settings.CurrentOption[1]) or "Select",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 11,
        Font = FontBold,
        AutoButtonColor = false,
        Parent = row
    })
    Corner(btn, 4)
    return { Set = function(_, v) btn.Text = tostring(v) end }
end

function TabClass:CreateColorPicker(settings)
    local row = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 36),
        BackgroundTransparency = 1,
        Parent = self.Page
    })
    Create("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = settings.Name or "Color",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontRegular,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
    })
    local preview = Create("Frame", {
        Size = UDim2.new(0, 40, 0, 22),
        Position = UDim2.new(1, -40, 0.5, -11),
        BackgroundColor3 = settings.Color or Theme.Accent,
        BorderSizePixel = 0,
        Parent = row
    })
    Corner(preview, 4)
    return { Set = function(_, c) preview.BackgroundColor3 = c end }
end

-- Sekme oluşturma
local WindowClass = {}
WindowClass.__index = WindowClass

function WindowClass:CreateTab(name)
    local btn = Create("TextButton", {
        Size = UDim2.new(0, 95, 0, 30),
        BackgroundColor3 = Theme.Element,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Parent = TabBar
    })
    Corner(btn, 6)
    local title = Create("TextLabel", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = btn
    })
    local page = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        Parent = Scroller
    })
    local tab = setmetatable({ Button = btn, Title = title, Page = page }, TabClass)
    table.insert(Tabs, tab)
    btn.MouseButton1Click:Connect(function() SelectTab(tab) end)
    if #Tabs == 1 then SelectTab(tab) end
    return tab
end

function WindowClass:SelectTab(tab) SelectTab(tab) end

local Window = setmetatable({ Root = Root, ScreenGui = ScreenGui, Topbar = Topbar, Tabs = Tabs }, WindowClass)

--==================================================================
-- RAYFIELD API TABLOSU (Sadeleştirilmiş)
--==================================================================

local RayfieldLibrary = {}
RayfieldLibrary.Flags = {}
RayfieldLibrary.Theme = { Default = Theme }

function RayfieldLibrary:CreateWindow(settings)
    Title.Text = (settings and settings.Name) or "Benim Menüm"
    return Window
end

function RayfieldLibrary:Notify(data)
    local n = Create("Frame", {
        Size = UDim2.new(0, 300, 0, 76),
        Position = UDim2.new(1, -320, 1, -96),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Parent = ScreenGui
    })
    Corner(n, 8)
    Stroke(n, Theme.Stroke, 1, 1)
    Create("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = n })
    local titleLbl = Create("TextLabel", {
        Size = UDim2.new(1, -30, 0, 22),
        Position = UDim2.new(0, 14, 0, 8),
        BackgroundTransparency = 1,
        Text = data.Title or "Bildirim",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FontBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        Parent = n
    })
    local contentLbl = Create("TextLabel", {
        Size = UDim2.new(1, -30, 0, 32),
        Position = UDim2.new(0, 14, 0, 32),
        BackgroundTransparency = 1,
        Text = data.Content or "",
        TextColor3 = Theme.Muted,
        TextSize = 11,
        Font = FontRegular,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextTransparency = 1,
        Parent = n
    })
    Tween(n, 0.35, { BackgroundTransparency = 0 })
    Stroke(n, Theme.Stroke, 1, 0)
    Tween(titleLbl, 0.35, { TextTransparency = 0 })
    Tween(contentLbl, 0.35, { TextTransparency = 0 })
    task.delay(data.Duration or 3, function()
        if not n.Parent then return end
        Tween(n, 0.35, { BackgroundTransparency = 1 })
        Tween(titleLbl, 0.3, { TextTransparency = 1 })
        Tween(contentLbl, 0.3, { TextTransparency = 1 })
        task.wait(0.4)
        n:Destroy()
    end)
end

function RayfieldLibrary:ChangeTheme(name) end
function RayfieldLibrary:Destroy()
    if ScreenGui then ScreenGui:Destroy() end
end

--==================================================================
-- DIŞA AKTARIM
--==================================================================

return RayfieldLibrary
