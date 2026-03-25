--[[ 
    SLAX PREMIUM MOBILE AIM-ASSIST
    - Red Fixed FOV
    - Advanced Wall Check (Raycast)
    - Luxury Toggle UI
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- الإعدادات الأساسية
local FOV_RADIUS = 120 
local SMOOTHNESS = 0.15 
local AimbotEnabled = true

-- 1. إنشاء واجهة الزر الفخمة (Luxury UI)
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "SLAX_Premium_UI"

local MainButton = Instance.new("TextButton", ScreenGui)
MainButton.Name = "SLAX_Toggle"
-- وضعه تحت زر الإعدادات (جهة اليمين فوق)
MainButton.Position = UDim2.new(1, -170, 0, 50) 
MainButton.Size = UDim2.new(0, 150, 0, 40)
MainButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20) -- خلفية سوداء فخمة
MainButton.Text = "SLAX: ON"
MainButton.TextColor3 = Color3.fromRGB(0, 255, 127) -- أخضر نيون
MainButton.Font = Enum.Font.GothamBold
MainButton.TextSize = 14
MainButton.AutoButtonColor = true

local Corner = Instance.new("UICorner", MainButton)
Corner.CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke", MainButton)
Stroke.Thickness = 2
Stroke.Color = Color3.fromRGB(0, 255, 127)
Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- 2. دائرة التصويب الحمراء
local FOVGui = Instance.new("ScreenGui", game.CoreGui)
local FOVFrame = Instance.new("Frame", FOVGui)
FOVFrame.Size = UDim2.new(0, FOV_RADIUS * 2, 0, FOV_RADIUS * 2)
FOVFrame.Position = UDim2.new(0.5, -FOV_RADIUS, 0.5, -FOV_RADIUS)
FOVFrame.BackgroundTransparency = 1

local FOVStroke = Instance.new("UIStroke", FOVFrame)
FOVStroke.Thickness = 1.5
FOVStroke.Color = Color3.fromRGB(255, 0, 0)

local CircleCorner = Instance.new("UICorner", FOVFrame)
CircleCorner.CornerRadius = UDim.new(1, 0)

-- وظيفة فحص العوائق (Wall Check)
local function IsVisible(targetPart)
    local character = LocalPlayer.Character
    if not character then return false end
    
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character, Camera} -- تجاهل لاعبك والكاميرا
    
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin)
    local result = workspace:Raycast(origin, direction, params)
    
    -- إذا لم يصطدم الشعاع بشيء أو اصطدم بالهدف مباشرة، فهو مرئي
    if result then
        return result.Instance:IsDescendantOf(targetPart.Parent)
    end
    return true
end

-- وظيفة البحث عن أقرب هدف مرئي
local function GetTarget()
    local target = nil
    local shortestDistance = FOV_RADIUS
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            local hum = player.Character:FindFirstChild("Humanoid")
            
            if hum and hum.Health > 0 then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    -- فحص الجدار هنا
                    if IsVisible(head) then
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
    end
    return target
end

-- برمجة زر التشغيل/الإطفاء
MainButton.MouseButton1Click:Connect(function()
    AimbotEnabled = not AimbotEnabled
    if AimbotEnabled then
        MainButton.Text = "SLAX: ON"
        MainButton.TextColor3 = Color3.fromRGB(0, 255, 127)
        Stroke.Color = Color3.fromRGB(0, 255, 127)
        FOVFrame.Visible = true
    else
        MainButton.Text = "SLAX: OFF"
        MainButton.TextColor3 = Color3.fromRGB(255, 50, 50) -- أحمر نيون عند الإطفاء
        Stroke.Color = Color3.fromRGB(255, 50, 50)
        FOVFrame.Visible = false
    end
end)

-- الحلقة التكرارية
RunService.RenderStepped:Connect(function()
    if AimbotEnabled then
        local target = GetTarget()
        if target then
            local currentCF = Camera.CFrame
            local targetCF = CFrame.new(currentCF.Position, target.Position)
            Camera.CFrame = currentCF:Lerp(targetCF, SMOOTHNESS)
        end
    end
end)

print("SLAX PREMIUM LOADED - WALL CHECK ACTIVE")
