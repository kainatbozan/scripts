--==================================================================
-- RAYFIELD BENZERİ GUI KÜTÜPHANESİ v2
-- Sadece arayüz. Aynı API, tamamen yenilenmiş görünüm.
--==================================================================

local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")
local Players          = game:GetService("Players")
local GuiService       = game:GetService("GuiService")

--==================================================================
-- TEMA (ekran görüntüsündeki mor / kırmızı palet)
--==================================================================

local Theme = {
	Window        = Color3.fromRGB(21, 22, 30),
	Topbar        = Color3.fromRGB(26, 27, 37),
	Rail          = Color3.fromRGB(18, 19, 26),
	Card          = Color3.fromRGB(28, 30, 41),
	CardHeader    = Color3.fromRGB(31, 33, 45),
	Row           = Color3.fromRGB(35, 37, 49),
	RowHover      = Color3.fromRGB(43, 46, 60),
	Stroke        = Color3.fromRGB(44, 47, 62),
	StrokeSoft    = Color3.fromRGB(37, 39, 52),
	Text          = Color3.fromRGB(230, 232, 240),
	Muted         = Color3.fromRGB(140, 145, 162),
	Faint         = Color3.fromRGB(96, 101, 118),
	Accent        = Color3.fromRGB(126, 92, 226),
	AccentSoft    = Color3.fromRGB(86, 66, 158),
	Red           = Color3.fromRGB(232, 76, 84),
	RedSoft       = Color3.fromRGB(120, 48, 54),
	Green         = Color3.fromRGB(96, 208, 132),
	Track         = Color3.fromRGB(45, 47, 61),
}

local FontReg  = Enum.Font.Gotham
local FontMed  = Enum.Font.GothamMedium
local FontBold = Enum.Font.GothamBold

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
		Parent = parent,
	})
end

local function Pad(parent, top, right, bottom, left)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
		Parent = parent,
	})
end

local function Tween(obj, time, props, style)
	local t = TweenService:Create(
		obj,
		TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		props
	)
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

local function Track(conn)
	table.insert(Rayfield.Connections, conn)
	return conn
end

--==================================================================
-- İKONLAR (asset yok, hepsi frame ile çiziliyor)
--==================================================================

local function DrawIcon(parent, kind, size, color)
	size = size or 18
	color = color or Theme.Muted

	local holder = Create("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent,
	})

	local function part(w, h, x, y, radius, filled)
		local f = Create("Frame", {
			Size = UDim2.fromOffset(w, h),
			Position = UDim2.fromOffset(x, y),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			BackgroundTransparency = filled and 0 or 1,
			BorderSizePixel = 0,
			Parent = holder,
		})
		if radius then Corner(f, radius) end
		if not filled then Stroke(f, color, 1.4, 0) end
		return f
	end

	local c = size / 2

	if kind == "crosshair" then
		part(size - 4, size - 4, c, c, size, false)
		part(size - 1, 1.4, c, c, 1, true)
		part(1.4, size - 1, c, c, 1, true)
	elseif kind == "user" then
		part(size * 0.42, size * 0.42, c, size * 0.3, size, true)
		local body = part(size * 0.72, size * 0.34, c, size * 0.78, size, false)
		body.AnchorPoint = Vector2.new(0.5, 0.5)
	elseif kind == "eye" then
		part(size - 2, size * 0.62, c, c, size, false)
		part(4, 4, c, c, 4, true)
	elseif kind == "box" then
		part(size - 4, size - 4, c, c, 2, false)
		part(3, 3, c, c, 1, true)
	elseif kind == "wrench" then
		local a = part(2.6, size - 3, c - 2, c, 1, true)
		a.Rotation = -40
		local b = part(2.6, size - 6, c + 3, c - 2, 1, true)
		b.Rotation = -40
	elseif kind == "folder" then
		part(size - 4, size * 0.62, c, c + 2, 2, false)
		part(size * 0.4, 2, c - 3, 3, 1, true)
	elseif kind == "code" then
		local a = part(2.4, size * 0.55, c - 3, c, 1, true)
		a.Rotation = 40
		local b = part(2.4, size * 0.55, c + 3, c, 1, true)
		b.Rotation = -40
	elseif kind == "gear" then
		part(size - 6, size - 6, c, c, size, false)
		for i = 1, 4 do
			local ang = math.rad(i * 90)
			part(3, 3, c + math.cos(ang) * (size / 2 - 2), c + math.sin(ang) * (size / 2 - 2), 1, true)
		end
	elseif kind == "dot" then
		part(6, 6, c, c, 6, true)
	elseif kind == "logo" then
		local sq = part(size, size, c, c, 4, true)
		sq.BackgroundColor3 = Theme.Accent
		local dot = part(5, 5, c, c, 3, true)
		dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	end

	return holder
end

--==================================================================
-- KÜTÜPHANE
--==================================================================

local Rayfield = {}
Rayfield.Flags = {}
Rayfield.Theme = Theme
Rayfield.Connections = {}
Rayfield._screenGui = nil

--==================================================================
-- BİLDİRİM
--==================================================================

local NotifHolder = nil

local function EnsureNotifs(gui)
	if NotifHolder and NotifHolder.Parent then return end
	NotifHolder = Create("Frame", {
		Name = "Notifications",
		Size = UDim2.new(0, 300, 1, -24),
		Position = UDim2.new(1, -316, 0, 12),
		BackgroundTransparency = 1,
		ZIndex = 200,
		Parent = gui,
	})
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, 8),
		Parent = NotifHolder,
	})
end

function Rayfield:Notify(data)
	data = data or {}
	if not self._screenGui then return end
	EnsureNotifs(self._screenGui)

	local card = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = NotifHolder,
	})
	Corner(card, 8)
	local stroke = Stroke(card, Theme.Stroke, 1, 1)

	Create("Frame", {
		Size = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		Parent = card,
	})

	local title = Create("TextLabel", {
		Size = UDim2.new(1, -26, 0, 20),
		Position = UDim2.new(0, 14, 0, 10),
		BackgroundTransparency = 1,
		Text = data.Title or "Bildirim",
		TextColor3 = Theme.Text,
		TextSize = 13,
		Font = FontBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = 1,
		Parent = card,
	})

	local desc = Create("TextLabel", {
		Size = UDim2.new(1, -26, 0, 28),
		Position = UDim2.new(0, 14, 0, 32),
		BackgroundTransparency = 1,
		Text = data.Content or "",
		TextColor3 = Theme.Muted,
		TextSize = 11,
		Font = FontReg,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTransparency = 1,
		Parent = card,
	})

	Tween(card, 0.3, { BackgroundTransparency = 0, Size = UDim2.new(1, 0, 0, 66) })
	Tween(stroke, 0.3, { Transparency = 0 })
	Tween(title, 0.25, { TextTransparency = 0 })
	task.wait(0.05)
	Tween(desc, 0.25, { TextTransparency = 0 })

	task.delay(data.Duration or 5, function()
		if not card.Parent then return end
		Tween(card, 0.25, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) })
		Tween(title, 0.2, { TextTransparency = 1 })
		Tween(desc, 0.2, { TextTransparency = 1 })
		task.wait(0.3)
		card:Destroy()
	end)
end

--==================================================================
-- ELEMAN TABANI
--==================================================================

local Element = {}
Element.__index = Element

function Element:SetVisible(v) self.Root.Visible = v end
function Element:SetLayoutOrder(n) self.Root.LayoutOrder = n end
function Element:Destroy() self.Root:Destroy() end

local function BaseRow(parent, name, height)
	local self = setmetatable({}, Element)
	self.Root = Create("Frame", {
		Name = name or "Element",
		Size = UDim2.new(1, 0, 0, height or 32),
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent,
	})
	Corner(self.Root, 6)

	local label = Create("TextLabel", {
		Size = UDim2.new(0.62, 0, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		BackgroundTransparency = 1,
		Text = name or "",
		TextColor3 = Theme.Text,
		TextSize = 12,
		Font = FontReg,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = self.Root,
	})
	self.Label = label

	self.Root.MouseEnter:Connect(function()
		Tween(self.Root, 0.12, { BackgroundTransparency = 0 })
	end)
	self.Root.MouseLeave:Connect(function()
		Tween(self.Root, 0.12, { BackgroundTransparency = 1 })
	end)

	return self
end

local function Store(self, settings)
	if settings.Flag then
		self.Flag = settings.Flag
		Rayfield.Flags[settings.Flag] = self
	end
end

-- Toggle
local function CreateToggle(parent, settings)
	local self = BaseRow(parent, settings.Name, 32)
	self.Type = "Toggle"
	self.Value = settings.CurrentValue or false

	local switch = Create("TextButton", {
		Size = UDim2.fromOffset(34, 18),
		Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = Theme.Track,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = self.Root,
	})
	Corner(switch, 9)

	local knob = Create("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.new(0, 3, 0.5, -6),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Parent = switch,
	})
	Corner(knob, 6)

	local function paint()
		if self.Value then
			Tween(switch, 0.18, { BackgroundColor3 = Theme.Accent })
			Tween(knob, 0.18, { Position = UDim2.new(1, -15, 0.5, -6) })
		else
			Tween(switch, 0.18, { BackgroundColor3 = Theme.Track })
			Tween(knob, 0.18, { Position = UDim2.new(0, 3, 0.5, -6) })
		end
	end
	paint()

	switch.MouseButton1Click:Connect(function()
		self.Value = not self.Value
		paint()
		if settings.Callback then pcall(settings.Callback, self.Value) end
	end)

	function self:Set(v)
		self.Value = v and true or false
		paint()
		if settings.Callback then pcall(settings.Callback, self.Value) end
	end

	Store(self, settings)
	return self
end

-- Slider
local function CreateSlider(parent, settings)
	local minV = settings.Range and settings.Range[1] or 0
	local maxV = settings.Range and settings.Range[2] or 100
	local inc = settings.Increment or 1

	local self = BaseRow(parent, settings.Name, 44)
	self.Type = "Slider"
	self.Value = math.clamp(settings.CurrentValue or minV, minV, maxV)

	local valueLabel = Create("TextLabel", {
		Size = UDim2.new(0, 80, 0, 16),
		Position = UDim2.new(1, -90, 0, 6),
		BackgroundTransparency = 1,
		Text = tostring(self.Value) .. (settings.Suffix and (" " .. settings.Suffix) or ""),
		TextColor3 = Theme.Red,
		TextSize = 11,
		Font = FontBold,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = self.Root,
	})

	local track = Create("Frame", {
		Size = UDim2.new(1, -20, 0, 4),
		Position = UDim2.new(0, 10, 0, 28),
		BackgroundColor3 = Theme.Track,
		BorderSizePixel = 0,
		Parent = self.Root,
	})
	Corner(track, 2)

	local fill = Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Theme.Red,
		BorderSizePixel = 0,
		Parent = track,
	})
	Corner(fill, 2)

	local hit = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 0.5, -8),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = track,
	})

	local function paint()
		local alpha = (self.Value - minV) / math.max(1e-5, maxV - minV)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		valueLabel.Text = tostring(self.Value) .. (settings.Suffix and (" " .. settings.Suffix) or "")
	end
	paint()

	local dragging = false

	local function applyFromX(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local raw = minV + rel * (maxV - minV)
		local snapped = math.clamp(math.floor(raw / inc + 0.5) * inc, minV, maxV)
		if snapped ~= self.Value then
			self.Value = snapped
			paint()
			if settings.Callback then pcall(settings.Callback, self.Value) end
		end
	end

	hit.MouseButton1Down:Connect(function()
		dragging = true
		applyFromX(UserInputService:GetMouseLocation().X)
	end)

	Track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			applyFromX(input.Position.X)
		end
	end))

	Track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	function self:Set(v)
		self.Value = math.clamp(v, minV, maxV)
		paint()
		if settings.Callback then pcall(settings.Callback, self.Value) end
	end

	Store(self, settings)
	return self
end

-- Keybind
local function CreateKeybind(parent, settings)
	local self = BaseRow(parent, settings.Name, 32)
	self.Type = "Keybind"
	self.Value = settings.CurrentKeybind or "None"

	local pill = Create("TextButton", {
		Size = UDim2.fromOffset(80, 20),
		Position = UDim2.new(1, -90, 0.5, -10),
		BackgroundColor3 = Theme.Red,
		BorderSizePixel = 0,
		Text = self.Value,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 10,
		Font = FontBold,
		AutoButtonColor = false,
		Parent = self.Root,
	})
	Corner(pill, 4)

	local listening = false

	pill.MouseButton1Click:Connect(function()
		listening = true
		pill.Text = "..."
		pill.BackgroundColor3 = Theme.Accent
	end)

	Track(UserInputService.InputBegan:Connect(function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				self.Value = input.KeyCode.Name
				pill.Text = self.Value
				pill.BackgroundColor3 = Theme.Red
				listening = false
				if settings.Callback then pcall(settings.Callback, self.Value) end
			end
			return
		end
		if processed then return end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == self.Value then
			if settings.Callback then pcall(settings.Callback, self.Value) end
		end
	end))

	function self:Set(v)
		self.Value = v
		pill.Text = v
		if settings.Callback then pcall(settings.Callback, v) end
	end

	Store(self, settings)
	return self
end

-- Dropdown
local function CreateDropdown(parent, settings)
	local options = settings.Options or {}
	local self = BaseRow(parent, settings.Name, 32)
	self.Type = "Dropdown"
	self.Value = settings.CurrentOption or (options[1] and { options[1] } or {})
	if type(self.Value) == "string" then self.Value = { self.Value } end

	local btn = Create("TextButton", {
		Size = UDim2.fromOffset(120, 20),
		Position = UDim2.new(1, -130, 0.5, -10),
		BackgroundColor3 = Theme.Row,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = self.Root,
	})
	Corner(btn, 4)
	Stroke(btn, Theme.Stroke, 1, 0)

	local btnText = Create("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = self.Value[1] or "Seç",
		TextColor3 = Theme.Text,
		TextSize = 11,
		Font = FontReg,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = btn,
	})

	local arrow = Create("TextLabel", {
		Size = UDim2.new(0, 12, 1, 0),
		Position = UDim2.new(1, -14, 0, 0),
		BackgroundTransparency = 1,
		Text = "▾",
		TextColor3 = Theme.Muted,
		TextSize = 10,
		Parent = btn,
	})

	local list = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		Position = UDim2.new(0, 0, 1, 4),
		BackgroundColor3 = Theme.Card,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 60,
		Parent = self.Root,
	})
	Corner(list, 6)
	Stroke(list, Theme.Stroke, 1, 0)
	Pad(list, 4, 4, 4, 4)
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = list,
	})

	local open = false

	local function refreshText()
		if #self.Value == 0 then
			btnText.Text = "Yok"
		elseif #self.Value == 1 then
			btnText.Text = self.Value[1]
		else
			btnText.Text = "Çeşitli"
		end
	end

	local function build()
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end

		for i, opt in ipairs(options) do
			local ob = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundColor3 = Theme.Row,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = i,
				ZIndex = 61,
				Parent = list,
			})
			Corner(ob, 4)

			local ol = Create("TextLabel", {
				Size = UDim2.new(1, -12, 1, 0),
				Position = UDim2.new(0, 8, 0, 0),
				BackgroundTransparency = 1,
				Text = opt,
				TextColor3 = Theme.Text,
				TextSize = 11,
				Font = FontReg,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 61,
				Parent = ob,
			})

			if table.find(self.Value, opt) then
				ob.BackgroundColor3 = Theme.AccentSoft
				ol.TextColor3 = Color3.fromRGB(255, 255, 255)
			end

			ob.MouseEnter:Connect(function()
				Tween(ob, 0.1, { BackgroundColor3 = Theme.RowHover })
			end)
			ob.MouseLeave:Connect(function()
				local sel = table.find(self.Value, opt)
				ob.BackgroundColor3 = sel and Theme.AccentSoft or Theme.Row
			end)

			ob.MouseButton1Click:Connect(function()
				if not settings.MultipleOptions then
					self.Value = { opt }
					open = false
					Tween(list, 0.15, { Size = UDim2.new(1, 0, 0, 0) })
					task.delay(0.15, function() list.Visible = false end)
				else
					local idx = table.find(self.Value, opt)
					if idx then
						table.remove(self.Value, idx)
					else
						table.insert(self.Value, opt)
					end
				end
				refreshText()
				build()
				if settings.Callback then pcall(settings.Callback, self.Value) end
			end)
		end
	end

	btn.MouseButton1Click:Connect(function()
		open = not open
		if open then
			build()
			list.Visible = true
			list.Size = UDim2.new(1, 0, 0, 0)
			Tween(list, 0.18, { Size = UDim2.new(1, 0, 0, #options * 24 + 8) })
		else
			Tween(list, 0.15, { Size = UDim2.new(1, 0, 0, 0) })
			task.delay(0.15, function() list.Visible = false end)
		end
	end)

	function self:Set(v)
		if type(v) == "string" then v = { v } end
		self.Value = v
		refreshText()
		if settings.Callback then pcall(settings.Callback, self.Value) end
	end

	refreshText()
	Store(self, settings)
	return self
end

-- Input
local function CreateInput(parent, settings)
	local self = BaseRow(parent, settings.Name, 32)
	self.Type = "Input"

	local box = Create("TextBox", {
		Size = UDim2.fromOffset(150, 20),
		Position = UDim2.new(1, -160, 0.5, -10),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		Text = settings.CurrentValue or "",
		PlaceholderText = settings.PlaceholderText or "Yaz...",
		PlaceholderColor3 = Theme.Faint,
		TextColor3 = Theme.Text,
		TextSize = 11,
		Font = FontReg,
		ClearTextOnFocus = false,
		Parent = self.Root,
	})
	Corner(box, 4)
	Stroke(box, Theme.Stroke, 1, 0)
	Pad(box, 0, 6, 0, 6)

	box.FocusLost:Connect(function()
		if settings.Callback then pcall(settings.Callback, box.Text) end
		if settings.RemoveTextAfterFocusLost then box.Text = "" end
	end)

	function self:Set(v)
		box.Text = v
		if settings.Callback then pcall(settings.Callback, v) end
	end

	Store(self, settings)
	return self
end

-- Button
local function CreateButton(parent, settings)
	local self = setmetatable({}, Element)
	self.Type = "Button"

	local root = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Theme.Row,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = parent,
	})
	Corner(root, 6)
	Stroke(root, Theme.StrokeSoft, 1, 0)
	self.Root = root

	local label = Create("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = settings.Name or "Buton",
		TextColor3 = Theme.Text,
		TextSize = 12,
		Font = FontBold,
		Parent = root,
	})
	self.Label = label

	root.MouseEnter:Connect(function() Tween(root, 0.12, { BackgroundColor3 = Theme.RowHover }) end)
	root.MouseLeave:Connect(function() Tween(root, 0.12, { BackgroundColor3 = Theme.Row }) end)

	root.MouseButton1Click:Connect(function()
		if settings.Callback then
			local ok, err = pcall(settings.Callback)
			if not ok then
				warn("[Rayfield] Buton hatası: " .. tostring(err))
				label.Text = "Hata"
				task.wait(0.6)
				label.Text = settings.Name or "Buton"
			end
		end
	end)

	function self:Set(v) label.Text = v end
	return self
end

-- Label
local function CreateLabel(parent, text, color)
	local self = setmetatable({}, Element)
	self.Type = "Label"

	local root = Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = text or "",
		TextColor3 = color or Theme.Muted,
		TextSize = 11,
		Font = FontReg,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = parent,
	})
	self.Root = root

	function self:Set(v, c)
		root.Text = v
		if c then root.TextColor3 = c end
	end
	return self
end

-- Paragraph
local function CreateParagraph(parent, settings)
	local self = setmetatable({}, Element)
	self.Type = "Paragraph"

	local root = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = parent,
	})
	Corner(root, 6)
	Stroke(root, Theme.StrokeSoft, 1, 0)
	Pad(root, 8, 10, 8, 10)
	self.Root = root

	local title = Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Text = settings.Title or "Başlık",
		TextColor3 = Theme.Text,
		TextSize = 11,
		Font = FontBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = root,
	})

	local content = Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		Position = UDim2.new(0, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = settings.Content or "",
		TextColor3 = Theme.Muted,
		TextSize = 11,
		Font = FontReg,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = root,
	})

	function self:Set(t)
		title.Text = t.Title or title.Text
		content.Text = t.Content or content.Text
	end
	return self
end

-- Divider
local function CreateDivider(parent)
	local self = setmetatable({}, Element)
	self.Type = "Divider"
	self.Root = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.StrokeSoft,
		BorderSizePixel = 0,
		Parent = parent,
	})
	return self
end

-- ColorPicker (hue kaydırıcı)
local function CreateColorPicker(parent, settings)
	local self = BaseRow(parent, settings.Name, 32)
	self.Type = "ColorPicker"
	self.Value = settings.Color or Theme.Accent

	local swatch = Create("Frame", {
		Size = UDim2.fromOffset(34, 18),
		Position = UDim2.new(1, -44, 0.5, -9),
		BackgroundColor3 = self.Value,
		BorderSizePixel = 0,
		Parent = self.Root,
	})
	Corner(swatch, 4)
	Stroke(swatch, Theme.Stroke, 1, 0)

	local hue = 0

	swatch.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		local moving = true
		local conn
		conn = Track(UserInputService.InputChanged:Connect(function(i)
			if not moving then return end
			if i.UserInputType == Enum.UserInputType.MouseMovement then
				hue = (hue + i.Delta.X / 200) % 1
				self.Value = Color3.fromHSV(hue, 0.65, 0.95)
				swatch.BackgroundColor3 = self.Value
				if settings.Callback then pcall(settings.Callback, self.Value) end
			end
		end))
		Track(UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then moving = false end
		end))
	end)

	function self:Set(c)
		self.Value = c
		local h = c:ToHSV()
		hue = h
		swatch.BackgroundColor3 = c
		if settings.Callback then pcall(settings.Callback, c) end
	end

	Store(self, settings)
	return self
end

-- Image
local function CreateImage(parent, assetId, height)
	local self = setmetatable({}, Element)
	self.Type = "Image"
	self.Root = Create("ImageLabel", {
		Size = UDim2.new(1, 0, 0, height or 180),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		Image = type(assetId) == "number" and ("rbxassetid://" .. assetId) or (assetId or ""),
		ScaleType = Enum.ScaleType.Fit,
		Parent = parent,
	})
	Corner(self.Root, 6)
	Stroke(self.Root, Theme.StrokeSoft, 1, 0)

	function self:Set(id)
		self.Root.Image = type(id) == "number" and ("rbxassetid://" .. id) or id
	end
	return self
end

--==================================================================
-- SEKME
--==================================================================

local Tab = {}
Tab.__index = Tab

function Tab:_container()
	return self.Column == "Right" and self.Right or self.Left
end

function Tab:SetColumn(side)
	self.Column = (side == "Right" or side == 2) and "Right" or "Left"
end

function Tab:CreateSection(name)
	local card = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Theme.Card,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = self:_container(),
	})
	Corner(card, 8)
	Stroke(card, Theme.StrokeSoft, 1, 0)

	local header = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = Theme.CardHeader,
		BorderSizePixel = 0,
		Parent = card,
	})
	Corner(header, 8)

	local title = Create("TextLabel", {
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		BackgroundTransparency = 1,
		Text = name or "Bölüm",
		TextColor3 = Theme.Text,
		TextSize = 12,
		Font = FontBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})

	local body = Create("Frame", {
		Size = UDim2.new(1, -16, 0, 0),
		Position = UDim2.new(0, 8, 0, 34),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = card,
	})
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = body,
	})
	Pad(card, 0, 0, 8, 0)

	self._current = body

	return { Set = function(_, v) title.Text = v end, Body = body }
end

local function add(self, fn, settings)
	return fn(self._current or self:_container(), settings)
end

function Tab:CreateToggle(s) return add(self, CreateToggle, s) end
function Tab:CreateSlider(s) return add(self, CreateSlider, s) end
function Tab:CreateKeybind(s) return add(self, CreateKeybind, s) end
function Tab:CreateDropdown(s) return add(self, CreateDropdown, s) end
function Tab:CreateInput(s) return add(self, CreateInput, s) end
function Tab:CreateButton(s) return add(self, CreateButton, s) end
function Tab:CreateParagraph(s) return add(self, CreateParagraph, s) end
function Tab:CreateColorPicker(s) return add(self, CreateColorPicker, s) end
function Tab:CreateLabel(t, c) return add(self, CreateLabel, t) end
function Tab:CreateDivider() return add(self, CreateDivider, {}) end
function Tab:CreateImage(id, h) return add(self, CreateImage, id) end

--==================================================================
-- PENCERE
--==================================================================

local Window = {}
Window.__index = Window

function Window:CreateTab(name, icon)
	local btn = Create("TextButton", {
		Name = name,
		Size = UDim2.new(0, 0, 0, 26),
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = self.TabBar,
	})
	Corner(btn, 5)

	local btnLabel = Create("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = Theme.Muted,
		TextSize = 12,
		Font = FontMed,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = btn,
	})

	btn.Size = UDim2.fromOffset(btnLabel.TextBounds.X + 20, 26)

	local railBtn = Create("TextButton", {
		Size = UDim2.new(1, -16, 0, 34),
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = self.Rail,
	})
	Corner(railBtn, 6)

	local railIcon = DrawIcon(railBtn, icon or "dot", 18, Theme.Muted)
	railIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	railIcon.Position = UDim2.fromScale(0.5, 0.5)

	local indicator = Create("Frame", {
		Size = UDim2.new(0, 2, 0, 0),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Theme.Red,
		BorderSizePixel = 0,
		Parent = railBtn,
	})
	Corner(indicator, 1)

	local holder = Create("Frame", {
		Name = name .. "Page",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.Content,
	})

	local left = Create("ScrollingFrame", {
		Size = UDim2.new(0.5, -5, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.AccentSoft,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = holder,
	})
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = left,
	})
	Pad(left, 2, 4, 8, 2)

	local right = Create("ScrollingFrame", {
		Size = UDim2.new(0.5, -5, 1, 0),
		Position = UDim2.new(0.5, 5, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.AccentSoft,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = holder,
	})
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = right,
	})
	Pad(right, 2, 2, 8, 4)

	local tab = setmetatable({
		Name = name,
		Button = btn,
		Label = btnLabel,
		RailButton = railBtn,
		RailIcon = railIcon,
		Indicator = indicator,
		Holder = holder,
		Left = left,
		Right = right,
		Column = "Left",
		Window = self,
	}, Tab)

	table.insert(self.Tabs, tab)

	btn.MouseButton1Click:Connect(function() self:SelectTab(tab) end)
	railBtn.MouseButton1Click:Connect(function() self:SelectTab(tab) end)

	btn.MouseEnter:Connect(function()
		if self.ActiveTab ~= tab then btnLabel.TextColor3 = Theme.Text end
	end)
	btn.MouseLeave:Connect(function()
		if self.ActiveTab ~= tab then btnLabel.TextColor3 = Theme.Muted end
	end)

	if #self.Tabs == 1 then self:SelectTab(tab) end

	return tab
end

function Window:SelectTab(tab)
	if self.ActiveTab == tab then return end

	if self.ActiveTab then
		local old = self.ActiveTab
		old.Holder.Visible = false
		Tween(old.Button, 0.15, { BackgroundTransparency = 1 })
		Tween(old.Label, 0.15, { TextColor3 = Theme.Muted })
		Tween(old.RailButton, 0.15, { BackgroundTransparency = 1 })
		Tween(old.RailIcon, 0.15, {})
		Tween(old.Indicator, 0.15, { Size = UDim2.new(0, 2, 0, 0) })
		old.RailIcon.BackgroundTransparency = 1
		for _, d in ipairs(old.RailIcon:GetChildren()) do
			if d:IsA("Frame") then
				if d.BackgroundTransparency == 0 then d.BackgroundColor3 = Theme.Muted
				else d.UIStroke.Color = Theme.Muted end
			end
		end
	end

	self.ActiveTab = tab
	tab.Holder.Visible = true
	Tween(tab.Button, 0.15, { BackgroundTransparency = 0 })
	Tween(tab.Label, 0.15, { TextColor3 = Color3.fromRGB(255, 255, 255) })
	Tween(tab.RailButton, 0.15, { BackgroundTransparency = 0.15 })
	Tween(tab.Indicator, 0.2, { Size = UDim2.new(0, 2, 0, 16) })

	for _, d in ipairs(tab.RailIcon:GetChildren()) do
		if d:IsA("Frame") then
			if d.BackgroundTransparency == 0 then d.BackgroundColor3 = Theme.Red
			else d.UIStroke.Color = Theme.Red end
		end
	end
end

function Window:ModifyTheme()
	-- Tema tablosu Rayfield.Theme üzerinden değiştirilebilir
end

function Window:Destroy()
	self.ScreenGui:Destroy()
end

--==================================================================
-- PENCERE KURULUMU
--==================================================================

function Rayfield:CreateWindow(settings)
	settings = settings or {}

	for _, gui in ipairs(CoreGui:GetChildren()) do
		if gui.Name == "RayfieldUI" then gui:Destroy() end
	end

	local gui = Create("ScreenGui", {
		Name = "RayfieldUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	})
	SafeParent(gui)
	self._screenGui = gui

	local scale = Create("UIScale", { Parent = gui })
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	scale.Scale = math.clamp(math.min(viewport.X / 1000, viewport.Y / 620), 0.62, 1)

	local root = Create("Frame", {
		Name = "Main",
		Size = UDim2.fromOffset(880, 540),
		Position = UDim2.new(0.5, -440, 0.5, -270),
		BackgroundColor3 = Theme.Window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = gui,
	})
	Corner(root, 12)
	Stroke(root, Theme.Stroke, 1, 0)

	local topbar = Create("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = Theme.Topbar,
		BorderSizePixel = 0,
		Parent = root,
	})
	Corner(topbar, 12)
	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 1, -14),
		BackgroundColor3 = Theme.Topbar,
		BorderSizePixel = 0,
		Parent = topbar,
	})
	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = Theme.Stroke,
		BorderSizePixel = 0,
		Parent = topbar,
	})

	local logo = DrawIcon(topbar, "logo", 18, Theme.Accent)
	logo.Position = UDim2.fromOffset(14, 16)

	local title = Create("TextLabel", {
		Size = UDim2.new(0, 150, 0, 20),
		Position = UDim2.new(0, 42, 0, 15),
		BackgroundTransparency = 1,
		Text = settings.Name or "Legitbot",
		TextColor3 = Theme.Text,
		TextSize = 14,
		Font = FontBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = topbar,
	})

	Create("Frame", {
		Size = UDim2.new(0, 1, 0, 20),
		Position = UDim2.new(0, 200, 0, 15),
		BackgroundColor3 = Theme.Stroke,
		BorderSizePixel = 0,
		Parent = topbar,
	})

	local tabBar = Create("Frame", {
		Name = "TabBar",
		Size = UDim2.new(1, -330, 0, 26),
		Position = UDim2.new(0, 212, 0, 12),
		BackgroundTransparency = 1,
		Parent = topbar,
	})
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = tabBar,
	})

	local gear = Create("TextButton", {
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(1, -112, 0, 13),
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Parent = topbar,
	})
	Corner(gear, 5)
	local gearIcon = DrawIcon(gear, "gear", 15, Theme.Muted)
	gearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	gearIcon.Position = UDim2.fromScale(0.5, 0.5)

	local minBtn = Create("TextButton", {
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(1, -80, 0, 13),
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "—",
		TextColor3 = Theme.Muted,
		TextSize = 15,
		Font = FontBold,
		AutoButtonColor = false,
		Parent = topbar,
	})
	Corner(minBtn, 5)

	local closeBtn = Create("TextButton", {
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(1, -46, 0, 13),
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "✕",
		TextColor3 = Theme.Muted,
		TextSize = 13,
		Font = FontBold,
		AutoButtonColor = false,
		Parent = topbar,
	})
	Corner(closeBtn, 5)

	for _, b in ipairs({ gear, minBtn, closeBtn }) do
		b.MouseEnter:Connect(function() Tween(b, 0.12, { BackgroundTransparency = 0 }) end)
		b.MouseLeave:Connect(function() Tween(b, 0.12, { BackgroundTransparency = 1 }) end)
	end
	closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = Theme.Red end)
	closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = Theme.Muted end)

	local body = Create("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 1, -50),
		Position = UDim2.new(0, 0, 0, 50),
		BackgroundTransparency = 1,
		Parent = root,
	})

	local rail = Create("Frame", {
		Name = "Rail",
		Size = UDim2.new(0, 46, 1, 0),
		BackgroundColor3 = Theme.Rail,
		BorderSizePixel = 0,
		Parent = body,
	})
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Parent = rail,
	})
	Pad(rail, 8, 0, 8, 0)

	local content = Create("Frame", {
		Name = "Content",
		Size = UDim2.new(1, -58, 1, -16),
		Position = UDim2.new(0, 54, 0, 8),
		BackgroundTransparency = 1,
		Parent = body,
	})

	local win = setmetatable({
		Root = root,
		ScreenGui = gui,
		Topbar = topbar,
		TabBar = tabBar,
		Rail = rail,
		Content = content,
		Tabs = {},
		ActiveTab = nil,
		Visible = true,
		Settings = settings,
	}, Window)

	-- Sürükle
	local dragging, dragStart, startPos
	topbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = root.Position
		end
	end)
	Track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - dragStart
			root.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end))
	Track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	-- Küçültme
	local minimised = false
	local function minimise()
		if minimised then return end
		minimised = true
		Tween(root, 0.3, { Size = UDim2.fromOffset(880, 0) })
		task.delay(0.32, function()
			if not minimised then return end
			root.Visible = false
			local pill = Create("TextButton", {
				Name = "Mini",
				Size = UDim2.fromOffset(46, 46),
				Position = UDim2.new(0, 24, 0.5, -23),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Parent = gui,
			})
			Corner(pill, 12)
			Stroke(pill, Theme.Stroke, 1, 0)
			local ic = DrawIcon(pill, "crosshair", 20, Color3.fromRGB(255, 255, 255))
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)

			local d2, s2, p2
			pill.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 then
					d2, s2, p2 = true, i.Position, pill.Position
				end
			end)
			Track(UserInputService.InputChanged:Connect(function(i)
				if d2 and i.UserInputType == Enum.UserInputType.MouseMovement then
					local dd = i.Position - s2
					pill.Position = UDim2.new(p2.X.Scale, p2.X.Offset + dd.X, p2.Y.Scale, p2.Y.Offset + dd.Y)
				end
			end))
			Track(UserInputService.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 then d2 = false end
			end))

			pill.MouseButton1Click:Connect(function()
				minimised = false
				root.Visible = true
				Tween(root, 0.3, { Size = UDim2.fromOffset(880, 540) })
				pill:Destroy()
			end)
		end)
	end

	minBtn.MouseButton1Click:Connect(minimise)

	closeBtn.MouseButton1Click:Connect(function()
		Rayfield:Destroy()
	end)

	-- Gizle / göster (K)
	local hidden = false
	local function toggleHidden()
		hidden = not hidden
		if hidden then minimise() else
			minimised = false
			root.Visible = true
			Tween(root, 0.3, { Size = UDim2.fromOffset(880, 540) })
		end
	end

	Track(UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.K then toggleHidden() end
	end))

	-- Ayarlar sekmesi
	local settingsMade = false
	gear.MouseButton1Click:Connect(function()
		if not settingsMade then
			settingsMade = true
			local st = win:CreateTab("Ayarlar", "gear")
			st:CreateSection("Arayüz")
			st:CreateKeybind({
				Name = "Arayüz Tuşu",
				CurrentKeybind = "K",
				Callback = function() end,
			})
			st:CreateSection("Görünüm")
			st:CreateColorPicker({
				Name = "Vurgu Rengi",
				Color = Theme.Accent,
				Callback = function(c) Theme.Accent = c end,
			})
			st:CreateLabel("Değişiklikler yeniden açınca tam uygulanır.")
		end
		for _, t in ipairs(win.Tabs) do
			if t.Name == "Ayarlar" then win:SelectTab(t) end
		end
	end)

	-- Açılış animasyonu
	root.Size = UDim2.fromOffset(880, 0)
	Tween(root, 0.4, { Size = UDim2.fromOffset(880, 540) }, Enum.EasingStyle.Back)

	return win
end

function Rayfield:Destroy()
	for _, c in ipairs(self.Connections) do pcall(function() c:Disconnect() end) end
	self.Connections = {}
	if self._screenGui then self._screenGui:Destroy() end
end

return Rayfield
