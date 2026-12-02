-- language: Luau, file: LunarHub.lua, target: Roblox executor
-- *substitui o arquivo inteiro; WallBang precisa de hookfunction*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

if getgenv and getgenv().LunarHub and getgenv().LunarHub.Unload then
    pcall(getgenv().LunarHub.Unload)
end

local LP = Players.LocalPlayer
local hasHookfunction = type(hookfunction) == "function"

local Config = {
    Aimbot     = false,
    AimFOV     = 120,
    AimSpeed   = 12,       -- agora é "graus/segundos * 10" — não lerp factor
    Noclip     = false,
    WallBang   = false,
    AimPart    = "Head",   -- "Head" | "Nearest"
    Visible    = true,     -- exige linha de visão
    Predict    = true,     -- predição de velocidade
    Smooth     = true,     -- easing smoothstep
}

local connections = {}
local unloaded = false

-- ================= GUI raiz =================
local gui = Instance.new("ScreenGui")
gui.Name = "LunarHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = game.CoreGui

-- ================= botão flutuante =================
local float = Instance.new("TextButton")
float.Size = UDim2.new(0, 60, 0, 60)
float.Position = UDim2.new(0, 20, 0.5, -30)
float.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
float.BorderSizePixel = 0
float.Text = "L"
float.TextColor3 = Color3.fromRGB(0, 255, 200)
float.Font = Enum.Font.GothamBold
float.TextSize = 28
float.AutoButtonColor = false
float.Parent = gui
Instance.new("UICorner", float).CornerRadius = UDim.new(1, 0)
local fstroke = Instance.new("UIStroke", float)
fstroke.Color = Color3.fromRGB(0, 255, 200)
fstroke.Thickness = 2

do
    local dragging, dragStart, startPos
    float.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, float.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            float.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- ================= painel =================
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 300, 0, 470)
panel.Position = UDim2.new(0, 100, 0.5, -235)
panel.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
local pstroke = Instance.new("UIStroke", panel)
pstroke.Color = Color3.fromRGB(0, 255, 200)
pstroke.Thickness = 1

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
titleBar.BorderSizePixel = 0
titleBar.Parent = panel
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.BackgroundTransparency = 1
title.Text = "LUNAR HUB"
title.TextColor3 = Color3.fromRGB(0, 255, 200)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -32, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 20, 25)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.BorderSizePixel = 0
closeBtn.AutoButtonColor = false
closeBtn.Parent = titleBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

do
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, panel.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

float.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

connections.hotkey = UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        panel.Visible = not panel.Visible
    end
end)

-- ================= círculo de FOV =================
local fovCircle = Instance.new("Frame")
fovCircle.Size = UDim2.new(0, 240, 0, 240)
fovCircle.Position = UDim2.new(0.5, -120, 0.5, -120)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = gui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color = Color3.fromRGB(0, 255, 200)
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.4

-- ================= widgets =================
local function makeToggle(name, y, cb)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, -30, 0, 34)
    c.Position = UDim2.new(0, 15, 0, y)
    c.BackgroundTransparency = 1
    c.Parent = panel

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -60, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = name
    l.TextColor3 = Color3.fromRGB(225, 225, 225)
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = c

    local t = Instance.new("TextButton")
    t.Size = UDim2.new(0, 44, 0, 22)
    t.Position = UDim2.new(1, -44, 0.5, -11)
    t.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
    t.Text = ""
    t.AutoButtonColor = false
    t.BorderSizePixel = 0
    t.Parent = c
    Instance.new("UICorner", t).CornerRadius = UDim.new(1, 0)

    local k = Instance.new("Frame")
    k.Size = UDim2.new(0, 16, 0, 16)
    k.Position = UDim2.new(0, 3, 0.5, -8)
    k.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
    k.BorderSizePixel = 0
    k.Parent = t
    Instance.new("UICorner", k).CornerRadius = UDim.new(1, 0)

    local st = false
    t.MouseButton1Click:Connect(function()
        st = not st
        TweenService:Create(t, TweenInfo.new(0.18), {
            BackgroundColor3 = st and Color3.fromRGB(0, 200, 160) or Color3.fromRGB(38, 38, 46)
        }):Play()
        TweenService:Create(k, TweenInfo.new(0.18), {
            Position = st and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = st and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150),
        }):Play()
        if cb then cb(st) end
    end)
end

local function makeSlider(name, y, mn, mx, dflt, cb)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, -30, 0, 48)
    c.Position = UDim2.new(0, 15, 0, y)
    c.BackgroundTransparency = 1
    c.Parent = panel

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -60, 0, 18)
    l.BackgroundTransparency = 1
    l.Text = name
    l.TextColor3 = Color3.fromRGB(225, 225, 225)
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = c

    local vl = Instance.new("TextLabel")
    vl.Size = UDim2.new(0, 50, 0, 18)
    vl.Position = UDim2.new(1, -50, 0, 0)
    vl.BackgroundTransparency = 1
    vl.Text = tostring(dflt)
    vl.TextColor3 = Color3.fromRGB(0, 255, 200)
    vl.Font = Enum.Font.GothamBold
    vl.TextSize = 14
    vl.TextXAlignment = Enum.TextXAlignment.Right
    vl.Parent = c

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 6)
    bar.Position = UDim2.new(0, 0, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
    bar.BorderSizePixel = 0
    bar.Parent = c
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((dflt - mn) / (mx - mn), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(fill.Size.X.Scale, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = bar
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local drag = false
    local function upd(i)
        local p = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(mn + (mx - mn) * p + 0.5)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, -7, 0.5, -7)
        vl.Text = tostring(v)
        if cb then cb(v) end
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; upd(i)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            upd(i)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end)
end

local function makeCycle(name, y, opts, dflt, cb)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, -30, 0, 34)
    c.Position = UDim2.new(0, 15, 0, y)
    c.BackgroundTransparency = 1
    c.Parent = panel

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -90, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = name
    l.TextColor3 = Color3.fromRGB(225, 225, 225)
    l.Font = Enum.Font.Gotham
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = c

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 80, 0, 24)
    b.Position = UDim2.new(1, -80, 0.5, -12)
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
    b.Text = dflt
    b.TextColor3 = Color3.fromRGB(0, 255, 200)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Parent = c
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    local idx = 1
    for i, v in ipairs(opts) do if v == dflt then idx = i break end end
    b.MouseButton1Click:Connect(function()
        idx = idx % #opts + 1
        b.Text = opts[idx]
        if cb then cb(opts[idx]) end
    end)
end

-- ================= wallbang =================
local wallbangHooked = false
local function applyWallBangHook()
    if wallbangHooked then return true end
    if not hasHookfunction then
        warn("[Lunar] WallBang precisa de hookfunction")
        return false
    end
    wallbangHooked = true
    local origRaycast = workspace.Raycast
    hookfunction(workspace.Raycast, function(self, origin, direction, params)
        if Config.WallBang then
            params = params or RaycastParams.new()
            local inc = {}
            for _, p in pairs(Players:GetPlayers()) do
                if p.Character then table.insert(inc, p.Character) end
            end
            if #inc > 0 then
                params.FilterType = Enum.RaycastFilterType.Include
                params.FilterDescendantsInstances = inc
            end
        end
        return origRaycast(self, origin, direction, params)
    end)
    return true
end

-- ================= noclip =================
connections.noclip = RunService.Stepped:Connect(function()
    if unloaded then return end
    if Config.Noclip and LP.Character then
        for _, p in pairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                p.CanCollide = false
            end
        end
    end
end)

-- ================= aimbot (reescrito) =================
local currentTarget = nil          -- retenção
local currentPart = nil

local function isAlive(char)
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    return true
end

local function hasLineOfSight(fromPos, toPart)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ex = { LP.Character }
    if currentTarget and currentTarget.Character then
        table.insert(ex, currentTarget.Character)
    end
    params.FilterDescendantsInstances = ex
    local dir = (toPart.Position - fromPos)
    local res = workspace:Raycast(fromPos, dir, params)
    return res == nil
end

local function pickPart(char)
    if Config.AimPart == "Head" then
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    end
    -- Nearest: entre Head e HumanoidRootPart, o mais próximo do centro da tela
    local cam = workspace.CurrentCamera
    local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
    local best, bestD
    for _, nm in ipairs({"Head", "HumanoidRootPart", "UpperTorso", "Torso"}) do
        local p = char:FindFirstChild(nm)
        if p then
            local sp, on = cam:WorldToViewportPoint(p.Position)
            if on then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if not bestD or d < bestD then bestD, best = d, p end
            end
        end
    end
    return best or char:FindFirstChild("HumanoidRootPart")
end

local function viewportDist(part)
    local cam = workspace.CurrentCamera
    local sp, on = cam:WorldToViewportPoint(part.Position)
    if not on then return math.huge end
    local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
    return (Vector2.new(sp.X, sp.Y) - center).Magnitude
end

local function isValidTarget(part)
    if not part or not part.Parent then return false end
    return viewportDist(part) <= Config.AimFOV
end

local function findBestTarget()
    local cam = workspace.CurrentCamera
    local camPos = cam.CFrame.Position
    local best, bestScore = nil, math.huge

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and isAlive(p.Character) then
            local part = pickPart(p.Character)
            if part then
                local d = viewportDist(part)
                if d <= Config.AimFOV then
                    -- score = distância em tela + penalidade por distância no mundo (prefere o mais perto)
                    local worldD = (part.Position - camPos).Magnitude
                    local score = d + worldD * 0.05
                    local visible = (not Config.Visible) or Config.WallBang or hasLineOfSight(camPos, part)
                    if visible and score < bestScore then
                        bestScore, best = score, part
                    end
                end
            end
        end
    end
    return best
end

local lastStep = os.clock()
local function aimStep()
    if unloaded then return end
    local now = os.clock()
    local dt = math.clamp(now - lastStep, 0.001, 0.1)
    lastStep = now

    fovCircle.Visible = Config.Aimbot
    if not Config.Aimbot then
        currentTarget = nil
        currentPart = nil
        return
    end

    local cam = workspace.CurrentCamera
    fovCircle.Size = UDim2.new(0, Config.AimFOV * 2, 0, Config.AimFOV * 2)
    fovCircle.Position = UDim2.new(0.5, -Config.AimFOV, 0.5, -Config.AimFOV)

    -- retenção: mantém alvo atual se ainda válido
    if currentTarget and isAlive(currentTarget.Character) then
        local part = pickPart(currentTarget.Character)
        if part and isValidTarget(part) then
            currentPart = part
        else
            currentTarget, currentPart = nil, nil
        end
    else
        currentTarget, currentPart = nil, nil
    end

    if not currentPart then
        currentPart = findBestTarget()
        if currentPart then
            currentTarget = Players:GetPlayerFromCharacter(currentPart.Parent)
        end
    end

    if not currentPart then return end

    -- predição: usa AssemblyLinearVelocity do part
    local aimPos = currentPart.Position
    if Config.Predict and currentPart:IsA("BasePart") then
        local vel = currentPart.AssemblyLinearVelocity
        local dist = (aimPos - cam.CFrame.Position).Magnitude
        -- tempo estimado do projétil (~2000 studs/s como base — ajusta conforme a arma)
        local leadTime = math.clamp(dist / 2000, 0, 0.25)
        aimPos = aimPos + vel * leadTime
    end

    local desired = CFrame.new(cam.CFrame.Position, aimPos)
    -- lerp exponencial frame-independent: escala com dt
    local alpha = 1 - math.exp(-Config.AimSpeed * dt)
    if Config.Smooth then
        -- smoothstep: acelera no meio, desacelera no fim
        alpha = alpha * alpha * (3 - 2 * alpha)
    end
    cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(alpha, 0, 1))
end
RunService:BindToRenderStep("LunarAimbot", Enum.RenderPriority.Camera.Value + 1, aimStep)

-- ================= montagem =================
makeToggle("Aimbot", 50, function(s) Config.Aimbot = s end)
makeSlider("Aim FOV", 88, 10, 600, 120, function(v) Config.AimFOV = v end)
makeSlider("Aim Speed", 140, 1, 60, 12, function(v) Config.AimSpeed = v end)
makeCycle("Aim Part", 192, {"Head", "Nearest"}, "Head", function(v) Config.AimPart = v end)
makeToggle("Visible only", 230, function(s) Config.Visible = s end)
makeToggle("Predict", 264, function(s) Config.Predict = s end)
makeToggle("Smoothstep", 298, function(s) Config.Smooth = s end)
makeToggle("Noclip", 332, function(s) Config.Noclip = s end)
makeToggle("WallBang", 366, function(s)
    Config.WallBang = s
    if s then applyWallBangHook() end
end)

-- ================= unload =================
local unloadBtn = Instance.new("TextButton")
unloadBtn.Size = UDim2.new(1, -30, 0, 32)
unloadBtn.Position = UDim2.new(0, 15, 1, -42)
unloadBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
unloadBtn.Text = "UNLOAD"
unloadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
unloadBtn.Font = Enum.Font.GothamBold
unloadBtn.TextSize = 14
unloadBtn.BorderSizePixel = 0
unloadBtn.AutoButtonColor = false
unloadBtn.Parent = panel
Instance.new("UICorner", unloadBtn).CornerRadius = UDim.new(0, 6)

local function unload()
    if unloaded then return end
    unloaded = true
    pcall(function() RunService:UnbindFromRenderStep("LunarAimbot") end)
    for _, c in pairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    if gui then gui:Destroy() end
    if getgenv then getgenv().LunarHub = nil end
end
unloadBtn.MouseButton1Click:Connect(unload)

if getgenv then
    getgenv().LunarHub = { Unload = unload, Config = Config }
end
