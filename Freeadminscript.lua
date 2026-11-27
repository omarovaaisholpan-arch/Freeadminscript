-- LocalScript: StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Команды для переключения
local COMMANDS = {"respawn", "explode"}
local modeIndex = 1

-- ===== GUI =====
local gui = Instance.new("ScreenGui")
gui.Name = "CommandCopyGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0, 380, 0, 310)
frame.Position = UDim2.new(0.5, -190, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

-- Шапка (за неё двигаем GUI)
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0, 36)
title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
title.BorderSizePixel = 0
title.Text = "Команды (тяни за шапку)"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = frame
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

-- Статус
local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -20, 0, 22)
status.Position = UDim2.new(0, 10, 0, 42)
status.BackgroundTransparency = 1
status.Text = "Обновлено: --:--:--"
status.TextColor3 = Color3.fromRGB(180, 180, 180)
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

-- Кнопка переключения режима
local modeBtn = Instance.new("TextButton")
modeBtn.Name = "Mode"
modeBtn.Size = UDim2.new(1, -20, 0, 32)
modeBtn.Position = UDim2.new(0, 10, 0, 68)
modeBtn.BackgroundColor3 = Color3.fromRGB(60, 90, 160)
modeBtn.BorderSizePixel = 0
modeBtn.Text = ""
modeBtn.TextColor3 = Color3.new(1, 1, 1)
modeBtn.Font = Enum.Font.GothamBold
modeBtn.TextSize = 15
modeBtn.Parent = frame
Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 8)

-- Область с текстом
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Scroll"
scroll.Size = UDim2.new(1, -20, 0, 110)
scroll.Position = UDim2.new(0, 10, 0, 108)
scroll.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 6
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.None
scroll.Parent = frame
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 8)

local box = Instance.new("TextBox")
box.Name = "Output"
box.Size = UDim2.new(1, -10, 0, 110)
box.Position = UDim2.new(0, 5, 0, 5)
box.BackgroundTransparency = 1
box.MultiLine = true
box.TextWrapped = true
box.TextXAlignment = Enum.TextXAlignment.Left
box.TextYAlignment = Enum.TextYAlignment.Top
box.ClearTextOnFocus = false
box.Text = ""
box.TextColor3 = Color3.new(1, 1, 1)
box.Font = Enum.Font.Code
box.TextSize = 14
box.Parent = scroll

-- Кнопка выделения
local copyBtn = Instance.new("TextButton")
copyBtn.Name = "Copy"
copyBtn.Size = UDim2.new(1, -20, 0, 40)
copyBtn.Position = UDim2.new(0, 10, 1, -50)
copyBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 90)
copyBtn.BorderSizePixel = 0
copyBtn.Text = "Выделить весь текст"
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 15
copyBtn.Parent = frame
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 8)

-- ===== ПЕРЕТАСКИВАНИЕ =====
local dragging = false
local dragStart, startPos

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

-- ===== ФОРМИРОВАНИЕ ТЕКСТА =====
local function buildText()
	local cmd = COMMANDS[modeIndex]
	local parts = {}
	for _, p in ipairs(Players:GetPlayers()) do
		table.insert(parts, ":" .. cmd .. " " .. p.Name)
	end
	return table.concat(parts, " ")
end

local function updateModeButton()
	modeBtn.Text = "Режим: :" .. COMMANDS[modeIndex] .. "  (нажми, чтобы сменить)"
end

local function refreshBox()
	local text = buildText()
	box.Text = text
	task.wait()
	local h = math.max(box.TextBounds.Y + 10, 110)
	box.Size = UDim2.new(1, -10, 0, h)
	scroll.CanvasSize = UDim2.new(0, 0, 0, h + 10)
end

-- Переключение режима
modeBtn.MouseButton1Click:Connect(function()
	modeIndex = modeIndex % #COMMANDS + 1
	updateModeButton()
	refreshBox()
end)

-- ===== ВЫДЕЛЕНИЕ ВСЕГО ТЕКСТА =====
copyBtn.MouseButton1Click:Connect(function()
	box:CaptureFocus()
	task.wait()
	box.SelectionStart = 1
	box.CursorPosition = #box.Text + 1
end)

-- ===== УВЕДОМЛЕНИЕ О ВЫХОДЕ =====
local noticeToken = 0

Players.PlayerRemoving:Connect(function(leaving)
	noticeToken += 1
	local myToken = noticeToken
	status.Text = "⚠ Игрок " .. leaving.Name .. " вышел"
	status.TextColor3 = Color3.fromRGB(255, 180, 60)

	task.delay(4, function()
		if myToken == noticeToken then
			status.TextColor3 = Color3.fromRGB(180, 180, 180)
		end
	end)
end)

-- ===== ОБНОВЛЕНИЕ КАЖДУЮ СЕКУНДУ =====
task.spawn(function()
	while gui.Parent do
		if not box:IsFocused() then
			refreshBox()
		end

		if noticeToken == 0 or status.TextColor3 == Color3.fromRGB(180, 180, 180) then
			status.Text = "Обновлено: " .. os.date("%H:%M:%S")
		end

		task.wait(1)
	end
end)

updateModeButton()
refreshBox()
