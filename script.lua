local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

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
local BG_DARK = Color3.fromRGB(12, 14, 24)
local BG_PANEL = Color3.fromRGB(20, 24, 40)
local TEXT_LIGHT = Color3.fromRGB(235, 245, 255)

-- KONFIGURASI PREVIEW & SCAN
local NPC_FALLBACK_ICON = "rbxassetid://0"
local MAX_HEAD_PREVIEWS = 12
local INCLUDE_NON_HUMANOID = false -- ubah ke true jika game pakai NPC AnimationController tanpa Humanoid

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

local npcFrame = Instance.new("Frame")
npcFrame.Size = MAIN_SIZE
npcFrame.Position = UDim2.new(0.5, -163, 0, 34)
npcFrame.BackgroundColor3 = BG_DARK
npcFrame.BackgroundTransparency = 0.12
npcFrame.BorderSizePixel = 0
npcFrame.ClipsDescendants = true
npcFrame.ZIndex = 1
npcFrame.Visible = false
npcFrame.Parent = screenGui
setDraggable(npcFrame)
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

-- KLIK NAMA HAMIMSFY = MINIMIZE
local brandBtn = Instance.new("TextButton")
brandBtn.Size = UDim2.new(0, 88, 1, -8)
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

-- RANGE BUTTON (100 - 1000)
local rangeButton = Instance.new("TextButton")
rangeButton.Size = UDim2.new(0, 66, 0, 26)
rangeButton.Position = UDim2.new(0, 111, 0.5, -13)
rangeButton.Text = "Range"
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
customButton.Size = UDim2.new(0, 66, 0, 26)
customButton.Position = UDim2.new(0, 184, 0.5, -13)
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

-- CLOSE BUTTON
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 28, 0, 26)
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

-- CUSTOM RANGE PANEL (10 - 10000, TERPISAH DARI PRESET)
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
setDraggable(nextBtn)
addCorner(nextBtn, 8)
attachNeonSweep(nextBtn, 8, 2)

-- TOMBOL BALIK KE UI (OTOMATIS DI ATAS NEXT >>, TETAP DRAGGABLE)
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

-- STATE & CACHE NPC
local npcs = {}
local rows = {}
local previewCache = setmetatable({}, {__mode = "k"}) -- {mode = "viewport"|"face", parts = {...}, faceTexture = "..."}
local currentIndex = 0
local lastScan = 0
local isDestroyed = false
local isClosing = false
local isMinimized = false
local isCustomOpen = false
local connHeartbeat

local function cleanup()
	if isDestroyed then return end
	isDestroyed = true
	if connHeartbeat then pcall(function() connHeartbeat:Disconnect() end) end
	table.clear(previewCache)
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

closeButton.MouseButton1Click:Connect(function()
	playShortCircuitExit(nil)
end)

local function getMyRoot()
	local char = player.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then
		return hrp
	end
	return nil
end

local function getNPCRoot(model)
	if not model or not model:IsA("Model") then return nil end
	if Players:GetPlayerFromCharacter(model) then return nil end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		if hum.Health <= 0 then return nil end
	elseif not INCLUDE_NON_HUMANOID then
		return nil
	else
		local hasAnim = model:FindFirstChildOfClass("AnimationController")
		if not hasAnim then return nil end
	end

	local root = model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then return root end
	if model.PrimaryPart and model.PrimaryPart:IsA("BasePart") then return model.PrimaryPart end

	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") then return head end

	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			return d
		end
	end
	return nil
end

local function teleportToNPC(model)
	local myRoot = getMyRoot()
	local targetRoot = getNPCRoot(model)
	if myRoot and targetRoot then
		pcall(function()
			myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, -4)
		end)
	end
end

local function formatNPCLabel(model, dist)
	return string.format("%s | %dm", model.Name, math.round(dist))
end

local function stripHeavyNodes(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ParticleEmitter")
			or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Sound") or d:IsA("Fire") or d:IsA("Smoke") then
			d:Destroy()
		end
	end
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

local function buildPreviewData(model)
	local cached = previewCache[model]
	if cached then return cached end

	local entry = {mode = "fallback", parts = {}, faceTexture = ""}
	local head = model:FindFirstChild("Head")

	if head and head:IsA("BasePart") then
		local headCFrame = head.CFrame
		local invHead = headCFrame:Inverse()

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

			-- Ambil tekstur wajah jika ada Decal
			for _, d in ipairs(head:GetChildren()) do
				if d:IsA("Decal") and d.Texture ~= "" then
					entry.faceTexture = d.Texture
					break
				end
			end

			-- Clone aksesori kepala/wajah/rambut yang menempel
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
								table.insert(entry.parts, accClone)
							end
						end)
					end
				end
			end

			entry.mode = "viewport"
			previewCache[model] = entry
			return entry
		end
	end

	previewCache[model] = entry
	return entry
end

local function applyNPCPreview(data, model, allowViewport)
	for _, child in ipairs(data.viewport:GetChildren()) do
		if not child:IsA("Camera") then
			child:Destroy()
		end
	end

	if not allowViewport then
		data.viewport.Visible = false
		data.fallbackImg.Visible = true
		data.fallbackImg.Image = NPC_FALLBACK_ICON
		data.badge.Visible = (NPC_FALLBACK_ICON == "rbxassetid://0")
		return
	end

	local entry = buildPreviewData(model)
	if entry.mode == "viewport" and #entry.parts > 0 then
		local ok = pcall(function()
			for _, part in ipairs(entry.parts) do
				local copy = part:Clone()
				copy.Parent = data.viewport
			end
		end)
		if ok then
			data.viewport.Visible = true
			if entry.faceTexture ~= "" then
				data.fallbackImg.Visible = true
				data.fallbackImg.ImageTransparency = 0.72
				data.fallbackImg.Image = entry.faceTexture
				data.badge.Visible = false
			else
				data.fallbackImg.Visible = false
				data.fallbackImg.ImageTransparency = 0
				data.badge.Visible = false
			end
			return
		end
	end

	data.viewport.Visible = false
	data.fallbackImg.Visible = true
	data.fallbackImg.ImageTransparency = 0
	data.fallbackImg.Image = NPC_FALLBACK_ICON
	data.badge.Visible = (NPC_FALLBACK_ICON == "rbxassetid://0")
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
	fallbackImg.Visible = true
	fallbackImg.ZIndex = 13
	fallbackImg.Parent = thumbHolder

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(1, 0, 1, 0)
	badge.BackgroundTransparency = 1
	badge.Text = "NPC"
	badge.TextColor3 = MAGENTA
	badge.TextSize = 8
	badge.Font = Enum.Font.GothamBlack
	badge.ZIndex = 14
	badge.Parent = thumbHolder

	local btn = Instance.new("TextButton")
	btn.Name = "NPCBtn"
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
		viewport = viewport,
		fallbackImg = fallbackImg,
		badge = badge,
		button = btn,
		model = nil,
		previewEnabled = nil,
		displayDist = 0,
		targetDist = 0,
		hasDist = false,
	}

	btn.MouseButton1Click:Connect(function()
		if data.model then
			teleportToNPC(data.model)
		end
	end)

	rows[index] = data
	return data
end

local function collectCandidateContainers()
	local containers = {}
	local folderNames = {"NPCs", "NPC", "Enemies", "Enemy", "Mobs", "Mob", "Monsters", "Bosses"}
	for _, name in ipairs(folderNames) do
		local found = workspace:FindFirstChild(name)
		if found then
			table.insert(containers, found)
		end
	end
	if #containers == 0 then
		table.insert(containers, workspace)
	end
	return containers
end

local function updateNPCs()
	npcs = {}
	local myRoot = getMyRoot()
	if not myRoot then return end
	local myPos = myRoot.Position
	local maxDist = getActiveMaxDistance()
	local seen = {}

	local containers = collectCandidateContainers()
	local function scanContainer(container)
		for _, desc in ipairs(container:GetDescendants()) do
			if desc:IsA("Model") and not seen[desc] then
				local root = getNPCRoot(desc)
				if root then
					local dist = (root.Position - myPos).Magnitude
					if dist <= maxDist then
						seen[desc] = true
						table.insert(npcs, {
							model = desc,
							root = root,
							distance = dist,
						})
					end
				end
			end
		end
	end

	for _, c in ipairs(containers) do
		scanContainer(c)
	end

	-- Fallback ke workspace jika folder khusus tidak mengembalikan hasil
	if #npcs == 0 and (containers[1] ~= workspace) then
		scanContainer(workspace)
	end

	table.sort(npcs, function(a, b)
		return a.distance < b.distance
	end)
end

local function populateList()
	local noNPC = scrollFrame:FindFirstChild("NoNPC")
	if #npcs == 0 then
		for _, data in ipairs(rows) do
			data.row.Visible = false
			data.model = nil
			data.previewEnabled = nil
			data.hasDist = false
			for _, child in ipairs(data.viewport:GetChildren()) do
				if not child:IsA("Camera") then child:Destroy() end
			end
		end
		if not noNPC then
			noNPC = Instance.new("TextLabel")
			noNPC.Name = "NoNPC"
			noNPC.Size = UDim2.new(1, 0, 0, 44)
			noNPC.BackgroundTransparency = 1
			noNPC.Text = "// NO NPC IN RANGE"
			noNPC.TextColor3 = CYAN
			noNPC.TextSize = 11
			noNPC.Font = Enum.Font.Code
			noNPC.TextWrapped = true
			noNPC.LayoutOrder = 9999
			noNPC.ZIndex = 11
			noNPC.Parent = scrollFrame
		end
		noNPC.Visible = true
	else
		if noNPC then noNPC.Visible = false end

		for i, item in ipairs(npcs) do
			local data = getOrCreateRow(i)
			local allowViewport = (i <= MAX_HEAD_PREVIEWS)
			local changed = (data.model ~= item.model) or (data.previewEnabled ~= allowViewport)

			data.model = item.model
			data.targetDist = item.distance
			if not data.hasDist or changed then
				data.displayDist = item.distance
				data.hasDist = true
			end
			data.button.Text = formatNPCLabel(item.model, data.displayDist)

			if changed then
				data.previewEnabled = allowViewport
				applyNPCPreview(data, item.model, allowViewport)
			end
		end

		for i = #npcs + 1, #rows do
			local data = rows[i]
			data.row.Visible = false
			data.model = nil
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
		if data.row.Visible and data.model then
			local root = getNPCRoot(data.model)
			if root then
				local realDist = (root.Position - myPos).Magnitude
				if realDist <= maxDist then
					data.targetDist = realDist
					data.displayDist = data.displayDist + (data.targetDist - data.displayDist) * alpha
					data.button.Text = formatNPCLabel(data.model, data.displayDist)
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
	if currentRangeIndex > #rangeOptions then currentRangeIndex = 1 end
	presetRange = rangeOptions[currentRangeIndex]
	customMode = false
	refreshModeVisuals()
	updateNPCs()
	populateList()
end)

customButton.MouseButton1Click:Connect(function()
	isCustomOpen = not isCustomOpen
	customPanel.Visible = isCustomOpen
	if isCustomOpen then
		customMode = true
		rangeBox.Text = tostring(customRange)
		refreshModeVisuals()
		updateNPCs()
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
	updateNPCs()
	populateList()
end

minusRangeBtn.MouseButton1Click:Connect(function() setCustomRange(customRange - 10) end)
plusRangeBtn.MouseButton1Click:Connect(function() setCustomRange(customRange + 10) end)
rangeBox.FocusLost:Connect(function() setCustomRange(rangeBox.Text) end)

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
		npcFrame.Visible = false
		restoreBtn.Visible = true
	else
		restoreBtn.Visible = false
		npcFrame.Size = MAIN_SIZE
		npcFrame.Visible = true
		updateNPCs()
		populateList()
	end
end

brandBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
restoreBtn.MouseButton1Click:Connect(function() setMinimized(false) end)

nextBtn.MouseButton1Click:Connect(function()
	local myRoot = getMyRoot()
	if not myRoot then return end
	local maxDist = getActiveMaxDistance()

	local valid = {}
	for _, item in ipairs(npcs) do
		local root = getNPCRoot(item.model)
		if root and (root.Position - myRoot.Position).Magnitude <= maxDist then
			table.insert(valid, item.model)
		end
	end
	if #valid == 0 then return end

	currentIndex += 1
	if currentIndex > #valid then currentIndex = 1 end
	teleportToNPC(valid[currentIndex])
end)

-- MAIN LOOP
connHeartbeat = RunService.Heartbeat:Connect(function(dt)
	if isDestroyed or isClosing or not screenGui.Parent then return end
	local now = os.clock()

	updateSmoothDistances(dt)

	if now - lastScan > 3 and getMyRoot() then
		lastScan = now
		updateNPCs()
		populateList()
	end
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
		updateNPCs()
		populateList()
	end
end)
