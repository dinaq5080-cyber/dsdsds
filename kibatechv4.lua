local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local TargetParent = game:GetService("CoreGui")
if not TargetParent then
    TargetParent = LocalPlayer:WaitForChild("PlayerGui")
end

local SETTINGS = {
    CurrentMode = "Legit", 
    LegitRange = 45,
    LegitHoldDistance = 4.5,
    RageRange = 65,            
    RageHoldDistance = 6.5,    
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KibaMultiMenu"
ScreenGui.ResetOnSpawn = false

if syn and syn.protect_gui then 
    syn.protect_gui(ScreenGui) 
elseif gethui then
    ScreenGui.Parent = gethui()
end
if not ScreenGui.Parent then ScreenGui.Parent = TargetParent end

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
Title.Text = "KIBA TECH V3"
Title.TextSize = 16
Title.Font = Enum.Font.SourceSansBold
Title.Parent = MainFrame

task.spawn(function()
    local counter = 0
    while true do
        RunService.RenderStepped:Wait()
        counter = counter + 0.005
        Title.TextColor3 = Color3.fromHSV(counter % 1, 1, 1)
    end
end)

local LegitBtn = Instance.new("TextButton")
LegitBtn.Size = UDim2.new(0, 180, 0, 30)
LegitBtn.Position = UDim2.new(0, 25, 0, 50)
LegitBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 150)
LegitBtn.Text = "LEGIT"
LegitBtn.TextColor3 = Color3.fromRGB(10, 10, 15)
LegitBtn.Font = Enum.Font.SourceSansBold
LegitBtn.TextSize = 14
LegitBtn.Parent = MainFrame

local RageBtn = Instance.new("TextButton")
RageBtn.Size = UDim2.new(0, 180, 0, 30)
RageBtn.Position = UDim2.new(0, 25, 0, 90)
RageBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
RageBtn.Text = "RAGE"
RageBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
RageBtn.Font = Enum.Font.SourceSansBold
RageBtn.TextSize = 14
RageBtn.Parent = MainFrame

local HintLabel = Instance.new("TextLabel")
HintLabel.Size = UDim2.new(1, 0, 0, 20)
HintLabel.Position = UDim2.new(0, 0, 0, 140)
HintLabel.BackgroundTransparency = 1
HintLabel.Text = "[Insert] — скрыть меню"
HintLabel.TextColor3 = Color3.fromRGB(100, 100, 105)
HintLabel.TextSize = 11
HintLabel.Font = Enum.Font.SourceSansItalic
HintLabel.Parent = MainFrame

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

LegitBtn.MouseButton1Click:Connect(function()
    SETTINGS.CurrentMode = "Legit"
    updateUI()
end)

RageBtn.MouseButton1Click:Connect(function()
    SETTINGS.CurrentMode = "Rage"
    updateUI()
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

local function isShiftLockDisabled()
    local behavior = UserInputService.MouseBehavior
    return behavior ~= Enum.MouseBehavior.LockCenter
end

local function getTarget(currentRange)
    local closest, dist = nil, currentRange
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
            if p.Character.Humanoid.Health > 0 then
                local d = (myRoot.Position - p.Character.HumanoidRootPart.Position).Magnitude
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
    if not myRoot or myChar.Humanoid.Health <= 0 then return end
    
    local currentRange = (SETTINGS.CurrentMode == "Rage") and SETTINGS.RageRange or SETTINGS.LegitRange
    local targetChar = getTarget(currentRange)
    
    local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return end
    
    local targetLegs = targetChar:FindFirstChild("HumanoidRootPart") or targetChar:FindFirstChild("LowerTorso")
    if not targetLegs then return end
    
    local distance = (myRoot.Position - targetRoot.Position).Magnitude
    local lookAtPos = Vector3.new(targetLegs.Position.X, myRoot.Position.Y, targetLegs.Position.Z)
    local targetCFrame = CFrame.lookAt(myRoot.Position, lookAtPos)
    
    local success, enemyVel = pcall(function() return targetRoot.AssemblyLinearVelocity end)
    if not success or not enemyVel then enemyVel = targetRoot.Velocity end
    
    local speedXZ = Vector3.new(enemyVel.X, 0, enemyVel.Z).Magnitude
    
    if SETTINGS.CurrentMode == "Rage" then
        local alpha = math.clamp(0.88 * (deltaTime * 60), 0.01, 1)
        myRoot.CFrame = myRoot.CFrame:Lerp(targetCFrame, alpha)
    else
        local baseSmoothness = (speedXZ > 13) and 0.85 or 0.2
        local alpha = math.clamp(baseSmoothness * (deltaTime * 60), 0.01, 1)
        myRoot.CFrame = myRoot.CFrame:Lerp(targetCFrame, alpha)
    end
    
    if speedXZ > 13 then
        local directionToMe = (myRoot.Position - targetRoot.Position).Unit
        local holdDist = (SETTINGS.CurrentMode == "Rage") and SETTINGS.RageHoldDistance or SETTINGS.LegitHoldDistance
        
        if distance > holdDist then
            local returnSpeed = (SETTINGS.CurrentMode == "Rage") and 85 or 58
            
            pcall(function()
                targetRoot.AssemblyLinearVelocity = Vector3.new(directionToMe.X * returnSpeed, -5, directionToMe.Z * returnSpeed)
            end)
        else
            pcall(function()
                targetRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end)
            targetRoot.CFrame = CFrame.new(Vector3.new(targetRoot.Position.X, myRoot.Position.Y, targetRoot.Position.Z), myRoot.Position)
        end
    end
end)
