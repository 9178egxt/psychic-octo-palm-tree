local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local character, humanoid, rootPart
local flying = false
local flySpeed = 50

-- 刷新角色
local function refreshChar()
    character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
end
refreshChar()
LocalPlayer.CharacterAdded:Connect(refreshChar)

-- 1. 其他玩家高亮透视ESP
RunService.RenderStepped:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local rp = plr.Character.HumanoidRootPart
            local highlight = rp:FindFirstChild("PlayerESP") or Instance.new("Highlight")
            highlight.Name = "PlayerESP"
            highlight.FillTransparency = 0.7
            highlight.OutlineTransparency = 0
            highlight.FillColor = Color3.new(0, 1, 0)
            highlight.OutlineColor = Color3.new(1, 1, 0)
            highlight.Parent = rp
        end
    end
end)

-- 2. 按F切换飞行开关
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then
        flying = not flying
        if humanoid then
            humanoid.GravityScale = flying and 0 or 1
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, not flying)
        end
    end
end)

-- 飞行移动逻辑
RunService.RenderStepped:Connect(function()
    if not flying or not rootPart then return end
    local cam = workspace.CurrentCamera
    local moveDir = Vector3.new()
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
    moveDir = moveDir * flySpeed
    rootPart.Velocity = Vector3.new(moveDir.X, UserInputService:IsKeyDown(Enum.KeyCode.Space) and flySpeed or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and -flySpeed or 0, moveDir.Z)
end)
