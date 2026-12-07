-- JV MENU | Delta Executor Script for MooMoo 2
-- Developed by DeepHat

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Camera = workspace.CurrentCamera
local VirtualUser = LocalPlayer:WaitForChild("VirtualUser")

local JVMenu = {
    Theme = {
        Primary = Color3.fromRGB(45, 45, 45),
        Accent = Color3.fromRGB(0, 200, 255),
        Text = Color3.fromRGB(255, 255, 255),
        Background = Color3.fromRGB(20, 20, 20),
        Hover = Color3.fromRGB(60, 60, 60)
    },
    Config = {
        AutoKill = true,
        AutoCrit = true,
        AutoAim = true,
        AutoPotion = true,
        PotionThreshold = 0.5,
        FarmBoss = true,
        TargetBoss = nil,
        Speed = 16,
        JumpPower = 50,
        NoClip = false,
        ESP = true,
        ESPColor = Color3.fromRGB(0, 255, 128),
        KillAura = false,
        KillAuraRange = 15,
        TargetName = "Auto Target",
        LastAction = "N/A"
    },
    State = {
        IsRunning = false,
        LastAttack = tick(),
        AttackSpeed = 0.25,
        Target = nil
    }
}

-- UI FRAMEWORK (Delta Optimized)
local function CreateInstance(className, properties, children)
    local instance = Instance.new(className)
    if properties then
        for i, v in pairs(properties) do
            instance[i] = v
        end
    end
    if children then
        for i, v in pairs(children) do
            v.Parent = instance
        end
    end
    return instance
end

local function CreateUI(parent, className, props)
    local obj = CreateInstance(className, props)
    obj.Parent = parent
    return obj
end

local function CreateTextButton(parent, text, props)
    local btn = CreateUI(parent, "TextButton", {
        BackgroundTransparency = 0,
        BackgroundColor3 = JVMenu.Theme.Primary,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = JVMenu.Theme.Text,
        TextScaled = true,
        Size = UDim2.new(0, 120, 0, 30),
        AutoButtonColor = true
    })
    if props then
        for i, v in pairs(props) do
            btn[i] = v
        end
    end
    return btn
end

local function CreateTextLabel(parent, text, props)
    local label = CreateUI(parent, "TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.Gotham,
        TextColor3 = JVMenu.Theme.Text,
        TextScaled = true,
        Size = UDim2.new(0, 120, 0, 20),
        BorderSizePixel = 0
    })
    if props then
        for i, v in pairs(props) do
            label[i] = v
        end
    end
    return label
end

local function CreateFrame(parent, props)
    local frame = CreateUI(parent, "Frame", {
        BackgroundTransparency = 0,
        BackgroundColor3 = JVMenu.Theme.Background,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 300, 0, 400),
        Position = UDim2.new(0.5, -150, 0.5, -200)
    })
    if props then
        for i, v in pairs(props) do
            frame[i] = v
        end
    end
    return frame
end

local function CreateSlider(parent, label, min, max, default, callback)
    local container = CreateUI(parent, "Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 50),
        BorderSizePixel = 0
    })
    
    CreateTextLabel(container, label, {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(0.5, 0, 0, 20),
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    local currentVal = CreateTextLabel(container, tostring(default), {
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.new(0.5, 0, 0, 20),
        TextXAlignment = Enum.TextXAlignment.Right
    })
    
    local sliderBg = CreateUI(container, "Frame", {
        BackgroundColor3 = JVMenu.Theme.Primary,
        Size = UDim2.new(1, 0, 0, 8),
        Position = UDim2.new(0, 0, 0, 25),
        BorderSizePixel = 0
    })
    
    local sliderFill = CreateUI(sliderBg, "Frame", {
        BackgroundColor3 = JVMenu.Theme.Accent,
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BorderSizePixel = 0
    })
    
    local sliderHandle = CreateUI(sliderBg, "Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = UDim2.new(0, 10, 0, 16),
        Position = UDim2.new((default - min) / (max - min) - 0.05, 0, -0.5, 0),
        BorderSizePixel = 0
    })
    
    local dragging = false
    local dragStart = Vector2.zero
    local startPos = Vector2.zero
    
    sliderHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = sliderHandle.Position
        end
    end)
    
    sliderHandle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    sliderHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                local delta = input.Position - dragStart
                local newPct = math.clamp((startPos.X.Offset + delta.X) / (sliderBg.AbsoluteSize.X - 10), 0, 1)
                local newVal = min + (max - min) * newPct
                sliderFill.Size = UDim2.new(newPct, 0, 1, 0)
                sliderHandle.Position = UDim2.new(newPct - 0.05, 0, -0.5, 0)
                currentVal.Text = tostring(math.floor(newVal))
                if callback then
                    callback(newVal)
                end
            end
        end
    end)
    
    return container
end

local function CreateToggleButton(parent, label, default, callback)
    local container = CreateUI(parent, "Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
        BorderSizePixel = 0
    })
    
    CreateTextLabel(container, label, {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(0.7, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    local toggle = CreateUI(container, "Frame", {
        BackgroundColor3 = JVMenu.Theme.Primary,
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(0.75, 0, 0, 5),
        BorderSizePixel = 0
    })
    
    local knob = CreateUI(toggle, "Frame", {
        BackgroundColor3 = JVMenu.Theme.Accent,
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(default and 0.8 or 0.1, 0, 0, 2),
        BorderSizePixel = 0
    })
    
    toggle.MouseButton1Click:Connect(function()
        default = not default
        knob.Position = UDim2.new(default and 0.8 or 0.1, 0, 0, 2)
        toggle.BackgroundColor3 = default and JVMenu.Theme.Accent or JVMenu.Theme.Primary
        if callback then
            callback(default)
        end
    end)
    
    return container
end

-- UI INITIALIZATION
local ScreenGui = CreateInstance("ScreenGui", {
    Name = "JV_MENU",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = CreateFrame(ScreenGui, {
    Name = "MainFrame",
    Active = true,
    Draggable = true,
    Visible = true
})

local TitleBar = CreateUI(MainFrame, "Frame", {
    Name = "TitleBar",
    BackgroundColor3 = JVMenu.Theme.Primary,
    Size = UDim2.new(1, 0, 0, 35),
    Position = UDim2.new(0, 0, 0, 0),
    BorderSizePixel = 0
})

CreateTextLabel(TitleBar, "JV MENU | MOOMOO 2", {
    Size = UDim2.new(1, 0, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.new(0.05, 0, 0, 0),
    Font = Enum.Font.GothamBold
})

local CloseBtn = CreateTextButton(TitleBar, "X", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -35, 0, 0),
    TextColor3 = Color3.fromRGB(255, 0, 0)
})
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    JVMenu.State.IsRunning = false
end)

local ScrollFrame = CreateUI(MainFrame, "ScrollingFrame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, -35),
    Position = UDim2.new(0, 0, 0, 35),
    CanvasSize = UDim2.new(0, 0, 0, 600),
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = JVMenu.Theme.Accent
})

local UIList = CreateUI(ScrollFrame, "UIListLayout", {
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder
})

local function AddSection(title)
    local section = CreateUI(ScrollFrame, "Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, 30),
        LayoutOrder = 999
    })
    CreateTextLabel(section, title, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = JVMenu.Theme.Primary,
        BackgroundTransparency = 0,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    return section
end

local function AddToggle(title, default, callback)
    local toggle = CreateUI(ScrollFrame, "Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, 30),
        LayoutOrder = 999
    })
    CreateToggleButton(toggle, title, default, callback)
    return toggle
end

local function AddSlider(title, min, max, default, callback)
    local slider = CreateUI(ScrollFrame, "Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, 50),
        LayoutOrder = 999
    })
    CreateSlider(slider, title, min, max, default, callback)
    return slider
end

-- BUILD UI
AddSection("COMBATE")
AddToggle("Auto Kill", JVMenu.Config.AutoKill, function(v) JVMenu.Config.AutoKill = v end)
AddToggle("Auto Crit", JVMenu.Config.AutoCrit, function(v) JVMenu.Config.AutoCrit = v end)
AddToggle("Auto Aim", JVMenu.Config.AutoAim, function(v) JVMenu.Config.AutoAim = v end)
AddToggle("Kill Aura", JVMenu.Config.KillAura, function(v) JVMenu.Config.KillAura = v end)
AddSlider("Aura Range", 5, 50, JVMenu.Config.KillAuraRange, function(v) JVMenu.Config.KillAuraRange = v end)

AddSection("MOVIMENTO")
AddSlider("Walk Speed", 0, 100, JVMenu.Config.Speed, function(v) 
    JVMenu.Config.Speed = v
    if Character then
        Character:FindFirstChild("Humanoid").WalkSpeed = v
    end
end)
AddSlider("Jump Power", 0, 200, JVMenu.Config.JumpPower, function(v) 
    JVMenu.Config.JumpPower = v
    if Character then
        Character:FindFirstChild("Humanoid").JumpPower = v
    end
end)
AddToggle("No Clip", JVMenu.Config.NoClip, function(v) 
    JVMenu.Config.NoClip = v
    if Character then
        Character:FindFirstChild("Humanoid").PlatformStand = v
    end
end)

AddSection("UTILITÁRIOS")
AddToggle("ESP", JVMenu.Config.ESP, function(v) 
    JVMenu.Config.ESP = v
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("BillboardGui") and obj.Name == "JV_ESP" then
            obj:Destroy()
        end
    end
end)
AddToggle("Auto Potion", JVMenu.Config.AutoPotion, function(v) JVMenu.Config.AutoPotion = v end)
AddSlider("Potion Threshold", 0, 100, JVMenu.Config.PotionThreshold * 100, function(v) 
    JVMenu.Config.PotionThreshold = v / 100
end)

-- CORE LOGIC

local function GetTarget()
    if JVMenu.Config.TargetName ~= "Auto Target" then
        return workspace:FindFirstChild(JVMenu.Config.TargetName)
    end
    
    local nearest = nil
    local nearestDist = math.huge
    local playerPos = Character and Character.PrimaryPart.Position or Camera.CFrame.Position
    
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj ~= Character then
            local targetPos = obj.PrimaryPart and obj.PrimaryPart.Position or obj:GetPivot().Position
            local dist = (playerPos - targetPos).Magnitude
            
            if dist < nearestDist and dist < JVMenu.Config.KillAuraRange then
                nearest = obj
                nearestDist = dist
            end
        end
    end
    return nearest
end

local function Attack(target)
    if not target then return end
    
    local root = Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local rootCFrame = CFrame.new(root.Position, target.PrimaryPart.Position)
    root.CFrame = rootCFrame
    
    -- Simulate Mouse Click for Roblox Animation
    local mouse = LocalPlayer:GetMouse()
    mouse.Hit = workspace.CurrentCamera:WorldToViewportPoint(target.PrimaryPart.Position)
    
    -- Trigger Animation via Tool if possible, else manual
    local equippedTool = LocalPlayer:FindFirstChildOfClass("Backpack"):FindFirstChildOfClass("Tool")
    if equippedTool then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid").MoveTo = target.PrimaryPart.Position
    end
    
    JVMenu.State.LastAttack = tick()
    JVMenu.State.Target = target
    JVMenu.Config.LastAction = "Attack: " .. target.Name
end

local function ApplyESP(target)
    if
