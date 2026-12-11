-- ============================================================
-- Roblox Stealth Utility: Invisible & Noclip (Protected)
-- Client-Side Bypass for basic AC
-- ============================================================

if getgenv and getgenv().XK_STEALTH_LOADED then
    warn("[XK] السكربت شغال بالفعل!")
    return
end
if getgenv then getgenv().XK_STEALTH_LOADED = true end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local isInvisible = false
local isNoclip = false

-- ============================================================
-- [1] واجهة صغيرة (GUI)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "XK_Stealth"
gui.ResetOnSpawn = false
gui.Parent = LP:WaitForChild("PlayerGui")

local function createToggle(text, yPos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 180, 0, 35)
    btn.Position = UDim2.new(0.5, -90, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.BorderColor3 = Color3.fromRGB(0, 255, 255)
    btn.BorderSizePixel = 2
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Code
    btn.TextSize = 14
    btn.Parent = gui
    return btn
end

local btnInvisible = createToggle("Invisible", 50)
local btnNoclip = createToggle("Noclip", 95)

-- ============================================================
-- [2] دالة التخفي (Invisible) - محمية
-- ============================================================
local function applyInvisible(char, state)
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            -- تعديل القيمة بدل ما نستخدم Loop مستمر
            v.Transparency = state and 1 or 0
            v.CanCollide = not isNoclip
            -- إخفاء الـ Decals (الملابس) 
            if v:IsA("Decal") then
                v.Transparency = state and 1 or 0
            end
        end
    end
    
    -- إخفاء الاسم (Overhead)
    local hum = char:FindFirstChild("Humanoid")
    if hum then
        local nameTag = hum:FindFirstChild("DisplayName")
        if nameTag then nameTag.Enabled = not state end
    end
end

btnInvisible.MouseButton1Click:Connect(function()
    isInvisible = not isInvisible
    btnInvisible.Text = "Invisible: " .. (isInvisible and "ON" or "OFF")
    btnInvisible.TextColor3 = isInvisible and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 255, 255)
    
    -- تطبيق فوري عشان نمنع الكشف
    local char = LP.Character
    if char then
        task.spawn(function()
            applyInvisible(char, isInvisible)
        end)
    end
end)

-- ============================================================
-- [3] دالة الـ Noclip - محمية
-- ============================================================
local function applyNoclip(char, state)
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            -- تعديل الـ Collision
            v.CanCollide = not state
        end
    end
end

btnNoclip.MouseButton1Click:Connect(function()
    isNoclip = not isNoclip
    btnNoclip.Text = "Noclip: " .. (isNoclip and "ON" or "OFF")
    btnNoclip.TextColor3 = isNoclip and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 255, 255)
    
    local char = LP.Character
    if char then
        task.spawn(function()
            applyNoclip(char, isNoclip)
        end)
    end
end)

-- ============================================================
-- [4] تحديث تلقائي عند إعادة الظهور (Respawn)
-- ============================================================
LP.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if isInvisible then applyInvisible(char, true) end
    if isNoclip then applyNoclip(char, true) end
end)

-- ============================================================
-- [5] حماية إضافية (Anti-Kick)
-- ============================================================
local oldKick
oldKick = hookfunction(LP.Kick, function(self, msg)
    if self == LP then
        warn("[XK] تم منع الطرد: " .. tostring(msg))
        return
    end
    return oldKick(self, msg)
end)

warn("[XK] Stealth Script Loaded — Protected Mode Active")
