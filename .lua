local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local plr = Players.LocalPlayer

local POTENCIA = 10000
local RADIO = 6
local PUNCH_ID = "rbxassetid://126531727201167"

local PACK = {
	idle  = "101828715237922",
	walk  = "102377850283966",
	run   = "107608822101813",
	jump  = "90638445294129",
	fall  = "138086655504367",
	climb = "118995157306049",
	swim  = "101968922120766",
}

local activo = false
local fighter = false
local originales = {}
local punchAnim, punchTrack
local enCooldown = false
local contador = 0

local vieja = plr.PlayerGui:FindFirstChild("TouchFlingGui")
if vieja then vieja:Destroy() end

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "TouchFlingGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = plr.PlayerGui

local marco = Instance.new("Frame")
marco.Size = UDim2.fromOffset(150, 160)
marco.Position = UDim2.new(0.34, 0, 0.34, 0)
marco.BackgroundColor3 = Color3.new()
marco.BorderSizePixel = 2
marco.BorderColor3 = Color3.new(1, 1, 1)
marco.Active = true
marco.Parent = gui

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, 0, 0.2, 0)
titulo.BackgroundTransparency = 1
titulo.Font = Enum.Font.SourceSans
titulo.Text = "Touch Fling"
titulo.TextColor3 = Color3.new(1, 1, 1)
titulo.TextScaled = true
titulo.Parent = marco

local botonFling = Instance.new("TextButton")
botonFling.Size = UDim2.new(0.85, 0, 0.2, 0)
botonFling.Position = UDim2.new(0.075, 0, 0.26, 0)
botonFling.BackgroundColor3 = Color3.new()
botonFling.BorderSizePixel = 2
botonFling.BorderColor3 = Color3.new(1, 1, 1)
botonFling.Font = Enum.Font.SourceSans
botonFling.Text = "OFF"
botonFling.TextColor3 = Color3.new(1, 1, 1)
botonFling.TextScaled = true
botonFling.Parent = marco

local botonFighter = Instance.new("TextButton")
botonFighter.Size = UDim2.new(0.85, 0, 0.2, 0)
botonFighter.Position = UDim2.new(0.075, 0, 0.53, 0)
botonFighter.BackgroundColor3 = Color3.new()
botonFighter.BorderSizePixel = 2
botonFighter.BorderColor3 = Color3.new(1, 1, 1)
botonFighter.Font = Enum.Font.SourceSans
botonFighter.Text = "FIGHTER: OFF"
botonFighter.TextColor3 = Color3.new(1, 1, 1)
botonFighter.TextScaled = true
botonFighter.Parent = marco

local estado = Instance.new("TextLabel")
estado.Size = UDim2.new(1, 0, 0.12, 0)
estado.Position = UDim2.new(0, 0, 0.88, 0)
estado.BackgroundTransparency = 1
estado.Font = Enum.Font.Code
estado.Text = "cargando..."
estado.TextColor3 = Color3.fromRGB(255, 200, 60)
estado.TextScaled = true
estado.Parent = marco

local function log(t)
	estado.Text = t
end

-- arrastre
local arrastrando, inicio, posInicial
marco.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		arrastrando, inicio, posInicial = true, i.Position, marco.Position
	end
end)
UIS.InputChanged:Connect(function(i)
	if arrastrando and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - inicio
		marco.Position = UDim2.new(posInicial.X.Scale, posInicial.X.Offset + d.X, posInicial.Y.Scale, posInicial.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		arrastrando = false
	end
end)

-- ================= utilidades =================
local function hrp()
	local c = plr.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function animadorSeguro()
	local c = plr.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h then return nil end
	local a = h:FindFirstChildOfClass("Animator")
	if not a then
		a = Instance.new("Animator")
		a.Parent = h
	end
	return a
end

-- ================= pack =================
local function recargarAnimate()
	local c = plr.Character
	local animate = c and c:FindFirstChild("Animate")
	if not animate then return false end
	local copia = animate:Clone()
	animate:Destroy()
	copia.Parent = c
	return true
end

local function aplicarPack()
	local c = plr.Character
	local animate = c and c:FindFirstChild("Animate")
	if not animate then
		log("sin Animate")
		return
	end
	for nombre, id in pairs(PACK) do
		local carpeta = animate:FindFirstChild(nombre)
		if carpeta then
			for _, sv in ipairs(carpeta:GetChildren()) do
				if sv:IsA("StringValue") then
					if not originales[sv] then
						originales[sv] = sv.Value
					end
					sv.Value = "rbxassetid://" .. id
				end
			end
		end
	end
	recargarAnimate()
	log("pack ON")
end

local function quitarPack()
	local c = plr.Character
	local animate = c and c:FindFirstChild("Animate")
	for sv, original in pairs(originales) do
		if sv.Parent then
			sv.Value = original
		end
	end
	originales = {}
	if animate then
		recargarAnimate()
	end
	log("pack OFF")
end

-- ================= emote =================
local function cargarPunch()
	local a = animadorSeguro()
	if not a then
		log("sin Animator")
		return
	end

	if punchAnim then punchAnim:Destroy() end
	punchAnim = Instance.new("Animation")
	punchAnim.AnimationId = PUNCH_ID
	punchAnim.Parent = a

	pcall(function()
		ContentProvider:PreloadAsync({ punchAnim })
	end)

	local ok, track = pcall(function()
		return a:LoadAnimation(punchAnim)
	end)
	if not ok or not track then
		log("emote no carga")
		return
	end

	track.Priority = Enum.AnimationPriority.Action4
	track.Looped = false

	local t = 0
	while track.Length == 0 and t < 5 do
		task.wait(0.1)
		t = t + 0.1
	end

	if track.Length == 0 then
		log("asset bloqueado")
		punchTrack = nil
		return
	end

	punchTrack = track
	log("listo")
end

local function golpear()
	if enCooldown or not punchTrack then return end
	enCooldown = true
	task.delay(1.8, function() enCooldown = false end)

	punchTrack:Play(0.08, 1, 1.3)
	task.delay(1.4, function()
		if punchTrack and punchTrack.IsPlaying then
			punchTrack:Stop(0.15)
		end
	end)
end

-- ================= detección =================
local function revisarCerca()
	local h = hrp()
	if not h then return end
	local pos = h.Position
	for _, otro in ipairs(Players:GetPlayers()) do
		if otro ~= plr then
			local oc = otro.Character
			local oh = oc and oc:FindFirstChild("HumanoidRootPart")
			if oh and oc:FindFirstChildOfClass("Humanoid") and (oh.Position - pos).Magnitude <= RADIO then
				golpear()
				return
			end
		end
	end
end

local function conectarTouch()
	local h = hrp()
	if not h then return end
	h.Touched:Connect(function(parte)
		if not activo then return end
		local modelo = parte:FindFirstAncestorOfClass("Model")
		if not modelo or modelo == plr.Character then return end
		if not Players:GetPlayerFromCharacter(modelo) then return end
		golpear()
	end)
end

-- ================= respawn =================
plr.CharacterAdded:Connect(function(c)
	task.wait(0.7)
	cargarPunch()
	conectarTouch()
	if fighter then
		task.wait(0.5)
		aplicarPack()
	end
end)

-- ================= toggles =================
local function cambiarFling()
	activo = not activo
	botonFling.Text = activo and "ON" or "OFF"
	if not activo and punchTrack and punchTrack.IsPlaying then
		punchTrack:Stop(0.2)
	end
end

local function cambiarFighter()
	fighter = not fighter
	botonFighter.Text = fighter and "FIGHTER: ON" or "FIGHTER: OFF"
	if fighter then
		aplicarPack()
	else
		quitarPack()
	end
end

botonFling.MouseButton1Click:Connect(cambiarFling)
botonFighter.MouseButton1Click:Connect(cambiarFighter)
UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.F then cambiarFling() end
	if i.KeyCode == Enum.KeyCode.G then cambiarFighter() end
end)

-- ================= loop =================
task.spawn(function()
	while task.wait() do
		if activo then
			contador = contador + 1
			if contador % 3 == 0 then
				revisarCerca()
			end

			local h = hrp()
			if h then
				local v = h.AssemblyLinearVelocity
				h.AssemblyLinearVelocity = v * POTENCIA + Vector3.new(0, 10000, 0)
				RunService.RenderStepped:Wait()
				h = hrp()
				if h then
					h.AssemblyLinearVelocity = v
					RunService.Stepped:Wait()
					h = hrp()
					if h then h.AssemblyLinearVelocity = v + Vector3.new(0, 0.1, 0) end
				end
			end
		end
	end
end)

if humanoid and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
	local h = plr.Character:FindFirstChildOfClass("Humanoid")
	if h.RigType ~= Enum.HumanoidRigType.R15 then
		log("aviso: R6")
	end
end

cargarPunch()
conectarTouch()
