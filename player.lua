local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")

-- CLEANUP OLD GUI
local oldGui = playerGui:FindFirstChild("HamimSfy")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HamimSfy"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- CYBERPUNK PALETTE
local CYAN = Color3.fromRGB(0, 240, 255)
local MAGENTA = Color3.fromRGB(255, 42, 133)
local BG_DARK = Color3.fromRGB(12, 14, 24)
local BG_PANEL = Color3.fromRGB(20, 24, 40)
local TEXT_LIGHT = Color3.fromRGB(235, 245, 255)

local function addCorner(parent, px)
	pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, px)
		c.Parent = parent
	end)
end

local function addStroke(parent, color, thickness, transparency)
	local strokeRef
	pcall(function()
		local s = Instance.new("UIStroke")
		s.Color = color
		s.Thickness = thickness or 1.2
		s.Transparency = transparency or 0.25
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = parent
		strokeRef = s
	end)
	return strokeRef
end

local function setDraggable(guiObj)
	pcall(function()
		guiObj.Active = true
		guiObj.Draggable = true
	end)
end

-- NEON SWEEP BORDER (kiri -> kanan, tidak memblokir klik)
local function attachNeonSweep(frame, cornerRadius, baseZIndex)
	local sweepHolder = Instance.new("Frame")
	sweepHolder.Name = "NeonSweep"
	sweepHolder.Size = UDim2.new(1, 0, 1, 0)
	sweepHolder.Position = UDim2.new(0, 0, 0, 0)
	sweepHolder.BackgroundTransparency = 1
	sweepHolder.BorderSizePixel = 0
	sweepHolder.Active = false
	pcall(function() sweepHolder.InputTransparent = true end)
	sweepHolder.ZIndex = baseZIndex or 2
	sweepHolder.Parent = frame
	addCorner(sweepHolder, cornerRadius or 14)

	local stroke = addStroke(sweepHolder, Color3.new(1, 1, 1), 2, 0.08)
	if not stroke then return stroke end

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 26, 44)),
		ColorSequenceKeypoint.new(0.35, CYAN),
		ColorSequenceKeypoint.new(0.55, TEXT_LIGHT),
		ColorSequenceKeypoint.new(0.75, MAGENTA),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 26, 44)),
	}
	grad.Transparency = NumberSequence.new{
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.45, 0.05),
		NumberSequenceKeypoint.new(0.55, 0),
		NumberSequenceKeypoint.new(1, 0.85),
	}
	grad.Offset = Vector2.new(-1, 0)
	grad.Parent = stroke

	local tween = TweenService:Create(
		grad,
		TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{Offset = Vector2.new(1, 0)}
	)
	tween:Play()
	return stroke
end

-- MAIN FRAME
local MAIN_SIZE = UDim2.new(0, 326, 0, 336)

local enemyFrame = Instance.new("Frame")
enemyFrame.Size = MAIN_SIZE
enemyFrame.Position = UDim2.new(0.5, -163, 0, 34)
enemyFrame.BackgroundColor3 = BG_DARK
enemyFrame.BackgroundTransparency = 0.12
enemyFrame.BorderSizePixel = 0
enemyFrame.ClipsDescendants = true
enemyFrame.ZIndex = 1
enemyFrame.Visible = false
enemyFrame.Parent = screenGui
setDraggable(enemyFrame)
addCorner(enemyFrame, 14)
local mainSweepStroke = attachNeonSweep(enemyFrame, 14, 2)

pcall(function()
	local mainGrad = Instance.new("UIGradient")
	mainGrad.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 22, 38)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(12, 14, 24)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 12, 32)),
	}
	mainGrad.Rotation = 135
	mainGrad.Parent = enemyFrame
end)

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1, -12, 0, 40)
header.Position = UDim2.new(0, 6, 0, 6)
header.BackgroundColor3 = BG_PANEL
header.BackgroundTransparency = 0.25
header.BorderSizePixel = 0
header.ZIndex = 10
header.Parent = enemyFrame
addCorner(header, 10)
addStroke(header, MAGENTA, 1, 0.5)

local accentBar = Instance.new("Frame")
accentBar.Size = UDim2.new(0, 4, 0.65, 0)
accentBar.Position = UDim2.new(0, 8, 0.175, 0)
accentBar.BackgroundColor3 = CYAN
accentBar.BorderSizePixel = 0
accentBar.ZIndex = 11
accentBar.Parent = header
addCorner(accentBar, 2)

-- KLIK NAMA HAMIMSFY = MINIMIZE
local brandBtn = Instance.new("TextButton")
brandBtn.Size = UDim2.new(0, 82, 1, -8)
brandBtn.Position = UDim2.new(0, 16, 0, 4)
brandBtn.BackgroundColor3 = Color3.fromRGB(14, 24, 42)
brandBtn.BackgroundTransparency = 0.35
brandBtn.BorderSizePixel = 0
brandBtn.Text = "HAMIMSFY"
brandBtn.TextColor3 = TEXT_LIGHT
brandBtn.TextSize = 10
brandBtn.Font = Enum.Font.GothamBlack
brandBtn.ZIndex = 12
brandBtn.Parent = header
addCorner(brandBtn, 6)
addStroke(brandBtn, CYAN, 0.8, 0.55)

-- RANGE STATE (TERPISAH DARI CUSTOM)
local rangeOptions = {100, 200, 300, 400, 500, 600, 700, 800, 900, 1000}
local currentRangeIndex = 2
local presetRange = rangeOptions[currentRangeIndex]

local customMode = false
local customRange = 200

local function getActiveMaxDistance()
	return customMode and customRange or presetRange
end

-- RANGE BUTTON (100 - 1000, tampilkan angka + Range)
local rangeButton = Instance.new("TextButton")
rangeButton.Size = UDim2.new(0, 62, 0, 26)
rangeButton.Position = UDim2.new(0, 103, 0.5, -13)
rangeButton.Text = presetRange .. "m"
rangeButton.TextSize = 10
rangeButton.Font = Enum.Font.GothamBold
rangeButton.TextColor3 = CYAN
rangeButton.BackgroundColor3 = Color3.fromRGB(10, 36, 52)
rangeButton.BackgroundTransparency = 0.15
rangeButton.BorderSizePixel = 0
rangeButton.ZIndex = 12
rangeButton.Parent = header
addCorner(rangeButton, 7)
addStroke(rangeButton, CYAN, 1, 0.35)

-- CUSTOM BUTTON (10 - 10000 STEP 10, TERPISAH)
local customButton = Instance.new("TextButton")
customButton.Size = UDim2.new(0, 56, 0, 26)
customButton.Position = UDim2.new(0, 170, 0.5, -13)
customButton.Text = "Custom"
customButton.TextSize = 10
customButton.Font = Enum.Font.GothamBold
customButton.TextColor3 = Color3.fromRGB(140, 255, 220)
customButton.BackgroundColor3 = Color3.fromRGB(12, 42, 44)
customButton.BackgroundTransparency = 0.15
customButton.BorderSizePixel = 0
customButton.ZIndex = 12
customButton.Parent = header
addCorner(customButton, 7)
addStroke(customButton, CYAN, 1, 0.35)

-- NPC BUTTON
local npcButton = Instance.new("TextButton")
npcButton.Size = UDim2.new(0, 38, 0, 26)
npcButton.Position = UDim2.new(1, -74, 0.5, -13)
npcButton.Text = "NPC"
npcButton.TextSize = 9
npcButton.Font = Enum.Font.GothamBold
npcButton.TextColor3 = Color3.fromRGB(255, 195, 90)
npcButton.BackgroundColor3 = Color3.fromRGB(46, 24, 14)
npcButton.BackgroundTransparency = 0.15
npcButton.BorderSizePixel = 0
npcButton.ZIndex = 12
npcButton.Parent = header
addCorner(npcButton, 7)
addStroke(npcButton, Color3.fromRGB(255, 150, 40), 1, 0.35)

-- CLOSE BUTTON
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 26, 0, 26)
closeButton.Position = UDim2.new(1, -30, 0.5, -13)
closeButton.Text = "X"
closeButton.Font = Enum.Font.GothamBlack
closeButton.TextSize = 11
closeButton.TextColor3 = MAGENTA
closeButton.BackgroundColor3 = Color3.fromRGB(42, 12, 26)
closeButton.BackgroundTransparency = 0.15
closeButton.BorderSizePixel = 0
closeButton.ZIndex = 12
closeButton.Parent = header
addCorner(closeButton, 7)
addStroke(closeButton, MAGENTA, 1, 0.35)

-- CUSTOM RANGE PANEL (10 - 10000, TERPISAH DARI PRESET)
local customPanel = Instance.new("Frame")
customPanel.Size = UDim2.new(1, -16, 0, 42)
customPanel.Position = UDim2.new(0, 8, 0, 50)
customPanel.BackgroundColor3 = BG_PANEL
customPanel.BackgroundTransparency = 0.12
customPanel.BorderSizePixel = 0
customPanel.ZIndex = 10
customPanel.Visible = false
customPanel.Parent = enemyFrame
addCorner(customPanel, 8)
addStroke(customPanel, MAGENTA, 1, 0.3)

local minusRangeBtn = Instance.new("TextButton")
minusRangeBtn.Size = UDim2.new(0, 38, 0, 28)
minusRangeBtn.Position = UDim2.new(0, 8, 0.5, -14)
minusRangeBtn.Text = "-10"
minusRangeBtn.TextSize = 10
minusRangeBtn.Font = Enum.Font.GothamBold
minusRangeBtn.TextColor3 = TEXT_LIGHT
minusRangeBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 48)
minusRangeBtn.BorderSizePixel = 0
minusRangeBtn.ZIndex = 11
minusRangeBtn.Parent = customPanel
addCorner(minusRangeBtn, 6)
addStroke(minusRangeBtn, CYAN, 0.9, 0.4)

local rangeBox = Instance.new("TextBox")
rangeBox.Size = UDim2.new(0, 86, 0, 28)
rangeBox.Position = UDim2.new(0, 52, 0.5, -14)
rangeBox.Text = tostring(customRange)
rangeBox.ClearTextOnFocus = false
rangeBox.TextSize = 11
rangeBox.Font = Enum.Font.Code
rangeBox.TextColor3 = CYAN
rangeBox.BackgroundColor3 = Color3.fromRGB(10, 16, 28)
rangeBox.BorderSizePixel = 0
rangeBox.ZIndex = 11
rangeBox.Parent = customPanel
addCorner(rangeBox, 6)
addStroke(rangeBox, CYAN, 0.9, 0.35)

local plusRangeBtn = Instance.new("TextButton")
plusRangeBtn.Size = UDim2.new(0, 38, 0, 28)
plusRangeBtn.Position = UDim2.new(0, 144, 0.5, -14)
plusRangeBtn.Text = "+10"
plusRangeBtn.TextSize = 10
plusRangeBtn.Font = Enum.Font.GothamBold
plusRangeBtn.TextColor3 = TEXT_LIGHT
plusRangeBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 48)
plusRangeBtn.BorderSizePixel = 0
plusRangeBtn.ZIndex = 11
plusRangeBtn.Parent = customPanel
addCorner(plusRangeBtn, 6)
addStroke(plusRangeBtn, CYAN, 0.9, 0.4)

local customHint = Instance.new("TextLabel")
customHint.Size = UDim2.new(1, -192, 1, 0)
customHint.Position = UDim2.new(0, 186, 0, 0)
customHint.BackgroundTransparency = 1
customHint.Text = "10-10000m"
customHint.TextColor3 = MAGENTA
customHint.TextSize = 10
customHint.Font = Enum.Font.Code
customHint.TextXAlignment = Enum.TextXAlignment.Right
customHint.ZIndex = 11
customHint.Parent = customPanel

-- SCROLLFRAME
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -16, 1, -60)
scrollFrame.Position = UDim2.new(0, 8, 0, 52)
scrollFrame.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
scrollFrame.BackgroundTransparency = 0.45
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = CYAN
scrollFrame.ZIndex = 10
scrollFrame.Parent = enemyFrame
addCorner(scrollFrame, 10)
addStroke(scrollFrame, CYAN, 0.8, 0.7)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 6)
listPad.PaddingBottom = UDim.new(0, 6)
listPad.PaddingLeft = UDim.new(0, 6)
listPad.PaddingRight = UDim.new(0, 6)
listPad.Parent = scrollFrame

-- OVERLAY KORSLET / MATI LAMPU (DI SEKITAR UI SAJA)
local blackoutOverlay = Instance.new("Frame")
blackoutOverlay.Size = UDim2.new(1, 0, 1, 0)
blackoutOverlay.Position = UDim2.new(0, 0, 0, 0)
blackoutOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
blackoutOverlay.BackgroundTransparency = 1
blackoutOverlay.BorderSizePixel = 0
blackoutOverlay.ZIndex = 50
blackoutOverlay.Visible = false
blackoutOverlay.Active = false
pcall(function() blackoutOverlay.InputTransparent = true end)
blackoutOverlay.Parent = enemyFrame
addCorner(blackoutOverlay, 14)

-- NEXT BUTTON (dideklarasikan sebelum restoreBtn agar posisi snap ke atas NEXT >>)
local nextBtn = Instance.new("TextButton")
nextBtn.Size = UDim2.new(0, 96, 0, 32)
nextBtn.Position = UDim2.new(1, -118, 0, 62)
nextBtn.Text = "NEXT >>"
nextBtn.TextSize = 11
nextBtn.BackgroundColor3 = Color3.fromRGB(34, 12, 34)
nextBtn.BackgroundTransparency = 0.12
nextBtn.TextColor3 = MAGENTA
nextBtn.Font = Enum.Font.GothamBlack
nextBtn.Visible = false
nextBtn.Parent = screenGui
setDraggable(nextBtn)
addCorner(nextBtn, 8)
attachNeonSweep(nextBtn, 8, 2)

-- TOMBOL BALIK KE UI (MUNCUL SAAT MINIMIZE, OTOMATIS DI ATAS NEXT >>, TETAP DRAGGABLE)
local restoreBtn = Instance.new("TextButton")
restoreBtn.Size = UDim2.new(0, 118, 0, 30)
restoreBtn.Position = UDim2.new(
	nextBtn.Position.X.Scale,
	nextBtn.Position.X.Offset - 11,
	nextBtn.Position.Y.Scale,
	nextBtn.Position.Y.Offset - 36
)
restoreBtn.Text = "HAMIMSFY  ▲"
restoreBtn.TextSize = 10
restoreBtn.Font = Enum.Font.GothamBlack
restoreBtn.TextColor3 = CYAN
restoreBtn.BackgroundColor3 = BG_DARK
restoreBtn.BackgroundTransparency = 0.1
restoreBtn.BorderSizePixel = 0
restoreBtn.ZIndex = 20
restoreBtn.Visible = false
restoreBtn.Parent = screenGui
setDraggable(restoreBtn)
addCorner(restoreBtn, 9)
attachNeonSweep(restoreBtn, 9, 21)

-- CACHE PLAYER LIST
local playerList = Players:GetPlayers()
local connAdded = Players.PlayerAdded:Connect(function(plr)
	table.insert(playerList, plr)
end)
local connRemoving = Players.PlayerRemoving:Connect(function(plr)
	for i, p in ipairs(playerList) do
		if p == plr then
			table.remove(playerList, i)
			break
		end
	end
end)

-- STATE & CACHE
local players = {}
local rows = {}
local thumbnailCache = {}
local currentIndex = 0
local lastPlayerUpdate = 0
local isDestroyed = false
local isClosing = false
local isMinimized = false
local isCustomOpen = false
local connHeartbeat

local function cleanup()
	if isDestroyed then return end
	isDestroyed = true
	if connHeartbeat then pcall(function() connHeartbeat:Disconnect() end) end
	if connAdded then pcall(function() connAdded:Disconnect() end) end
	if connRemoving then pcall(function() connRemoving:Disconnect() end) end
	pcall(function() screenGui:Destroy() end)
end

local function playShortCircuitExit(afterDone)
	if isClosing or isDestroyed then return end
	isClosing = true
	restoreBtn.Visible = false
	enemyFrame.Visible = true
	enemyFrame.Size = MAIN_SIZE

	task.spawn(function()
		blackoutOverlay.Visible = true
		local flickerSequence = {
			{0.55, Color3.fromRGB(255, 42, 133), 0.04},
			{0.92, Color3.fromRGB(0, 0, 0), 0.05},
			{0.35, Color3.fromRGB(0, 240, 255), 0.03},
			{0.88, Color3.fromRGB(0, 0, 0), 0.06},
			{0.25, Color3.fromRGB(255, 255, 255), 0.03},
			{0.96, Color3.fromRGB(0, 0, 0), 0.05},
		}

		for _, step in ipairs(flickerSequence) do
			if isDestroyed then return end
			blackoutOverlay.BackgroundColor3 = step[2]
			blackoutOverlay.BackgroundTransparency = step[1]
			if mainSweepStroke then
				mainSweepStroke.Color = (step[2] == Color3.fromRGB(0, 0, 0)) and MAGENTA or step[2]
			end
			task.wait(step[3])
		end

		if not isDestroyed then
			pcall(function()
				TweenService:Create(
					blackoutOverlay,
					TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingOut),
					{BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.05}
				):Play()
			end)
			task.wait(0.2)
		end

		if afterDone then
			afterDone()
		else
			cleanup()
		end
	end)
end

closeButton.MouseButton1Click:Connect(function()
	playShortCircuitExit(nil)
end)

local function getFreshRoot(plr)
	if not plr or not plr.Parent then return nil end
	local char = plr.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then
		return hrp
	end
	return nil
end

local function teleportToPlayer(plr)
	local targetRoot = getFreshRoot(plr)
	local myRoot = getFreshRoot(player)
	if targetRoot and myRoot then
		pcall(function()
			myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, -4)
		end)
	end
end

local function formatPlayerLabel(plr, dist)
	local namePart = (plr.DisplayName and plr.DisplayName ~= "" and plr.DisplayName ~= plr.Name)
		and string.format("%s (@%s)", plr.DisplayName, plr.Name)
		or plr.Name
	return string.format("%s | %dm", namePart, math.round(dist))
end

local function getThumbnailAsync(targetPlayer, headImg, rowIndex)
	if not targetPlayer or not headImg then return end
	local uid = targetPlayer.UserId
	if thumbnailCache[uid] then
		headImg.Image = thumbnailCache[uid]
		return
	end
	headImg.Image = "rbxassetid://0"
	task.spawn(function()
		local ok, content, isReady = pcall(function()
			return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if isDestroyed or not ok or not isReady or not content or content == "" then return end
		thumbnailCache[uid] = content
		pcall(function()
			local rowData = rows[rowIndex]
			if headImg.Parent and rowData and rowData.player == targetPlayer and rowData.userId == uid then
				headImg.Image = content
			end
		end)
	end)
end

local function getOrCreateRow(index)
	local data = rows[index]
	if data then
		data.row.LayoutOrder = index
		data.row.Visible = true
		return data
	end

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = BG_PANEL
	row.BackgroundTransparency = 0.35
	row.BorderSizePixel = 0
	row.LayoutOrder = index
	row.ZIndex = 11
	row.Parent = scrollFrame
	addCorner(row, 8)
	addStroke(row, CYAN, 0.8, 0.65)

	local headImg = Instance.new("ImageLabel")
	headImg.Name = "Head"
	headImg.Size = UDim2.new(0, 26, 0, 26)
	headImg.Position = UDim2.new(0, 4, 0.5, -13)
	headImg.BackgroundColor3 = Color3.fromRGB(28, 34, 54)
	headImg.BackgroundTransparency = 0.2
	headImg.BorderSizePixel = 0
	headImg.Image = "rbxassetid://0"
	headImg.ZIndex = 12
	headImg.Parent = row
	addCorner(headImg, 13)
	addStroke(headImg, MAGENTA, 1, 0.4)

	local btn = Instance.new("TextButton")
	btn.Name = "PlayerBtn"
	btn.Size = UDim2.new(1, -38, 1, -4)
	btn.Position = UDim2.new(0, 35, 0, 2)
	btn.BackgroundColor3 = Color3.fromRGB(16, 24, 42)
	btn.BackgroundTransparency = 0.45
	btn.BorderSizePixel = 0
	btn.TextColor3 = TEXT_LIGHT
	btn.TextSize = 10
	btn.Font = Enum.Font.GothamSemibold
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.TextTruncate = Enum.TextTruncate.AtEnd
	btn.ZIndex = 12
	btn.Parent = row
	addCorner(btn, 6)

	local btnPad = Instance.new("UIPadding")
	btnPad.PaddingLeft = UDim.new(0, 8)
	btnPad.Parent = btn

	data = {
		row = row,
		headImg = headImg,
		button = btn,
		player = nil,
		userId = nil,
		displayDist = 0,
		targetDist = 0,
		hasDist = false,
	}

	btn.MouseButton1Click:Connect(function()
		if data.player then
			teleportToPlayer(data.player)
		end
	end)

	rows[index] = data
	return data
end

local function updatePlayers()
	players = {}
	local myRoot = getFreshRoot(player)
	if not myRoot then return end
	local charPos = myRoot.Position
	local maxDist = getActiveMaxDistance()

	for _, plr in ipairs(playerList) do
		if plr ~= player then
			local targetRoot = getFreshRoot(plr)
			if targetRoot then
				local dist = (targetRoot.Position - charPos).Magnitude
				if dist <= maxDist then
					table.insert(players, {
						player = plr,
						distance = dist,
					})
				end
			end
		end
	end

	table.sort(players, function(a, b)
		return a.distance < b.distance
	end)
end

local function populateList()
	local noPlayer = scrollFrame:FindFirstChild("NoPlayer")
	if #players == 0 then
		for _, data in ipairs(rows) do
			data.row.Visible = false
			data.player = nil
			data.userId = nil
			data.hasDist = false
			data.headImg.Image = "rbxassetid://0"
		end
		if not noPlayer then
			noPlayer = Instance.new("TextLabel")
			noPlayer.Name = "NoPlayer"
			noPlayer.Size = UDim2.new(1, 0, 0, 44)
			noPlayer.BackgroundTransparency = 1
			noPlayer.Text = "// NO TARGETS IN RANGE"
			noPlayer.TextColor3 = CYAN
			noPlayer.TextSize = 11
			noPlayer.Font = Enum.Font.Code
			noPlayer.TextWrapped = true
			noPlayer.LayoutOrder = 9999
			noPlayer.ZIndex = 11
			noPlayer.Parent = scrollFrame
		end
		noPlayer.Visible = true
	else
		if noPlayer then noPlayer.Visible = false end

		for i, target in ipairs(players) do
			local data = getOrCreateRow(i)
			local plr = target.player
			local uidChanged = (data.userId ~= plr.UserId) or (data.player ~= plr)
			data.player = plr
			data.userId = plr.UserId
			data.targetDist = target.distance
			if not data.hasDist or uidChanged then
				data.displayDist = target.distance
				data.hasDist = true
			end
			data.button.Text = formatPlayerLabel(plr, data.displayDist)
			if uidChanged then
				getThumbnailAsync(plr, data.headImg, i)
			end
		end

		for i = #players + 1, #rows do
			rows[i].row.Visible = false
			rows[i].player = nil
			rows[i].userId = nil
			rows[i].hasDist = false
			rows[i].headImg.Image = "rbxassetid://0"
		end
	end

	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 14)
end

local function updateSmoothDistances(dt)
	if isMinimized or not enemyFrame.Visible or isClosing then return end
	local myRoot = getFreshRoot(player)
	if not myRoot then return end
	local charPos = myRoot.Position
	local maxDist = getActiveMaxDistance()
	local alpha = math.clamp(dt * 14, 0, 1)

	for _, data in ipairs(rows) do
		if data.row.Visible and data.player then
			local targetRoot = getFreshRoot(data.player)
			if targetRoot then
				local realDist = (targetRoot.Position - charPos).Magnitude
				if realDist <= maxDist then
					data.targetDist = realDist
					if not data.hasDist then
						data.displayDist = realDist
						data.hasDist = true
					else
						data.displayDist = data.displayDist + (data.targetDist - data.displayDist) * alpha
					end
					data.button.Text = formatPlayerLabel(data.player, data.displayDist)
				else
					data.row.Visible = false
					data.hasDist = false
				end
			else
				data.row.Visible = false
				data.hasDist = false
			end
		end
	end
end

local function layoutScrollFrame()
	if isCustomOpen then
		scrollFrame.Position = UDim2.new(0, 8, 0, 98)
		scrollFrame.Size = UDim2.new(1, -16, 1, -106)
	else
		scrollFrame.Position = UDim2.new(0, 8, 0, 52)
		scrollFrame.Size = UDim2.new(1, -16, 1, -60)
	end
end

local function refreshModeVisuals()
	if customMode then
		rangeButton.TextColor3 = Color3.fromRGB(120, 150, 170)
		customButton.TextColor3 = CYAN
		customButton.Text = customRange .. "m"
	else
		rangeButton.TextColor3 = CYAN
		rangeButton.Text = presetRange .. "m"
		customButton.TextColor3 = Color3.fromRGB(140, 255, 220)
		customButton.Text = "Custom"
	end
end

rangeButton.MouseButton1Click:Connect(function()
	currentRangeIndex += 1
	if currentRangeIndex > #rangeOptions then
		currentRangeIndex = 1
	end
	presetRange = rangeOptions[currentRangeIndex]
	customMode = false
	refreshModeVisuals()
	updatePlayers()
	populateList()
end)

customButton.MouseButton1Click:Connect(function()
	isCustomOpen = not isCustomOpen
	customPanel.Visible = isCustomOpen
	if isCustomOpen then
		customMode = true
		rangeBox.Text = tostring(customRange)
		refreshModeVisuals()
		updatePlayers()
		populateList()
	end
	layoutScrollFrame()
end)

local function setCustomRange(val)
	local num = tonumber(val)
	if not num then
		rangeBox.Text = tostring(customRange)
		return
	end
	customRange = math.clamp(math.floor(num + 0.5), 10, 10000)
	customMode = true
	rangeBox.Text = tostring(customRange)
	refreshModeVisuals()
	updatePlayers()
	populateList()
end

minusRangeBtn.MouseButton1Click:Connect(function()
	setCustomRange(customRange - 10)
end)

plusRangeBtn.MouseButton1Click:Connect(function()
	setCustomRange(customRange + 10)
end)

rangeBox.FocusLost:Connect(function()
	setCustomRange(rangeBox.Text)
end)

-- MINIMIZE: SNAP KE ATAS NEXT >> (TETAP DRAGGABLE)
local function setMinimized(state)
	if isClosing or isDestroyed then return end
	isMinimized = state
	if isMinimized then
		restoreBtn.Position = UDim2.new(
			nextBtn.Position.X.Scale,
			nextBtn.Position.X.Offset - 11,
			nextBtn.Position.Y.Scale,
			nextBtn.Position.Y.Offset - 36
		)
		enemyFrame.Visible = false
		restoreBtn.Visible = true
	else
		restoreBtn.Visible = false
		enemyFrame.Size = MAIN_SIZE
		enemyFrame.Visible = true
		updatePlayers()
		populateList()
	end
end

brandBtn.MouseButton1Click:Connect(function()
	setMinimized(true)
end)

restoreBtn.MouseButton1Click:Connect(function()
	setMinimized(false)
end)

npcButton.MouseButton1Click:Connect(function()
	playShortCircuitExit(function()
		cleanup()
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/freedom-gun/Radar/main/script.lua"))()
		end)
	end)
end)

-- MAIN LOOP
connHeartbeat = RunService.Heartbeat:Connect(function(dt)
	if isDestroyed or isClosing or not screenGui.Parent then return end
	local now = os.clock()

	updateSmoothDistances(dt)

	if now - lastPlayerUpdate > 2.5 and getFreshRoot(player) then
		lastPlayerUpdate = now
		updatePlayers()
		populateList()
	end
end)

nextBtn.MouseButton1Click:Connect(function()
	local myRoot = getFreshRoot(player)
	if not myRoot then return end
	local maxDist = getActiveMaxDistance()

	local validPlayers = {}
	for _, item in ipairs(players) do
		local targetRoot = getFreshRoot(item.player)
		if targetRoot and (targetRoot.Position - myRoot.Position).Magnitude <= maxDist then
			table.insert(validPlayers, item.player)
		end
	end
	if #validPlayers == 0 then return end

	currentIndex += 1
	if currentIndex > #validPlayers then
		currentIndex = 1
	end
	teleportToPlayer(validPlayers[currentIndex])
end)

-- LIGHTWEIGHT CYBERPUNK INTRO
local introFrame = Instance.new("Frame")
introFrame.Size = UDim2.new(0, 260, 0, 92)
introFrame.Position = UDim2.new(0.5, -130, 0.5, -46)
introFrame.BackgroundColor3 = BG_DARK
introFrame.BackgroundTransparency = 0.08
introFrame.BorderSizePixel = 0
introFrame.Parent = screenGui
addCorner(introFrame, 12)
attachNeonSweep(introFrame, 12, 2)

local introBar = Instance.new("Frame")
introBar.Size = UDim2.new(0, 0, 0, 3)
introBar.Position = UDim2.new(0, 12, 1, -14)
introBar.BackgroundColor3 = MAGENTA
introBar.BorderSizePixel = 0
introBar.Parent = introFrame
addCorner(introBar, 2)

local introTitle = Instance.new("TextLabel")
introTitle.Size = UDim2.new(1, -24, 0, 32)
introTitle.Position = UDim2.new(0, 12, 0, 14)
introTitle.BackgroundTransparency = 1
introTitle.Text = "HAMIMSFY // CYBER"
introTitle.TextColor3 = TEXT_LIGHT
introTitle.TextSize = 16
introTitle.Font = Enum.Font.GothamBlack
introTitle.TextTransparency = 1
introTitle.Parent = introFrame

local introSub = Instance.new("TextLabel")
introSub.Size = UDim2.new(1, -24, 0, 18)
introSub.Position = UDim2.new(0, 12, 0, 46)
introSub.BackgroundTransparency = 1
introSub.Text = "INITIALIZING RADAR..."
introSub.TextColor3 = CYAN
introSub.TextSize = 10
introSub.Font = Enum.Font.Code
introSub.TextTransparency = 1
introSub.Parent = introFrame

task.spawn(function()
	pcall(function()
		local tInTitle = TweenService:Create(introTitle, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingOut), {TextTransparency = 0})
		local tInSub = TweenService:Create(introSub, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingOut), {TextTransparency = 0})
		local tBar = TweenService:Create(introBar, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingOut), {Size = UDim2.new(1, -24, 0, 3)})

		tInTitle:Play()
		tInSub:Play()
		tBar:Play()
		tBar.Completed:Wait()
		task.wait(0.18)

		if isDestroyed or isClosing or not screenGui.Parent then return end
		local tOutFrame = TweenService:Create(introFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingIn), {BackgroundTransparency = 1})
		local tOutTitle = TweenService:Create(introTitle, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {TextTransparency = 1})
		local tOutSub = TweenService:Create(introSub, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {TextTransparency = 1})
		local tOutBar = TweenService:Create(introBar, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {BackgroundTransparency = 1})

		tOutFrame:Play()
		tOutTitle:Play()
		tOutSub:Play()
		tOutBar:Play()
		tOutFrame.Completed:Wait()
	end)

	pcall(function() introFrame:Destroy() end)
	if not isDestroyed and not isClosing and screenGui.Parent then
		enemyFrame.Visible = true
		nextBtn.Visible = true
		refreshModeVisuals()
		updatePlayers()
		populateList()
	end
end)
