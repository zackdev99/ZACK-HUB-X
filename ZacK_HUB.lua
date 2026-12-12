-- ZacK HUB v3 | Feito por Isack Gabriel e Claude
local USE_GEN2 = true
local Rayfield
local G2 = USE_GEN2 and loadstring(game:HttpGet("https://sirius.menu/gen2"))()
if G2 then
	-- camada de compatibilidade: traduz a API antiga do Rayfield para o Gen2
	local gw
	Rayfield = {}
	function Rayfield:CreateWindow(c)
		gw = G2:CreateWindow({name = c.Name, subtitle = c.LoadingSubtitle, sidebarLayout = true})
		local W = {}
		function W:CreateTab(name)
			local gt = gw:CreateTab({name = name})
			local T = {}
			local Dummy = {Set = function() end, Refresh = function() end, Destroy = function() end}
			local function mkEl(kind, ename, fn)
				local ok, r = pcall(fn)
				if ok then return r or Dummy end
				local msg = "[" .. name .. "] " .. kind .. " '" .. tostring(ename) .. "': " .. tostring(r)
				warn(msg)
				if gw.Notify then gw:Notify({title = "Erro no Gen2", content = msg, duration = 8}) end
				return Dummy
			end
			function T:CreateSection(n) return mkEl("Section", n, function() return gt:CreateSection({name = n}) end) end
			function T:CreateLabel(t)
				local h = mkEl("Text", t, function() return gt:CreateText({text = t}) end)
				return {Set = function(_, s) h:Set(tostring(s)) end}
			end
			function T:CreateStat(c)
				return mkEl("Stat", c.Name, function()
					return gt:CreateStat({name = c.Name, value = c.Value, changeMode = "absolute"})
				end)
			end
			function T:CreateButton(c) return mkEl("Button", c.Name, function() return gt:CreateButton({name = c.Name, callback = c.Callback}) end) end
			function T:CreateToggle(c)
				return mkEl("Toggle", c.Name, function() return gt:CreateToggle({name = c.Name, value = c.CurrentValue, forgetState = true, callback = c.Callback}) end)
			end
			function T:CreateSlider(c)
				return mkEl("Slider", c.Name, function()
					return gt:CreateSlider({name = c.Name, range = c.Range, increment = c.Increment, value = c.CurrentValue, suffix = c.Suffix, forgetState = true, callback = function(v) c.Callback(v) end})
				end)
			end
			function T:CreateDropdown(c)
				return mkEl("Dropdown", c.Name, function()
					return gt:CreateDropdown({name = c.Name, options = c.Options, value = c.CurrentOption, multiSelect = c.MultipleOptions, forgetState = true,
						callback = function(s)
							if type(s) ~= "table" then s = {s} end
							c.Callback(s)
						end})
				end)
			end
			function T:CreateInput(c)
				return mkEl("Input", c.Name, function()
					return gt:CreateInput({name = c.Name, value = c.CurrentValue or "", placeholder = c.PlaceholderText, forgetState = true, callback = c.Callback})
				end)
			end
			function T:CreateColorPicker(c)
				return mkEl("ColorPicker", c.Name, function()
					return gt:CreateColorPicker({name = c.Name, color = c.Color, forgetState = true, callback = function(col) c.Callback(col) end})
				end)
			end
			return T
		end
		return W
	end
	function Rayfield:Notify(c)
		gw:Notify({title = c.Title, content = c.Content, duration = c.Duration})
	end
	function Rayfield:Destroy() gw:Unload() end
	function Rayfield:ChangeTheme(n) gw:ChangeTheme(n) end
else
	Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end
local ZK_ok, ZK_err = xpcall(function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Window = Rayfield:CreateWindow({
	Name = "ZacK HUB",
	LoadingTitle = "ZacK HUB",
	LoadingSubtitle = "by ZacK",
	ConfigurationSaving = {Enabled = false},
	KeySystem = false
})
local State = {
	CustomFOV = false, FOV = 70,
	NoFall = false,
	WaterWalk = false,
	Fullbright = false,
	NoFog = false,
	AntiAFK = false,
	Aimbot = false, AimFOV = 150, AimSmooth = 0.25, AimPart = "Head",
	AimTeamCheck = false, ShowFOV = false, AimWallCheck = false,
	AimTrigger = "Botão na tela",
	ESP = false, ESPTeam = false, ESPName = false, ESPDist = false,
	ESPHealth = false, ESPTracer = false, ESPHighlight = false, ESPBox = false,
	ESPColor = Color3.fromRGB(255, 60, 60), ESPMaxDist = 2000,
	ESPTextSize = 11, TracerOrigin = "Baixo",
	Fly = false, FlySpeed = 60,
	Speed = false, SpeedValue = 20,
	InfJump = false, JumpVel = 55,
	Noclip = false,
	SelectedPlayer = nil,
}
local function getChar() return LocalPlayer.Character end
local function getHRP()
	local c = getChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function rname()
	return (HttpService:GenerateGUID(false):gsub("-", "")):sub(1, 12)
end
local function safeParent(gui)
	pcall(function()
		if syn and syn.protect_gui then
			syn.protect_gui(gui)
		elseif protect_gui then
			protect_gui(gui)
		end
	end)
	local ok = pcall(function()
		gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not ok or not gui.Parent then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end
local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local ESPGui = mk("ScreenGui", {
	Name = rname(), ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 997
}, nil)
safeParent(ESPGui)
local ToolGui = mk("ScreenGui", {
	Name = rname(), ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999
}, nil)
safeParent(ToolGui)
local TabMain = Window:CreateTab("PRINCIPAL", 4483362458)
TabMain:CreateSection("Câmera")
TabMain:CreateToggle({
	Name = "Custom FOV",
	CurrentValue = false,
	Flag = "CustomFOV",
	Callback = function(v)
		State.CustomFOV = v
		if not v then Camera.FieldOfView = 70 end
	end
})
TabMain:CreateSlider({
	Name = "Valor do FOV",
	Range = {30, 120},
	Increment = 1,
	Suffix = "°",
	CurrentValue = 70,
	Flag = "FOVValue",
	Callback = function(v) State.FOV = v end
})
TabMain:CreateSection("Proteção / Mundo")
TabMain:CreateToggle({
	Name = "No Fall Damage",
	CurrentValue = false,
	Flag = "NoFall",
	Callback = function(v) State.NoFall = v end
})
TabMain:CreateToggle({
	Name = "Walk on Water (andar na água)",
	CurrentValue = false,
	Flag = "WaterWalk",
	Callback = function(v) State.WaterWalk = v end
})
local OrigLight = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient = Lighting.Ambient,
	FogEnd = Lighting.FogEnd,
	FogStart = Lighting.FogStart,
}
TabMain:CreateToggle({
	Name = "Fullbright",
	CurrentValue = false,
	Flag = "Fullbright",
	Callback = function(v)
		State.Fullbright = v
		if not v then
			Lighting.Brightness = OrigLight.Brightness
			Lighting.ClockTime = OrigLight.ClockTime
			Lighting.GlobalShadows = OrigLight.GlobalShadows
			Lighting.Ambient = OrigLight.Ambient
		end
	end
})
TabMain:CreateToggle({
	Name = "Remover Neblina",
	CurrentValue = false,
	Flag = "NoFog",
	Callback = function(v)
		State.NoFog = v
		if not v then
			Lighting.FogEnd = OrigLight.FogEnd
			Lighting.FogStart = OrigLight.FogStart
		end
	end
})
TabMain:CreateButton({
	Name = "FPS Boost",
	Callback = function()
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		Lighting.GlobalShadows = false
		for _, v in ipairs(Workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
				or v:IsA("Fire") or v:IsA("Sparkles") then
				v.Enabled = false
			end
		end
		Rayfield:Notify({Title = "ZacK HUB", Content = "FPS Boost aplicado.", Duration = 3})
	end
})
TabMain:CreateSection("Utilidades")
TabMain:CreateToggle({
	Name = "Anti-AFK",
	CurrentValue = false,
	Flag = "AntiAFK",
	Callback = function(v) State.AntiAFK = v end
})
LocalPlayer.Idled:Connect(function()
	if State.AntiAFK then
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end
end)
TabMain:CreateButton({
	Name = "Rejoin (reentrar no servidor)",
	Callback = function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end
})
TabMain:CreateButton({
	Name = "Server Hop (trocar de servidor)",
	Callback = function()
		local ok, data = pcall(function()
			return HttpService:JSONDecode(game:HttpGet(
				"https://games.roblox.com/v1/games/" .. game.PlaceId ..
				"/servers/Public?sortOrder=Asc&limit=100"))
		end)
		if ok and data and data.data then
			for _, s in ipairs(data.data) do
				if s.id ~= game.JobId and s.playing < s.maxPlayers then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
					return
				end
			end
		end
		Rayfield:Notify({Title = "ZacK HUB", Content = "Nenhum servidor encontrado.", Duration = 3})
	end
})
TabMain:CreateButton({
	Name = "Copiar JobId",
	Callback = function()
		if setclipboard then setclipboard(game.JobId) end
	end
})
TabMain:CreateButton({
	Name = "Fechar ZacK HUB",
	Callback = function()
		pcall(function() RunService:UnbindFromRenderStep("ZacKAimbot") end)
		pcall(function() RunService:UnbindFromRenderStep("ZacKESP") end)
		ESPGui:Destroy()
		ToolGui:Destroy()
		Rayfield:Destroy()
	end
})
local HUD = {
	Lock = false, Rainbow = false, Preview = false, Size = 64, Moved = false,
	Color = Color3.fromRGB(255, 60, 60), Pos = {}, List = {}, Defs = {}, File = "ZacK_HUD.json",
}
local canFile = writefile ~= nil and readfile ~= nil and isfile ~= nil
if canFile and isfile(HUD.File) then
	local ok, d = pcall(function() return HttpService:JSONDecode(readfile(HUD.File)) end)
	if ok and type(d) == "table" then
		HUD.Pos = type(d.pos) == "table" and d.pos or {}
		HUD.Lock = d.lock == true
		HUD.Rainbow = d.rainbow == true
		HUD.Size = tonumber(d.size) or 64
		if type(d.color) == "table" then HUD.Color = Color3.fromRGB(d.color[1] or 255, d.color[2] or 60, d.color[3] or 60) end
	end
end
local function hudSave()
	if not canFile then return end
	local c = HUD.Color
	writefile(HUD.File, HttpService:JSONEncode({
		pos = HUD.Pos, lock = HUD.Lock, rainbow = HUD.Rainbow, size = HUD.Size,
		color = {math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)},
	}))
end
local function hudStyle(b)
	b.Size = UDim2.fromOffset(HUD.Size, HUD.Size)
	b.BackgroundColor3 = Color3.new(0, 0, 0)
	b.BackgroundTransparency = 0
	b.Font = Enum.Font.GothamBlack
	b.TextSize = math.floor(HUD.Size * 0.27)
	local c = b:FindFirstChildOfClass("UICorner")
	if c then c.CornerRadius = UDim.new(0.22, 0) end
	local st = b:FindFirstChildOfClass("UIStroke")
	if st then st.Thickness = 3 st.Color = HUD.Color end
end
local function hudAttach(b, key, dx, dy)
	HUD.Defs[key] = UDim2.new(dx, 0, dy, 0)
	local sp = HUD.Pos[key]
	b.Position = sp and UDim2.new(sp[1], sp[2], sp[3], sp[4]) or HUD.Defs[key]
	hudStyle(b)
	table.insert(HUD.List, {btn = b, key = key})
	local dragging, startIn, startPos = false, nil, nil
	b.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		HUD.Moved = false
		if HUD.Lock then return end
		dragging, startIn, startPos = true, i.Position, b.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				dragging = false
				if HUD.Moved then
					local p = b.Position
					HUD.Pos[key] = {p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset}
					hudSave()
				end
			end
		end)
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - startIn
			if d.Magnitude > 8 then HUD.Moved = true end
			if HUD.Moved then
				b.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end
	end)
end
local function hudColorAll(col)
	for _, e in ipairs(HUD.List) do
		local st = e.btn:FindFirstChildOfClass("UIStroke")
		if st then st.Color = col end
	end
end
RunService.Heartbeat:Connect(function()
	if HUD.Rainbow then hudColorAll(Color3.fromHSV((tick() * 0.4) % 1, 1, 1)) end
end)
TabMain:CreateSection("HUD dos botões (UP / DOWN / AIM)")
TabMain:CreateToggle({
	Name = "Modo configurar (mostrar todos os botões)",
	CurrentValue = false,
	Flag = "HudPreview",
	Callback = function(v) HUD.Preview = v end
})
TabMain:CreateToggle({
	Name = "Fixar botões (travar posição)",
	CurrentValue = HUD.Lock,
	Flag = "HudLock",
	Callback = function(v) HUD.Lock = v hudSave() end
})
TabMain:CreateColorPicker({
	Name = "Cor da borda dos botões",
	Color = HUD.Color,
	Flag = "HudColor",
	Callback = function(c)
		HUD.Color = c
		if not HUD.Rainbow then hudColorAll(c) end
		hudSave()
	end
})
TabMain:CreateToggle({
	Name = "Borda Rainbow",
	CurrentValue = HUD.Rainbow,
	Flag = "HudRainbow",
	Callback = function(v)
		HUD.Rainbow = v
		if not v then hudColorAll(HUD.Color) end
		hudSave()
	end
})
TabMain:CreateSlider({
	Name = "Tamanho dos botões",
	Range = {44, 110},
	Increment = 2,
	Suffix = " px",
	CurrentValue = HUD.Size,
	Flag = "HudSize",
	Callback = function(v)
		HUD.Size = v
		for _, e in ipairs(HUD.List) do hudStyle(e.btn) end
		if HUD.Rainbow == false then hudColorAll(HUD.Color) end
		hudSave()
	end
})
TabMain:CreateButton({
	Name = "Resetar posições dos botões",
	Callback = function()
		HUD.Pos = {}
		for _, e in ipairs(HUD.List) do e.btn.Position = HUD.Defs[e.key] end
		hudSave()
	end
})
TabMain:CreateSection("Tema da janela")
TabMain:CreateDropdown({
	Name = "Tema (muda na hora)",
	Options = {"default", "cobalt", "ember", "amethyst", "frost", "rose"},
	CurrentOption = {"default"},
	MultipleOptions = false,
	Flag = "ZKTheme",
	Callback = function(opt)
		local n = type(opt) == "table" and opt[1] or opt
		if USE_GEN2 and G2 and n then Rayfield:ChangeTheme(n) end
	end
})
TabMain:CreateSection("Créditos")
TabMain:CreateLabel("Feito por Isack Gabriel e Claude")
local WaterPart = Instance.new("Part")
WaterPart.Name = "ZK_" .. HttpService:GenerateGUID(false):sub(1, 6)
WaterPart.Size = Vector3.new(14, 1, 14)
WaterPart.Anchored = true
WaterPart.CanCollide = true
WaterPart.Transparency = 1
WaterPart.CanQuery = false
WaterPart.CanTouch = false
local waterParams = RaycastParams.new()
waterParams.IgnoreWater = false
waterParams.FilterType = Enum.RaycastFilterType.Exclude
local fallParams = RaycastParams.new()
fallParams.FilterType = Enum.RaycastFilterType.Exclude
RunService.Stepped:Connect(function()
	local hrp = getHRP()
	local char = getChar()
	if State.WaterWalk and hrp and char then
		waterParams.FilterDescendantsInstances = {char, WaterPart}
		local res = Workspace:Raycast(hrp.Position + Vector3.new(0, 4, 0), Vector3.new(0, -40, 0), waterParams)
		if res and res.Material == Enum.Material.Water then
			WaterPart.CFrame = CFrame.new(res.Position.X, res.Position.Y - 0.5, res.Position.Z)
			WaterPart.Parent = Workspace
		else
			WaterPart.Parent = nil
		end
	else
		WaterPart.Parent = nil
	end
	if State.NoFall and hrp and char then
		local vel = hrp.AssemblyLinearVelocity
		if vel.Y < -45 then
			fallParams.FilterDescendantsInstances = {char}
			local res = Workspace:Raycast(hrp.Position, Vector3.new(0, -14, 0), fallParams)
			if res then
				hrp.AssemblyLinearVelocity = Vector3.new(vel.X, -22, vel.Z)
			end
		end
	end
end)
RunService.RenderStepped:Connect(function()
	Camera = Workspace.CurrentCamera
	if State.CustomFOV then Camera.FieldOfView = State.FOV end
	if State.Fullbright then
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(178, 178, 178)
	end
	if State.NoFog then
		Lighting.FogEnd = 9e9
		Lighting.FogStart = 9e9
	end
end)
local function WrapDD(tab, cfg)
	local w = {broken = false, last = 0}
	w.obj = tab:CreateDropdown(cfg)
	local function rebuild(opts, cur)
		pcall(function() w.obj:Destroy() end)
		cfg.Options = opts
		cfg.CurrentOption = cur or {}
		w.obj = tab:CreateDropdown(cfg)
	end
	function w:Refresh(opts)
		if self.broken then
			if tick() - self.last < 1 then return end
			self.last = tick()
			return rebuild(opts, {})
		end
		local ok = pcall(function() self.obj:Refresh(opts) end)
		if not ok then self.broken = true; self.last = tick(); rebuild(opts, {}) end
	end
	function w:Set(cur)
		if self.broken then return rebuild(cfg.Options, cur) end
		local ok = pcall(function() self.obj:Set(cur) end)
		if not ok then self.broken = true; rebuild(cfg.Options, cur) end
	end
	return w
end
local TabAim = Window:CreateTab("AIMBOT", 4483362458)
TabAim:CreateSection("Aimbot")
TabAim:CreateToggle({
	Name = "Ativar Aimbot",
	CurrentValue = false,
	Flag = "AimbotToggle",
	Callback = function(v) State.Aimbot = v end
})
TabAim:CreateDropdown({
	Name = "Gatilho",
	Options = {"Botão na tela", "Sempre ativo"},
	CurrentOption = {"Botão na tela"},
	MultipleOptions = false,
	Flag = "AimTrigger",
	Callback = function(opt)
		State.AimTrigger = type(opt) == "table" and opt[1] or opt
	end
})
TabAim:CreateToggle({
	Name = "Checar Time (ignorar aliados)",
	CurrentValue = false,
	Flag = "AimTeam",
	Callback = function(v) State.AimTeamCheck = v end
})
TabAim:CreateToggle({
	Name = "Wall Check (ignorar alvos atrás de parede)",
	CurrentValue = false,
	Flag = "AimWall",
	Callback = function(v) State.AimWallCheck = v end
})
TabAim:CreateSection("Filtro de jogadores")
State.AimIgnore = {}
State.AimIgnoreFriends = false
local function aimNames()
	local names = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then table.insert(names, plr.Name) end
	end
	if #names == 0 then table.insert(names, "(ninguém)") end
	return names
end
local AimIgnoreDD = WrapDD(TabAim, {
	Name = "Não mirar nesses jogadores",
	Options = aimNames(),
	CurrentOption = {},
	MultipleOptions = true,
	Flag = "AimIgnore",
	Callback = function(opts)
		State.AimIgnore = {}
		if type(opts) == "table" then
			for _, n in ipairs(opts) do State.AimIgnore[n] = true end
		elseif type(opts) == "string" then
			State.AimIgnore[opts] = true
		end
	end
})
local function refreshAimIgnore()
	AimIgnoreDD:Refresh(aimNames())
	local keep = {}
	for n in pairs(State.AimIgnore) do
		if Players:FindFirstChild(n) then
			table.insert(keep, n)
		else
			State.AimIgnore[n] = nil
		end
	end
	AimIgnoreDD:Set(keep)
end
TabAim:CreateButton({
	Name = "Atualizar lista de jogadores",
	Callback = refreshAimIgnore
})
TabAim:CreateButton({
	Name = "Limpar filtro (mirar em todos)",
	Callback = function()
		State.AimIgnore = {}
		AimIgnoreDD:Set({})
	end
})
local FriendCache = {}
local function cacheFriend(plr)
	task.spawn(function()
		local ok, res = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, plr.UserId)
		FriendCache[plr.UserId] = ok and res or false
	end)
end
TabAim:CreateToggle({
	Name = "Não mirar em amigos",
	CurrentValue = false,
	Flag = "AimIgnoreFriends",
	Callback = function(v)
		State.AimIgnoreFriends = v
		if v then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and FriendCache[plr.UserId] == nil then cacheFriend(plr) end
			end
		end
	end
})
Players.PlayerAdded:Connect(function(plr)
	if State.AimIgnoreFriends then cacheFriend(plr) end
	refreshAimIgnore()
end)
Players.PlayerRemoving:Connect(function()
	task.wait(0.2)
	refreshAimIgnore()
end)
TabAim:CreateSection("Mira")
TabAim:CreateDropdown({
	Name = "Parte do Alvo",
	Options = {"Head", "HumanoidRootPart", "UpperTorso", "Torso"},
	CurrentOption = {"Head"},
	MultipleOptions = false,
	Flag = "AimPart",
	Callback = function(opt)
		State.AimPart = type(opt) == "table" and opt[1] or opt
	end
})
TabAim:CreateSlider({
	Name = "Tamanho do FOV",
	Range = {50, 400},
	Increment = 5,
	Suffix = "px",
	CurrentValue = 150,
	Flag = "AimFOV",
	Callback = function(v) State.AimFOV = v end
})
TabAim:CreateSlider({
	Name = "Suavidade (menor = mais suave)",
	Range = {1, 100},
	Increment = 1,
	Suffix = "%",
	CurrentValue = 25,
	Flag = "AimSmooth",
	Callback = function(v) State.AimSmooth = v / 100 end
})
TabAim:CreateToggle({
	Name = "Mostrar círculo do FOV",
	CurrentValue = false,
	Flag = "ShowFOV",
	Callback = function(v) State.ShowFOV = v end
})
local FOVFrame = mk("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
}, ToolGui)
mk("UICorner", {CornerRadius = UDim.new(1, 0)}, FOVFrame)
mk("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1.5}, FOVFrame)
local AimHeld = false
local AimBtn = mk("TextButton", {
	Size = UDim2.fromOffset(70, 70),
	Position = UDim2.new(0.8, 0, 0.45, 0),
	BackgroundColor3 = Color3.fromRGB(25, 25, 25),
	BackgroundTransparency = 0.2,
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	Text = "AIM\nOFF",
	Visible = false,
}, ToolGui)
mk("UICorner", {CornerRadius = UDim.new(1, 0)}, AimBtn)
mk("UIStroke", {Color = Color3.fromRGB(255, 60, 60), Thickness = 2}, AimBtn)
hudAttach(AimBtn, "aim", 0.8, 0.45)
AimBtn.Activated:Connect(function()
	if HUD.Moved then return end
	AimHeld = not AimHeld
	AimBtn.Text = AimHeld and "AIM\nON" or "AIM\nOFF"
	AimBtn.TextColor3 = AimHeld and Color3.fromRGB(80, 255, 120) or Color3.new(1, 1, 1)
end)
local function isEnemy(plr)
	if plr == LocalPlayer then return false end
	if State.AimIgnore[plr.Name] then return false end
	if State.AimIgnoreFriends and FriendCache[plr.UserId] then return false end
	if State.AimTeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team then
		return false
	end
	return true
end
local wallParams = RaycastParams.new()
wallParams.FilterType = Enum.RaycastFilterType.Exclude
local function isVisible(part)
	wallParams.FilterDescendantsInstances = {LocalPlayer.Character, part.Parent}
	local origin = Camera.CFrame.Position
	return Workspace:Raycast(origin, part.Position - origin, wallParams) == nil
end
local function getClosestTarget()
	local closest, shortest = nil, State.AimFOV
	local center = Camera.ViewportSize / 2
	for _, plr in ipairs(Players:GetPlayers()) do
		if isEnemy(plr) and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local part = plr.Character:FindFirstChild(State.AimPart)
				or plr.Character:FindFirstChild("Head")
				or plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and part then
				local pos = Camera:WorldToViewportPoint(part.Position)
				if pos.Z > 0 then
					local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
					if dist < shortest and (not State.AimWallCheck or isVisible(part)) then
						shortest = dist
						closest = part
					end
				end
			end
		end
	end
	return closest
end
pcall(function() RunService:UnbindFromRenderStep("ZacKAimbot") end)
RunService:BindToRenderStep("ZacKAimbot", Enum.RenderPriority.Camera.Value + 1, function()
	Camera = Workspace.CurrentCamera
	FOVFrame.Visible = State.Aimbot and State.ShowFOV
	FOVFrame.Size = UDim2.fromOffset(State.AimFOV * 2, State.AimFOV * 2)
	AimBtn.Visible = HUD.Preview or (State.Aimbot and State.AimTrigger == "Botão na tela")
	if not State.Aimbot then return end
	local active = (State.AimTrigger == "Sempre ativo") or AimHeld
	if not active then return end
	local target = getClosestTarget()
	if not target then return end
	local goal = CFrame.new(Camera.CFrame.Position, target.Position)
	Camera.CFrame = Camera.CFrame:Lerp(goal, State.AimSmooth)
end)
local TabESP = Window:CreateTab("ESP", 4483362458)
TabESP:CreateSection("Geral")
TabESP:CreateToggle({
	Name = "Ativar ESP",
	CurrentValue = false,
	Flag = "ESPToggle",
	Callback = function(v) State.ESP = v end
})
TabESP:CreateToggle({
	Name = "Checar Time (ocultar aliados)",
	CurrentValue = false,
	Flag = "ESPTeam",
	Callback = function(v) State.ESPTeam = v end
})
TabESP:CreateSlider({
	Name = "Distância máxima",
	Range = {100, 5000},
	Increment = 50,
	Suffix = " studs",
	CurrentValue = 2000,
	Flag = "ESPMaxDist",
	Callback = function(v) State.ESPMaxDist = v end
})
TabESP:CreateColorPicker({
	Name = "Cor do ESP",
	Color = Color3.fromRGB(255, 60, 60),
	Flag = "ESPColor",
	Callback = function(c) State.ESPColor = c end
})
TabESP:CreateSection("Cargos (ESP Team)")
local ESPT = {Filter = false, Roles = {}, UseTeamColor = false, ShowRole = false, TracerMax = 5, TracerCount = 0}
TabESP:CreateToggle({
	Name = "Filtrar por Cargo (ESP Team)",
	CurrentValue = false,
	Flag = "ESPTeamFilter",
	Callback = function(v) ESPT.Filter = v end
})
TabESP:CreateDropdown({
	Name = "Cargos visíveis (marque os que quer ver)",
	Options = {"Conselho", "Samu", "Bombeiro", "BOPE", "Civil", "PC", "PF", "PM", "PRF"},
	CurrentOption = {},
	MultipleOptions = true,
	Flag = "ESPRoles",
	Callback = function(opts)
		ESPT.Roles = {}
		if type(opts) == "table" then
			for _, n in ipairs(opts) do ESPT.Roles[tostring(n):lower()] = true end
		elseif type(opts) == "string" then
			ESPT.Roles[opts:lower()] = true
		end
	end
})
TabESP:CreateToggle({
	Name = "Cor por cargo (cor do time)",
	CurrentValue = false,
	Flag = "ESPTeamColor",
	Callback = function(v) ESPT.UseTeamColor = v end
})
TabESP:CreateToggle({
	Name = "Mostrar nome do cargo ao lado do nome",
	CurrentValue = false,
	Flag = "ESPShowRole",
	Callback = function(v) ESPT.ShowRole = v end
})
TabESP:CreateSlider({
	Name = "Máx. de tracers (só os mais próximos)",
	Range = {1, 10},
	Increment = 1,
	Suffix = "",
	CurrentValue = 5,
	Flag = "ESPTracerMax",
	Callback = function(v) ESPT.TracerMax = v end
})
TabESP:CreateSection("Elementos")
TabESP:CreateToggle({
	Name = "Nome (pequeno)",
	CurrentValue = false,
	Flag = "ESPName",
	Callback = function(v) State.ESPName = v end
})
TabESP:CreateSlider({
	Name = "Tamanho do texto",
	Range = {9, 18},
	Increment = 1,
	Suffix = "",
	CurrentValue = 11,
	Flag = "ESPTextSize",
	Callback = function(v) State.ESPTextSize = v end
})
TabESP:CreateToggle({
	Name = "Distância (studs)",
	CurrentValue = false,
	Flag = "ESPDist",
	Callback = function(v) State.ESPDist = v end
})
TabESP:CreateToggle({
	Name = "Vida (barra + HP)",
	CurrentValue = false,
	Flag = "ESPHealth",
	Callback = function(v) State.ESPHealth = v end
})
TabESP:CreateToggle({
	Name = "Caixa (Box)",
	CurrentValue = false,
	Flag = "ESPBox",
	Callback = function(v) State.ESPBox = v end
})
TabESP:CreateToggle({
	Name = "Tracer (linha)",
	CurrentValue = false,
	Flag = "ESPTracer",
	Callback = function(v) State.ESPTracer = v end
})
TabESP:CreateDropdown({
	Name = "Origem do Tracer",
	Options = {"Baixo", "Centro"},
	CurrentOption = {"Baixo"},
	MultipleOptions = false,
	Flag = "TracerOrigin",
	Callback = function(opt)
		State.TracerOrigin = type(opt) == "table" and opt[1] or opt
	end
})
TabESP:CreateToggle({
	Name = "Highlight (chams)",
	CurrentValue = false,
	Flag = "ESPHighlight",
	Callback = function(v) State.ESPHighlight = v end
})
TabESP:CreateSection("Extras do ESP")
TabESP:CreateToggle({
	Name = "ESP Amigo (roxo)",
	CurrentValue = false,
	Flag = "ESPFriend",
	Callback = function(v) State.ESPFriend = v end
})
TabESP:CreateToggle({
	Name = "ESP Rainbow",
	CurrentValue = false,
	Flag = "ESPRainbow",
	Callback = function(v) State.ESPRainbow = v end
})
TabESP:CreateToggle({
	Name = "ESP Tool (item equipado)",
	CurrentValue = false,
	Flag = "ESPTool",
	Callback = function(v) State.ESPTool = v end
})
TabESP:CreateToggle({
	Name = "ESP Carros e modelo",
	CurrentValue = false,
	Flag = "ESPCar",
	Callback = function(v) State.ESPCar = v end
})
local FriendCache = {}
local function isFriend(plr)
	if FriendCache[plr] == nil then
		FriendCache[plr] = false
		task.spawn(function() FriendCache[plr] = LocalPlayer:IsFriendsWith(plr.UserId) end)
	end
	return FriendCache[plr]
end
Players.PlayerRemoving:Connect(function(plr) FriendCache[plr] = nil end)
local RoleColors = {
	bope = Color3.fromRGB(15, 15, 15),
	pm = Color3.fromRGB(30, 120, 255),
	prf = Color3.fromRGB(40, 200, 70),
}
local ESPData = {}
local function createGuiESP()
	local d = {}
	d.Box = mk("Frame", {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false}, ESPGui)
	d.BoxStroke = mk("UIStroke", {Thickness = 1, Color = Color3.new(1, 1, 1)}, d.Box)
	d.Name = mk("TextLabel", {
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3,
		AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(200, 14), Visible = false,
	}, ESPGui)
	d.Info = mk("TextLabel", {
		BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11,
		TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3,
		AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(200, 14), Visible = false,
	}, ESPGui)
	d.HPBack = mk("Frame", {
		BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Visible = false,
	}, ESPGui)
	d.HPBar = mk("Frame", {
		BackgroundColor3 = Color3.new(0, 1, 0), BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 1, 1, -1),
		Size = UDim2.new(1, -2, 1, -2),
	}, d.HPBack)
	d.Tracer = mk("Frame", {
		BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false,
	}, ESPGui)
	return d
end
local function hideGui(d)
	if not d then return end
	d.Box.Visible = false
	d.Name.Visible = false
	d.Info.Visible = false
	d.HPBack.Visible = false
	d.Tracer.Visible = false
end
local function removeESP(plr)
	local data = ESPData[plr]
	if not data then return end
	if data.gui then
		for _, k in ipairs({"Box", "Name", "Info", "HPBack", "Tracer"}) do
			if data.gui[k] then data.gui[k]:Destroy() end
		end
	end
	if data.hl then data.hl:Destroy() end
	ESPData[plr] = nil
end
Players.PlayerRemoving:Connect(removeESP)
local function updateESP(plr)
	local data = ESPData[plr]
	if data and data.gui.Box.Parent == nil then
		removeESP(plr)
		data = nil
	end
	if not data then
		if not State.ESP then return end
		data = {gui = createGuiESP()}
		ESPData[plr] = data
	end
	local d = data.gui
	local char = plr.Character
	if not char then
		local wc = Workspace:FindFirstChild(plr.Name)
		if wc and wc:IsA("Model") then char = wc end
	end
	local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
		or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart", true))
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local myHRP = getHRP()
	local valid = State.ESP and hrp and myHRP
	if valid and State.ESPTeam and plr.Team ~= nil and plr.Team == LocalPlayer.Team then
		valid = false
	end
	local dist = valid and (myHRP.Position - hrp.Position).Magnitude or 0
	if valid and dist > State.ESPMaxDist then valid = false end
	if valid and ESPT.Filter then
		local tn = plr.Team and plr.Team.Name:lower() or ""
		if not ESPT.Roles[tn] then valid = false end
	end
	local roleColor = State.ESPColor
	local teamKey = plr.Team and plr.Team.Name:lower() or ""
	local isPM = teamKey == "pm"
	if ESPT.UseTeamColor and plr.Team then
		roleColor = plr.Team.TeamColor.Color
	end
	if RoleColors[teamKey] then roleColor = RoleColors[teamKey] end
	if State.ESPFriend and isFriend(plr) then roleColor = Color3.fromRGB(170, 60, 255) end
	if State.ESPRainbow then roleColor = Color3.fromHSV((tick() * 0.4) % 1, 1, 1) end
	if valid and State.ESPHighlight then
		if not data.hl or data.hl.Parent ~= char then
			if data.hl then data.hl:Destroy() end
			data.hl = mk("Highlight", {
				Name = rname(),
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
				FillTransparency = 0.55,
				OutlineColor = Color3.new(1, 1, 1),
				Adornee = char,
			}, char)
		end
		data.hl.FillColor = roleColor
	elseif data.hl then
		data.hl:Destroy()
		data.hl = nil
	end
	if not valid then hideGui(d) return end
	local okb, bcf, bsize = pcall(char.GetBoundingBox, char)
	if not okb or not bcf or not bsize then
		bcf = CFrame.new(hrp.Position)
		bsize = Vector3.new(4, 5.5, 2)
	end
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local anyVisible = false
	for ix = -1, 1, 2 do
		for iy = -1, 1, 2 do
			for iz = -1, 1, 2 do
				local corner = (bcf * CFrame.new(bsize.X / 2 * ix, bsize.Y / 2 * iy, bsize.Z / 2 * iz)).Position
				local p = Camera:WorldToViewportPoint(corner)
				if p.Z > 0 then
					anyVisible = true
					minX = math.min(minX, p.X)
					maxX = math.max(maxX, p.X)
					minY = math.min(minY, p.Y)
					maxY = math.max(maxY, p.Y)
				end
			end
		end
	end
	if not anyVisible then hideGui(d) return end
	local h = math.max(maxY - minY, 4)
	local w = math.max(maxX - minX, 3)
	local cx = (minX + maxX) / 2
	local top = {X = cx, Y = minY}
	local bottom = {X = cx, Y = maxY}
	local color = roleColor
	local size = State.ESPTextSize
	d.Box.Visible = State.ESPBox
	if State.ESPBox then
		d.BoxStroke.Color = color
		d.Box.Position = UDim2.fromOffset(cx - w / 2, top.Y)
		d.Box.Size = UDim2.fromOffset(w, h)
	end
	d.Name.Visible = State.ESPName
	if State.ESPName then
		d.Name.TextSize = size
		d.Name.TextColor3 = color
		d.Name.TextStrokeColor3 = (color.R + color.G + color.B < 0.5) and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
		d.Name.Text = ((ESPT.ShowRole or isPM) and plr.Team) and (plr.DisplayName .. " [" .. plr.Team.Name .. "]") or plr.DisplayName
		d.Name.Size = UDim2.fromOffset(200, size + 3)
		d.Name.Position = UDim2.fromOffset(cx, top.Y - 2)
	end
	local parts = {}
	if State.ESPTool then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then table.insert(parts, "[" .. tool.Name .. "]") end
	end
	if hum and hum.Health <= 0 then table.insert(parts, "morto") end
	if State.ESPDist then table.insert(parts, math.floor(dist) .. " studs") end
	if State.ESPHealth and hum then table.insert(parts, math.floor(hum.Health) .. " HP") end
	d.Info.Visible = #parts > 0
	if #parts > 0 then
		d.Info.TextSize = size
		d.Info.Text = table.concat(parts, " | ")
		d.Info.Size = UDim2.fromOffset(200, size + 3)
		d.Info.Position = UDim2.fromOffset(cx, bottom.Y + 2)
	end
	d.HPBack.Visible = State.ESPHealth and hum ~= nil
	if State.ESPHealth and hum then
		local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		d.HPBack.Position = UDim2.fromOffset(cx - w / 2 - 6, top.Y - 1)
		d.HPBack.Size = UDim2.fromOffset(4, h + 2)
		d.HPBar.Size = UDim2.new(1, -2, pct, -2)
		d.HPBar.BackgroundColor3 = Color3.fromHSV(pct * 0.33, 1, 1)
	end
	local showTracer = State.ESPTracer and ESPT.TracerCount < ESPT.TracerMax
	d.Tracer.Visible = showTracer
	if showTracer then
		ESPT.TracerCount = ESPT.TracerCount + 1
		local vp = Camera.ViewportSize
		local from = (State.TracerOrigin == "Centro")
			and Vector2.new(vp.X / 2, vp.Y / 2)
			or Vector2.new(vp.X / 2, vp.Y)
		local to = Vector2.new(cx, bottom.Y)
		local diff = to - from
		d.Tracer.BackgroundColor3 = color
		d.Tracer.BackgroundTransparency = 0.45
		d.Tracer.Size = UDim2.fromOffset(diff.Magnitude, 1)
		d.Tracer.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
		d.Tracer.Rotation = math.deg(math.atan2(diff.Y, diff.X))
	end
end
local CarESP = {labels = {}, list = {}, t = 0}
local function updateCars()
	local used = 0
	local myHRP = getHRP()
	if State.ESPCar and myHRP then
		if tick() - CarESP.t > 2 then
			CarESP.t = tick()
			CarESP.list = {}
			local w = Workspace:FindFirstChild("world")
			local vf = w and w:FindFirstChild("Vehicles")
			if vf then
				for _, m in ipairs(vf:GetChildren()) do
					if m:IsA("Model") then table.insert(CarESP.list, m) end
				end
			end
		end
		for _, m in ipairs(CarESP.list) do
			if m.Parent then
				local pos = m:GetPivot().Position
				local dist = (pos - myHRP.Position).Magnitude
				if dist <= State.ESPMaxDist then
					local p = Camera:WorldToViewportPoint(pos)
					if p.Z > 0 then
						used = used + 1
						local l = CarESP.labels[used]
						if not l then
							l = mk("TextLabel", {
								BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11,
								TextStrokeTransparency = 0.3, Size = UDim2.fromOffset(240, 30),
								AnchorPoint = Vector2.new(0.5, 0.5), Visible = false,
							}, ESPGui)
							CarESP.labels[used] = l
						end
						local owner = m.Name:gsub("_Carro$", ""):gsub("_Fixo$", "")
						l.TextColor3 = State.ESPRainbow and Color3.fromHSV((tick() * 0.4) % 1, 1, 1) or Color3.fromRGB(255, 200, 40)
						l.Text = owner .. "\n" .. math.floor(dist) .. " studs"
						l.Position = UDim2.fromOffset(p.X, p.Y)
						l.Visible = true
					end
				end
			end
		end
	end
	for i = used + 1, #CarESP.labels do CarESP.labels[i].Visible = false end
end
local ESPErrN = 0
pcall(function() RunService:UnbindFromRenderStep("ZacKESP") end)
RunService:BindToRenderStep("ZacKESP", Enum.RenderPriority.Last.Value, function()
	Camera = Workspace.CurrentCamera
	if ESPGui.Parent == nil then safeParent(ESPGui) end
	ESPT.TracerCount = 0
	local myHRP = getHRP()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local r = plr.Character and (plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character.PrimaryPart)
			local dd = (r and myHRP) and (r.Position - myHRP.Position).Magnitude or math.huge
			table.insert(list, {plr = plr, d = dd})
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	for _, e in ipairs(list) do
		local okE, errE = pcall(updateESP, e.plr)
		if not okE then
			ESPErrN = ESPErrN + 1
			if ESPErrN <= 3 then warn("[ZacK ESP] " .. tostring(errE)) end
			removeESP(e.plr)
		end
	end
	updateCars()
end)
local TabServer = Window:CreateTab("SERVER", 4483362458)
do
	local SV = {Alert = false, Dist = 450, Roles = {bope = true, pm = true, prf = true}, Seen = {}, T = {}, Tick = 0}
	local roleList = {"BOPE", "PM", "PRF", "PF", "PC", "Bombeiro", "Samu", "Conselho", "Civil"}
	local nameRoles = {bope = true, pm = true, prf = true}
	TabServer:CreateSection("Jogadores por cargo")
	local labels, lastText = {}, {}
	for _, r in ipairs(roleList) do
		labels[r:lower()] = TabServer:CreateLabel("[" .. r .. "] 0 pessoas")
	end
	local otherLabel = TabServer:CreateLabel("[Outros] 0 pessoas")
	local function refresh()
		local counts, names, other = {}, {}, 0
		for _, p in ipairs(Players:GetPlayers()) do
			local k = p.Team and p.Team.Name:lower()
			if k and labels[k] then
				counts[k] = (counts[k] or 0) + 1
				names[k] = names[k] or {}
				table.insert(names[k], p.DisplayName)
			else
				other = other + 1
			end
		end
		for _, r in ipairs(roleList) do
			local k = r:lower()
			local n = counts[k] or 0
			local t = "[" .. r .. "] " .. n .. (n == 1 and " pessoa" or " pessoas")
			if nameRoles[k] and n > 0 then
				local shown = {}
				for i = 1, math.min(#names[k], 6) do shown[i] = names[k][i] end
				t = t .. ": " .. table.concat(shown, ", ") .. (#names[k] > 6 and (" +" .. (#names[k] - 6)) or "")
			end
			if lastText[k] ~= t then
				lastText[k] = t
				labels[k]:Set(t)
			end
		end
		local ot = "[Outros] " .. other .. (other == 1 and " pessoa" or " pessoas")
		if lastText.other ~= ot then
			lastText.other = ot
			otherLabel:Set(ot)
		end
	end
	TabServer:CreateSection("Alerta de policiais")
	TabServer:CreateToggle({
		Name = "Alertar BOPE / PM / PRF por perto",
		CurrentValue = false,
		Flag = "SVAlert",
		Callback = function(v)
			SV.Alert = v
			SV.Seen = {}
		end
	})
	TabServer:CreateSlider({
		Name = "Distância do alerta",
		Range = {100, 1000},
		Increment = 10,
		Suffix = " studs",
		CurrentValue = 450,
		Flag = "SVDist",
		Callback = function(v) SV.Dist = v end
	})
	TabServer:CreateDropdown({
		Name = "Cargos do alerta",
		Options = {"BOPE", "PM", "PRF"},
		CurrentOption = {"BOPE", "PM", "PRF"},
		MultipleOptions = true,
		Flag = "SVRoles",
		Callback = function(opts)
			SV.Roles = {}
			if type(opts) == "table" then
				for _, n in ipairs(opts) do SV.Roles[tostring(n):lower()] = true end
			elseif type(opts) == "string" then
				SV.Roles[opts:lower()] = true
			end
			SV.Seen = {}
		end
	})
	Players.PlayerRemoving:Connect(function(p)
		SV.Seen[p] = nil
		SV.T[p] = nil
	end)
	local acc = 0
	local svConn
	svConn = RunService.Heartbeat:Connect(function(dt)
		if ESPGui.Parent == nil then svConn:Disconnect() return end
		acc = acc + dt
		if acc < 0.5 then return end
		acc = 0
		SV.Tick = SV.Tick + 1
		if SV.Tick >= 4 then
			SV.Tick = 0
			refresh()
		end
		if not SV.Alert then return end
		local my = getHRP()
		if not my then return end
		local lines = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				local k = p.Team and p.Team.Name:lower()
				local c = p.Character
				local r = c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart)
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if k and SV.Roles[k] and r and (not h or h.Health > 0) then
					local d = (r.Position - my.Position).Magnitude
					if d <= SV.Dist then
						if not SV.Seen[p] and tick() - (SV.T[p] or 0) > 15 then
							SV.Seen[p] = true
							SV.T[p] = tick()
							table.insert(lines, "[" .. p.Team.Name .. "] " .. p.DisplayName .. " - " .. math.floor(d) .. " studs")
						end
					elseif d > SV.Dist + 40 then
						SV.Seen[p] = nil
					end
				else
					SV.Seen[p] = nil
				end
			end
		end
		if #lines > 0 then
			local out = {}
			for i = 1, math.min(#lines, 4) do out[i] = lines[i] end
			if #lines > 4 then table.insert(out, "+" .. (#lines - 4) .. " outros") end
			Rayfield:Notify({Title = "ALERTA: policial perto", Content = table.concat(out, "\n"), Duration = 5})
		end
	end)
	refresh()
end
local TabStats = Window:CreateTab("STATS", 4483362458)
do
	local St = {Kills = 0, Npc = 0, Deaths = 0, Streak = 0, Best = 0, Last = "-", Notify = false, TotK = 0, TotD = 0, Done = setmetatable({}, {__mode = "k"})}
	local FILE = "ZacK_stats.json"
	local canFile = writefile ~= nil and readfile ~= nil and isfile ~= nil
	if canFile and isfile(FILE) then
		local okR, data = pcall(function() return HttpService:JSONDecode(readfile(FILE)) end)
		if okR and type(data) == "table" then
			St.TotK = tonumber(data.k) or 0
			St.TotD = tonumber(data.d) or 0
		end
	end
	local function save()
		if canFile then writefile(FILE, HttpService:JSONEncode({k = St.TotK, d = St.TotD})) end
	end
	TabStats:CreateSection("Sessão")
	local function mkStat(name, init)
		if USE_GEN2 and G2 then
			local h = TabStats:CreateStat({Name = name, Value = init})
			return {Set = function(_, v) h:Set(v) end}
		end
		local l = TabStats:CreateLabel(name .. ": " .. init)
		return {Set = function(_, v) l:Set(name .. ": " .. v) end}
	end
	local sKills = mkStat("Kills (jogadores)", 0)
	local sNpc = mkStat("Kills (NPC)", 0)
	local sDeaths = mkStat("Mortes", 0)
	local sStreak = mkStat("Sequência atual", 0)
	local sBest = mkStat("Melhor sequência", 0)
	local lKD = TabStats:CreateLabel("K/D: 0")
	local lLast = TabStats:CreateLabel("Última vítima: -")
	TabStats:CreateSection("Total salvo (todas as sessões)")
	local sTotK = mkStat("Kills (total)", St.TotK)
	local sTotD = mkStat("Mortes (total)", St.TotD)
	local function render()
		sKills:Set(St.Kills)
		sNpc:Set(St.Npc)
		sDeaths:Set(St.Deaths)
		sStreak:Set(St.Streak)
		sBest:Set(St.Best)
		lKD:Set("K/D: " .. (St.Deaths > 0 and string.format("%.2f", St.Kills / St.Deaths) or tostring(St.Kills)))
		lLast:Set("Última vítima: " .. St.Last)
		sTotK:Set(St.TotK)
		sTotD:Set(St.TotD)
	end
	TabStats:CreateSection("Opções")
	TabStats:CreateToggle({
		Name = "Avisar quando eu matar",
		CurrentValue = false,
		Flag = "StatsNotify",
		Callback = function(v) St.Notify = v end
	})
	TabStats:CreateButton({
		Name = "Zerar sessão",
		Callback = function()
			St.Kills, St.Npc, St.Deaths, St.Streak, St.Best, St.Last = 0, 0, 0, 0, 0, "-"
			render()
		end
	})
	TabStats:CreateButton({
		Name = "Zerar total salvo",
		Callback = function()
			St.TotK, St.TotD = 0, 0
			save()
			render()
		end
	})
	-- O jogo grava em Humanoid.Killer (StringValue) o nome de quem matou aquele personagem.
	local function onKiller(hum, value)
		if value == "" or St.Done[hum] then return end
		St.Done[hum] = true
		local model = hum.Parent
		if model and model == LocalPlayer.Character then
			St.Deaths = St.Deaths + 1
			St.TotD = St.TotD + 1
			St.Streak = 0
			save()
			render()
			return
		end
		if value ~= LocalPlayer.Name then return end
		local plr = model and Players:GetPlayerFromCharacter(model)
		if plr then
			St.Kills = St.Kills + 1
			St.TotK = St.TotK + 1
			St.Streak = St.Streak + 1
			St.Best = math.max(St.Best, St.Streak)
			St.Last = plr.DisplayName
			save()
			if St.Notify then
				Rayfield:Notify({Title = "KILL", Content = plr.DisplayName .. " (sequência " .. St.Streak .. ")", Duration = 3})
			end
		else
			St.Npc = St.Npc + 1
			St.Last = model and model.Name or "NPC"
		end
		render()
	end
	local function hookHum(hum, initial)
		local function bind(kv, init)
			if not kv:IsA("StringValue") then return end
			if init and kv.Value ~= "" then St.Done[hum] = true end
			kv.Changed:Connect(function(v) onKiller(hum, v) end)
			if not init then onKiller(hum, kv.Value) end
		end
		local kv = hum:FindFirstChild("Killer")
		if kv then bind(kv, initial) end
		hum.ChildAdded:Connect(function(c)
			if c.Name == "Killer" then bind(c, false) end
		end)
	end
	task.spawn(function()
		local w = Workspace:WaitForChild("world", 30)
		if not w then
			warn("[ZacK STATS] workspace.world não encontrado")
			return
		end
		for _, d in ipairs(w:GetDescendants()) do
			if d:IsA("Humanoid") then hookHum(d, true) end
		end
		w.DescendantAdded:Connect(function(d)
			if d:IsA("Humanoid") then hookHum(d, false) end
		end)
	end)
	render()
end
local TabPlayer = Window:CreateTab("PLAYER", 4483362458)
TabPlayer:CreateSection("Fly")
TabPlayer:CreateToggle({
	Name = "Fly (botões UP / DOWN na tela)",
	CurrentValue = false,
	Flag = "Fly",
	Callback = function(v) State.Fly = v end
})
TabPlayer:CreateSlider({
	Name = "Velocidade do Fly",
	Range = {10, 300},
	Increment = 5,
	Suffix = "",
	CurrentValue = 60,
	Flag = "FlySpeed",
	Callback = function(v) State.FlySpeed = v end
})
local FlyUpHeld, FlyDownHeld = false, false
local function flyButton(text, yScale, setter)
	local b = mk("TextButton", {
		Size = UDim2.fromOffset(60, 60),
		Position = UDim2.new(0.9, 0, yScale, 0),
		BackgroundColor3 = Color3.fromRGB(25, 25, 25),
		BackgroundTransparency = 0.2,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Text = text,
		Visible = false,
	}, ToolGui)
	mk("UICorner", {CornerRadius = UDim.new(1, 0)}, b)
	mk("UIStroke", {Color = Color3.fromRGB(255, 60, 60), Thickness = 2}, b)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			setter(true)
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then setter(false) end
			end)
		end
	end)
	return b
end
local FlyUpBtn = flyButton("UP", 0.55, function(v) FlyUpHeld = v end)
local FlyDownBtn = flyButton("DOWN", 0.68, function(v) FlyDownHeld = v end)
hudAttach(FlyUpBtn, "up", 0.9, 0.55)
hudAttach(FlyDownBtn, "down", 0.9, 0.68)
local FlyJoy = {Use = true, Vec = Vector2.zero}
TabPlayer:CreateToggle({
	Name = "Fly: joystick próprio (não use o joystick do Roblox)",
	CurrentValue = true,
	Flag = "FlyJoy",
	Callback = function(v) FlyJoy.Use = v end
})
local JoyBase = mk("Frame", {
	Size = UDim2.fromOffset(130, 130), AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0.04, 0, 0.4, 0), BackgroundColor3 = Color3.fromRGB(25, 25, 25),
	BackgroundTransparency = 0.5, Active = true, Visible = false,
}, ToolGui)
mk("UICorner", {CornerRadius = UDim.new(1, 0)}, JoyBase)
mk("UIStroke", {Color = Color3.fromRGB(255, 60, 60), Thickness = 2}, JoyBase)
local JoyKnob = mk("Frame", {
	Size = UDim2.fromOffset(52, 52), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 60, 60),
	BackgroundTransparency = 0.15,
}, JoyBase)
mk("UICorner", {CornerRadius = UDim.new(1, 0)}, JoyKnob)
local JoyInput
local function joyUpdate(pos)
	local c = JoyBase.AbsolutePosition + JoyBase.AbsoluteSize / 2
	local d = Vector2.new(pos.X, pos.Y) - c
	local r = JoyBase.AbsoluteSize.X / 2
	if d.Magnitude > r then d = d.Unit * r end
	JoyKnob.Position = UDim2.new(0.5, d.X, 0.5, d.Y)
	FlyJoy.Vec = Vector2.new(d.X / r, -d.Y / r)
end
JoyBase.InputBegan:Connect(function(i)
	if JoyInput == nil and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
		JoyInput = i
		joyUpdate(i.Position)
	end
end)
UIS.InputChanged:Connect(function(i)
	if JoyInput and (i == JoyInput or (JoyInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)) then
		joyUpdate(i.Position)
	end
end)
UIS.InputEnded:Connect(function(i)
	if JoyInput and i == JoyInput then
		JoyInput = nil
		FlyJoy.Vec = Vector2.zero
		JoyKnob.Position = UDim2.fromScale(0.5, 0.5)
	end
end)
TabPlayer:CreateSection("Velocidade (física, suave)")
TabPlayer:CreateToggle({
	Name = "Speed (CFrame)",
	CurrentValue = false,
	Flag = "Speed",
	Callback = function(v) State.Speed = v end
})
TabPlayer:CreateSlider({
	Name = "Velocidade extra",
	Range = {1, 150},
	Increment = 1,
	Suffix = " studs/s",
	CurrentValue = 20,
	Flag = "SpeedValue",
	Callback = function(v) State.SpeedValue = v end
})
local function jumpY()
	return State.JumpVel
end
TabPlayer:CreateSection("Pulo / Colisão")
TabPlayer:CreateToggle({
	Name = "Pulo Infinito",
	CurrentValue = false,
	Flag = "InfJump",
	Callback = function(v) State.InfJump = v end
})
TabPlayer:CreateSlider({
	Name = "Força do pulo",
	Range = {30, 200},
	Increment = 1,
	Suffix = "",
	CurrentValue = 55,
	Flag = "JumpVel",
	Callback = function(v) State.JumpVel = v end
})
TabPlayer:CreateToggle({
	Name = "Noclip",
	CurrentValue = false,
	Flag = "Noclip",
	Callback = function(v) State.Noclip = v end
})
TabPlayer:CreateSection("Mais funções")
local Ext = {
	ClickTP = false, Grav = false, GravVal = 60, Spin = false, SpinSpeed = 360,
	AntiFling = false, Bhop = false, Lock = false, LockCF = nil, Saved = nil,
}
local OrigGravity = Workspace.Gravity
TabPlayer:CreateToggle({
	Name = "Click TP (toque no chão para teleportar)",
	CurrentValue = false,
	Flag = "ClickTP",
	Callback = function(v) Ext.ClickTP = v end
})
local clickParams = RaycastParams.new()
clickParams.FilterType = Enum.RaycastFilterType.Exclude
UIS.TouchTap:Connect(function(touches, processed)
	if not Ext.ClickTP or processed then return end
	local hrp = getHRP()
	local pos = touches[1]
	if not (hrp and pos) then return end
	local ray = Camera:ScreenPointToRay(pos.X, pos.Y)
	clickParams.FilterDescendantsInstances = {getChar()}
	local res = Workspace:Raycast(ray.Origin, ray.Direction * 1000, clickParams)
	if res then
		hrp.CFrame = CFrame.new(res.Position + Vector3.new(0, 3, 0))
	end
end)
TabPlayer:CreateToggle({
	Name = "Gravidade Baixa",
	CurrentValue = false,
	Flag = "LowGrav",
	Callback = function(v)
		Ext.Grav = v
		if not v then Workspace.Gravity = OrigGravity end
	end
})
TabPlayer:CreateSlider({
	Name = "Valor da gravidade",
	Range = {5, 196},
	Increment = 1,
	Suffix = "",
	CurrentValue = 60,
	Flag = "GravVal",
	Callback = function(v) Ext.GravVal = v end
})
TabPlayer:CreateToggle({
	Name = "Bunny Hop (pula sozinho ao andar)",
	CurrentValue = false,
	Flag = "Bhop",
	Callback = function(v) Ext.Bhop = v end
})
TabPlayer:CreateToggle({
	Name = "Spin (girar)",
	CurrentValue = false,
	Flag = "Spin",
	Callback = function(v) Ext.Spin = v end
})
TabPlayer:CreateSlider({
	Name = "Velocidade do giro",
	Range = {30, 1440},
	Increment = 10,
	Suffix = " °/s",
	CurrentValue = 360,
	Flag = "SpinSpeed",
	Callback = function(v) Ext.SpinSpeed = v end
})
TabPlayer:CreateToggle({
	Name = "Anti-Fling (anula rotação/impulso forte)",
	CurrentValue = false,
	Flag = "AntiFling",
	Callback = function(v) Ext.AntiFling = v end
})
TabPlayer:CreateToggle({
	Name = "Travar Posição",
	CurrentValue = false,
	Flag = "LockPos",
	Callback = function(v)
		Ext.Lock = v
		local hrp = getHRP()
		Ext.LockCF = (v and hrp) and hrp.CFrame or nil
	end
})
TabPlayer:CreateButton({
	Name = "Salvar posição atual",
	Callback = function()
		local hrp = getHRP()
		if hrp then
			Ext.Saved = hrp.CFrame
			Rayfield:Notify({Title = "ZacK HUB", Content = "Posição salva.", Duration = 2})
		end
	end
})
TabPlayer:CreateButton({
	Name = "Ir para posição salva",
	Callback = function()
		local hrp = getHRP()
		if hrp and Ext.Saved then hrp.CFrame = Ext.Saved end
	end
})
TabPlayer:CreateButton({
	Name = "Ir para o Spawn",
	Callback = function()
		local hrp = getHRP()
		for _, v in ipairs(Workspace:GetDescendants()) do
			if v:IsA("SpawnLocation") and hrp then
				hrp.CFrame = v.CFrame + Vector3.new(0, 4, 0)
				return
			end
		end
	end
})
RunService.Heartbeat:Connect(function(dt)
	if Ext.Grav then Workspace.Gravity = Ext.GravVal end
	local hrp = getHRP()
	local hum = getHum()
	if not hrp then return end
	if Ext.AntiFling then
		if hrp.AssemblyAngularVelocity.Magnitude > 30 then
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
		if hrp.AssemblyLinearVelocity.Magnitude > 250 and not State.Fly then
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
	end
	if Ext.Bhop and not State.Fly and hum and hum.MoveDirection.Magnitude > 0
		and hum.FloorMaterial ~= Enum.Material.Air then
		local v = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(v.X, jumpY(), v.Z)
	end
	if Ext.Spin then
		hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(Ext.SpinSpeed) * dt, 0)
	end
	if Ext.Lock and Ext.LockCF then
		hrp.CFrame = Ext.LockCF
		hrp.AssemblyLinearVelocity = Vector3.zero
	end
end)
UIS.JumpRequest:Connect(function()
	if State.InfJump and not State.Fly then
		local hrp = getHRP()
		if hrp then
			local v = hrp.AssemblyLinearVelocity
			hrp.AssemblyLinearVelocity = Vector3.new(v.X, jumpY(), v.Z)
		end
	end
end)
RunService.Heartbeat:Connect(function(dt)
	FlyUpBtn.Visible = HUD.Preview or State.Fly or State.CarFly == true
	FlyDownBtn.Visible = HUD.Preview or State.Fly or State.CarFly == true
	JoyBase.Visible = State.Fly and FlyJoy.Use
	local hrp = getHRP()
	local hum = getHum()
	if not hrp then return end
	if State.Fly then
		local dir
		if FlyJoy.Use then
			local cf = Camera.CFrame
			dir = cf.LookVector * FlyJoy.Vec.Y + cf.RightVector * FlyJoy.Vec.X
		else
			dir = hum and hum.MoveDirection or Vector3.zero
		end
		if FlyUpHeld then dir = dir + Vector3.yAxis end
		if FlyDownHeld then dir = dir - Vector3.yAxis end
		hrp.AssemblyLinearVelocity = Vector3.zero
		if dir.Magnitude > 0.05 then
			hrp.CFrame = hrp.CFrame + dir.Unit * State.FlySpeed * math.min(dir.Magnitude, 1) * dt
		end
	elseif State.Noclip then
		-- Noclip sem mexer em colisão: move por CFrame (igual ao Fly), zera o empurrão horizontal.
		local v = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
		if hum and hum.MoveDirection.Magnitude > 0 then
			local spd = hum.WalkSpeed + (State.Speed and State.SpeedValue or 0)
			hrp.CFrame = hrp.CFrame + hum.MoveDirection * spd * dt
		end
	elseif State.Speed and hum and hum.MoveDirection.Magnitude > 0 then
		-- Velocidade física direta (sem rampa, sem pausa), no chão e no ar.
		local goal = hum.MoveDirection * (hum.WalkSpeed + State.SpeedValue)
		local v = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(goal.X, v.Y, goal.Z)
	end
end)
local TabPlayers = Window:CreateTab("PLAYERS", 4483362458)
TabPlayers:CreateSection("Lista de Jogadores")
local function getPlayerNames()
	local names = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then table.insert(names, plr.Name) end
	end
	if #names == 0 then table.insert(names, "(ninguém)") end
	return names
end
local PlayerDropdown = WrapDD(TabPlayers, {
	Name = "Selecionar Jogador",
	Options = getPlayerNames(),
	CurrentOption = {},
	MultipleOptions = false,
	Flag = "SelectedPlayer",
	Callback = function(opt)
		local name = type(opt) == "table" and opt[1] or opt
		State.SelectedPlayer = Players:FindFirstChild(name)
	end
})
TabPlayers:CreateButton({
	Name = "Atualizar Lista",
	Callback = function() PlayerDropdown:Refresh(getPlayerNames()) end
})
TabPlayers:CreateButton({
	Name = "Teleportar até o Jogador",
	Callback = function()
		local target = State.SelectedPlayer
		local hrp = getHRP()
		if target and target.Character and hrp then
			local thrp = target.Character:FindFirstChild("HumanoidRootPart")
			if thrp then hrp.CFrame = thrp.CFrame * CFrame.new(0, 0, 3) end
		else
			Rayfield:Notify({Title = "ZacK HUB", Content = "Selecione um jogador válido.", Duration = 3})
		end
	end
})
TabPlayers:CreateToggle({
	Name = "Espectar Jogador",
	CurrentValue = false,
	Flag = "Spectate",
	Callback = function(v)
		if v and State.SelectedPlayer and State.SelectedPlayer.Character then
			local h = State.SelectedPlayer.Character:FindFirstChildOfClass("Humanoid")
			if h then Camera.CameraSubject = h end
		else
			local h = getHum()
			if h then Camera.CameraSubject = h end
		end
	end
})
Players.PlayerAdded:Connect(function() PlayerDropdown:Refresh(getPlayerNames()) end)
Players.PlayerRemoving:Connect(function()
	task.wait(0.2)
	PlayerDropdown:Refresh(getPlayerNames())
end)
local TabTroll = Window:CreateTab("TROLL", 4483362458)
local Troll = {On = false, Mode = "Costas", Radius = 6, OrbitSpeed = 2, Approach = 100, Angle = 0}
TabTroll:CreateSection("Alvo")
local TrollDropdown = WrapDD(TabTroll, {
	Name = "Selecionar Jogador",
	Options = getPlayerNames(),
	CurrentOption = {},
	MultipleOptions = false,
	Flag = "TrollTarget",
	Callback = function(opt)
		local name = type(opt) == "table" and opt[1] or opt
		State.SelectedPlayer = Players:FindFirstChild(name)
	end
})
TabTroll:CreateButton({
	Name = "Atualizar Lista",
	Callback = function()
		TrollDropdown:Refresh(getPlayerNames())
		PlayerDropdown:Refresh(getPlayerNames())
	end
})
Players.PlayerAdded:Connect(function() TrollDropdown:Refresh(getPlayerNames()) end)
Players.PlayerRemoving:Connect(function()
	task.wait(0.2)
	TrollDropdown:Refresh(getPlayerNames())
end)
TabTroll:CreateSection("Grudar no jogador")
TabTroll:CreateDropdown({
	Name = "Modo",
	Options = {"Costas", "Cabeça", "Frente", "Seguir atrás", "Orbitar"},
	CurrentOption = {"Costas"},
	MultipleOptions = false,
	Flag = "TrollMode",
	Callback = function(opt)
		Troll.Mode = type(opt) == "table" and opt[1] or opt
	end
})
TabTroll:CreateToggle({
	Name = "Ativar Troll",
	CurrentValue = false,
	Flag = "TrollOn",
	Callback = function(v)
		Troll.On = v
		if not v and getChar() then
			for _, n in ipairs({"Head", "Torso", "UpperTorso", "LowerTorso"}) do
				local p = getChar():FindFirstChild(n)
				if p then p.CanCollide = true end
			end
		end
	end
})
TabTroll:CreateSlider({
	Name = "Distância / raio",
	Range = {2, 30},
	Increment = 1,
	Suffix = " studs",
	CurrentValue = 6,
	Flag = "TrollRadius",
	Callback = function(v) Troll.Radius = v end
})
TabTroll:CreateSlider({
	Name = "Velocidade da órbita",
	Range = {1, 10},
	Increment = 1,
	Suffix = "",
	CurrentValue = 2,
	Flag = "TrollOrbit",
	Callback = function(v) Troll.OrbitSpeed = v end
})
TabTroll:CreateSlider({
	Name = "Velocidade de aproximação",
	Range = {20, 300},
	Increment = 5,
	Suffix = " studs/s",
	CurrentValue = 100,
	Flag = "TrollApproach",
	Callback = function(v) Troll.Approach = v end
})
local function stepTo(goal, speed, dt)
	local hrp = getHRP()
	if not hrp then return end
	local cur = hrp.CFrame
	local delta = goal.Position - cur.Position
	local maxStep = speed * dt
	local pos
	if delta.Magnitude <= maxStep then
		pos = goal.Position
	else
		pos = cur.Position + delta.Unit * maxStep
	end
	hrp.CFrame = CFrame.new(pos) * cur.Rotation:Lerp(goal.Rotation, 0.5)
	hrp.AssemblyLinearVelocity = Vector3.zero
end
RunService.Stepped:Connect(function()
	if Troll.On and getChar() then
		for _, part in ipairs(getChar():GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end
end)
RunService.Heartbeat:Connect(function(dt)
	if not Troll.On then return end
	local target = State.SelectedPlayer
	local tchar = target and target.Character
	local thrp = tchar and tchar:FindFirstChild("HumanoidRootPart")
	if not (thrp and getHRP()) then return end
	local m = Troll.Mode
	local goal
	if m == "Costas" then
		goal = thrp.CFrame * CFrame.new(0, 0.5, 1.1)
	elseif m == "Cabeça" then
		goal = thrp.CFrame * CFrame.new(0, 3.2, 0)
	elseif m == "Frente" then
		goal = thrp.CFrame * CFrame.new(0, 0, -3) * CFrame.Angles(0, math.pi, 0)
	elseif m == "Seguir atrás" then
		goal = thrp.CFrame * CFrame.new(0, 0, Troll.Radius)
	else -- Orbitar
		Troll.Angle = Troll.Angle + Troll.OrbitSpeed * dt
		local pos = thrp.Position + Vector3.new(math.cos(Troll.Angle) * Troll.Radius, 0, math.sin(Troll.Angle) * Troll.Radius)
		goal = CFrame.lookAt(pos, thrp.Position)
	end
	stepTo(goal, Troll.Approach, dt)
end)
local TabBypass = Window:CreateTab("BYPASS", 4483362458)
local ProximityPromptService = game:GetService("ProximityPromptService")
local Bp = {Instant = false, Range = false, RangeVal = 30, NoLOS = false}
local BpOrig = setmetatable({}, {__mode = "k"})
Bp.Words = {"coletar", "hackear", "abrir cofre", "plantar", "vasculhar", "colher", "quebrar"}
local function holdMatch(p)
	if #Bp.Words == 0 then return true end
	local text = ((p.ActionText or "") .. " " .. (p.ObjectText or "")):lower()
	for _, w in ipairs(Bp.Words) do
		if w ~= "" and text:find(w, 1, true) then return true end
	end
	return false
end
local function applyPrompt(p)
	if not p:IsA("ProximityPrompt") then return end
	local o = BpOrig[p]
	if not o then
		o = {Hold = p.HoldDuration, Dist = p.MaxActivationDistance, LOS = p.RequiresLineOfSight}
		BpOrig[p] = o
	end
	local keepOriginal = Bp.AutoHold and o.Hold > 0.05 and holdMatch(p)
	p.HoldDuration = (Bp.Instant and not keepOriginal) and 0 or o.Hold
	p.MaxActivationDistance = Bp.Range and Bp.RangeVal or o.Dist
end
local function bpAnyOn()
	return Bp.Instant or Bp.Range
end
local function scanPrompts()
	for _, v in ipairs(Workspace:GetDescendants()) do
		if v:IsA("ProximityPrompt") then pcall(applyPrompt, v) end
	end
	for p in pairs(BpOrig) do
		if p.Parent then pcall(applyPrompt, p) end
	end
end
Workspace.DescendantAdded:Connect(function(v)
	if bpAnyOn() and v:IsA("ProximityPrompt") then
		task.defer(function() pcall(applyPrompt, v) end)
	end
end)
task.spawn(function()
	while task.wait(3) do
		if bpAnyOn() then scanPrompts() end
	end
end)
Bp.AutoHold = false
local HoldStart = setmetatable({}, {__mode = "k"})
local function origHold(prompt)
	local o = BpOrig[prompt]
	return o and o.Hold or prompt.HoldDuration
end
ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
	HoldStart[prompt] = tick()
	if Bp.AutoHold and origHold(prompt) > 0.05 and holdMatch(prompt) then return end
	if Bp.Instant and fireproximityprompt then
		pcall(fireproximityprompt, prompt)
	end
end)
ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt)
	if not Bp.AutoHold then return end
	local hold = origHold(prompt)
	if hold <= 0.05 or not holdMatch(prompt) then return end
	local started = HoldStart[prompt]
	if not started or tick() - started >= hold then return end
	task.spawn(function()
		pcall(function() prompt:InputHoldBegin() end)
		task.wait(hold + 0.15)
		pcall(function() prompt:InputHoldEnd() end)
	end)
end)
TabBypass:CreateSection("Prompts (botões de interação do jogo)")
TabBypass:CreateToggle({
	Name = "Prompt Instantâneo (sem segurar)",
	CurrentValue = false,
	Flag = "BpInstant",
	Callback = function(v)
		Bp.Instant = v
		scanPrompts()
	end
})
TabBypass:CreateToggle({
	Name = "Segurar Automático (dinheiro / bolsa)",
	CurrentValue = false,
	Flag = "BpAutoHold",
	Callback = function(v)
		Bp.AutoHold = v
		scanPrompts()
	end
})
TabBypass:CreateInput({
	Name = "Palavras do prompt p/ segurar auto (separe por vírgula)",
	CurrentValue = "coletar, hackear, abrir cofre, plantar, vasculhar, colher, quebrar",
	PlaceholderText = "coletar, hackear",
	RemoveTextAfterFocusLost = false,
	Flag = "BpHoldWords",
	Callback = function(text)
		Bp.Words = {}
		for w in tostring(text):gmatch("[^,]+") do
			w = w:lower():gsub("^%s+", ""):gsub("%s+$", "")
			if w ~= "" then table.insert(Bp.Words, w) end
		end
		if Bp.AutoHold then scanPrompts() end
	end
})
TabBypass:CreateToggle({
	Name = "Alcance Estendido dos Prompts",
	CurrentValue = false,
	Flag = "BpRange",
	Callback = function(v)
		Bp.Range = v
		scanPrompts()
	end
})
TabBypass:CreateSlider({
	Name = "Alcance",
	Range = {10, 100},
	Increment = 1,
	Suffix = " studs",
	CurrentValue = 30,
	Flag = "BpRangeVal",
	Callback = function(v)
		Bp.RangeVal = v
		if Bp.Range then scanPrompts() end
	end
})
TabBypass:CreateSection("Ações")
local function promptPos(p)
	local par = p.Parent
	if not par then return nil end
	if par:IsA("Attachment") then return par.WorldPosition end
	if par:IsA("BasePart") then return par.Position end
	if par:IsA("Model") then return par:GetPivot().Position end
end
TabBypass:CreateButton({
	Name = "Ativar prompt mais próximo",
	Callback = function()
		local hrp = getHRP()
		if not hrp then return end
		if not fireproximityprompt then
			Rayfield:Notify({Title = "ZacK HUB", Content = "Seu executor não tem fireproximityprompt.", Duration = 3})
			return
		end
		local best, bestDist = nil, 60
		for _, v in ipairs(Workspace:GetDescendants()) do
			if v:IsA("ProximityPrompt") and v.Enabled then
				local pos = promptPos(v)
				if pos then
					local d = (pos - hrp.Position).Magnitude
					if d < bestDist then best, bestDist = v, d end
				end
			end
		end
		if best then
			pcall(fireproximityprompt, best)
		else
			Rayfield:Notify({Title = "ZacK HUB", Content = "Nenhum prompt por perto.", Duration = 2})
		end
	end
})
TabBypass:CreateButton({
	Name = "Clicar no ClickDetector mais próximo",
	Callback = function()
		local hrp = getHRP()
		if not hrp then return end
		if not fireclickdetector then
			Rayfield:Notify({Title = "ZacK HUB", Content = "Seu executor não tem fireclickdetector.", Duration = 3})
			return
		end
		local best, bestDist = nil, 60
		for _, v in ipairs(Workspace:GetDescendants()) do
			if v:IsA("ClickDetector") and v.Parent and v.Parent:IsA("BasePart") then
				local d = (v.Parent.Position - hrp.Position).Magnitude
				if d < bestDist then best, bestDist = v, d end
			end
		end
		if best then
			pcall(fireclickdetector, best)
		else
			Rayfield:Notify({Title = "ZacK HUB", Content = "Nenhum ClickDetector por perto.", Duration = 2})
		end
	end
})
TabBypass:CreateSection("Mods de Arma (Backpack > Settings)")
local Gun = {NoRecoil = false, InfAmmo = false, Auto = false}
local GunOrig = setmetatable({}, {__mode = "k"})
local RecOrig = setmetatable({}, {__mode = "k"})
local GunLabel = TabBypass:CreateLabel("Armas: (nenhuma detectada ainda)")
TabBypass:CreateLabel("Se não mudar na hora, guarde a arma e pegue de novo.")
local function recoilKey(k)
	if type(k) ~= "string" then return false end
	local l = k:lower()
	return l:find("horiz") or l:find("vert") or l:find("kick")
		or l:find("spread") or l:find("recoil") or l:find("sway")
end
local function applyRecoil(t)
	if type(t) ~= "table" then return end
	local o = RecOrig[t]
	if not o then
		o = {}
		for k, v in pairs(t) do
			if type(v) == "number" and recoilKey(k) then o[k] = v end
		end
		RecOrig[t] = o
	end
	for k, v in pairs(o) do
		t[k] = Gun.NoRecoil and 0 or v
	end
end
local function applyTool(tool)
	if not tool:IsA("Tool") then return end
	local s = tool:FindFirstChild("Settings")
	if not s then return end
	local main = s:FindFirstChild("Main")
	local rec = s:FindFirstChild("Recoil")
	if main and main:IsA("ModuleScript") then
		local ok, cfg = pcall(require, main)
		if ok and type(cfg) == "table" then
			local o = GunOrig[cfg]
			if not o then
				o = {Auto = cfg.Automatic}
				if type(cfg.Ammo) == "table" then
					o.Inf = cfg.Ammo.Infinite
					o.Res = cfg.Ammo.Reserve
				end
				GunOrig[cfg] = o
			end
			if o.Auto ~= nil then cfg.Automatic = Gun.Auto and true or o.Auto end
			if type(cfg.Ammo) == "table" then
				if o.Inf ~= nil then cfg.Ammo.Infinite = Gun.InfAmmo and true or o.Inf end
				if o.Res ~= nil then cfg.Ammo.Reserve = Gun.InfAmmo and 9999 or o.Res end
			end
			applyRecoil(cfg.Recoil)
		end
	end
	if rec and rec:IsA("ModuleScript") then
		local ok, r = pcall(require, rec)
		if ok then applyRecoil(r) end
	end
end
local function applyAllGuns()
	local names = {}
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then
				table.insert(names, t.Name)
				pcall(applyTool, t)
			end
		end
	end
	local ch = getChar()
	if ch then
		for _, t in ipairs(ch:GetChildren()) do
			if t:IsA("Tool") then
				table.insert(names, t.Name .. " (equipada)")
				pcall(applyTool, t)
			end
		end
	end
	pcall(function()
		GunLabel:Set("Armas: " .. (#names > 0 and table.concat(names, ", ") or "(nenhuma)"))
	end)
end
local function gunAnyOn()
	return Gun.NoRecoil or Gun.InfAmmo or Gun.Auto
end
task.spawn(function()
	while task.wait(1) do
		if gunAnyOn() then pcall(applyAllGuns) end
	end
end)
TabBypass:CreateToggle({
	Name = "No Recoil (sem recuo)",
	CurrentValue = false,
	Flag = "GunNoRecoil",
	Callback = function(v)
		Gun.NoRecoil = v
		applyAllGuns()
	end
})
TabBypass:CreateToggle({
	Name = "Munição Infinita",
	CurrentValue = false,
	Flag = "GunInfAmmo",
	Callback = function(v)
		Gun.InfAmmo = v
		applyAllGuns()
	end
})
TabBypass:CreateToggle({
	Name = "Sempre Automática",
	CurrentValue = false,
	Flag = "GunAuto",
	Callback = function(v)
		Gun.Auto = v
		applyAllGuns()
	end
})
TabBypass:CreateButton({
	Name = "Reaplicar nas armas agora",
	Callback = function() applyAllGuns() end
})
TabBypass:CreateSection("Stamina")
local StamLabel = TabBypass:CreateLabel("Stamina: desligada")
local StamOn = false
local StamTargets = {}
local StamConn = nil
local StamSearching = false
local STAM_FUNCS = {update = 6, update_bar = 4, apply_impulse = 4, do_dash = 2}
local STAM_MAX = 100
local function setStamLabel(t)
	pcall(function() StamLabel:Set(t) end)
end
local function findStamina()
	if StamSearching then return end
	StamSearching = true
	local found = {}
	local ok, fs = pcall(getgc, false)
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if ok and pg then
		for i, f in ipairs(fs) do
			if i % 4000 == 0 then task.wait() end
			if type(f) == "function" then
				local okL, isL = pcall(islclosure, f)
				if okL and isL then
					local okN, fname = pcall(debug.info, f, "n")
					local idx = okN and STAM_FUNCS[fname]
					if idx then
						local okS, sc = pcall(function() return getfenv(f).script end)
						if okS and typeof(sc) == "Instance"
							and sc.Name:lower():find("movement", 1, true)
							and sc:IsDescendantOf(pg) then
							local okU, ups = pcall(debug.getupvalues, f)
							if okU and type(ups) == "table" and type(ups[idx]) == "number" then
								table.insert(found, {f = f, idx = idx})
							end
						end
					end
				end
			end
		end
	end
	StamTargets = found
	StamSearching = false
	setStamLabel(#found > 0 and ("Stamina: travada (" .. #found .. " pontos)")
		or "Stamina: não encontrei o script, tente 'Procurar de novo'")
end
local stamLastFind = 0
local function stamStart()
	if StamConn then return end
	StamConn = RunService.Heartbeat:Connect(function()
		local bad = false
		for _, t in ipairs(StamTargets) do
			local okS = pcall(debug.setupvalue, t.f, t.idx, STAM_MAX)
			if not okS then bad = true end
		end
		if (bad or #StamTargets == 0) and not StamSearching and tick() - stamLastFind > 4 then
			stamLastFind = tick()
			task.spawn(findStamina)
		end
	end)
end
local function stamStop()
	if StamConn then
		StamConn:Disconnect()
		StamConn = nil
	end
end
TabBypass:CreateToggle({
	Name = "Stamina Infinita",
	CurrentValue = false,
	Flag = "InfStamina",
	Callback = function(v)
		StamOn = v
		if v then
			setStamLabel("Stamina: procurando...")
			task.spawn(function()
				findStamina()
				if StamOn then stamStart() end
			end)
		else
			stamStop()
			setStamLabel("Stamina: desligada")
		end
	end
})
TabBypass:CreateButton({
	Name = "Procurar de novo (se parar de funcionar)",
	Callback = function()
		stamLastFind = tick()
		task.spawn(findStamina)
	end
})
LocalPlayer.CharacterAdded:Connect(function()
	if StamOn then
		task.wait(3)
		findStamina()
	end
end)
do
local TabCar = Window:CreateTab("CAR MODS", 4483362458)
local Car = {
	Fly = false, FlySpeed = 120,
	Speed = false, Accel = 60, MaxSpeed = 200,
	ClickTP = false, Saved = nil,
	Gas = false, Indest = false,
}
State.CarFly = false
local function getSeat()
	local hum = getHum()
	return hum and hum.SeatPart or nil
end
local function carModelOf(seat)
	local m = seat.Parent
	while m and m ~= Workspace do
		if m:IsA("Model") and m:FindFirstChild("Management") then return m end
		m = m.Parent
	end
	return seat:FindFirstAncestorWhichIsA("Model")
end
local function carNote(t)
	Rayfield:Notify({Title = "CAR MODS", Content = t, Duration = 3})
end
TabCar:CreateSection("Voo e velocidade (entre no carro)")
TabCar:CreateToggle({
	Name = "Car Fly (joystick na tela + botões UP / DOWN)",
	CurrentValue = false,
	Flag = "CarFly",
	Callback = function(v)
		Car.Fly = v
		State.CarFly = v
	end
})
TabCar:CreateSlider({
	Name = "Velocidade do Car Fly",
	Range = {20, 400},
	Increment = 10,
	Suffix = " studs/s",
	CurrentValue = 120,
	Flag = "CarFlySpeed",
	Callback = function(v) Car.FlySpeed = v end
})
TabCar:CreateToggle({
	Name = "Car Speed (botão BOOST na tela: segure para acelerar)",
	CurrentValue = false,
	Flag = "CarSpeed",
	Callback = function(v) Car.Speed = v end
})
TabCar:CreateSlider({
	Name = "Aceleração extra",
	Range = {10, 300},
	Increment = 5,
	Suffix = "",
	CurrentValue = 60,
	Flag = "CarAccel",
	Callback = function(v) Car.Accel = v end
})
TabCar:CreateSlider({
	Name = "Velocidade máxima",
	Range = {50, 500},
	Increment = 10,
	Suffix = " studs/s",
	CurrentValue = 200,
	Flag = "CarMaxSpeed",
	Callback = function(v) Car.MaxSpeed = v end
})
-- Joystick na tela (o carro do jogo não usa o analógico do Roblox)
local Joy = {x = 0, y = 0}
local JOY_R = 60
local JoyBase = mk("Frame", {
	Size = UDim2.fromOffset(JOY_R * 2, JOY_R * 2),
	Position = UDim2.new(0.04, 0, 0.45, 0),
	BackgroundColor3 = Color3.fromRGB(20, 20, 20),
	BackgroundTransparency = 0.45,
	Visible = false,
	Active = true,
}, ToolGui)
mk("UICorner", {CornerRadius = UDim.new(1, 0)}, JoyBase)
mk("UIStroke", {Color = Color3.fromRGB(255, 60, 60), Thickness = 2}, JoyBase)
local JoyThumb = mk("Frame", {
	Size = UDim2.fromOffset(46, 46),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(255, 60, 60),
	BackgroundTransparency = 0.2,
}, JoyBase)
mk("UICorner", {CornerRadius = UDim.new(1, 0)}, JoyThumb)

local joyInput
local function joyUpdate(pos)
	local c = JoyBase.AbsolutePosition + JoyBase.AbsoluteSize / 2
	local d = Vector2.new(pos.X, pos.Y) - c
	if d.Magnitude > JOY_R then d = d.Unit * JOY_R end
	Joy.x, Joy.y = d.X / JOY_R, d.Y / JOY_R
	JoyThumb.Position = UDim2.new(0.5, d.X, 0.5, d.Y)
end
local function joyReset()
	joyInput = nil
	Joy.x, Joy.y = 0, 0
	JoyThumb.Position = UDim2.fromScale(0.5, 0.5)
end
JoyBase.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		joyInput = i
		joyUpdate(i.Position)
	end
end)
UIS.InputChanged:Connect(function(i)
	if joyInput and (i == joyInput or i.UserInputType == Enum.UserInputType.MouseMovement) then
		joyUpdate(i.Position)
	end
end)
UIS.InputEnded:Connect(function(i)
	if joyInput and i == joyInput then joyReset() end
end)

-- Voo por velocidade (não teleporta o carro: as rodas, presas por
-- constraints, acompanham a física em vez de soltar).
local BoostHeld = false
local BoostBtn = flyButton("BOOST", 0.42, function(v) BoostHeld = v end)
RunService.Heartbeat:Connect(function(dt)
	BoostBtn.Visible = Car.Speed and getSeat() ~= nil
	if not BoostBtn.Visible then BoostHeld = false end
	local show = Car.Fly and getSeat() ~= nil
	if JoyBase.Visible ~= show then
		JoyBase.Visible = show
		if not show then joyReset() end
	end
	if not (Car.Fly or Car.Speed) then return end
	local seat = getSeat()
	if not seat then return end
	local root = seat.AssemblyRootPart or seat
	local hum = getHum()
	local md = hum and hum.MoveDirection or Vector3.zero
	local throttle, steer = 0, 0
	if seat:IsA("VehicleSeat") then
		throttle, steer = seat.ThrottleFloat, seat.SteerFloat
	end

	if Car.Fly then
		local cam = Camera.CFrame
		local dir = cam.LookVector * (-Joy.y) + cam.RightVector * Joy.x
		if dir.Magnitude < 0.05 then dir = md end
		if dir.Magnitude < 0.05 then
			dir = cam.LookVector * throttle + cam.RightVector * steer
		end
		if FlyUpHeld then dir = dir + Vector3.yAxis end
		if FlyDownHeld then dir = dir - Vector3.yAxis end
		if dir.Magnitude > 1 then dir = dir.Unit end
		root.AssemblyLinearVelocity = dir * Car.FlySpeed
		root.AssemblyAngularVelocity = Vector3.zero
	elseif Car.Speed and BoostHeld then
		local v = root.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		local dir = flat.Magnitude > 3 and flat.Unit or Vector3.new(seat.CFrame.LookVector.X, 0, seat.CFrame.LookVector.Z)
		if dir.Magnitude > 0.01 and flat.Magnitude < Car.MaxSpeed then
			root.AssemblyLinearVelocity = v + dir.Unit * Car.Accel * dt
		end
	end
end)
TabCar:CreateSection("Gasolina e vida")
local GasLabel = TabCar:CreateLabel("Gasolina: desligado")
local HpLabel = TabCar:CreateLabel("Vida: desligado")
local CarHp = {model = nil, list = {}, t = 0}
local function refreshHp(model)
	CarHp.model = model
	CarHp.t = tick()
	CarHp.list = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("NumberValue") and d.Name == "Health" then
			table.insert(CarHp.list, d)
		end
	end
	local own = model:FindFirstChild("Health")
	if own and own:IsA("NumberValue") then table.insert(CarHp.list, own) end
end
local carLastShown = 0
RunService.Heartbeat:Connect(function()
	if not (Car.Gas or Car.Indest) then return end
	local seat = getSeat()
	if not seat then return end
	local model = carModelOf(seat)
	if not model then return end
	local gasTxt, hpTxt
	if Car.Gas then
		local mg = model:FindFirstChild("Management")
		local g = mg and mg:FindFirstChild("Gasoline")
		if g and g:IsA("NumberValue") then
			if g.Value < 100 then g.Value = 100 end
			gasTxt = "Gasolina: travada em " .. string.format("%.0f", g.Value)
		else
			gasTxt = "Gasolina: Management.Gasoline não encontrado"
		end
	end
	if Car.Indest then
		if CarHp.model ~= model or tick() - CarHp.t > 2 then refreshHp(model) end
		local n = 0
		for _, h in ipairs(CarHp.list) do
			if h.Parent then
				local mx = h:GetAttribute("MaxHealth")
				if type(mx) == "number" and h.Value < mx then h.Value = mx end
				n = n + 1
			end
		end
		hpTxt = n > 0 and ("Vida: travada no máximo (" .. n .. " itens)") or "Vida: Health não encontrado"
	end
	if tick() - carLastShown > 1 then
		carLastShown = tick()
		if gasTxt then pcall(function() GasLabel:Set(gasTxt) end) end
		if hpTxt then pcall(function() HpLabel:Set(hpTxt) end) end
	end
end)
TabCar:CreateToggle({
	Name = "Gasolina Infinita (mantém em 100)",
	CurrentValue = false,
	Flag = "CarGas",
	Callback = function(v)
		Car.Gas = v
		if not v then pcall(function() GasLabel:Set("Gasolina: desligado") end) end
	end
})
TabCar:CreateToggle({
	Name = "Indestrutível (vida do carro e rodas no máximo)",
	CurrentValue = false,
	Flag = "CarIndest",
	Callback = function(v)
		Car.Indest = v
		if not v then pcall(function() HpLabel:Set("Vida: desligado") end) end
	end
})
TabCar:CreateLabel("Teste: ligue, bata o carro e veja no scanner (MONITOR) se a vida cai.")
TabCar:CreateSection("Teleporte do carro")
local carClickParams = RaycastParams.new()
carClickParams.FilterType = Enum.RaycastFilterType.Exclude
local function teleportCar(cf)
	local seat = getSeat()
	if not seat then carNote("Entre no carro primeiro.") return end
	local root = seat.AssemblyRootPart or seat
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.CFrame = cf
end
TabCar:CreateToggle({
	Name = "Click TP do carro (toque no chão)",
	CurrentValue = false,
	Flag = "CarClickTP",
	Callback = function(v) Car.ClickTP = v end
})
UIS.TouchTap:Connect(function(touches, processed)
	if not Car.ClickTP or processed then return end
	local seat = getSeat()
	local pos = touches[1]
	if not (seat and pos) then return end
	local root = seat.AssemblyRootPart or seat
	local ray = Camera:ScreenPointToRay(pos.X, pos.Y)
	local ex = {getChar()}
	local m = carModelOf(seat)
	if m then table.insert(ex, m) end
	carClickParams.FilterDescendantsInstances = ex
	local res = Workspace:Raycast(ray.Origin, ray.Direction * 1500, carClickParams)
	if res then
		teleportCar(CFrame.new(res.Position + Vector3.new(0, 4, 0)) * root.CFrame.Rotation)
	end
end)
TabCar:CreateButton({
	Name = "Salvar posição do carro",
	Callback = function()
		local seat = getSeat()
		if not seat then carNote("Entre no carro primeiro.") return end
		Car.Saved = (seat.AssemblyRootPart or seat).CFrame
		carNote("Posição do carro salva.")
	end
})
TabCar:CreateButton({
	Name = "Levar carro à posição salva",
	Callback = function()
		if Car.Saved then teleportCar(Car.Saved) else carNote("Nenhuma posição salva.") end
	end
})
TabCar:CreateButton({
	Name = "Levar carro até o jogador selecionado (aba PLAYERS)",
	Callback = function()
		local t = State.SelectedPlayer
		local thrp = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
		if thrp then
			teleportCar(thrp.CFrame * CFrame.new(0, 4, -8))
		else
			carNote("Selecione um jogador na aba PLAYERS.")
		end
	end
})
TabCar:CreateButton({
	Name = "Levar carro ao Spawn",
	Callback = function()
		for _, v in ipairs(Workspace:GetDescendants()) do
			if v:IsA("SpawnLocation") then
				teleportCar(v.CFrame + Vector3.new(0, 6, 0))
				return
			end
		end
		carNote("Spawn não encontrado.")
	end
})
end
do
local TabRev = Window:CreateTab("REVISTAR", 4483362458)
local Rev = {On = false, Dist = 8, Cool = 5, Cmd = "/revistar", Done = {}, Last = 0}
local TCS = game:GetService("TextChatService")
local RS = game:GetService("ReplicatedStorage")

local function sendChat(msg)
	local ok = pcall(function()
		local ch = TCS.TextChannels:FindFirstChild("RBXGeneral")
		if not ch then error("sem canal") end
		ch:SendAsync(msg)
	end)
	if ok then return true end
	local ev = RS:FindFirstChild("DefaultChatSystemChatEvents")
	local say = ev and ev:FindFirstChild("SayMessageRequest")
	if say then say:FireServer(msg, "All") return true end
	return false
end

-- retorna (jogador morto mais perto, distância)
local function nearestDead()
	local hrp = getHRP()
	if not hrp then return nil end
	local best, bd
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			local r = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Torso")
			if h and r and h.Health <= 0 then
				local d = (r.Position - hrp.Position).Magnitude
				if d <= Rev.Dist and (not bd or d < bd) then best, bd = p, d end
			end
		end
	end
	return best, bd
end

local RevLabel = TabRev:CreateLabel("Status: desligado")

local function doRevistar(p)
	if sendChat(Rev.Cmd .. " " .. p.Name) then
		Rev.Done[p.Name] = p.Character
		Rev.Last = tick()
		RevLabel:Set("Revistou: " .. p.Name)
	else
		RevLabel:Set("Não achei o chat para enviar.")
	end
end

TabRev:CreateSection("Automático")
TabRev:CreateToggle({
	Name = "Auto Revistar (jogador morto perto dos pés)",
	CurrentValue = false,
	Flag = "AutoRevistar",
	Callback = function(v)
		Rev.On = v
		if not v then RevLabel:Set("Status: desligado") end
	end
})
TabRev:CreateSlider({
	Name = "Distância máxima", Range = {3, 20}, Increment = 1,
	Suffix = " studs", CurrentValue = 8, Flag = "RevDist",
	Callback = function(v) Rev.Dist = v end
})
TabRev:CreateSlider({
	Name = "Intervalo entre revistas", Range = {2, 20}, Increment = 1,
	Suffix = " s", CurrentValue = 5, Flag = "RevCool",
	Callback = function(v) Rev.Cool = v end
})
TabRev:CreateInput({
	Name = "Comando enviado no chat",
	PlaceholderText = "/revistar",
	RemoveTextAfterFocusLost = false,
	Callback = function(t)
		t = tostring(t or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if t ~= "" then Rev.Cmd = t end
	end
})
TabRev:CreateSection("Manual")
TabRev:CreateButton({
	Name = "Revistar o morto mais perto agora",
	Callback = function()
		local p, d = nearestDead()
		if p then doRevistar(p) else RevLabel:Set("Nenhum morto perto (" .. Rev.Dist .. " studs).") end
	end
})

local acc = 0
RunService.Heartbeat:Connect(function(dt)
	if not Rev.On then return end
	acc = acc + dt
	if acc < 0.5 then return end
	acc = 0
	if tick() - Rev.Last < Rev.Cool then return end
	local p, d = nearestDead()
	if not p then
		RevLabel:Set("Procurando morto perto...")
		return
	end
	-- não repete no mesmo corpo
	if Rev.Done[p.Name] == p.Character then return end
	doRevistar(p)
end)
end
do
local TabTp = Window:CreateTab("TELEPORTES", 4483362458)
local Places = {
	{"Spawn PF", Vector3.new(2031, 567, -8778)},
	{"Spawn Civil", Vector3.new(1471, 486, -9315)},
	{"Spawn Samu", Vector3.new(1029, 488, -9522)},
	{"Centro (ponto salvo)", Vector3.new(1437, 485, -8674)},
	{"Prefeitura", Vector3.new(1867, 486, -9196)},
	{"Hospital (ATM perto)", Vector3.new(1175, 486, -9168)},
	{"Joalheria", Vector3.new(2148, 488, -9171)},
	{"Loja de sapatos", Vector3.new(2185, 485, -9468)},
	{"Elevador PM", Vector3.new(1083, 486, -8611)},
	{"Farmácia", Vector3.new(4047, 485, -11066)},
	{"Barbearia", Vector3.new(3851, 485, -11739)},
	{"Casa dos tios", Vector3.new(4434, 491, -12205)},
	{"Casa das tias", Vector3.new(-2233, 495, -16469)},
	{"Posto rodoviário", Vector3.new(-4422, 470, -2740)},
	{"Spawn Base", Vector3.new(3720, 480, 1552)},
}
local names, byName = {}, {}
for _, p in ipairs(Places) do
	names[#names + 1] = p[1]
	byName[p[1]] = p[2]
end
local Tp = {Sel = nil, Gradual = true, Speed = 250, Busy = false}

TabTp:CreateSection("Destino (só funciona dentro do veículo)")
TabTp:CreateDropdown({
	Name = "Escolher lugar",
	Options = names,
	CurrentOption = {},
	MultipleOptions = false,
	Flag = "TpPlace",
	Callback = function(o)
		Tp.Sel = type(o) == "table" and o[1] or o
	end
})
TabTp:CreateToggle({
	Name = "Deslocamento gradual (mais seguro)",
	CurrentValue = true,
	Flag = "TpGradual",
	Callback = function(v) Tp.Gradual = v end
})
TabTp:CreateSlider({
	Name = "Velocidade do deslocamento",
	Range = {100, 600}, Increment = 25,
	Suffix = " studs/s", CurrentValue = 250, Flag = "TpSpeed",
	Callback = function(v) Tp.Speed = v end
})
local function tpCarModel(seat)
	local m = seat.Parent
	while m and m ~= Workspace do
		if m:IsA("Model") and m:FindFirstChild("Management") then return m end
		m = m.Parent
	end
	return seat:FindFirstAncestorWhichIsA("Model")
end
-- Chega no alto e DESCE DEVAGAR (velocidade) ate a altura do destino; so desce se ha chao carregado embaixo.
local function settleCar(seat, root, model, target)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = {model or root.Parent, getChar()}
	local t0, still, last = tick(), 0, root.Position
	while tick() - t0 < 90 do
		task.wait()
		local h = getHum()
		if not (h and h.SeatPart == seat and root.Parent and Tp.Busy) then return false end
		local pos = root.Position
		local dy = pos.Y - (target.Y + 4)
		if dy <= 1 then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			return true
		end
		local ground = Workspace:Raycast(pos, Vector3.new(0, -800, 0), rp)
		local flat = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
		if flat.Magnitude > 60 then
			root.AssemblyLinearVelocity = flat.Unit * math.min(Tp.Speed, 120)
		elseif ground then
			local hv = flat * 1.5
			if hv.Magnitude > 20 then hv = hv.Unit * 20 end
			root.AssemblyLinearVelocity = hv + Vector3.new(0, -math.clamp(dy * 0.4, 5, 28), 0)
			if (pos - last).Magnitude < 0.04 then still = still + 1 else still = 0 end
			if still > 90 then return true end
		else
			root.AssemblyLinearVelocity = Vector3.zero
			if tick() - t0 > 20 then return false end
		end
		root.AssemblyAngularVelocity = Vector3.zero
		last = pos
	end
	return false
end
TabTp:CreateButton({
	Name = "CAR TP: levar o carro até o lugar",
	Callback = function()
		local target = Tp.Sel and byName[Tp.Sel]
		local hum = getHum()
		local seat = hum and hum.SeatPart
		if not target then
			Rayfield:Notify({Title = "CAR TP", Content = "Escolha um lugar primeiro.", Duration = 3})
			return
		end
		if not seat then
			Rayfield:Notify({Title = "CAR TP", Content = "Entre no carro primeiro.", Duration = 3})
			return
		end
		if Tp.Busy then return end
		local root = seat.AssemblyRootPart or seat
		local model = tpCarModel(seat)
		local goal = target + Vector3.new(0, 220, 0)
		Tp.Busy = true
		task.spawn(function()
			if not Tp.Gradual then
				if model then
					local pv = model:GetPivot()
					model:PivotTo(CFrame.new(goal) * (pv - pv.Position))
				else
					root.CFrame = CFrame.new(goal) * (root.CFrame - root.CFrame.Position)
				end
			else
				while Tp.Busy do
					task.wait()
					local h = getHum()
					if not (h and h.SeatPart == seat and root.Parent) then Tp.Busy = false return end
					local d = goal - root.Position
					if d.Magnitude <= Tp.Speed / 30 then break end
					root.AssemblyLinearVelocity = d.Unit * Tp.Speed
					root.AssemblyAngularVelocity = Vector3.zero
				end
			end
			if Tp.Busy then
				local ok = settleCar(seat, root, model, target)
				if not ok then
					Rayfield:Notify({Title = "CAR TP", Content = "Chão não carregou. Carro parado no ar (use Cancelar).", Duration = 4})
				end
			end
			Tp.Busy = false
		end)
	end
})
TabTp:CreateButton({
	Name = "Cancelar deslocamento",
	Callback = function() Tp.Busy = false end
})
end
Rayfield:Notify({
	Title = "ZacK HUB",
	Content = "Carregado. Tudo desativado.",
	Duration = 4
})
end, function(e) return debug.traceback(tostring(e), 2) end)
if not ZK_ok then
	warn("[ZacK HUB] ERRO: " .. tostring(ZK_err))
	if setclipboard then setclipboard(tostring(ZK_err)) end
	Rayfield:Notify({Title = "ZacK HUB: erro ao carregar", Content = tostring(ZK_err):sub(1, 220) .. " (erro copiado, cole no chat)", Duration = 20})
end
