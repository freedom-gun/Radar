local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")

-- CLEANUP OLD GUI
local oldGui = playerGui:FindFirstChild("HamimSfyNPC")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HamimSfyNPC"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- CYBERPUNK PALETTE
local CYAN = Color3.fromRGB(0, 240, 255)
local MAGENTA = Color3.fromRGB(255, 42, 133)
local FRIEND_COLOR = Color3.fromRGB(80, 255, 175)
local PROP_COLOR = Color3.fromRGB(255, 200, 60)
local BG_DARK = Color3.fromRGB(12, 14, 24)
local BG_PANEL = Color3.fromRGB(20, 24, 40)
local TEXT_LIGHT = Color3.fromRGB(235, 245, 255)

-- KONFIGURASI PREVIEW & SCAN
local NPC_FALLBACK_ICON = "rbxassetid://0"
local MAX_HEAD_PREVIEWS = 12
local INCLUDE_NON_HUMANOID = true
local ALLOW_ZERO_HEALTH_NPC = true
local SCAN_INTERVAL = 2.5
local MAX_SCAN_MODELS = 600
local MAX_PROP_RESULTS = 120
local MAX_DESCENDANTS_PER_SCAN = 12000

local ENEMY_TAGS = {"Enemy", "Enemies", "Mob", "Mobs", "Monster", "Monsters", "Boss", "Bosses", "Hostile"}
local FRIEND_TAGS = {"Shop", "Vendor", "Merchant", "Quest", "Friendly", "Ally", "Dialogue", "Trader"}
local ALL_NPC_TAGS = {
	"NPC", "Npc", "Enemy", "Enemies", "Mob", "Mobs", "Monster", "Monsters",
	"Boss", "Bosses", "Shop", "Vendor", "Friendly", "Ally", "Quest"
}
local PROP_FOLDERS = {"Items", "Drops", "Loot", "Chests", "Props", "Pickups", "Crates", "Coins", "Shops"}

local activeConnections = {}
local function trackConn(conn)
	table.insert(activeConnections, conn)
	return conn
end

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

local function makeSmoothDraggable(guiObj, onDragged)
	guiObj.Active = true
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = guiObj.Position

	trackConn(guiObj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			dragStart = input.Position
			startPos = guiObj.Position
		end
	end))

	trackConn(guiObj.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			guiObj.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
			if onDragged then onDragged() end
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if input == dragInput then
			dragging = false
			dragInput = nil
		end
	end))
end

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
local MAIN_SIZE = UDim2.new(0, 344, 0, 340)

local npcFrame = Instance.new("Frame")
npcFrame.Size = MAIN_SIZE
npcFrame.Position = UDim2.new(0.5, -172, 0, 34)
npcFrame.BackgroundColor3 = BG_DARK
npcFrame.BackgroundTransparency = 0.12
npcFrame.BorderSizePixel = 0
npcFrame.ClipsDescendants = true
npcFrame.ZIndex = 1
npcFrame.Visible = false
npcFrame.Parent = screenGui
addCorner(npcFrame, 14)
local mainSweepStroke = attachNeonSweep(npcFrame, 14, 2)

pcall(function()
	local mainGrad = Instance.new("UIGradient")
	mainGrad.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 22, 38)),
		ColorSequenceKeypoint.new(0.6, Color3.fromRGB(12, 14, 24)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 12, 32)),
	}
	mainGrad.Rotation = 135
	mainGrad.Parent = npcFrame
end)

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1, -12, 0, 40)
header.Position = UDim2.new(0, 6, 0, 6)
header.BackgroundColor3 = BG_PANEL
header.BackgroundTransparency = 0.25
header.BorderSizePixel = 0
header.ZIndex = 10
header.Parent = npcFrame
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

local brandLabel = Instance.new("TextLabel")
brandLabel.Size = UDim2.new(0, 74, 1, -8)
brandLabel.Position = UDim2.new(0, 16, 0, 4)
brandLabel.BackgroundColor3 = Color3.fromRGB(14, 24, 42)
brandLabel.BackgroundTransparency = 0.35
brandLabel.BorderSizePixel = 0
brandLabel.Text = "HAMIMSFY"
brandLabel.TextColor3 = TEXT_LIGHT
brandLabel.TextSize = 9
brandLabel.Font = Enum.Font.GothamBlack
brandLabel.ZIndex = 12
brandLabel.Parent = header
addCorner(brandLabel, 6)
addStroke(brandLabel, CYAN, 0.8, 0.55)

-- TAB PROPS (TERPISAH DARI NPC)
local activeTab = "NPC" -- "NPC" | "PROPS"

local propsButton = Instance.new("TextButton")
propsButton.Size = UDim2.new(0, 48, 0, 26)
propsButton.Position = UDim2.new(0, 94, 0.5, -13)
propsButton.Text = "Props"
propsButton.TextSize = 9
propsButton.Font = Enum.Font.GothamBold
propsButton.TextColor3 = PROP_COLOR
propsButton.BackgroundColor3 = Color3.fromRGB(40, 32, 14)
propsButton.BackgroundTransparency = 0.15
propsButton.BorderSizePixel = 0
propsButton.ZIndex = 12
propsButton.Parent = header
addCorner(propsButton, 7)
addStroke(propsButton, PROP_COLOR, 1, 0.35)

-- RANGE STATE (TERPISAH DARI CUSTOM)
local rangeOptions = {100, 200, 300, 400, 500, 600, 700, 800, 900, 1000}
local currentRangeIndex = 2
local presetRange = rangeOptions[currentRangeIndex]
local customMode = false
local customRange = 200

local function getActiveMaxDistance()
	return customMode and customRange or presetRange
end

local rangeButton = Instance.new("TextButton")
rangeButton.Size = UDim2.new(0, 58, 0, 26)
rangeButton.Position = UDim2.new(0, 146, 0.5, -13)
rangeButton.Text = "200 meter"
rangeButton.TextSize = 8
rangeButton.Font = Enum.Font.GothamBold
rangeButton.TextColor3 = CYAN
rangeButton.BackgroundColor3 = Color3.fromRGB(10, 36, 52)
rangeButton.BackgroundTransparency = 0.15
rangeButton.BorderSizePixel = 0
rangeButton.ZIndex = 12
rangeButton.Parent = header
addCorner(rangeButton, 7)
addStroke(rangeButton, CYAN, 1, 0.35)

local customButton = Instance.new("TextButton")
customButton.Size = UDim2.new(0, 56, 0, 26)
customButton.Position = UDim2.new(0, 208, 0.5, -13)
customButton.Text = "Custom"
customButton.TextSize = 8
customButton.Font = Enum.Font.GothamBold
customButton.TextColor3 = Color3.fromRGB(140, 255, 220)
customButton.BackgroundColor3 = Color3.fromRGB(12, 42, 44)
customButton.BackgroundTransparency = 0.15
customButton.BorderSizePixel = 0
customButton.ZIndex = 12
customButton.Parent = header
addCorner(customButton, 7)
addStroke(customButton, CYAN, 1, 0.35)

-- MINIMIZE BUTTON (-)
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0, 26, 0, 26)
minimizeButton.Position = UDim2.new(1, -64, 0.5, -13)
minimizeButton.Text = "-"
minimizeButton.Font = Enum.Font.GothamBlack
minimizeButton.TextSize = 14
minimizeButton.TextColor3 = CYAN
minimizeButton.BackgroundColor3 = Color3.fromRGB(12, 34, 52)
minimizeButton.BackgroundTransparency = 0.15
minimizeButton.BorderSizePixel = 0
minimizeButton.ZIndex = 12
minimizeButton.Parent = header
addCorner(minimizeButton, 7)
addStroke(minimizeButton, CYAN, 1, 0.35)

-- CLOSE BUTTON (X)
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 26, 0, 26)
closeButton.Position = UDim2.new(1, -34, 0.5, -13)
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

-- CUSTOM RANGE PANEL
local customPanel = Instance.new("Frame")
customPanel.Size = UDim2.new(1, -16, 0, 42)
customPanel.Position = UDim2.new(0, 8, 0, 50)
customPanel.BackgroundColor3 = BG_PANEL
customPanel.BackgroundTransparency = 0.12
customPanel.BorderSizePixel = 0
customPanel.ZIndex = 10
customPanel.Visible = false
customPanel.Parent = npcFrame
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
customHint.Text = "10-10000 meter"
customHint.TextColor3 = MAGENTA
customHint.TextSize = 9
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
scrollFrame.Parent = npcFrame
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

-- BLACKOUT OVERLAY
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
blackoutOverlay.Parent = npcFrame
addCorner(blackoutOverlay, 14)

-- NEXT BUTTON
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
addCorner(nextBtn, 8)
attachNeonSweep(nextBtn, 8, 2)

-- RESTORE BUTTON
local restoreBtn = Instance.new("TextButton")
restoreBtn.Size = UDim2.new(0, 118, 0, 30)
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
addCorner(restoreBtn, 9)
attachNeonSweep(restoreBtn, 9, 21)

local function syncRestorePosition()
	restoreBtn.Position = UDim2.new(
		nextBtn.Position.X.Scale,
		nextBtn.Position.X.Offset - 11,
		nextBtn.Position.Y.Scale,
		nextBtn.Position.Y.Offset - 36
	)
end
syncRestorePosition()

makeSmoothDraggable(npcFrame, nil)
makeSmoothDraggable(nextBtn, syncRestorePosition)
makeSmoothDraggable(restoreBtn, nil)

-- STATE
local npcs = {}
local props = {}
local rows = {}
local previewCache = setmetatable({}, {__mode = "k"})
local lastTeleportedNPC = nil
local lastTeleportedProp = nil
local lastScan = 0
local isScanning = false
local isDestroyed = false
local isClosing = false
local isMinimized = false
local isCustomOpen = false
local connHeartbeat

local function cleanup()
	if isDestroyed then return end
	isDestroyed = true
	for _, conn in ipairs(activeConnections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(activeConnections)
	if connHeartbeat then pcall(function() connHeartbeat:Disconnect() end) end
	table.clear(previewCache)
	table.clear(npcs)
	table.clear(props)
	pcall(function() screenGui:Destroy() end)
end

local function playShortCircuitExit(afterDone)
	if isClosing or isDestroyed then return end
	isClosing = true
	restoreBtn.Visible = false
	npcFrame.Visible = true
	npcFrame.Size = MAIN_SIZE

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

		if afterDone then afterDone() else cleanup() end
	end)
end

trackConn(closeButton.MouseButton1Click:Connect(function()
	playShortCircuitExit(nil)
end))

local function getMyRoot()
	local char = player.Character
	if not char then return nil end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then return hrp end
	local head = char:FindFirstChild("Head")
	if head and head:IsA("BasePart") then return head end
	return nil
end

local function isPlayerCharacter(model)
	if Players:GetPlayerFromCharacter(model) then return true end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character == model then return true end
	end
	return false
end

local function hasTag(inst, tagList)
	for _, t in ipairs(tagList) do
		local ok, res = pcall(function() return CollectionService:HasTag(inst, t) end)
		if ok and res then return true end
	end
	return false
end

local function hasInteractionPrompt(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") or d:IsA("Dialog") then
			return true
		end
	end
	return false
end

local function getNPCAnchor(model)
	if not model or not model:IsA("Model") or not model.Parent then return nil, nil, nil end
	if isPlayerCharacter(model) then return nil, nil, nil end

	local hum = model:FindFirstChildOfClass("Humanoid")
	local hasAnim = model:FindFirstChildOfClass("AnimationController") ~= nil

	if hum then
		if not ALLOW_ZERO_HEALTH_NPC and hum.Health <= 0 then
			return nil, nil, nil
		end
	elseif not (INCLUDE_NON_HUMANOID and hasAnim) then
		return nil, nil, nil
	end

	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then return root, root.Position, hum end
	if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then return model.PrimaryPart, model.PrimaryPart.Position, hum end

	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") then return head, head.Position, hum end

	local okPivot, pivotCf = pcall(function() return model:GetPivot() end)
	if okPivot and pivotCf then return nil, pivotCf.Position, hum end

	return nil, nil, nil
end

local function classifyNPCColor(model, hum)
	local lowerName = string.lower(model.Name)
	local ancPath = string.lower(model:GetFullName())

	local isFriend = hasTag(model, FRIEND_TAGS) or hasInteractionPrompt(model)
		or string.find(lowerName, "shop", 1, true)
		or string.find(lowerName, "vendor", 1, true)
		or string.find(lowerName, "merchant", 1, true)
		or string.find(lowerName, "quest", 1, true)
		or string.find(ancPath, "friendly", 1, true)

	local isEnemy = hasTag(model, ENEMY_TAGS)
		or string.find(ancPath, "enem", 1, true)
		or string.find(ancPath, "mob", 1, true)
		or string.find(ancPath, "boss", 1, true)
		or string.find(lowerName, "enemy", 1, true)
		or string.find(lowerName, "boss", 1, true)
		or string.find(lowerName, "mob", 1, true)

	if isFriend and not isEnemy then return FRIEND_COLOR end
	if isEnemy or (hum and hum.MaxHealth > 0 and not isFriend) then return MAGENTA end
	return CYAN
end

local function getPropAnchor(inst)
	if not inst or not inst.Parent or not inst:IsDescendantOf(workspace) then return nil end
	if inst:IsA("Model") then
		if isPlayerCharacter(inst) then return nil end
		if inst:FindFirstChildOfClass("Humanoid") then return nil end
		if inst.PrimaryPart and inst.PrimaryPart:IsA("BasePart") then
			return inst.PrimaryPart.Position
		end
		local okPivot, cf = pcall(function() return inst:GetPivot() end)
		if okPivot and cf then return cf.Position end
	elseif inst:IsA("Tool") then
		local handle = inst:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") then return handle.Position end
		local okPivot, cf = pcall(function() return inst:GetPivot() end)
		if okPivot and cf then return cf.Position end
	elseif inst:IsA("BasePart") then
		local parentModel = inst:FindFirstAncestorOfClass("Model")
		if parentModel and (isPlayerCharacter(parentModel) or parentModel:FindFirstChildOfClass("Humanoid")) then
			return nil
		end
		return inst.Position
	end
	return nil
end

local function teleportToTarget(inst, isProp)
	local myRoot = getMyRoot()
	if not myRoot then return end

	if isProp then
		lastTeleportedProp = inst
		local pos = getPropAnchor(inst)
		if pos then
			pcall(function()
				myRoot.CFrame = CFrame.new(pos + Vector3.new(0, 3, -3))
			end)
		end
	else
		lastTeleportedNPC = inst
		local targetRoot, targetPos = getNPCAnchor(inst)
		pcall(function()
			if targetRoot then
				myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, -4)
			elseif targetPos then
				myRoot.CFrame = CFrame.new(targetPos + Vector3.new(0, 2, -4))
			end
		end)
	end
end

local function formatLabel(item, dist)
	local meters = math.round(dist)
	if not item.isProp and item.hum and item.hum.MaxHealth > 0 then
		return string.format("%s | HP %d | %d meter", item.inst.Name, math.round(item.hum.Health), meters)
	end
	return string.format("%s | %d meter", item.inst.Name, meters)
end

local function stripHeavyNodes(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ParticleEmitter")
			or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Sound") or d:IsA("Fire") or d:IsA("Smoke") then
			d:Destroy()
		end
	end
end

local function extractTextureFallback(model, head)
	if head then
		for _, d in ipairs(head:GetChildren()) do
			if d:IsA("Decal") and d.Texture ~= "" then
				return d.Texture
			end
		end
		local sm = head:FindFirstChildOfClass("SpecialMesh")
		if sm and sm.TextureId ~= "" then
			return sm.TextureId
		end
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("MeshPart") and d.TextureID ~= "" then
			return d.TextureID
		elseif d:IsA("Decal") and d.Texture ~= "" then
			return d.Texture
		end
	end
	return ""
end

local function isFaceOrHatAccessory(acc)
	if not acc:IsA("Accessory") then return false end
	for _, d in ipairs(acc:GetDescendants()) do
		if d:IsA("Attachment") then
			local n = string.lower(d.Name)
			if string.find(n, "face") or string.find(n, "hat") or string.find(n, "hair") then
				return true
			end
		end
	end
	return false
end

local function fitViewportCamera(viewport, parts)
	local cam = viewport.CurrentCamera
	if not cam or #parts == 0 then return end

	local minB = Vector3.new(math.huge, math.huge, math.huge)
	local maxB = Vector3.new(-math.huge, -math.huge, -math.huge)
	local found = false

	for _, p in ipairs(parts) do
		if p:IsA("BasePart") then
			found = true
			local half = p.Size * 0.5
			local c = p.Position
			minB = Vector3.new(math.min(minB.X, c.X - half.X), math.min(minB.Y, c.Y - half.Y), math.min(minB.Z, c.Z - half.Z))
			maxB = Vector3.new(math.max(maxB.X, c.X + half.X), math.max(maxB.Y, c.Y + half.Y), math.max(maxB.Z, c.Z + half.Z))
		end
	end

	if not found then return end
	local center = (minB + maxB) * 0.5
	local size = maxB - minB
	local radius = math.max(size.X, size.Y, size.Z, 0.8)
	cam.CFrame = CFrame.lookAt(center + Vector3.new(0, 0.05, radius * 1.65), center)
end

local function buildPreviewData(model)
	local cached = previewCache[model]
	if cached then return cached end

	local entry = {mode = "fallback", parts = {}, faceTexture = ""}
	local head = model:FindFirstChild("Head")
	entry.faceTexture = extractTextureFallback(model, head)

	if head and head:IsA("BasePart") then
		local invHead = head.CFrame:Inverse()
		local okHead, clonedHead = pcall(function()
			local c = head:Clone()
			stripHeavyNodes(c)
			c.Anchored = true
			c.CanCollide = false
			c.CFrame = CFrame.new(0, 0, 0)
			return c
		end)
		if okHead and clonedHead then
			table.insert(entry.parts, clonedHead)
			for _, child in ipairs(model:GetChildren()) do
				if isFaceOrHatAccessory(child) then
					local handle = child:FindFirstChild("Handle")
					if handle and handle:IsA("BasePart") then
						pcall(function()
							local accClone = child:Clone()
							stripHeavyNodes(accClone)
							local hClone = accClone:FindFirstChild("Handle")
							if hClone and hClone:IsA("BasePart") then
								hClone.Anchored = true
								hClone.CanCollide = false
								hClone.CFrame = invHead * handle.CFrame
								table.insert(entry.parts, hClone)
							end
						end)
					end
				end
			end
			entry.mode = "viewport"
		end
	end

	previewCache[model] = entry
	return entry
end

local function applyRowPreview(data, item, allowViewport)
	for _, child in ipairs(data.viewport:GetChildren()) do
		if not child:IsA("Camera") then child:Destroy() end
	end

	if item.isProp then
		data.viewport.Visible = false
		data.fallbackImg.Visible = (NPC_FALLBACK_ICON ~= "rbxassetid://0")
		data.fallbackImg.Image = NPC_FALLBACK_ICON
		return
	end

	local entry = buildPreviewData(item.inst)
	if allowViewport and entry.mode == "viewport" and #entry.parts > 0 then
		local copies = {}
		local ok = pcall(function()
			for _, part in ipairs(entry.parts) do
				local copy = part:Clone()
				copy.Parent = data.viewport
				table.insert(copies, copy)
			end
		end)
		if ok and #copies > 0 then
			fitViewportCamera(data.viewport, copies)
			data.viewport.Visible = true
			if entry.faceTexture ~= "" then
				data.fallbackImg.Visible = true
				data.fallbackImg.ImageTransparency = 0.65
				data.fallbackImg.Image = entry.faceTexture
			else
				data.fallbackImg.Visible = false
			end
			return
		end
	end

	data.viewport.Visible = false
	if entry.faceTexture ~= "" then
		data.fallbackImg.Visible = true
		data.fallbackImg.ImageTransparency = 0
		data.fallbackImg.Image = entry.faceTexture
	else
		data.fallbackImg.Visible = (NPC_FALLBACK_ICON ~= "rbxassetid://0")
		data.fallbackImg.Image = NPC_FALLBACK_ICON
	end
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
	local stroke = addStroke(row, CYAN, 0.8, 0.65)

	local thumbHolder = Instance.new("Frame")
	thumbHolder.Size = UDim2.new(0, 28, 0, 28)
	thumbHolder.Position = UDim2.new(0, 3, 0.5, -14)
	thumbHolder.BackgroundColor3 = Color3.fromRGB(28, 34, 54)
	thumbHolder.BackgroundTransparency = 0.2
	thumbHolder.BorderSizePixel = 0
	thumbHolder.ClipsDescendants = true
	thumbHolder.ZIndex = 12
	thumbHolder.Parent = row
	addCorner(thumbHolder, 14)
	addStroke(thumbHolder, MAGENTA, 1, 0.4)

	local viewport = Instance.new("ViewportFrame")
	viewport.Size = UDim2.new(1, 0, 1, 0)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = Color3.fromRGB(240, 245, 255)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(0, 0, -1)
	viewport.Visible = false
	viewport.ZIndex = 12
	viewport.Parent = thumbHolder

	local cam = Instance.new("Camera")
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 0.12, 2.55), Vector3.new(0, 0.05, 0))
	cam.Parent = viewport
	viewport.CurrentCamera = cam

	local fallbackImg = Instance.new("ImageLabel")
	fallbackImg.Size = UDim2.new(1, 0, 1, 0)
	fallbackImg.BackgroundTransparency = 1
	fallbackImg.Image = NPC_FALLBACK_ICON
	fallbackImg.Visible = false
	fallbackImg.ZIndex = 13
	fallbackImg.Parent = thumbHolder

	local btn = Instance.new("TextButton")
	btn.Name = "TargetBtn"
	btn.Size = UDim2.new(1, -40, 1, -4)
	btn.Position = UDim2.new(0, 36, 0, 2)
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
		stroke = stroke,
		viewport = viewport,
		fallbackImg = fallbackImg,
		button = btn,
		item = nil,
		inst = nil,
		previewEnabled = nil,
		displayDist = 0,
		targetDist = 0,
		hasDist = false,
	}

	trackConn(btn.MouseButton1Click:Connect(function()
		if data.item then
			teleportToTarget(data.item.inst, data.item.isProp)
		end
	end))

	rows[index] = data
	return data
end

local function updateNPCs(myPos, maxDist)
	local foundList = {}
	local seen = {}

	local function tryAddNPC(model)
		if #foundList >= MAX_SCAN_MODELS then return end
		if not model or not model:IsA("Model") or seen[model] then return end
		if model == player.Character or not model:IsDescendantOf(workspace) then return end

		local root, pos, hum = getNPCAnchor(model)
		if not pos then return end

		local dist = (pos - myPos).Magnitude
		if dist > maxDist then return end

		seen[model] = true
		table.insert(foundList, {
			inst = model,
			root = root,
			hum = hum,
			color = classifyNPCColor(model, hum),
			isProp = false,
			distance = dist,
		})
	end

	for _, tagName in ipairs(ALL_NPC_TAGS) do
		local ok, tagged = pcall(function() return CollectionService:GetTagged(tagName) end)
		if ok and tagged then
			for _, inst in ipairs(tagged) do
				local m = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
				if m then tryAddNPC(m) end
			end
		end
	end

	local folderNames = {"NPCs", "NPC", "Enemies", "Enemy", "Mobs", "Mob", "Monsters", "Bosses", "Live", "Characters"}
	for _, name in ipairs(folderNames) do
		local folder = workspace:FindFirstChild(name)
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("Model") then tryAddNPC(child) end
			end
		end
	end

	local scannedCount = 0
	for _, desc in ipairs(workspace:GetDescendants()) do
		scannedCount += 1
		if scannedCount > MAX_DESCENDANTS_PER_SCAN then break end

		if desc:IsA("Humanoid") then
			local m = desc.Parent
			if m and m:IsA("Model") then tryAddNPC(m) end
		elseif INCLUDE_NON_HUMANOID and desc:IsA("AnimationController") then
			local m = desc.Parent
			if m and m:IsA("Model") then tryAddNPC(m) end
		end
	end

	table.sort(foundList, function(a, b) return a.distance < b.distance end)
	npcs = foundList
end

local function updateProps(myPos, maxDist)
	local foundList = {}
	local seen = {}

	local function tryAddProp(inst)
		if #foundList >= MAX_PROP_RESULTS then return end
		if not inst or seen[inst] then return end
		if inst == player.Character or not inst:IsDescendantOf(workspace) then return end

		local target = inst
		if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") or inst:IsA("Dialog") then
			target = inst:FindFirstAncestorOfClass("Model") or inst.Parent
		end
		if not target or not (target:IsA("Model") or target:IsA("Tool") or target:IsA("BasePart")) then return end
		if seen[target] then return end

		local pos = getPropAnchor(target)
		if not pos then return end

		local dist = (pos - myPos).Magnitude
		if dist > maxDist then return end

		seen[target] = true
		table.insert(foundList, {
			inst = target,
			hum = nil,
			color = PROP_COLOR,
			isProp = true,
			distance = dist,
		})
	end

	for _, folderName in ipairs(PROP_FOLDERS) do
		local folder = workspace:FindFirstChild(folderName)
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				tryAddProp(child)
			end
		end
	end

	local scannedCount = 0
	for _, desc in ipairs(workspace:GetDescendants()) do
		scannedCount += 1
		if scannedCount > MAX_DESCENDANTS_PER_SCAN then break end

		if desc:IsA("Tool") or desc:IsA("ProximityPrompt") or desc:IsA("ClickDetector") or desc:IsA("Dialog") then
			tryAddProp(desc)
		end
	end

	table.sort(foundList, function(a, b) return a.distance < b.distance end)
	props = foundList
end

local function getActiveList()
	return (activeTab == "PROPS") and props or npcs
end

local function populateList()
	local list = getActiveList()
	local noItem = scrollFrame:FindFirstChild("NoNPC")
	if #list == 0 then
		for _, data in ipairs(rows) do
			data.row.Visible = false
			data.inst = nil
			data.item = nil
			data.previewEnabled = nil
			data.hasDist = false
			for _, child in ipairs(data.viewport:GetChildren()) do
				if not child:IsA("Camera") then child:Destroy() end
			end
		end
		if not noItem then
			noItem = Instance.new("TextLabel")
			noItem.Name = "NoNPC"
			noItem.Size = UDim2.new(1, 0, 0, 44)
			noItem.BackgroundTransparency = 1
			noItem.TextColor3 = CYAN
			noItem.TextSize = 11
			noItem.Font = Enum.Font.Code
			noItem.TextWrapped = true
			noItem.LayoutOrder = 9999
			noItem.ZIndex = 11
			noItem.Parent = scrollFrame
		end
		noItem.Text = (activeTab == "PROPS") and "// NO PROPS IN RANGE" or "// NO TARGET IN RANGE"
		noItem.Visible = true
	else
		if noItem then noItem.Visible = false end
		for i, item in ipairs(list) do
			local data = getOrCreateRow(i)
			local allowViewport = (not item.isProp) and (i <= MAX_HEAD_PREVIEWS)
			local changed = (data.inst ~= item.inst) or (data.previewEnabled ~= allowViewport)

			data.inst = item.inst
			data.item = item
			data.targetDist = item.distance
			if not data.hasDist or changed then
				data.displayDist = item.distance
				data.hasDist = true
			end
			if data.stroke then data.stroke.Color = item.color end
			data.button.Text = formatLabel(item, data.displayDist)

			if changed then
				data.previewEnabled = allowViewport
				applyRowPreview(data, item, allowViewport)
			end
		end

		for i = #list + 1, #rows do
			local data = rows[i]
			data.row.Visible = false
			data.inst = nil
			data.item = nil
			data.previewEnabled = nil
			data.hasDist = false
			for _, child in ipairs(data.viewport:GetChildren()) do
				if not child:IsA("Camera") then child:Destroy() end
			end
		end
	end
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 14)
end

local function updateSmoothDistances(dt)
	if isMinimized or not npcFrame.Visible or isClosing then return end
	local myRoot = getMyRoot()
	if not myRoot then return end
	local myPos = myRoot.Position
	local maxDist = getActiveMaxDistance()
	local alpha = math.clamp(dt * 14, 0, 1)

	for _, data in ipairs(rows) do
		if data.row.Visible and data.inst and data.item then
			local pos
			if data.item.isProp then
				pos = getPropAnchor(data.inst)
			else
				local _, p = getNPCAnchor(data.inst)
				pos = p
			end
			if pos then
				local realDist = (pos - myPos).Magnitude
				if realDist <= maxDist then
					data.targetDist = realDist
					data.displayDist = data.displayDist + (data.targetDist - data.displayDist) * alpha
					data.button.Text = formatLabel(data.item, data.displayDist)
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
	if activeTab == "PROPS" then
		propsButton.Text = "NPC"
		propsButton.TextColor3 = CYAN
	else
		propsButton.Text = "Props"
		propsButton.TextColor3 = PROP_COLOR
	end

	if customMode then
		rangeButton.TextColor3 = Color3.fromRGB(120, 150, 170)
		customButton.TextColor3 = CYAN
		customButton.Text = customRange .. " meter"
	else
		rangeButton.TextColor3 = CYAN
		rangeButton.Text = presetRange .. " meter"
		customButton.TextColor3 = Color3.fromRGB(140, 255, 220)
		customButton.Text = "Custom"
	end
end

local function triggerScanNow()
	if isScanning or isDestroyed or isClosing then return end
	local myRoot = getMyRoot()
	if not myRoot then return end
	isScanning = true
	pcall(function()
		local myPos = myRoot.Position
		local maxDist = getActiveMaxDistance()
		if activeTab == "PROPS" then
			updateProps(myPos, maxDist)
		else
			updateNPCs(myPos, maxDist)
		end
		populateList()
	end)
	isScanning = false
end

trackConn(propsButton.MouseButton1Click:Connect(function()
	activeTab = (activeTab == "NPC") and "PROPS" or "NPC"
	refreshModeVisuals()
	triggerScanNow()
end))

trackConn(rangeButton.MouseButton1Click:Connect(function()
	currentRangeIndex += 1
	if currentRangeIndex > #rangeOptions then currentRangeIndex = 1 end
	presetRange = rangeOptions[currentRangeIndex]
	customMode = false
	refreshModeVisuals()
	triggerScanNow()
end))

trackConn(customButton.MouseButton1Click:Connect(function()
	isCustomOpen = not isCustomOpen
	customPanel.Visible = isCustomOpen
	if isCustomOpen then
		customMode = true
		rangeBox.Text = tostring(customRange)
		refreshModeVisuals()
		triggerScanNow()
	end
	layoutScrollFrame()
end))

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
	triggerScanNow()
end

trackConn(minusRangeBtn.MouseButton1Click:Connect(function() setCustomRange(customRange - 10) end))
trackConn(plusRangeBtn.MouseButton1Click:Connect(function() setCustomRange(customRange + 10) end))
trackConn(rangeBox.FocusLost:Connect(function() setCustomRange(rangeBox.Text) end))

local function setMinimized(state)
	if isClosing or isDestroyed then return end
	isMinimized = state
	if isMinimized then
		syncRestorePosition()
		npcFrame.Visible = false
		restoreBtn.Visible = true
	else
		restoreBtn.Visible = false
		npcFrame.Size = MAIN_SIZE
		npcFrame.Visible = true
		triggerScanNow()
	end
end

trackConn(minimizeButton.MouseButton1Click:Connect(function() setMinimized(true) end))
trackConn(restoreBtn.MouseButton1Click:Connect(function() setMinimized(false) end))

trackConn(nextBtn.MouseButton1Click:Connect(function()
	local myRoot = getMyRoot()
	if not myRoot then return end
	local maxDist = getActiveMaxDistance()
	local isPropTab = (activeTab == "PROPS")
	local list = isPropTab and props or npcs

	local valid = {}
	for _, item in ipairs(list) do
		local pos
		if isPropTab then
			pos = getPropAnchor(item.inst)
		else
			local _, p = getNPCAnchor(item.inst)
			pos = p
		end
		if pos and (pos - myRoot.Position).Magnitude <= maxDist then
			table.insert(valid, item.inst)
		end
	end
	if #valid == 0 then return end

	local lastRef = isPropTab and lastTeleportedProp or lastTeleportedNPC
	local nextIdx = 1
	if lastRef then
		for i, inst in ipairs(valid) do
			if inst == lastRef then
				nextIdx = (i % #valid) + 1
				break
			end
		end
	end
	teleportToTarget(valid[nextIdx], isPropTab)
end))

connHeartbeat = RunService.Heartbeat:Connect(function(dt)
	if isDestroyed or isClosing or not screenGui.Parent then return end
	local now = os.clock()
	updateSmoothDistances(dt)
	if now - lastScan >= SCAN_INTERVAL and getMyRoot() then
		lastScan = now
		task.defer(triggerScanNow)
	end
end)

-- INTRO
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
introTitle.Text = "HAMIMSFY // NPC"
introTitle.TextColor3 = TEXT_LIGHT
introTitle.TextSize = 16
introTitle.Font = Enum.Font.GothamBlack
introTitle.TextTransparency = 1
introTitle.Parent = introFrame

local introSub = Instance.new("TextLabel")
introSub.Size = UDim2.new(1, -24, 0, 18)
introSub.Position = UDim2.new(0, 12, 0, 46)
introSub.BackgroundTransparency = 1
introSub.Text = "SCANNING NPC RADAR..."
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
		npcFrame.Visible = true
		nextBtn.Visible = true
		refreshModeVisuals()
		triggerScanNow()
	end
end)
