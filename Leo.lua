-- ==================== [ OSMZBOY TIME BOMB CHASER ] ====================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

-- إنشاء الواجهة على شاشة الجوال
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local TitleLabel = Instance.new("TextLabel")
local TargetInput = Instance.new("TextBox") -- مربع كتابة اسم الضحية
local ToggleFollowBtn = Instance.new("TextButton") -- زر تشغيل الملاحقة

ScreenGui.Name = "OsmzboyChaserGui"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

-- تصميم الواجهة
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(255, 0, 50) -- إطار أحمر ناري
MainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
MainFrame.Size = UDim2.new(0, 180, 0, 160)
MainFrame.Active = true
MainFrame.Draggable = true

-- العنوان
TitleLabel.Name = "TitleLabel"
TitleLabel.Parent = MainFrame
TitleLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TitleLabel.Size = UDim2.new(1, 0, 0.25, 0)
TitleLabel.Font = Enum.Font.SourceSansBold
TitleLabel.Text = "OSMZBOY BOMB CHASER"
TitleLabel.TextColor3 = Color3.fromRGB(255, 0, 50)
TitleLabel.TextSize = 13

-- مربع إدخال اسم اللاعب الضحية
TargetInput.Name = "TargetInput"
TargetInput.Parent = MainFrame
TargetInput.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TargetInput.Position = UDim2.new(0.05, 0, 0.32, 0)
TargetInput.Size = UDim2.new(0.9, 0, 0.25, 0)
TargetInput.Font = Enum.Font.SourceSans
TargetInput.PlaceholderText = "اكتب اسم اللاعب هنا..."
TargetInput.Text = ""
TargetInput.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetInput.TextSize = 12

-- زر تفعيل الملاحقة اللصيقة
ToggleFollowBtn.Name = "ToggleFollowBtn"
ToggleFollowBtn.Parent = MainFrame
ToggleFollowBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
ToggleFollowBtn.Position = UDim2.new(0.05, 0, 0.65, 0)
ToggleFollowBtn.Size = UDim2.new(0.9, 0, 0.28, 0)
ToggleFollowBtn.Font = Enum.Font.SourceSansBold
ToggleFollowBtn.Text = "START CHASE: OFF"
ToggleFollowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleFollowBtn.TextSize = 13

_G.ChasingPlayer = false
local chaseConnection = nil

-- دالة البحث عن اللاعب بالاسم (حتى لو كتبت جزء من الاسم)
local function getPlayerByName(name)
    name = name:lower()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and (player.Name:lower():sub(1, #name) == name or player.DisplayName:lower():sub(1, #name) == name) then
            return player
        end
    end
    return nil
end

-- دالة الملاحقة اللصيقة والمستمرة (تتحرك مع اللاعب في نفس الجزء من الثانية)
local function startChasing()
    local targetName = TargetInput.Text
    local targetPlayer = getPlayerByName(targetName)
    
    if not targetPlayer then
        ToggleFollowBtn.Text = "لم يتم العثور على اللاعب!"
        task.wait(1.5)
        ToggleFollowBtn.Text = "START CHASE: OFF"
        ToggleFollowBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
        _G.ChasingPlayer = false
        return
    end

    -- استخدام RunService.Heartbeat لجعل الحركة فائقة السلاسة وتلحق اللاعب في نفس اللحظة
    chaseConnection = RunService.Heartbeat:Connect(function()
        if not _G.ChasingPlayer then
            if chaseConnection then chaseConnection:Disconnect() end
            return
        end
        
        pcall(function()
            local myChar = LocalPlayer.Character
            local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            
            local targetChar = targetPlayer.Character
            local targetHrp = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
            
            if myHrp and targetHrp and targetHumanoid and targetHumanoid.Health > 0 then
                -- يلتصق باللاعب تماماً مع إزاحة بسيطة جداً للأمام عشان تضمن تلمسه وتفجر القنبلة
                myHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, -1) 
                
                -- تصفير الجاذبية والسرعة الخاصة بك عشان ما تطير أو يعلق اللاعبان
                myHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                myHrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end
        end)
    end)
end

-- برمجة زر الملاحقة
ToggleFollowBtn.MouseButton1Click:Connect(function()
    _G.ChasingPlayer = not _G.ChasingPlayer
    if _G.ChasingPlayer then
        ToggleFollowBtn.Text = "CHASING: ON"
        ToggleFollowBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
        startChasing()
    else
        ToggleFollowBtn.Text = "START CHASE: OFF"
        ToggleFollowBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
        if chaseConnection then
            chaseConnection:Disconnect()
        end
    end
end)

print("--- OSMZBOY CHASER LOADED ---")
