
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Clean Up old GUI
local oldGui = LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("VleanPlayerGui")
if oldGui then oldGui:Destroy() end

-- ==========================================
-- 1. MAIN GUI SETUP
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VleanPlayerGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 650, 0, 420)
MainFrame.Position = UDim2.new(0.5, -325, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(45, 45, 55)
MainStroke.Parent = MainFrame

-- ==========================================
-- 2. DRAGGABLE
-- ==========================================
local dragging, dragInput, dragStart, startPos
MainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
MainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- ==========================================
-- 3. SIDEBAR & TABS
-- ==========================================
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 160, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(16, 16, 21)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 14)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, 0, 0, 50)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "⚡ JaCraltski Hub"
TitleLabel.TextColor3 = Color3.fromRGB(255, 105, 180)
TitleLabel.TextSize = 17
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Parent = Sidebar

local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(1, -10, 1, -60)
TabContainer.Position = UDim2.new(0, 5, 0, 50)
TabContainer.BackgroundTransparency = 1
TabContainer.Parent = Sidebar

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.Padding = UDim.new(0, 6)
TabListLayout.Parent = TabContainer

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -170, 1, -20)
ContentArea.Position = UDim2.new(0, 165, 0, 10)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

local function createTabButton(name, icon)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
	btn.BackgroundTransparency = 0.5
	btn.Text = "  " .. icon .. "  " .. name
	btn.TextColor3 = Color3.fromRGB(150, 150, 160)
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 14
	btn.Parent = TabContainer
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	return btn
end

local function createTabContent(name)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = Color3.fromRGB(255, 105, 180)
	scroll.Visible = false
	scroll.Parent = ContentArea
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 12)
	layout.Parent = scroll
	return scroll
end

local playerBtn = createTabButton("Player", "👤")
local aimbotBtn = createTabButton("Aimbot", "🎯")
local visualsBtn = createTabButton("Visuals", "👁️")
local autofarmBtn = createTabButton("Autofarm", "💰")
local teleportBtn = createTabButton("Teleport", "🚀")

local playerContent = createTabContent("Player")
local aimbotContent = createTabContent("Aimbot")
local visualsContent = createTabContent("Visuals")
local autofarmContent = createTabContent("Autofarm")
local teleportContent = createTabContent("Teleport")

local tabs = {
	{btn = playerBtn, content = playerContent},
	{btn = aimbotBtn, content = aimbotContent},
	{btn = visualsBtn, content = visualsContent},
	{btn = autofarmBtn, content = autofarmContent},
	{btn = teleportBtn, content = teleportContent}
}

local function switchTab(activeBtn)
	for _, tab in ipairs(tabs) do
		local isActive = (tab.btn == activeBtn)
		tab.content.Visible = isActive
		tab.btn.BackgroundTransparency = isActive and 0 or 0.5
		tab.btn.BackgroundColor3 = isActive and Color3.fromRGB(35, 35, 45) or Color3.fromRGB(20, 20, 26)
		tab.btn.TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 160)
	end
end

for _, tab in ipairs(tabs) do
	tab.btn.MouseButton1Click:Connect(function() switchTab(tab.btn) end)
end
switchTab(playerBtn)

-- ==========================================
-- 4. UI HELPER 
-- ==========================================
local function createCard(titleText, descText, parent, height)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -10, 0, height or 120)
	card.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local title = Instance.new("TextLabel", card)
	title.Position = UDim2.new(0, 15, 0, 12)
	title.Size = UDim2.new(0.6, 0, 0, 20)
	title.BackgroundTransparency = 1
	title.Text = titleText
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 16
	title.TextXAlignment = Enum.TextXAlignment.Left

	local desc = Instance.new("TextLabel", card)
	desc.Position = UDim2.new(0, 15, 0, 32)
	desc.Size = UDim2.new(0.7, 0, 0, 18)
	desc.BackgroundTransparency = 1
	desc.Text = descText
	desc.TextColor3 = Color3.fromRGB(140, 140, 150)
	desc.Font = Enum.Font.Gotham
	desc.TextSize = 12
	desc.TextXAlignment = Enum.TextXAlignment.Left

	return card
end

local function createToggle(card, callback)
	local toggleBg = Instance.new("TextButton", card)
	toggleBg.Size = UDim2.new(0, 44, 0, 22)
	toggleBg.Position = UDim2.new(1, -55, 0, 15)
	toggleBg.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	toggleBg.Text = ""
	Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame", toggleBg)
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = UDim2.new(0, 3, 0.5, -8)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = false
	toggleBg.MouseButton1Click:Connect(function()
		state = not state
		knob:TweenPosition(state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8), "Out", "Quad", 0.15, true)
		toggleBg.BackgroundColor3 = state and Color3.fromRGB(255, 105, 180) or Color3.fromRGB(45, 45, 55)
		callback(state)
	end)
end

local function createSlider(card, labelText, minVal, maxVal, defaultVal, callback)
	local sliderContainer = Instance.new("Frame", card)
	sliderContainer.Size = UDim2.new(1, -30, 0, 40)
	sliderContainer.Position = UDim2.new(0, 15, 0, 65)
	sliderContainer.BackgroundTransparency = 1

	local label = Instance.new("TextLabel", sliderContainer)
	label.Size = UDim2.new(0.5, 0, 0, 18)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(200, 200, 210)
	label.TextSize = 13
	label.Font = Enum.Font.GothamMedium
	label.TextXAlignment = Enum.TextXAlignment.Left

	local valLabel = Instance.new("TextLabel", sliderContainer)
	valLabel.Size = UDim2.new(0.5, 0, 0, 18)
	valLabel.Position = UDim2.new(0.5, 0, 0, 0)
	valLabel.BackgroundTransparency = 1
	valLabel.Text = tostring(defaultVal)
	valLabel.TextColor3 = Color3.fromRGB(255, 105, 180)
	valLabel.TextSize = 13
	valLabel.Font = Enum.Font.GothamBold
	valLabel.TextXAlignment = Enum.TextXAlignment.Right

	local track = Instance.new("TextButton", sliderContainer)
	track.Size = UDim2.new(1, 0, 0, 6)
	track.Position = UDim2.new(0, 0, 0, 26)
	track.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	track.Text = ""
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local startScale = (defaultVal - minVal) / (maxVal - minVal)
	local fill = Instance.new("Frame", track)
	fill.Size = UDim2.new(startScale, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
	fill.BorderSizePixel = 0
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local thumb = Instance.new("Frame", fill)
	thumb.Size = UDim2.new(0, 14, 0, 14)
	thumb.Position = UDim2.new(1, -7, 0.5, -7)
	thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	thumb.BorderSizePixel = 0
	Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

	local sliding = false
	local function updateSlider(input)
		local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		fill.Size = UDim2.new(pos, 0, 1, 0)
		local value = math.floor(minVal + (maxVal - minVal) * pos)
		valLabel.Text = tostring(value)
		callback(value)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			sliding = true
			updateSlider(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
			updateSlider(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			sliding = false
		end
	end)
end

local function createButton(card, btnText, offsetY, callback)
	local btn = Instance.new("TextButton", card)
	btn.Size = UDim2.new(1, -30, 0, 32)
	btn.Position = UDim2.new(0, 15, 0, offsetY)
	btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	btn.Text = btnText
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 13
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	
	btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(60, 60, 75) end)
	btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55) end)
	
	btn.MouseButton1Click:Connect(callback)
	return btn
end

-- ==========================================
-- 5. MM2 ROLE LOGIC
-- ==========================================
local function getMM2Role(player)
	local role = "Innocent"
	local color = Color3.fromRGB(0, 255, 0) 

	local function checkWeapons(container)
		if not container then return end
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") then
				if item.Name == "Knife" or item:FindFirstChild("KnifeServer") or string.match(string.lower(item.Name), "knife") then
					role = "Murderer"
					color = Color3.fromRGB(255, 0, 0) 
				elseif item.Name == "Gun" or item.Name == "Revolver" or item:FindFirstChild("GunServer") then
					if role ~= "Murderer" then 
						role = "Sheriff"
						color = Color3.fromRGB(0, 80, 255) 
					end
				end
			end
		end
	end

	checkWeapons(player:FindFirstChild("Backpack"))
	checkWeapons(player.Character)
	return role, color
end

-- ==========================================
-- 6. FEATURES & LOGIC
-- ==========================================

local noclipEnabled = false
local autofarmEnabled = false
local infiniteJumpEnabled = false

-- PLAYER TAB
local wsCard = createCard("WalkSpeed", "Adjust your movement speed", playerContent, 120)
local walkSpeedEnabled, currentWalkSpeed = false, 50
createToggle(wsCard, function(state) 
	walkSpeedEnabled = state 
	if not state and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
		LocalPlayer.Character.Humanoid.WalkSpeed = 16
	end
end)
createSlider(wsCard, "Speed", 16, 200, 50, function(val) currentWalkSpeed = val end)

local flyCard = createCard("Flight System", "Fly freely through the map", playerContent, 120)
local flyEnabled, flySpeed = false, 50
local bodyVel, bodyGyro
createToggle(flyCard, function(state)
	flyEnabled = state
	local char = LocalPlayer.Character
	if not char then return end
	if flyEnabled then
		char.Humanoid.PlatformStand = true
		bodyVel = Instance.new("BodyVelocity", char.HumanoidRootPart)
		bodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bodyGyro = Instance.new("BodyGyro", char.HumanoidRootPart)
		bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	else
		char.Humanoid.PlatformStand = false
		if bodyVel then bodyVel:Destroy() end
		if bodyGyro then bodyGyro:Destroy() end
	end
end)
createSlider(flyCard, "Fly Speed", 10, 200, 50, function(val) flySpeed = val end)

local infJumpCard = createCard("Infinite Jump", "Jump continuously in the air", playerContent, 70)
createToggle(infJumpCard, function(state) infiniteJumpEnabled = state end)
UserInputService.JumpRequest:Connect(function()
	if infiniteJumpEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
		LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

local noclipCard = createCard("NoClip (Wallhack)", "Walk through walls and objects", playerContent, 70)
createToggle(noclipCard, function(state) noclipEnabled = state end)

-- AUTOFARM TAB (SMART + LYING DOWN)
local autofarmSpeed = 15

-- NEUE FUNKTION: Sucht immer die ALLERNÄCHSTE Münze!
local function getClosestCoin(hrp)
	local closest = nil
	local shortestDist = math.huge
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") and (obj.Name == "Coin_Server" or obj.Name == "Coin" or obj.Name == "Snowflake" or obj.Name == "Candy") then
			if obj.Position.Y > -50 then -- Ignoriere Münzen, die aus der Map gefallen sind
				local dist = (hrp.Position - obj.Position).Magnitude
				if dist < shortestDist then
					shortestDist = dist
					closest = obj
				end
			end
		end
	end
	return closest
end

local function startAutofarm()
	while autofarmEnabled do
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") then
			local hrp = char.HumanoidRootPart
			local humanoid = char.Humanoid
			
			local targetCoin = getClosestCoin(hrp)
			
			if targetCoin then
				-- WICHTIG: PlatformStand sorgt dafür, dass du Animationen ignorierst und flach liegst!
				humanoid.PlatformStand = true
				hrp.Anchored = true 
				
				local dist = (hrp.Position - targetCoin.Position).Magnitude
				local tweenTime = dist / autofarmSpeed
				
				-- CFrame.Angles(math.rad(-90), 0, 0) kippt deinen Charakter um 90 Grad = Liegen!
				local targetCFrame = CFrame.new(targetCoin.Position + Vector3.new(0, 1.2, 0)) * CFrame.Angles(math.rad(-90), 0, 0)
				
				local tweenInfo = TweenInfo.new(tweenTime, Enum.EasingStyle.Linear)
				local tween = TweenService:Create(hrp, tweenInfo, {CFrame = targetCFrame})
				tween:Play()

				local completed = false
				local connection
				connection = tween.Completed:Connect(function() completed = true end)

				while not completed and autofarmEnabled do
					task.wait(0.05)
					if not targetCoin or not targetCoin.Parent then
						tween:Cancel()
						break
					end
				end

				if connection then connection:Disconnect() end
				if tween then tween:Cancel() end
				
				if targetCoin and targetCoin.Parent and (hrp.Position - targetCoin.Position).Magnitude <= 15 then
					if firetouchinterest then
						firetouchinterest(hrp, targetCoin, 0)
						task.wait(0.05)
						firetouchinterest(hrp, targetCoin, 1)
					end
				end
			end
		end
		task.wait(0.1) -- Kurz warten bevor er die nächste sucht
	end
	
	-- Falls Autofarm aus ist: Wieder hinstellen und entsperren
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
		LocalPlayer.Character.HumanoidRootPart.Anchored = false
		if LocalPlayer.Character:FindFirstChild("Humanoid") then
			LocalPlayer.Character.Humanoid.PlatformStand = false
		end
	end
end

local afCard = createCard("Smart Autofarm", "Farm closest coins while lying down", autofarmContent, 120)
createToggle(afCard, function(state) 
	autofarmEnabled = state 
	if state then task.spawn(startAutofarm) end
end)
createSlider(afCard, "Farm Speed", 10, 50, 15, function(val) autofarmSpeed = val end)

-- AIMBOT TAB
local aimbotEnabled = false
local aimbotFov = 30
local aimbotCard = createCard("Legit Aimbot", "Locks onto targets within the FOV", aimbotContent, 120)
createToggle(aimbotCard, function(state) aimbotEnabled = state end)
createSlider(aimbotCard, "FOV Radius", 10, 300, 30, function(val) aimbotFov = val end)

local function isVisible(targetPart)
	local origin = Camera.CFrame.Position
	local direction = targetPart.Position - origin
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.IgnoreWater = true
	
	local result = Workspace:Raycast(origin, direction, raycastParams)
	if result and result.Instance then
		if result.Instance:IsDescendantOf(targetPart.Parent) then
			return true
		end
		return false
	end
	return true
end

local function getClosestPlayer()
	local closest, shortestDist = nil, aimbotFov
	local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
			local targetPart = p.Character.HumanoidRootPart
			local pos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
			if onScreen then
				local dist = (center - Vector2.new(pos.X, pos.Y)).Magnitude
				if dist < shortestDist then
					if isVisible(targetPart) then
						shortestDist = dist
						closest = p
					end
				end
			end
		end
	end
	return closest
end

-- TELEPORT TAB
local function teleportToRole(targetRole)
	local found = false
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			local role, _ = getMM2Role(p)
			if role == targetRole then
				if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
					if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
						LocalPlayer.Character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
						found = true
						break
					end
				end
			end
		end
	end
	if not found then print("No " .. targetRole .. " found!") end
end

local tpCard = createCard("MM2 Role Teleport", "Instantly teleport to Murderer or Sheriff", teleportContent, 150)
createButton(tpCard, "🔴 Teleport to Murderer", 65, function() teleportToRole("Murderer") end)
createButton(tpCard, "🔵 Teleport to Sheriff", 105, function() teleportToRole("Sheriff") end)

-- VISUALS TAB (FIXED BILLBOARD GUN ESP)
local espEnabled = false
local espFrames = {}
local espCard = createCard("Player ESP", "Shows roles, boxes, and health", visualsContent, 70)
createToggle(espCard, function(state) 
	espEnabled = state 
	if not state then
		for _, obj in pairs(espFrames) do 
			obj.Box.Visible = false 
			obj.Tracer.Visible = false 
		end
	end
end)

local gunEspEnabled = false
local gunEspCard = createCard("Gun ESP", "Shows a HUGE sign over dropped guns", visualsContent, 70)
createToggle(gunEspCard, function(state) gunEspEnabled = state end)

-- NEUES GUN ESP: BillboardGui statt Highlight
task.spawn(function()
	while task.wait(0.5) do
		if gunEspEnabled then
			for _, obj in ipairs(Workspace:GetChildren()) do
				if obj.Name == "GunDrop" or obj.Name == "RevolverDrop" or (obj:IsA("Tool") and (obj.Name == "Gun" or obj.Name == "Revolver")) then
					if not obj:FindFirstChild("GunBillboard") then
						local bb = Instance.new("BillboardGui")
						bb.Name = "GunBillboard"
						bb.Size = UDim2.new(0, 150, 0, 40)
						bb.StudsOffset = Vector3.new(0, 2, 0) -- Etwas über der Waffe
						bb.AlwaysOnTop = true -- SICHTBAR DURCH ALLE WÄNDE
						bb.Adornee = obj
						
						local txt = Instance.new("TextLabel", bb)
						txt.Size = UDim2.new(1, 0, 1, 0)
						txt.BackgroundTransparency = 1
						txt.Text = "🔫 GUN HIER!"
						txt.TextColor3 = Color3.fromRGB(255, 255, 0)
						txt.Font = Enum.Font.GothamBlack
						txt.TextScaled = true
						txt.TextStrokeTransparency = 0 -- Macht den Text durch Umrandung besser lesbar
						
						bb.Parent = obj
					end
				end
			end
		else
			for _, obj in ipairs(Workspace:GetChildren()) do
				local bb = obj:FindFirstChild("GunBillboard")
				if bb then bb:Destroy() end
			end
		end
	end
end)

local function createESP(player)
	if espFrames[player] then return end
	local box = Instance.new("Frame", ScreenGui)
	box.BackgroundTransparency = 1
	box.Visible = false
	local stroke = Instance.new("UIStroke", box)
	stroke.Color = Color3.fromRGB(0, 255, 0)
	stroke.Thickness = 1.5

	local nameTag = Instance.new("TextLabel", box)
	nameTag.BackgroundTransparency = 1
	nameTag.TextColor3 = Color3.new(1, 1, 1)
	nameTag.Font = Enum.Font.GothamBold
	nameTag.TextSize = 13
	nameTag.TextStrokeTransparency = 0
	nameTag.TextYAlignment = Enum.TextYAlignment.Bottom 

	local healthBg = Instance.new("Frame", box)
	healthBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	healthBg.BorderSizePixel = 0
	local healthBar = Instance.new("Frame", healthBg)
	healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	healthBar.BorderSizePixel = 0

	local tracer = Instance.new("Frame", ScreenGui)
	tracer.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	tracer.BorderSizePixel = 0
	tracer.AnchorPoint = Vector2.new(0.5, 0.5)
	tracer.Visible = false

	espFrames[player] = {Box = box, Stroke = stroke, NameTag = nameTag, HealthBg = healthBg, HealthBar = healthBar, Tracer = tracer}
end

Players.PlayerAdded:Connect(createESP)
for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then createESP(p) end
end
Players.PlayerRemoving:Connect(function(player)
	if espFrames[player] then
		espFrames[player].Box:Destroy()
		espFrames[player].Tracer:Destroy()
		espFrames[player] = nil
	end
end)

-- ==========================================
-- 7. MAIN RENDER LOOP 
-- ==========================================
RunService.RenderStepped:Connect(function()
	if walkSpeedEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
		LocalPlayer.Character.Humanoid.WalkSpeed = currentWalkSpeed
	end

	if flyEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and bodyVel and bodyGyro then
		bodyGyro.CFrame = Camera.CFrame
		local moveDir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + Camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - Camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - Camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + Camera.CFrame.RightVector end

		if moveDir.Magnitude > 0 then bodyVel.Velocity = moveDir.Unit * flySpeed else bodyVel.Velocity = Vector3.zero end
	end

	if aimbotEnabled then
		local target = getClosestPlayer()
		if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.HumanoidRootPart.Position)
		end
	end

	if espEnabled then
		for player, esp in pairs(espFrames) do
			local char = player.Character
			if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Head") and char.Humanoid.Health > 0 then
				local hrp = char.HumanoidRootPart
				local head = char.Head
				local rootPos, rootVis = Camera:WorldToViewportPoint(hrp.Position)
				local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
				local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

				if rootVis then
					esp.Box.Visible = true
					esp.Tracer.Visible = true
					local height = math.abs(headPos.Y - legPos.Y)
					local width = height / 2

					esp.Box.Size = UDim2.new(0, width, 0, height)
					esp.Box.Position = UDim2.new(0, rootPos.X - width/2, 0, headPos.Y)

					local roleName, roleColor = getMM2Role(player)
					esp.Stroke.Color = roleColor
					esp.Tracer.BackgroundColor3 = roleColor
					
					if roleName == "Innocent" then
						esp.NameTag.Text = player.Name
					else
						esp.NameTag.Text = player.Name .. "\n[" .. roleName .. "]"
					end
					
					esp.NameTag.TextColor3 = roleColor
					esp.NameTag.Size = UDim2.new(1, 0, 0, 30)
					esp.NameTag.Position = UDim2.new(0, 0, 0, -35)

					local healthPct = char.Humanoid.Health / char.Humanoid.MaxHealth
					esp.HealthBg.Size = UDim2.new(0, 3, 1, 0)
					esp.HealthBg.Position = UDim2.new(0, -6, 0, 0)
					esp.HealthBar.Size = UDim2.new(1, 0, healthPct, 0)
					esp.HealthBar.Position = UDim2.new(0, 0, 1 - healthPct, 0)

					local startVec = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
					local endVec = Vector2.new(rootPos.X, rootPos.Y)
					local distance = (startVec - endVec).Magnitude

					esp.Tracer.Size = UDim2.new(0, 1, 0, distance)
					local center = (startVec + endVec) / 2
					esp.Tracer.Position = UDim2.new(0, center.X, 0, center.Y)
					local angle = math.atan2(endVec.Y - startVec.Y, endVec.X - startVec.X)
					esp.Tracer.Rotation = math.deg(angle) + 90
				else
					esp.Box.Visible = false
					esp.Tracer.Visible = false
				end
			else
				esp.Box.Visible = false
				esp.Tracer.Visible = false
			end
		end
	end
end)

RunService.Stepped:Connect(function()
	if (noclipEnabled or autofarmEnabled) and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
		end
	end
end)

-- ==========================================
-- 8. UI TOGGLE BANNER
-- ==========================================
local ToggleInfo = Instance.new("Frame", ScreenGui)
ToggleInfo.Size = UDim2.new(0, 180, 0, 45)
ToggleInfo.Position = UDim2.new(1, -195, 1, -55)
ToggleInfo.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
ToggleInfo.BorderSizePixel = 0
Instance.new("UICorner", ToggleInfo).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", ToggleInfo).Color = Color3.fromRGB(45, 45, 55)

local InfoIcon = Instance.new("TextLabel", ToggleInfo)
InfoIcon.Size = UDim2.new(0, 30, 1, 0)
InfoIcon.Position = UDim2.new(0, 5, 0, 0)
InfoIcon.BackgroundTransparency = 1
InfoIcon.Text = "ℹ️"
InfoIcon.TextSize = 16

local InfoTitle = Instance.new("TextLabel", ToggleInfo)
InfoTitle.Size = UDim2.new(1, -40, 0, 20)
InfoTitle.Position = UDim2.new(0, 35, 0, 5)
InfoTitle.BackgroundTransparency = 1
InfoTitle.Text = "UI Toggle"
InfoTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
InfoTitle.TextSize = 13
InfoTitle.Font = Enum.Font.GothamBold
InfoTitle.TextXAlignment = Enum.TextXAlignment.Left

local InfoSub = Instance.new("TextLabel", ToggleInfo)
InfoSub.Size = UDim2.new(1, -40, 0, 16)
InfoSub.Position = UDim2.new(0, 35, 0, 22)
InfoSub.BackgroundTransparency = 1
InfoSub.Text = "Key: Right Ctrl"
InfoSub.TextColor3 = Color3.fromRGB(150, 150, 160)
InfoSub.TextSize = 11
InfoSub.Font = Enum.Font.Gotham
InfoSub.TextXAlignment = Enum.TextXAlignment.Left

UserInputService.InputBegan:Connect(function(input, gpe)
	if not gpe and input.KeyCode == Enum.KeyCode.RightControl then
		MainFrame.Visible = not MainFrame.Visible
	end
end)

print("⚡ JaCraltski Hub (Smart & Flounder Update) GELADEN!")
