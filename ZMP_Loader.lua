-- ==========================================
-- ZaloreHUB - MultiPurpose Key System
-- ==========================================

local HttpService = game:GetService("HttpService")
local Clipboard = setclipboard or writeclipboard
local BinID = "6a54e769da38895dfe56e88d"
local MasterKey = "$2a$10$XfwH69w.6W2mqAGDkhEHue3Pi8Jg4/P77wWtFSPOLw8eUYtvY2pUm" 
local BinURL = "https://api.jsonbin.io/v3/b/" .. BinID

-- Проверка, поддерживает ли экзютор request()
local function http_request(options)
    if request then
        return request(options)
    else
        -- Fallback для старых экзюторов
        if options.Method == "GET" then
            return {Body = game:HttpGet(options.Url), StatusCode = 200}
        end
        error("Your executor does not support HTTP requests.")
    end
end

-- Функция проверки даты (DD-MM-YY)
local function isExpired(dateStr)
    local day, month, year = dateStr:match("(%d+)-(%d+)-(%d+)")
    if not day then return true end
    year = tonumber(year) + 2000
    local expireTime = os.time({year=year, month=tonumber(month), day=tonumber(day), hour=23, min=59, sec=59})
    return os.time() > expireTime
end

-- Создание UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZaloreHUB_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 200)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Title.Text = "ZaloreHUB - MultiPurpose"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(0.8, 0, 0, 35)
KeyInput.Position = UDim2.new(0.1, 0, 0.3, 0)
KeyInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.PlaceholderText = "Enter your key..."
KeyInput.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
KeyInput.Font = Enum.Font.Gotham
KeyInput.TextSize = 16
KeyInput.ClearTextOnFocus = false
KeyInput.Parent = MainFrame
local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 6)
InputCorner.Parent = KeyInput

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 25)
StatusLabel.Position = UDim2.new(0, 0, 0.75, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 14
StatusLabel.Parent = MainFrame

local function createButton(text, pos, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.4, 0, 0, 35)
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.Parent = MainFrame
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Кнопка Get Key
createButton("Get Key", UDim2.new(0.05, 0, 0.55, 0), Color3.fromRGB(88, 101, 242), function()
    if Clipboard then
        Clipboard("https://discord.gg/Uqv7G7jsNW")
        StatusLabel.Text = "Link copied to clipboard!"
        StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        task.wait(2)
        StatusLabel.Text = ""
    end
end)

-- Кнопка Check Key
createButton("Check Key", UDim2.new(0.55, 0, 0.55, 0), Color3.fromRGB(46, 204, 113), function()
    local key = KeyInput.Text:gsub("^%s*(.-)%s*$", "%1") -- trim
    if key == "" then
        StatusLabel.Text = "Please enter a key!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    StatusLabel.Text = "Checking..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 100)

    local success, response = pcall(function()
        return http_request({
            Url = BinURL .. "/latest",
            Method = "GET",
            Headers = { ["X-Master-Key"] = MasterKey }
        })
    end)

    if not success or response.StatusCode ~= 200 then
        StatusLabel.Text = "Connection error!"
        return
    end

    local data = HttpService:JSONDecode(response.Body).record or {}
    local keyData = data[key]

    if not keyData then
        StatusLabel.Text = "Invalid key!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    if isExpired(keyData.expireDate) then
        StatusLabel.Text = "Key has expired!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    if keyData.activations >= keyData.maxActivations then
        StatusLabel.Text = "Max activations reached!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end

    -- Успешная проверка: увеличиваем счетчик
    keyData.activations = keyData.activations + 1
    
    local updateSuccess, updateResp = pcall(function()
        return http_request({
            Url = BinURL,
            Method = "PUT",
            Headers = { 
                ["X-Master-Key"] = MasterKey,
                ["Content-Type"] = "application/json"
            },
            Body = HttpService:JSONEncode(data)
        })
    end)

    if updateSuccess and updateResp.StatusCode == 200 then
        StatusLabel.Text = "Access granted!"
        StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        task.wait(1)
        
        -- Убираем UI и запускаем основной код
        ScreenGui:Destroy()
        
        -- ==========================================
        local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera

-- GUI Setup
local gui = Instance.new("ScreenGui")
gui.Name = "FlyUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 150)
frame.Position = UDim2.new(0, 20, 0, 20)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BackgroundTransparency = 0.3
frame.Parent = gui

local uicorner = Instance.new("UICorner")
uicorner.CornerRadius = UDim.new(0, 8)
uicorner.Parent = frame

-- Drag Bar
local dragBar = Instance.new("Frame")
dragBar.Size = UDim2.new(0, 145, 0, 20)
dragBar.Position = UDim2.new(0, 15, 0, 5)
dragBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
dragBar.Parent = frame
local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim.new(0, 5)
dragCorner.Parent = dragBar

local dragLabel = Instance.new("TextLabel")
dragLabel.Size = UDim2.new(1, 0, 1, 0)
dragLabel.BackgroundTransparency = 1
dragLabel.Text = "Drag"
dragLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
dragLabel.TextSize = 12
dragLabel.Font = Enum.Font.SourceSans
dragLabel.Parent = dragBar

-- Minimize Button
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0, 25, 0, 25)
minimizeButton.Position = UDim2.new(1, -30, 0, 5)
minimizeButton.Text = "-"
minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
minimizeButton.TextSize = 14
minimizeButton.Parent = frame
local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 5)
minimizeCorner.Parent = minimizeButton

-- Fly Toggle Button
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0, 170, 0, 40)
flyButton.Position = UDim2.new(0, 15, 0, 35)
flyButton.Text = "Fly: OFF"
flyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
flyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
flyButton.TextSize = 16
flyButton.Parent = frame
local flyCorner = Instance.new("UICorner")
flyCorner.CornerRadius = UDim.new(0, 5)
flyCorner.Parent = flyButton

-- No-Clip Toggle Button
local noClipButton = Instance.new("TextButton")
noClipButton.Size = UDim2.new(0, 170, 0, 40)
noClipButton.Position = UDim2.new(0, 15, 0, 80)
noClipButton.Text = "No-Clip: OFF"
noClipButton.TextColor3 = Color3.fromRGB(255, 255, 255)
noClipButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
noClipButton.TextSize = 16
noClipButton.Parent = frame
local noClipCorner = Instance.new("UICorner")
noClipCorner.CornerRadius = UDim.new(0, 5)
noClipCorner.Parent = noClipButton

-- Fly Speed Slider
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 170, 0, 20)
speedLabel.Position = UDim2.new(0, 15, 0, 120)
speedLabel.Text = "Speed: 50"
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.TextSize = 14
speedLabel.Parent = frame

local sliderFrame = Instance.new("Frame")
sliderFrame.Size = UDim2.new(0, 170, 0, 10)
sliderFrame.Position = UDim2.new(0, 15, 0, 140)
sliderFrame.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
sliderFrame.Parent = frame
local sliderCorner = Instance.new("UICorner")
sliderCorner.CornerRadius = UDim.new(0, 5)
sliderCorner.Parent = sliderFrame

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
sliderFill.Parent = sliderFrame
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 5)
fillCorner.Parent = sliderFill

-- Dragging Logic (Restricted to Drag Bar)
local dragging = false
local dragStart = nil
local startPos = nil

dragBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		frame.Position = newPos
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- Minimize/Maximize Logic
local isMinimized = false
local originalSize = frame.Size
minimizeButton.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	minimizeButton.Text = isMinimized and "+" or "-"
	local targetSize = isMinimized and UDim2.new(0, 200, 0, 30) or originalSize
	TweenService:Create(frame, TweenInfo.new(0.3), {Size = targetSize}):Play()
	dragBar.Visible = not isMinimized
	flyButton.Visible = not isMinimized
	noClipButton.Visible = not isMinimized
	speedLabel.Visible = not isMinimized
	sliderFrame.Visible = not isMinimized
end)

-- Variables
local isFlying = false
local isNoClip = false
local flySpeed = 50
local bodyVelocity = nil
local bodyGyro = nil
local moveDirection = Vector3.new(0, 0, 0)

-- Fly Function
local function startFlying()
	if not isFlying then
		isFlying = true
		flyButton.Text = "Fly: ON"
		flyButton.BackgroundColor3 = Color3.fromRGB(60, 100, 60)
		humanoid.PlatformStand = true
		humanoid.WalkSpeed = 0 -- Prevent walking movement interference
		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bodyVelocity.Velocity = Vector3.new(0, 0, 0)
		bodyVelocity.Parent = rootPart

		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000) -- Reduced torque for stability
		bodyGyro.CFrame = camera.CFrame
		bodyGyro.Parent = rootPart
	end
end

local function stopFlying()
	if isFlying then
		isFlying = false
		flyButton.Text = "Fly: OFF"
		flyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		humanoid.PlatformStand = false
		humanoid.WalkSpeed = 16 -- Restore default walk speed
		if bodyVelocity then
			bodyVelocity:Destroy()
			bodyVelocity = nil
		end
		if bodyGyro then
			bodyGyro:Destroy()
			bodyGyro = nil
		end
	end
end

-- No-Clip Function
local function setNoClip(state)
	isNoClip = state
	noClipButton.Text = "No-Clip: " .. (state and "ON" or "OFF")
	noClipButton.BackgroundColor3 = state and Color3.fromRGB(60, 100, 60) or Color3.fromRGB(50, 50, 50)
	for _, part in pairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = not state
		end
	end
end

-- Fly Movement
RunService.RenderStepped:Connect(function()
	if isFlying and bodyVelocity and bodyGyro then
		bodyGyro.CFrame = camera.CFrame
		local velocity = camera.CFrame:VectorToWorldSpace(moveDirection * flySpeed)
		bodyVelocity.Velocity = velocity
	end
end)

-- Input Handling
local inputStates = {}
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if isFlying then
		if input.KeyCode == Enum.KeyCode.W then
			inputStates.W = true
		elseif input.KeyCode == Enum.KeyCode.S then
			inputStates.S = true
		elseif input.KeyCode == Enum.KeyCode.A then
			inputStates.A = true
		elseif input.KeyCode == Enum.KeyCode.D then
			inputStates.D = true
		elseif input.KeyCode == Enum.KeyCode.Space then
			inputStates.Space = true
		elseif input.KeyCode == Enum.KeyCode.LeftShift then
			inputStates.LeftShift = true
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if isFlying then
		if input.KeyCode == Enum.KeyCode.W then
			inputStates.W = false
		elseif input.KeyCode == Enum.KeyCode.S then
			inputStates.S = false
		elseif input.KeyCode == Enum.KeyCode.A then
			inputStates.A = false
		elseif input.KeyCode == Enum.KeyCode.D then
			inputStates.D = false
		elseif input.KeyCode == Enum.KeyCode.Space then
			inputStates.Space = false
		elseif input.KeyCode == Enum.KeyCode.LeftShift then
			inputStates.LeftShift = false
		end
	end
end)

RunService.Heartbeat:Connect(function()
	if isFlying then
		moveDirection = Vector3.new(
			(inputStates.A and -1 or 0) + (inputStates.D and 1 or 0),
			(inputStates.Space and 1 or 0) + (inputStates.LeftShift and -1 or 0),
			(inputStates.W and -1 or 0) + (inputStates.S and 1 or 0)
		)
	end
end)

-- Button Connections
flyButton.MouseButton1Click:Connect(function()
	if isFlying then
		stopFlying()
	else
		startFlying()
	end
end)

noClipButton.MouseButton1Click:Connect(function()
	setNoClip(not isNoClip)
end)

-- Speed Slider Logic
local sliderDragging = false
sliderFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		sliderDragging = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		sliderDragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if sliderDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local mousePos = UserInputService:GetMouseLocation()
		local sliderPos = sliderFrame.AbsolutePosition
		local sliderWidth = sliderFrame.AbsoluteSize.X
		local relativePos = math.clamp((mousePos.X - sliderPos.X) / sliderWidth, 0, 1)
		flySpeed = 20 + relativePos * 130 -- Speed range: 20 to 150
		speedLabel.Text = "Speed: " .. math.floor(flySpeed)
		sliderFill.Size = UDim2.new(relativePos, 0, 1, 0)
	end
end)

-- Cleanup on character reset
player.CharacterAdded:Connect(function(newCharacter)
	character = newCharacter
	humanoid = character:WaitForChild("Humanoid")
	rootPart = character:WaitForChild("HumanoidRootPart")
	stopFlying()
	setNoClip(false)
end)
        -- ==========================================
    else
        StatusLabel.Text = "Failed to activate!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
end)