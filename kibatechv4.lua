local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local TargetParent = game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")

local SETTINGS = {
    CurrentMode = "Rage", 
    Range = 85,            
    LegitSmooth = 0.35, 
    RageSmooth = 1.0,   
    DashSpeed = 75,
    BackOffset = 3.2,
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KibaTech_V4_Intercept"
ScreenGui.ResetOnSpawn = false
if gethui then ScreenGui.Parent = gethui() else ScreenGui.Parent = TargetParent end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 230, 0, 180)
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
MainFrame.BorderSizePixel = 1
MainFrame.BorderColor3 = Color3.fromRGB(40, 40, 45)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "KIBA TECH V4 (INTERCEPT)"
Title.TextSize = 14
Title.Font = Enum.Font.SourceSansBold
Title.Parent = MainFrame

local counter = 0
RunService.RenderStepped:Connect(function()
    counter = counter + 0.005
    Title.TextColor3 = Color3.fromHSV(counter % 1, 1, 1)
end)

local LegitBtn = Instance.new("TextButton")
LegitBtn.Size = UDim2.new(0, 180, 0, 30)
LegitBtn.Position = UDim2.new(0, 25, 0, 50)
LegitBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
LegitBtn.Text = "LEGIT"
LegitBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
LegitBtn.Font = Enum.Font.SourceSansBold
LegitBtn.TextSize = 14
LegitBtn.Parent = MainFrame

local RageBtn = Instance.new("TextButton")
RageBtn.Size = UDim2.new(0, 180, 0, 30)
RageBtn.Position = UDim2.new(0, 25, 0, 90)
RageBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
RageBtn.Text = "RAGE"
RageBtn.TextColor3 = Color3.fromRGB(10, 10, 15)
RageBtn.Font = Enum.Font.SourceSansBold
RageBtn.TextSize = 14
RageBtn.Parent = MainFrame

local function updateUI()
    if SETTINGS.CurrentMode == "Legit" then
        LegitBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 150)
        LegitBtn.TextColor3 = Color3.fromRGB(10, 10, 15)
        RageBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
        RageBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    else
        RageBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        RageBtn.TextColor3 = Color3.fromRGB(10, 10, 15)
        LegitBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
        LegitBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
end

LegitBtn.MouseButton1Click:Connect(function() SETTINGS.CurrentMode = "Legit" updateUI() end)
RageBtn.MouseButton1Click:Connect(function() SETTINGS.CurrentMode = "Rage" updateUI() end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Insert then MainFrame.Visible = not MainFrame.Visible end
end)

local function isShiftLockDisabled()
    return UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter
end

local function getPingTime()
    local ping = 0.05
    local success, err = pcall(function()
        if Stats and Stats:FindFirstChild("Network") then
            local serverStats = Stats.Network:FindFirstChild("ServerStatsItem")
            if serverStats then
                local dataPing = serverStats:FindFirstChild("Data Ping")
                if dataPing then
                    ping = dataPing:GetValue() / 1000
                end
            end
        end
    end)
    return success and ping or 0.06
end

local function isTargetInRagdoll(targetChar)
    local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
    local root = targetChar:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return false end
    return humanoid.PlatformStand or root.AssemblyLinearVelocity.Magnitude > 18
end

local function getTarget()
    local closest, dist = nil, SETTINGS.Range
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local tRoot = p.Character:FindFirstChild("HumanoidRootPart")
            if tRoot and isTargetInRagdoll(p.Character) then
                local d = (myRoot.Position - tRoot.Position).Magnitude
                if d < dist then
                    closest = p.Character
                    dist = d
                end
            end
        end
    end
    return closest
end

RunService.Heartbeat:Connect(function(deltaTime)
    if not isShiftLockDisabled() then return end
    
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or (myChar:FindFirstChild("Humanoid") and myChar.Humanoid.Health <= 0) then return end
    
    local targetChar = getTarget()
    local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
    
    if targetRoot then
        local enemyVelocity = targetRoot.AssemblyLinearVelocity
        local distance = (myRoot.Position - targetRoot.Position).Magnitude
        
        local lookAtTarget
        
        if distance < 5 then
            lookAtTarget = Vector3.new(targetRoot.Position.X, myRoot.Position.Y, targetRoot.Position.Z)
        else
            local currentPing = getPingTime()
            local timeToReach = distance / math.max(SETTINGS.DashSpeed, 1)
            local totalPredictionTime = timeToReach + currentPing
            local predictedEnemyPos = targetRoot.Position + (enemyVelocity * totalPredictionTime)
            local velocityH = Vector3.new(enemyVelocity.X, 0, enemyVelocity.Z)
            local straightBackVector = Vector3.new(0, 0, 0)
            
            if velocityH.Magnitude > 2 then
                straightBackVector = -velocityH.Unit
            else
                straightBackVector = (myRoot.Position - predictedEnemyPos).Unit
            end

            local dynamicOffset = SETTINGS.BackOffset
            if distance < 10 then
                dynamicOffset = math.clamp(SETTINGS.BackOffset * (distance / 10), 1.0, SETTINGS.BackOffset)
            end
            
            local finalInterceptPoint = predictedEnemyPos + (straightBackVector * dynamicOffset)
            lookAtTarget = Vector3.new(finalInterceptPoint.X, myRoot.Position.Y, finalInterceptPoint.Z)
        end
        
        local targetCFrame = CFrame.lookAt(myRoot.Position, lookAtTarget)
        
        if SETTINGS.CurrentMode == "Rage" then
            myRoot.CFrame = targetCFrame
        else
            local alpha = math.clamp(SETTINGS.LegitSmooth * (deltaTime * 60), 0.01, 1)
            myRoot.CFrame = myRoot.CFrame:Lerp(targetCFrame, alpha)
        end
    end
end)
