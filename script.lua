-- [[ SLAX HUB - ELITE V2.1 | FIXED FOV CIRCLE ]] --
-- Optimized for iPhone 8 Plus | Transparent FOV

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")

local SlaxSettings = {
    Aimlock = false,
    AutoShoot = false,
    ESP = false,
    FOVRadius = 120,
    Smoothness = 0.01,
    AccentColor = Color3.fromRGB(255, 0, 0),
}

-- 1. وظيفة التحقق من الجدران
local function IsVisible(part)
    local char = LocalPlayer.Character
    if not char then return false end
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {char, part.Parent}
    local origin = Camera.CFrame.Position
    local direction = (part.Position - origin).Unit * (part.Position - origin).Magnitude
    local rayResult = workspace:Raycast(origin, direction, rayParams)
    return rayResult == nil
end

-- 2. واجهة المستخدم
local ScreenGui = Instance.new("ScreenGui", CoreGui)
local ToggleBtn = Instance.new("TextButton", ScreenGui)
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 0, 0)
ToggleBtn.Text = "S"
ToggleBtn.TextColor3 = SlaxSettings.AccentColor
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Draggable = true
ToggleBtn.Active = true
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", ToggleBtn).Color = SlaxSettings.AccentColor

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 240, 0, 340)
MainFrame.Position = UDim2.new(0.5, -120, 0.5, -170)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
MainFrame.Visible = false
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 15)
Instance.new("UIStroke", MainFrame).Color = Color3.fromRGB(80, 0, 0)

local function CreateBtn(text, pos)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Text = text
    btn.Size = UDim2.new(0.85, 0, 0, 40)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(30, 10, 10)
    btn.TextColor3 = Color3.new(0.7, 0.7, 0.7)
    btn.Font = Enum.Font.GothamMedium
    Instance.new("UICorner", btn)
    return btn
end

local AimBtn = CreateBtn("AIMBOT: OFF", UDim2.new(0.075, 0, 0.15, 0))
local ShootBtn = CreateBtn("AUTO SHOOT: OFF", UDim2.new(0.075, 0, 0.3, 0))
local ESPBtn = CreateBtn("WALL-HACK: OFF", UDim2.new(0.075, 0, 0.45, 0))

local SizeLabel = Instance.new("TextLabel", MainFrame)
SizeLabel.Text = "FOV SIZE: " .. SlaxSettings.FOVRadius
SizeLabel.Size = UDim2.new(1, 0, 0, 20)
SizeLabel.Position = UDim2.new(0, 0, 0.62, 0)
SizeLabel.TextColor3 = Color3.new(1,1,1)
SizeLabel.BackgroundTransparency = 1

local Plus = CreateBtn("+", UDim2.new(0.55, 0, 0.7, 0))
Plus.Size = UDim2.new(0.35, 0, 0, 35)
local Minus = CreateBtn("-", UDim2.new(0.1, 0, 0.7, 0))
Minus.Size = UDim2.new(0.35, 0, 0, 35)

--- التعديل هنا لحل مشكلة الدائرة المليانة ---
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5      -- سمك الإطار
FOVCircle.Color = SlaxSettings.AccentColor
FOVCircle.Transparency = 0.7   -- شفافية الإطار
FOVCircle.Filled = false       -- (هذا السطر يمنع الدائرة من الامتلاء)
FOVCircle.Visible = true

ToggleBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

AimBtn.MouseButton1Click:Connect(function()
    SlaxSettings.Aimlock = not SlaxSettings.Aimlock
    AimBtn.Text = SlaxSettings.Aimlock and "AIMBOT: ACTIVE" or "AIMBOT: OFF"
    AimBtn.TextColor3 = SlaxSettings.Aimlock and SlaxSettings.AccentColor or Color3.new(0.7, 0.7, 0.7)
end)

ShootBtn.MouseButton1Click:Connect(function()
    SlaxSettings.AutoShoot = not SlaxSettings.AutoShoot
    ShootBtn.Text = SlaxSettings.AutoShoot and "AUTO SHOOT: ON" or "AUTO SHOOT: OFF"
    ShootBtn.TextColor3 = SlaxSettings.AutoShoot and SlaxSettings.AccentColor or Color3.new(0.7, 0.7, 0.7)
end)

Plus.MouseButton1Click:Connect(function()
    SlaxSettings.FOVRadius = math.min(SlaxSettings.FOVRadius + 20, 600)
    SizeLabel.Text = "FOV SIZE: " .. SlaxSettings.FOVRadius
end)

Minus.MouseButton1Click:Connect(function()
    SlaxSettings.FOVRadius = math.max(SlaxSettings.FOVRadius - 20, 20)
    SizeLabel.Text = "FOV SIZE: " .. SlaxSettings.FOVRadius
end)

RunService.RenderStepped:Connect(function()
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    FOVCircle.Radius = SlaxSettings.FOVRadius
    FOVCircle.Position = center

    if SlaxSettings.Aimlock then
        local target = nil
        local lastDist = SlaxSettings.FOVRadius
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and p.Character.Humanoid.Health > 0 then
                local head = p.Character.Head
                local pos, vis = Camera:WorldToViewportPoint(head.Position)
                if vis then
                    local mag = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if mag < lastDist and IsVisible(head) then
                        target = head
                        lastDist = mag
                    end
                end
            end
        end

        if target then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), 0.25)
            if SlaxSettings.AutoShoot then
                local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
            end
        end
    end
end)
