-- AURA SOMBREROS (FE) - usa tus propios accesorios
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

-- Ajustes
local enabled = false
local speed, radius, height = 2, 6, 0
local MIN_R, MAX_R = 2, 40
local items = {}   -- {handle, target, a0, a1, ap, ao, weld = {Part0,Part1,C0,C1,Parent,Name}}
local conn

-- ================= GUI =================
local playerGui = lp:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("AuraSombreros")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AuraSombreros"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local FULL_H = 320
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(260, FULL_H)
frame.Position = UDim2.new(0.5, -130, 0.25, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(90, 160, 255)
stroke.Thickness = 2

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -70, 0, 32)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "🎩 AURA SOMBREROS"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true

local body = Instance.new("Frame", frame)
body.Size = UDim2.new(1, 0, 1, -32)
body.Position = UDim2.fromOffset(0, 32)
body.BackgroundTransparency = 1

local function mkBtn(parent, text, pos, size, color)
    local b = Instance.new("TextButton", parent)
    b.Text = text
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = color or Color3.fromRGB(60, 60, 90)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local status = Instance.new("TextLabel", body)
status.Size = UDim2.new(1, -20, 0, 36)
status.Position = UDim2.fromOffset(10, 236)
status.BackgroundTransparency = 1
status.Text = "Listo. Pulsa AURA: ON"
status.TextColor3 = Color3.fromRGB(180, 180, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left

-- ================= LÓGICA FE =================
local function release()
    -- Devuelve los accesorios al avatar
    if conn then conn:Disconnect() conn = nil end
    for _, it in ipairs(items) do
        pcall(function()
            if it.ap then it.ap:Destroy() end
            if it.ao then it.ao:Destroy() end
            if it.a0 then it.a0:Destroy() end
            if it.target then it.target:Destroy() end
            local h = it.handle
            if h and h.Parent and it.weld and it.weld.Part1 and it.weld.Part1.Parent then
                local w = Instance.new("Weld")
                w.Name = it.weld.Name
                w.Part0 = it.weld.Part0
                w.Part1 = it.weld.Part1
                w.C0 = it.weld.C0
                w.C1 = it.weld.C1
                w.Parent = h
            end
        end)
    end
    table.clear(items)
end

local function start()
    release()
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then status.Text = "❌ No hay personaje"; return false end

    pcall(function() sethiddenproperty(lp, "SimulationRadius", 1e9) end)
    pcall(function() lp.MaximumSimulationRadius = 1e9 end)

    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") then
            local handle = acc:FindFirstChild("Handle")
            if handle then
                local weld = handle:FindFirstChildWhichIsA("Weld") or handle:FindFirstChildWhichIsA("WeldConstraint")
                local info
                if weld and weld:IsA("Weld") then
                    info = {Name = weld.Name, Part0 = weld.Part0, Part1 = weld.Part1, C0 = weld.C0, C1 = weld.C1}
                end
                if weld then weld:Destroy() end

                handle.Massless = true
                handle.CanCollide = false

                local target = Instance.new("Part")
                target.Anchored = true
                target.CanCollide = false
                target.CanQuery = false
                target.CanTouch = false
                target.Transparency = 1
                target.Size = Vector3.new(0.2, 0.2, 0.2)
                target.CFrame = handle.CFrame
                target.Parent = workspace

                local a0 = Instance.new("Attachment", handle)
                local a1 = Instance.new("Attachment", target)

                local ap = Instance.new("AlignPosition")
                ap.Attachment0 = a0
                ap.Attachment1 = a1
                ap.MaxForce = math.huge
                ap.MaxVelocity = math.huge
                ap.Responsiveness = 200
                ap.RigidityEnabled = false
                ap.Parent = handle

                local ao = Instance.new("AlignOrientation")
                ao.Attachment0 = a0
                ao.Attachment1 = a1
                ao.MaxTorque = math.huge
                ao.Responsiveness = 200
                ao.RigidityEnabled = false
                ao.Parent = handle

                table.insert(items, {handle = handle, target = target, a0 = a0, a1 = a1, ap = ap, ao = ao, weld = info})
            end
        end
    end

    if #items == 0 then
        status.Text = "❌ No llevas accesorios puestos"
        return false
    end

    status.Text = "✅ " .. #items .. " accesorios en órbita"
    conn = RunService.RenderStepped:Connect(function()
        local c = lp.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        if not r then return end
        local n = #items
        local t = tick() * speed
        for i, it in ipairs(items) do
            local a = t + (i - 1) * (math.pi * 2 / n)
            local pos = r.Position + Vector3.new(math.cos(a) * radius, height + math.sin(t * 2 + i) * 0.5, math.sin(a) * radius)
            it.target.CFrame = CFrame.new(pos) * CFrame.Angles(0, -a, 0)
        end
    end)
    return true
end

-- Botones
local minBtn = mkBtn(frame, "-", UDim2.new(1, -62, 0, 5), UDim2.fromOffset(24, 22))
local closeBtn = mkBtn(frame, "X", UDim2.new(1, -32, 0, 5), UDim2.fromOffset(24, 22), Color3.fromRGB(170, 50, 50))
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    minBtn.Text = minimized and "+" or "-"
    frame.Size = minimized and UDim2.fromOffset(260, 32) or UDim2.fromOffset(260, FULL_H)
end)
closeBtn.MouseButton1Click:Connect(function()
    release()
    gui:Destroy()
end)

local toggle = mkBtn(body, "AURA: OFF", UDim2.fromOffset(10, 8), UDim2.new(0.5, -15, 0, 34), Color3.fromRGB(170, 50, 50))
local function setEnabled(v)
    if v then
        if not start() then v = false end
    else
        release()
        status.Text = "Detenido. Accesorios devueltos."
    end
    enabled = v
    toggle.Text = enabled and "AURA: ON" or "AURA: OFF"
    toggle.BackgroundColor3 = enabled and Color3.fromRGB(40, 150, 70) or Color3.fromRGB(170, 50, 50)
end
toggle.MouseButton1Click:Connect(function() setEnabled(not enabled) end)

local stopBtn = mkBtn(body, "⏹ STOP", UDim2.new(0.5, 5, 0, 8), UDim2.new(0.5, -15, 0, 34), Color3.fromRGB(200, 120, 20))
stopBtn.MouseButton1Click:Connect(function() setEnabled(false) end)

-- Barra de distancia
local distLbl = Instance.new("TextLabel", body)
distLbl.Size = UDim2.new(1, -20, 0, 20)
distLbl.Position = UDim2.fromOffset(10, 52)
distLbl.BackgroundTransparency = 1
distLbl.TextColor3 = Color3.new(1, 1, 1)
distLbl.Font = Enum.Font.Gotham
distLbl.TextSize = 13
distLbl.TextXAlignment = Enum.TextXAlignment.Left

local track = Instance.new("Frame", body)
track.Size = UDim2.new(1, -30, 0, 10)
track.Position = UDim2.fromOffset(15, 82)
track.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
track.BorderSizePixel = 0
Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

local fill = Instance.new("Frame", track)
fill.BackgroundColor3 = Color3.fromRGB(90, 160, 255)
fill.BorderSizePixel = 0
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame", track)
knob.Size = UDim2.fromOffset(20, 20)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.BackgroundColor3 = Color3.new(1, 1, 1)
knob.BorderSizePixel = 0
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local function updateSlider()
    local p = (radius - MIN_R) / (MAX_R - MIN_R)
    fill.Size = UDim2.new(p, 0, 1, 0)
    knob.Position = UDim2.new(p, 0, 0.5, 0)
    distLbl.Text = "Distancia: " .. string.format("%.1f", radius)
end
updateSlider()

local sliding = false
local function setFromX(x)
    local p = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
    radius = math.floor((MIN_R + p * (MAX_R - MIN_R)) * 10 + 0.5) / 10
    updateSlider()
end
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
track.InputBegan:Connect(function(i) if isPress(i) then sliding = true; setFromX(i.Position.X) end end)
knob.InputBegan:Connect(function(i) if isPress(i) then sliding = true end end)

local function control(label, y, get, set, step, min, max)
    local lbl = Instance.new("TextLabel", body)
    lbl.Size = UDim2.new(1, -110, 0, 30)
    lbl.Position = UDim2.fromOffset(10, y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local function refresh() lbl.Text = label .. ": " .. tostring(get()) end
    refresh()
    local minus = mkBtn(body, "-", UDim2.new(1, -90, 0, y), UDim2.fromOffset(36, 30))
    local plus = mkBtn(body, "+", UDim2.new(1, -48, 0, y), UDim2.fromOffset(36, 30))
    minus.MouseButton1Click:Connect(function() set(math.clamp(math.round((get() - step) * 10) / 10, min, max)); refresh() end)
    plus.MouseButton1Click:Connect(function() set(math.clamp(math.round((get() + step) * 10) / 10, min, max)); refresh() end)
end
control("Velocidad", 112, function() return speed end, function(v) speed = v end, 0.5, 0.5, 20)
control("Altura", 150, function() return height end, function(v) height = v end, 0.5, -3, 10)

-- Arrastrar menú desde el título
local dragging, dragStart, startPos
title.InputBegan:Connect(function(i)
    if isPress(i) then dragging, dragStart, startPos = true, i.Position, frame.Position end
end)
UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        if sliding then
            setFromX(i.Position.X)
        elseif dragging then
            local d = i.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end
end)
UIS.InputEnded:Connect(function(i)
    if isPress(i) then dragging = false; sliding = false end
end)

-- Si reapareces, se apaga solo
lp.CharacterAdded:Connect(function()
    if enabled then
        task.wait(1)
        setEnabled(false)
    end
end)
