-- Ждем загрузку игры, чтобы не было ошибок
if not game:IsLoaded() then game.Loaded:Wait() end

-- Используем более стабильную ссылку на Orion
local OrionLib = loadstring(game:HttpGet('https://raw.githubusercontent.com/jensonhirst/Orion/main/source'))()

-- Глобальные настройки
getgenv().Config = {
    SilentAim = false,
    AimBots = false,
    Fov = 150,
    MaxDistance = 500,
    WallCheck = false,
    EspPlayers = false,
    EspBots = false,
    EspBoxes = true,
    EspDistance = true
}

local Window = OrionLib:MakeWindow({Name = "Project Delta | FIX", HidePremium = false, SaveConfig = false})

-- 1. ВКЛАДКА АИМА
local AimTab = Window:MakeTab({Name = "Silent Aim", Icon = "rbxassetid://4483345998"})

AimTab:AddToggle({
    Name = "Аим на Игроков",
    Default = false,
    Callback = function(v) getgenv().Config.SilentAim = v end
})

AimTab:AddToggle({
    Name = "Аим на Ботов",
    Default = false,
    Callback = function(v) getgenv().Config.AimBots = v end
})

AimTab:AddSlider({
    Name = "FOV Radius",
    Min = 10, Max = 800, Default = 150,
    ValueName = "px",
    Callback = function(v) getgenv().Config.Fov = v end
})

-- 2. ВКЛАДКА ESP
local VisualsTab = Window:MakeTab({Name = "Visuals", Icon = "rbxassetid://4483345998"})

VisualsTab:AddToggle({
    Name = "ESP Players",
    Default = false,
    Callback = function(v) getgenv().Config.EspPlayers = v end
})

VisualsTab:AddToggle({
    Name = "ESP Bots",
    Default = false,
    Callback = function(v) getgenv().Config.EspBots = v end
})

---------------------------------------------------------
-- ЛОГИКА
---------------------------------------------------------
local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = Player:GetMouse()

-- Функция поиска цели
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

-- Хук (Silent Aim)
local old; old = hookmetamethod(game, "__index", function(self, key)
    if self == Mouse and key == "Hit" and (getgenv().Config.SilentAim or getgenv().Config.AimBots) then
        local t = GetAimTarget()
        if t then return t.CFrame end
    end
    return old(self, key)
end)

OrionLib:Init()
