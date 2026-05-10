-- Загрузка Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Настройки
getgenv().Config = {
    SilentAim = false,
    AimBots = false,
    Fov = 150,
    MaxDistance = 500,
    WallCheck = false,
    EspPlayers = false,
    EspBots = false,
}

local Window = Rayfield:CreateWindow({
   Name = "Project Delta | Pro Edition",
   LoadingTitle = "Запуск системы...",
   LoadingStatus = "By Gemini",
   ConfigurationSaving = { Enabled = false }
})

-- ВКЛАДКА АИМА
local AimTab = Window:CreateTab("Silent Aim", 4483362458)

AimTab:CreateToggle({
   Name = "Аим на Игроков",
   CurrentValue = false,
   Callback = function(v) getgenv().Config.SilentAim = v end,
})

AimTab:CreateToggle({
   Name = "Аим на Ботов (NPC)",
   CurrentValue = false,
   Callback = function(v) getgenv().Config.AimBots = v end,
})

AimTab:CreateSlider({
   Name = "FOV Radius",
   Range = {10, 800},
   Increment = 5,
   Suffix = "px",
   CurrentValue = 150,
   Callback = function(v) getgenv().Config.Fov = v end,
})

AimTab:CreateSlider({
   Name = "Max Distance",
   Range = {50, 2000},
   Increment = 50,
   Suffix = "studs",
   CurrentValue = 500,
   Callback = function(v) getgenv().Config.MaxDistance = v end,
})

-- ВКЛАДКА ВИЗУАЛОВ
local VisualsTab = Window:MakeTab("Visuals", 4483362458)

VisualsTab:CreateToggle({
   Name = "ESP Игроки",
   CurrentValue = false,
   Callback = function(v) getgenv().Config.EspPlayers = v end,
})

VisualsTab:CreateToggle({
   Name = "ESP Боты",
   CurrentValue = false,
   Callback = function(v) getgenv().Config.EspBots = v end,
})

---------------------------------------------------------
-- ЛОГИКА (АИМ + ЕСП)
---------------------------------------------------------

local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = Player:GetMouse()

-- Поиск цели
local function GetAimTarget()
    local closest = nil
    local shortestMouseDist = getgenv().Config.Fov
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") then
            local isBot = not game.Players:GetPlayerFromCharacter(v)
            local isPlayer = game.Players:GetPlayerFromCharacter(v) and v ~= Player.Character
            
            local canAim = (isPlayer and getgenv().Config.SilentAim) or (isBot and getgenv().Config.AimBots)
            
            if canAim then
                local hrp = v.HumanoidRootPart
                local dist = (Player.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                
                if dist <= getgenv().Config.MaxDistance then
                    local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                    if onScreen then
                        local mouseDist = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(pos.X, pos.Y)).Magnitude
                        if mouseDist < shortestMouseDist then
                            closest = hrp
                            shortestMouseDist = mouseDist
                        end
                    end
                end
            end
        end
    end
    return closest
end

-- Хук выстрела
local old; old = hookmetamethod(game, "__index", function(self, key)
    if self == Mouse and key == "Hit" and (getgenv().Config.SilentAim or getgenv().Config.AimBots) then
        local t = GetAimTarget()
        if t then return t.CFrame end
    end
    return old(self, key)
end)

-- Простой ESP цикл
task.spawn(function()
    while task.wait(0.2) do
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") then
                local isBot = not game.Players:GetPlayerFromCharacter(v)
                local isPlayer = game.Players:GetPlayerFromCharacter(v) and v ~= Player.Character
                
                local shouldShow = (isPlayer and getgenv().Config.EspPlayers) or (isBot and getgenv().Config.EspBots)
                
                if shouldShow then
                    if not v.HumanoidRootPart:FindFirstChild("Highlight") then
                        local hl = Instance.new("Highlight", v.HumanoidRootPart)
                        hl.FillTransparency = 1
                        hl.OutlineColor = isPlayer and Color3.new(1,0,0) or Color3.new(0,1,0)
                        hl.OutlineTransparency = 0
                    end
                else
                    if v.HumanoidRootPart:FindFirstChild("Highlight") then
                        v.HumanoidRootPart.Highlight:Destroy()
                    end
                end
            end
        end
    end
end)
