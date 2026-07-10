-- // Сервисы Roblox
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- // Локальный игрок
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- // GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.Name = "TeleportGUI"
screenGui.ResetOnSpawn = false

-- // ИНСТРУКЦИЯ СВЕРХУ
local instruction = Instance.new("TextLabel")
instruction.Parent = screenGui
instruction.Size = UDim2.new(0.9, 0, 0, 50)
instruction.Position = UDim2.new(0.05, 0, 0.05, 0)
instruction.Text = "👆 ТАПНИ КУДА ТЕЛЕПОРТИРОВАТЬСЯ"
instruction.TextColor3 = Color3.fromRGB(0, 255, 0)
instruction.TextScaled = true
instruction.Font = Enum.Font.GothamBold
instruction.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
instruction.BackgroundTransparency = 0.6
instruction.BorderSizePixel = 0
instruction.ZIndex = 10

-- // ПЕРЕМЕННЫЕ
local isTeleporting = false
local cooldown = 0.5 -- КУЛДАУН МЕЖДУ ТЕЛЕПОРТАМИ
local lastTeleport = 0

-- // ПОЛУЧИТЬ КОРНЕВУЮ ЧАСТЬ
local function getRoot(char)
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
end

-- // ПОЛУЧИТЬ HUMANOD
local function getHumanoid(char)
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

-- // МГНОВЕННЫЙ ТЕЛЕПОРТ
local function InstantTeleport(worldPosition)
    -- ПРОВЕРКА КУЛДАУНА
    if tick() - lastTeleport < cooldown then return end
    if isTeleporting then return end
    
    local char = player.Character
    if not char then return end
    
    local root = getRoot(char)
    local humanoid = getHumanoid(char)
    
    if not root or not humanoid then return end
    if humanoid.Health <= 0 then return end
    
    lastTeleport = tick()
    
    local targetPos = Vector3.new(worldPosition.X, worldPosition.Y + 3, worldPosition.Z)
    
    -- МГНОВЕННОЕ ПЕРЕМЕЩЕНИЕ
    root.CFrame = CFrame.new(targetPos)
    
    -- ЭФФЕКТ ПОЯВЛЕНИЯ
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = root
    particles.Rate = 500
    particles.Lifetime = NumberRange.new(0.2, 0.4)
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.VelocityInheritance = 0
    particles.Texture = "rbxassetid://2784474993"
    particles.Color = ColorSequence.new(Color3.fromRGB(0, 255, 255))
    particles.Transparency = NumberSequence.new(0, 1)
    particles.Size = NumberSequence.new(4, 0)
    particles:Emit(30)
    
    task.delay(0.5, function()
        particles:Destroy()
    end)
    
    -- ЗВУК ТЕЛЕПОРТА
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9120386436"
    sound.Volume = 0.3
    sound.Parent = root
    sound:Play()
    task.delay(0.5, function()
        sound:Destroy()
    end)
    
    print("⚡ МГНОВЕННЫЙ ТЕЛЕПОРТ:", targetPos)
end

-- // ОБРАБОТЧИК КЛИКОВ ПО ЭКРАНУ
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mouse = player:GetMouse()
        if mouse and mouse.Hit then
            -- ИГНОРИРУЕМ КЛИКИ ПО GUI
            if mouse.Target and mouse.Target:IsDescendantOf(screenGui) then
                return
            end
            InstantTeleport(mouse.Hit.Position)
        end
    end
end)

-- // МОБИЛЬНЫЙ ТАЧ
UserInputService.TouchStarted:Connect(function(input, processed)
    if processed then return end
    
    local touchPos = input.Position
    local camera = Workspace.CurrentCamera
    local ray = camera:ViewportPointToRay(touchPos.X, touchPos.Y, 0)
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    
    local rayResult = Workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
    
    if rayResult then
        InstantTeleport(rayResult.Position)
    end
end)

-- // ПРИ ПОЯВЛЕНИИ ПЕРСОНАЖА
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    task.wait(0.5)
end)

print("⚡ МГНОВЕННЫЙ ТЕЛЕПОРТ АКТИВИРОВАН!")
print("👆 Просто тапни в любое место на экране")
