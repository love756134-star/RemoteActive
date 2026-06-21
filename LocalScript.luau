local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- === 1. GUI 생성 및 구조 짜기 ===
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RemoteTesterGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- 메인 프레임 (드래그 가능, 하단 텍스트박스 공간 확보를 위해 세로 크기 키움)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 350, 0, 450) -- 세로를 400 -> 450으로 확장
mainFrame.Position = UDim2.new(0.5, -175, 0.5, -225)
mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = mainFrame

-- 상단 타이틀 바
local titleBar = Instance.new("TextLabel")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
titleBar.Text = "  RemoteEvent Explorer"
titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.Font = Enum.Font.SourceSansBold
titleBar.TextSize = 18
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

-- 우측 상단 닫기 (X) 버튼
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(1, -35, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.Font = Enum.Font.SourceSansBold
closeButton.TextSize = 16
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeButton

closeButton.MouseButton1Click:Connect(function()
	screenGui:Destroy()
end)

-- [추가] 하단 텍스트박스 (인자 입력창)
local argumentInput = Instance.new("TextBox")
argumentInput.Name = "ArgumentInput"
argumentInput.Size = UDim2.new(1, -20, 0, 35)
argumentInput.Position = UDim2.new(0, 10, 1, -45) -- 맨 아래에서 위로 45픽셀 띄움
argumentInput.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
argumentInput.BorderSizePixel = 0
argumentInput.Text = "" -- 기본값 빈칸
argumentInput.PlaceholderText = "여기에 보낼 메시지/인자 입력..."
argumentInput.TextColor3 = Color3.fromRGB(255, 255, 255)
argumentInput.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
argumentInput.Font = Enum.Font.SourceSans
argumentInput.TextSize = 14
argumentInput.ClearTextOnFocus = false -- 클릭해도 글자 안 지워지게
argumentInput.Parent = mainFrame

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 4)
inputCorner.Parent = argumentInput

local inputPadding = Instance.new("UIPadding")
inputPadding.PaddingLeft = UDim.new(0, 8)
inputPadding.Parent = argumentInput

-- 중앙 스크롤 프레임 (텍스트박스 영역을 피해 크기 조절)
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "RemoteScroll"
scrollFrame.Size = UDim2.new(1, -20, 1, -110) -- 하단 공간 확보를 위해 Y축 크기 줄임 (-60 -> -110)
scrollFrame.Position = UDim2.new(0, 10, 0, 50)
scrollFrame.BackgroundTransparency = 1
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.ScrollBarThickness = 6
scrollFrame.Parent = mainFrame

-- 세로 정렬 레이아웃
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Parent = scrollFrame
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Padding = UDim.new(0, 5)

-- 스크롤 영역 자동 조절
uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, uiListLayout.AbsoluteContentSize.Y + 10)
end)


-- === 2. 드래그 기능 구현 ===
local dragging, dragInput, dragStart, startPos

local function update(input)
	local delta = input.Position - dragStart
	mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

mainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

mainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		update(input)
	end
end)


-- === 3. RemoteEvent 목록 가져오기 및 버튼 생성 ===
local existingRemotes = {}

local function createRemoteButton(remote)
	if existingRemotes[remote] then return end
	existingRemotes[remote] = true

	local btn = Instance.new("TextButton")
	btn.Name = remote.Name
	btn.Size = UDim2.new(1, -10, 0, 35)
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	btn.Text = string.format("[%s] %s", remote.Parent.Name, remote.Name)
	btn.TextColor3 = Color3.fromRGB(230, 230, 230)
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 14
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Parent = scrollFrame

	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingLeft = UDim.new(0, 10)
	uiPadding.Parent = btn

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 4)
	btnCorner.Parent = btn

	-- 버튼 클릭 시 리모트 이벤트 발생! (텍스트박스의 값과 함께 전송)
	btn.MouseButton1Click:Connect(function()
		local messageToSend = argumentInput.Text -- 텍스트박스에 적힌 문자열 가져오기

		-- 서버로 입력받은 메시지를 동봉하여 전송합니다.
		remote:FireServer(messageToSend) 

		-- 클릭 시각 효과
		btn.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
		task.wait(0.1)
		btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	end)
end

-- 게임 내의 모든 서비스를 돌며 RemoteEvent를 찾는 함수
local function searchAllRemotes()
	for _, service in ipairs(game:GetChildren()) do
		pcall(function()
			for _, v in ipairs(service:GetDescendants()) do
				if v:IsA("RemoteEvent") then
					createRemoteButton(v)
				end
			end

			service.DescendantAdded:Connect(function(descendant)
				if descendant:IsA("RemoteEvent") then
					createRemoteButton(descendant)
				end
			end)
		end)
	end
end

searchAllRemotes()