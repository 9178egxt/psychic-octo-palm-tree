local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = game:GetService("Players").LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- 全局开关
local flyEnabled = false
local espEnabled = false
local flySpeed = 45
local character, humanoid, rootPart

-- 刷新角色
local function RefreshCharacter()
    character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
end
RefreshCharacter()
LocalPlayer.CharacterAdded:Connect(RefreshCharacter)

-- ==================== 可拖动UI界面 ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MobileFlyESP_UI"
ScreenGui.Parent = PlayerGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 160, 0, 140)
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(80,140,255)
MainFrame.Active = true
MainFrame.Draggable = true -- 开启整体拖动
MainFrame.Parent = ScreenGui

-- 标题栏
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1,0,0,30)
TitleBar.BackgroundColor3 = Color3.fromRGB(60,110,220)
TitleBar.Parent = MainFrame

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1,0,1,0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "功能控制面板"
TitleText.Font = Enum.Font.GothamBold
TitleText.TextColor3 = Color3.new(1,1,1)
TitleText.Parent = TitleBar

-- 飞行开关按钮
local FlyBtn = Instance.new("TextButton")
FlyBtn.Size = UDim2.new(0.8,0,0,35)
FlyBtn.Position = UDim2.new(0.1,0,0,40)
FlyBtn.BackgroundColor3 = Color3.fromRGB(40,160,60)
FlyBtn.Text = "飞行：关闭"
FlyBtn.TextColor3 = Color3.new(1,1,1)
FlyBtn.Parent = MainFrame

-- 透视开关按钮
local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(0.8,0,0,35)
ESPBtn.Position = UDim2.new(0.1,0,0,85)
ESPBtn.BackgroundColor3 = Color3.fromRGB(180,140,30)
ESPBtn.Text = "透视：关闭"
ESPBtn.TextColor3 = Color3.new(1,1,1)
ESPBtn.Parent = MainFrame

-- ==================== 飞行逻辑 ====================
FlyBtn.MouseButton1Click:Connect(function()
    flyEnabled = not flyEnabled
    FlyBtn.Text = flyEnabled and "飞行：开启" or "飞行：关闭"
    if humanoid then
        humanoid.GravityScale = flyEnabled and 0 or 1
    end
end)

RunService.RenderStepped:Connect(function()
    if not flyEnabled or not rootPart then return end
    local cam = workspace.CurrentCamera
    local moveDir = Vector3.new()
    local moveVector = rootPart.Velocity
    moveVector.Y = 0
    rootPart.Velocity = moveVector
end)

-- ==================== 透视高亮逻辑 ====================
ESPBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    ESPBtn.Text = espEnabled and "透视：开启" or "透视：关闭"
    -- 关闭时清除所有高亮
    if not espEnabled then
        for _,plr in ipairs(Players:GetPlayers()) do
            if plr.Character then
                local highlight = plr.Character:FindFirstChildOfClass("Highlight")
                if highlight then highlight:Destroy() end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if not espEnabled then return end
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local root = plr.Character.HumanoidRootPart
            local hl = root:FindFirstChild("PlayerHighlight") or Instance.new("Highlight")
            hl.Name = "PlayerHighlight"
            hl.FillColor = Color3.new(0,1,0)
            hl.OutlineColor = Color3.new(1,1,0)
            hl.FillTransparency = 0.6
            hl.OutlineTransparency = 0
            hl.Parent = root
        end
    end
end)
