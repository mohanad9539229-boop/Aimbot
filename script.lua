--[[ 
    ADMGOD MOBILE - MODDED BY SLAX
    FEATURES: RED FOV, TOGGLE BUTTON, AIM-ASSIST, HEALTH ESP
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- الإعدادات
local FOV_RADIUS = 120 
local HEAD_SIZE = 5.0 
local SMOOTHNESS = 0.15 
local AimbotEnabled = true -- حالة التشغيل الافتراضية

-- 1. إنشاء زر التحكم (SLAX Toggle)
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local ToggleBtn = Instance.new("TextButton", ScreenGui)

ToggleBtn.Name = "SLAX_Toggle"
ToggleBtn.Size = UDim2.new(0, 160, 0, 45)
ToggleBtn.Position = UDim2.new(0, 20, 0.5, -22)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0) -- أخضر في البداية
ToggleBtn.Text = "SLAX AIM: ON"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 16
ToggleBtn.AutoButtonColor = true

local Corner = Instance.new("UICorner", ToggleBtn)
Corner.CornerRadius = UDim.new(0, 10)

-- 2. إنشاء دائرة التصويب (حمراء ثابتة)
local FOVGui = Instance.new("ScreenGui", game.CoreGui)
local FOVFrame = Instance.new("Frame", FOVGui)
FOVFrame.Size = UDim2.new(0, FOV_RADIUS * 2, 0, FOV_RADIUS * 2)
FOVFrame.Position = UDim2.new(0.5, -FOV_RADIUS, 0.5, -FOV_RADIUS)
FOVFrame.BackgroundTransparency = 1

local Stroke = Instance.new("UIStroke", FOVFrame)
Stroke.Thickness = 2
Stroke.Color = Color3.fromRGB(255, 0, 0) -- اللون الأحمر كما طلبت

local CircleCorner = Instance.new("UICorner", FOVFrame)
CircleCorner.CornerRadius = UDim.new(1, 0)

-- وظيفة تغيير حالة الزر
ToggleBtn.MouseButton1Click:Connect(function()
    AimbotEnabled = not AimbotEnabled
    if AimbotEnabled then
        ToggleBtn.Text = "SLAX AIM: ON"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        FOVFrame.Visible = true
    else
        ToggleBtn.Text = "SLAX AIM: OFF"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
        FOVFrame.Visible = false
    end
end)

-- وظيفة البحث عن الهدف
local function GetClosestPlayer()
    local target = nil
    local shortestDistance = FOV_RADIUS
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            local health = player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health or 0
            
            if health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local mousePos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    
                    if distance < shortestDistance then
                        target = head
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    return target
end

-- الحلقة الرئيسية (تحديث كل إطار)
RunService.RenderStepped:Connect(function()
    if AimbotEnabled then
        local targetHead = GetClosestPlayer()
        if targetHead then
            local currentCF = Camera.CFrame
            local targetCF = CFrame.new(currentCF.Position, targetHead.Position)
            Camera.CFrame = currentCF:Lerp(targetCF, SMOOTHNESS)
        end
    end

    -- ميزة تكبير الرؤوس (Hitbox) والـ ESP
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head then
                head.Size = Vector3.new(HEAD_SIZE, HEAD_SIZE, HEAD_SIZE)
                head.Transparency = 0.7
                head.CanCollide = false
            end
        end
    end
end)

print("SLAX MOD ACTIVE - AIMBOT & RED FOV LOADED")
