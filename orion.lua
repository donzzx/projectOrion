local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()

getgenv().Config = {
    SilentAim = false,
    AimBots = false,
    Fov = 150,
    MaxDistance = 500,
    WallCheck = false,
    -- ESP
    EspPlayers = false,
    EspBots = false,
    EspBoxes = true,
    EspDistance = true
}

local Window = OrionLib:MakeWindow({Name = "Project Delta | Ultimate Edition", HidePremium = false, SaveConfig = false})

local AimTab = Window:MakeTab({Name = "Silent Aim", Icon = "rbxassetid://4483345998"})

AimTab:AddToggle({
    Name = "Аим на Игроков",
    Default = false,
    Callback = function(v) getgenv().Config.SilentAim = v end
})

AimTab:AddToggle({
    Name = "Аим на Ботов (NPC)",
    Default = false,
    Callback = function(v) getgenv().Config.AimBots = v end
})

AimTab:AddSlider({
    Name = "FOV Radius (Круг)",
    Min = 10, Max = 800, Default = 150,
    ValueName = "px",
    Callback = function(v) getgenv().Config.Fov = v end
})

AimTab:AddSlider({
    Name = "Max Distance (Дальность)",
    Min = 50, Max = 2000, Default = 500,
    ValueName = "studs",
    Callback = function(v) getgenv().Config.MaxDistance = v end
})

AimTab:AddToggle({
    Name = "Wall Check (Стены)",
    Default = false,
    Callback = function(v) getgenv().Config.WallCheck = v end
})

AimTab:AddBind({
    Name = "Бинд на Сайлент Аим",
    Default = Enum.KeyCode.RightShift,
    Callback = function() 
        getgenv().Config.SilentAim = not getgenv().Config.SilentAim 
        OrionLib:MakeNotification({Name = "Aimbot", Content = "Статус: "..tostring(getgenv().Config.SilentAim), Time = 2})
    end
})

local VisualsTab = Window:MakeTab({Name = "Visuals", Icon = "rbxassetid://4483345998"})

VisualsTab:AddToggle({
    Name = "ESP на Игроков",
    Default = false,
    Callback = function(v) getgenv().Config.EspPlayers = v end
})

VisualsTab:AddToggle({
    Name = "ESP на Ботов",
    Default = false,
    Callback = function(v) getgenv().Config.EspBots = v end
})

VisualsTab:AddToggle({
    Name = "Показывать Рамки (Boxes)",
    Default = true,
    Callback = function(v) getgenv().Config.EspBoxes = v end
})

VisualsTab:AddToggle({
    Name = "Показывать Дистанцию",
    Default = true,
    Callback = function(v) getgenv().Config.EspDistance = v end
})

local WorldTab = Window:MakeTab({Name = "World", Icon = "rbxassetid://4483345998"})

WorldTab:AddButton({
    Name = "FullBright (Убрать темноту)",
    Callback = function()
        game:GetService("Lighting").Brightness = 2
        game:GetService("Lighting").ClockTime = 14
        game:GetService("Lighting").GlobalShadows = false
    end
})

local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = Player:GetMouse()

local function GetPotentialTargets()
    local targets = {}
    if getgenv().Config.EspPlayers or getgenv().Config.SilentAim then
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                table.insert(targets, {Char = p.Character, Name = p.Name, Type = "Player"})
            end
        end
    end
    if getgenv().Config.EspBots or getgenv().Config.AimBots then
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") then
                if not game.Players:GetPlayerFromCharacter(v) and v ~= Player.Character then
                    table.insert(targets, {Char = v, Name = "[BOT] "..v.Name, Type = "Bot"})
                end
            end
        end
    end
    return targets
end

local function GetAimTarget()
    local closest = nil
    local shortestMouseDist = getgenv().Config.Fov
    local targets = GetPotentialTargets()

    for _, data in pairs(targets) do
        local canAim = (data.Type == "Player" and getgenv().Config.SilentAim) or (data.Type == "Bot" and getgenv().Config.AimBots)
        if canAim then
            local hrp = data.Char.HumanoidRootPart
            local worldDist = (Player.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
            
            if worldDist <= getgenv().Config.MaxDistance then
                local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local mouseDist = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(pos.X, pos.Y)).Magnitude
                    if mouseDist < shortestMouseDist then
                        local isVisible = true
                        if getgenv().Config.WallCheck then
                            local parts = Camera:GetPartsObscuringTarget({hrp.Position}, {Player.Character, data.Char})
                            isVisible = (#parts == 0)
                        end
                        if isVisible then
                            shortestMouseDist = mouseDist
                            closest = hrp
                        end
                    end
                end
            end
        end
    end
    return closest
end

task.spawn(function()
    while task.wait(0.1) do
        local targets = GetPotentialTargets()
        for _, data in pairs(targets) do
            local char = data.Char
            local folder = char:FindFirstChild("OrionEsp") or Instance.new("Folder", char)
            folder.Name = "OrionEsp"
            
            local shouldShow = (data.Type == "Player" and getgenv().Config.EspPlayers) or (data.Type == "Bot" and getgenv().Config.EspBots)
            
            if shouldShow then
                local gui = folder:FindFirstChild("EspGui") or Instance.new("BillboardGui", folder)
                gui.Name = "EspGui"
                gui.AlwaysOnTop = true
                gui.Size = UDim2.new(4, 0, 5.5, 0)
                gui.Adornee = char
                
                local box = gui:FindFirstChild("Box") or Instance.new("Frame", gui)
                box.Name = "Box"
                box.Size = UDim2.new(1, 0, 1, 0)
                box.BackgroundTransparency = 1
                box.BorderSizePixel = 2
                box.BorderColor3 = (data.Type == "Player" and Color3.new(1,0,0) or Color3.new(0,1,0))
                box.Visible = getgenv().Config.EspBoxes
                
                local dist = math.floor((Player.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude)
                local txt = gui:FindFirstChild("Txt") or Instance.new("TextLabel", gui)
                txt.Name = "Txt"
                txt.BackgroundTransparency = 1
                txt.Position = UDim2.new(0, 0, 1, 2)
                txt.Size = UDim2.new(1, 0, 0, 15)
                txt.TextColor3 = Color3.new(1,1,1)
                txt.Text = data.Name .. (getgenv().Config.EspDistance and " ["..dist.."m]" or "")
            else
                folder:ClearAllChildren()
            end
        end
    end
end)

local old; old = hookmetamethod(game, "__index", function(self, key)
    if self == Mouse and key == "Hit" then
        local t = GetAimTarget()
        if t then return t.CFrame end
    end
    return old(self, key)
end)
