--[[
  Optimizer3 (Delta)
  Default nyala: karakter sendiri, pemain lain disembunyikan, dekorasi + render 20 stud, loop 30s.
  Perubahan umumnya one-way (butuh rejoin untuk kembali),
  kecuali sub-fitur AFK Mode (Layar Hitam, FPS Cap, Mute volume, CoreGui) yang bisa dikembalikan.
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local Terrain = workspace:FindFirstChildOfClass("Terrain")

-- bersihkan eksekusi sebelumnya
if getgenv then
	local g = getgenv()
	if g.__AFK_OPT and g.__AFK_OPT.destroy then pcall(g.__AFK_OPT.destroy) end
end

local has = {
	hidden = type(sethiddenproperty) == "function",
	fps = type(setfpscap) == "function",
	clip = type(setclipboard) == "function",
}

------------------------------------------------------------------ STATE
local S = { tex = false, fx = false, chars = true, deco = true, loop = true, self = true,
	black = false, fps = false, mute = false, core = false, decoDestroy = true }
local cfg = { loopSec = 30, fpsCap = 10 }
local NAMES = {
	tex = "Hapus Tekstur", fx = "Partikel/Efek/Bayangan", chars = "Sembunyikan Karakter",
	deco = "Hapus Dekorasi & Pangkas Render", loop = "Loop Cycle", self = "Karakter Sendiri Ringan",
	black = "Layar Hitam", fps = "FPS Cap", mute = "Mute Suara", core = "Matikan CoreGui",
}
local alive = true
local gui
local allConns, watchConns, charConns, selfConns = {}, {}, {}, {}
local function track(c) allConns[#allConns + 1] = c return c end
local function ctrack(c) charConns[#charConns + 1] = c return c end
local function strack(c) selfConns[#selfConns + 1] = c return c end
local function disconnectAll(list)
	for i = #list, 1, -1 do pcall(function() list[i]:Disconnect() end) list[i] = nil end
end

------------------------------------------------------------------ LOG
local MAXLOG = 20
local logLines = {}
local pushLogUI
local function addLog(kind, text)
	local mark = kind == "ok" and "✔" or kind == "err" and "✘" or "•"
	local line = ("[%s] %s %s"):format(os.date("%H:%M:%S"), mark, text)
	logLines[#logLines + 1] = line
	if #logLines > MAXLOG then table.remove(logLines, 1) end
	if pushLogUI then pushLogUI(kind, line) end
end

local function try(fails, label, f)
	local ok = pcall(f)
	if not ok then fails[#fails + 1] = label end
end

------------------------------------------------------------------ FITUR PER-OBJEK
local SMOOTH = Enum.Material.SmoothPlastic
local TEX_DESTROY = { Texture = true, Decal = true, SurfaceAppearance = true,
	Shirt = true, Pants = true, ShirtGraphic = true }
local FX_DESTROY = { ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true,
	Sparkles = true, Highlight = true, Explosion = true, Atmosphere = true, Sky = true, Clouds = true,
	BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
	DepthOfFieldEffect = true, SunRaysEffect = true }

local function doTex(i)
	if TEX_DESTROY[i.ClassName] then i:Destroy() return true end
	if i:IsA("BasePart") then
		if i.Material ~= SMOOTH then i.Material = SMOOTH end
		if i.Reflectance ~= 0 then i.Reflectance = 0 end
		if i:IsA("MeshPart") then
			i.RenderFidelity = Enum.RenderFidelity.Performance
			if i.TextureID ~= "" then i.TextureID = "" end
		end
		return true
	end
	return false
end

local function doFx(i)
	if FX_DESTROY[i.ClassName] then i:Destroy() return true end
	if i:IsA("BasePart") and i.CastShadow then i.CastShadow = false return true end
	return false
end

local function stripSelf(char)
	local n = 0
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("Face") then continue end
		if d:IsA("Accessory") or d:IsA("Hat") or d:IsA("Shirt") or d:IsA("Pants")
			or d:IsA("ShirtGraphic") or d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture") then
			d:Destroy()
			n += 1
		elseif d:IsA("BasePart") then
			if d.Material ~= SMOOTH then d.Material = SMOOTH end
			if d.Reflectance ~= 0 then d.Reflectance = 0 end
			if d.CastShadow then d.CastShadow = false end
			if d:IsA("MeshPart") then
				pcall(function() if d.TextureID ~= "" then d.TextureID = "" end end)
				d.RenderFidelity = Enum.RenderFidelity.Performance
			end
			n += 1
		end
	end
	return n
end

local function hasImportantChild(p)
	for _, c in ipairs(p:GetChildren()) do
		local cn = c.ClassName
		if cn == "TouchTransmitter" or c.Name == "TouchInterest" or cn == "ProximityPrompt"
			or cn == "ClickDetector" or cn == "DragDetector"
			or c:IsA("LuaSourceContainer") or c:IsA("Constraint") or c:IsA("JointInstance") then
			return true
		end
	end
	return false
end

local function doDeco(i)
	if not i:IsA("BasePart") or i.CanCollide or i.Transparency >= 1 then return false end
	if i:IsA("Seat") or i:IsA("VehicleSeat") or i:IsA("SpawnLocation") then return false end
	if hasImportantChild(i) then return false end
	local sz = i.Size
	if sz.X * sz.Y * sz.Z > 8 then return false end -- ponytail: zona trigger besar dibiarkan; naikkan bila dekorasi besar ikut hilang
	local a = i.Parent
	while a and a ~= workspace do
		if (a:IsA("Model") and a:FindFirstChildOfClass("Humanoid"))
			or a:IsA("BackpackItem") or a:IsA("Accoutrement") then
			return false
		end
		a = a.Parent
	end
	if S.decoDestroy then i:Destroy() else i.Transparency = 1 end
	return true
end

-- urutan: yang paling membebaskan RAM dulu
local FEATS = {
	{ key = "tex", fn = doTex },
	{ key = "fx", fn = doFx }, { key = "deco", fn = doDeco },
}
local cnt, errc, firstErr = {}, {}, {}
local function resetCounters()
	for _, f in ipairs(FEATS) do cnt[f.key] = 0 errc[f.key] = 0 firstErr[f.key] = nil end
end
resetCounters()

local function processInst(i)
	if i == Terrain then return end
	for _, f in ipairs(FEATS) do
		if S[f.key] then
			local ok, r = pcall(f.fn, i)
			if ok then
				if r then cnt[f.key] += 1 end
			else
				errc[f.key] += 1
				firstErr[f.key] = firstErr[f.key] or tostring(r)
			end
			if i.Parent == nil then return end
		end
	end
end

------------------------------------------------------------------ SCAN (traversal bertahap, budget waktu)
local BUDGET = 0.002
local scanning, rescan = false, false
local pendingLog = {}

local function scan()
	if scanning then rescan = true return end
	scanning = true
	task.spawn(function()
		repeat
			rescan = false
			resetCounters()
			local t0 = os.clock()
			local stack = {}
			for _, root in ipairs({ workspace, Lighting, SoundService }) do
				for _, c in ipairs(root:GetChildren()) do stack[#stack + 1] = c end
			end
			while #stack > 0 and alive do
				local i = table.remove(stack)
				if i.Parent then
					processInst(i)
					if i.Parent then
						for _, c in ipairs(i:GetChildren()) do stack[#stack + 1] = c end
					end
				end
				if os.clock() - t0 > BUDGET then task.wait() t0 = os.clock() end
			end
		until not rescan or not alive
		scanning = false
		pcall(collectgarbage, "collect")
		for _, f in ipairs(FEATS) do
			if pendingLog[f.key] and S[f.key] then
				pendingLog[f.key] = nil
				if errc[f.key] > 0 then
					addLog("err", ("%s: %d objek gagal (%s)"):format(NAMES[f.key], errc[f.key], firstErr[f.key] or "?"))
				else
					addLog("ok", ("%s: OK (%d objek)"):format(NAMES[f.key], cnt[f.key]))
				end
			end
		end
	end)
end

-- antrean objek baru
local queue, qh, qt = {}, 1, 0
local watching = false
local function refreshWatch()
	local need = S.tex or S.fx or S.deco
	if need and not watching then
		watching = true
		for _, root in ipairs({ workspace, Lighting, SoundService }) do
			watchConns[#watchConns + 1] = root.DescendantAdded:Connect(function(i)
				qt += 1
				queue[qt] = i
			end)
		end
	elseif not need and watching then
		watching = false
		disconnectAll(watchConns)
	end
end

task.spawn(function()
	while alive do
		if qh <= qt then
			local t0 = os.clock()
			while qh <= qt and os.clock() - t0 < BUDGET do
				local i = queue[qh]
				queue[qh] = nil
				qh += 1
				if i.Parent then processInst(i) end
			end
			if qh > qt then qh, qt = 1, 0 end
			task.wait()
		else
			task.wait(0.25)
		end
	end
end)

------------------------------------------------------------------ CULL JARAK RENDER
local CULL_R = 20 -- stud; 20 stud ~= 5.6 m. ganti 6 kalau mau benar-benar 6 stud
local CULL_TICK = 1
local cullOrig = {}
local cullBusy = false
local function cullPass()
	if cullBusy then return end
	cullBusy = true
	task.spawn(function()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local cam = workspace.CurrentCamera
		local origin = hrp and hrp.Position or (cam and cam.CFrame.Position)
		if not origin then cullBusy = false return end
		local r2 = CULL_R * CULL_R
		local t0 = os.clock()
		local stack = {}
		for _, c in ipairs(workspace:GetChildren()) do stack[#stack + 1] = c end
		while #stack > 0 and alive do
			local i = table.remove(stack)
			if i.Parent then
				if i:IsA("BasePart") and not i:IsA("Terrain") then
					local d = i.Position - origin
					if d:Dot(d) > r2 then
						if i.Transparency < 1 then
							if cullOrig[i] == nil then cullOrig[i] = i.Transparency end
							i.Transparency = 1
						end
					elseif cullOrig[i] ~= nil then
						i.Transparency = cullOrig[i]
						cullOrig[i] = nil
					end
				end
				for _, c in ipairs(i:GetChildren()) do stack[#stack + 1] = c end
			end
			if os.clock() - t0 > BUDGET then task.wait() t0 = os.clock() end
		end
		cullBusy = false
	end)
end

task.spawn(function()
	while alive do
		task.wait(CULL_TICK)
		if S.deco then cullPass() end
	end
end)

------------------------------------------------------------------ KARAKTER PEMAIN LAIN
local function stripChar(char)
	local n = 0
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Humanoid") then
			local a = c:FindFirstChildOfClass("Animator")
			if a then a:Destroy() n += 1 end
		elseif c.Name ~= "HumanoidRootPart" then
			c:Destroy()
			n += 1
		end
	end
	return n
end

local function hookHumanoid(h)
	ctrack(h.ChildAdded:Connect(function(x)
		if x:IsA("Animator") then
			task.defer(function() if S.chars then pcall(x.Destroy, x) end end)
		end
	end))
end

local function hookChar(char)
	local n = stripChar(char)
	local h = char:FindFirstChildOfClass("Humanoid")
	if h then hookHumanoid(h) end
	ctrack(char.ChildAdded:Connect(function(c)
		if c:IsA("Humanoid") then
			task.defer(function()
				if not S.chars then return end
				local a = c:FindFirstChildOfClass("Animator")
				if a then pcall(a.Destroy, a) end
				hookHumanoid(c)
			end)
		elseif c.Name ~= "HumanoidRootPart" then
			task.defer(function() if S.chars then pcall(c.Destroy, c) end end)
		end
	end))
	return n
end

local function hookPlayer(p)
	if p == LocalPlayer then return 0 end
	local n = 0
	if p.Character then n = hookChar(p.Character) end
	ctrack(p.CharacterAdded:Connect(function(char) if S.chars then hookChar(char) end end))
	return n
end

local function hookAllChars()
	local total, pc = 0, 0
	local ok, err = pcall(function()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then pc += 1 end
			total += hookPlayer(p)
		end
		ctrack(Players.PlayerAdded:Connect(function(p) if S.chars then hookPlayer(p) end end))
	end)
	if ok then
		addLog("ok", ("%s: OK (%d objek, %d pemain)"):format(NAMES.chars, total, pc))
	else
		addLog("err", ("%s: GAGAL (%s)"):format(NAMES.chars, tostring(err)))
	end
end

local function unhookChars()
	disconnectAll(charConns)
end

------------------------------------------------------------------ GLOBAL SETTING (dipakai juga oleh loop)
local origVolume
local function setQuality(f)
	try(f, "QualityLevel", function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
end

local GLOBALS = {
	fx = { name = NAMES.fx, fn = function(f)
		try(f, "GlobalShadows", function() Lighting.GlobalShadows = false end)
		if has.hidden then
			try(f, "Technology", function() sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility) end)
			if Terrain then
				try(f, "TerrainDecoration", function() sethiddenproperty(Terrain, "Decoration", false) end)
			end
		else
			f[#f + 1] = "Technology/Decoration (sethiddenproperty tidak ada)"
		end
		if Terrain then
			try(f, "Air", function()
				Terrain.WaterWaveSize = 0
				Terrain.WaterWaveSpeed = 0
				Terrain.WaterReflectance = 0
			end)
		end
		setQuality(f)
	end },
	deco = { name = NAMES.deco, fn = function(f)
		setQuality(f)
		try(f, "MeshPartDetailLevel", function() settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04 end)
		try(f, "Fog", function() Lighting.FogStart = 0 Lighting.FogEnd = CULL_R end)
	end },
	mute = { name = NAMES.mute, fn = function(f)
		try(f, "MasterVolume", function()
			local gs = UserSettings():GetService("UserGameSettings")
			if origVolume == nil then origVolume = gs.MasterVolume end
			gs.MasterVolume = 0
		end)
	end },
	black = { name = NAMES.black, fn = function(f)
		try(f, "Set3dRenderingEnabled", function() RunService:Set3dRenderingEnabled(false) end)
	end },
	fps = { name = NAMES.fps, fn = function(f)
		if has.fps then
			try(f, "setfpscap", function() setfpscap(cfg.fpsCap) end)
		else
			f[#f + 1] = "setfpscap tidak didukung"
		end
	end },
	core = { name = NAMES.core, fn = function(f)
		try(f, "SetCoreGuiEnabled", function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
	end },
}

local UNDO = {
	black = function() RunService:Set3dRenderingEnabled(true) end,
	fps = function() if has.fps then setfpscap(60) end end,
	core = function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end,
	mute = function()
		if origVolume ~= nil then UserSettings():GetService("UserGameSettings").MasterVolume = origVolume end
	end,
}

local function applyGlobal(key, announce)
	local g = GLOBALS[key]
	local fails = {}
	if not g then return fails end
	local ok, err = pcall(g.fn, fails)
	if not ok then fails[#fails + 1] = tostring(err) end
	if announce then
		if #fails == 0 then
			addLog("ok", g.name .. ": OK")
		else
			addLog("err", ("%s: GAGAL sebagian (%s)"):format(g.name, table.concat(fails, ", ")))
		end
	end
	return fails
end

------------------------------------------------------------------ LOOP CYCLE
local loopToken = 0
local LOOP_KEYS = { "fx", "deco", "mute", "black", "fps", "core" }

local function startLoop()
	loopToken += 1
	local my = loopToken
	task.spawn(function()
		local lastOk
		local cyc = 0
		while alive and S.loop and my == loopToken do
			local t = 0
			while t < cfg.loopSec and alive and S.loop and my == loopToken do
				task.wait(1)
				t += 1
			end
			if not (alive and S.loop and my == loopToken) then break end
			cyc += 1
			local n, bad = 0, {}
			for _, k in ipairs(LOOP_KEYS) do
				if S[k] then
					n += 1
					if #applyGlobal(k, false) > 0 then bad[#bad + 1] = NAMES[k] end
				end
			end
			if S.chars then
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character then pcall(stripChar, p.Character) end
				end
				n += 1
			end
			if S.self and LocalPlayer.Character then
				pcall(stripSelf, LocalPlayer.Character)
				n += 1
			end
			if cyc % 5 == 0 then
				refreshWatch()
				scan()
			end
			local okNow = #bad == 0
			if okNow ~= lastOk then
				lastOk = okNow
				if okNow then
					addLog("ok", ("Loop: re-apply OK (%d fitur)"):format(n))
				else
					addLog("err", "Loop: gagal -> " .. table.concat(bad, ", "))
				end
			end
		end
	end)
end

------------------------------------------------------------------ TOGGLE HANDLER
local OBJ = { tex = true, fx = true, deco = true }

local function setFeature(key, val)
	S[key] = val
	if key == "decoDestroy" then
		addLog("info", "Mode dekorasi: " .. (val and "DESTROY" or "TRANSPARAN"))
		if S.deco then pendingLog.deco = true scan() end
		return
	end
	if key == "self" then
		if val then
			local n = 0
			if LocalPlayer.Character then n = stripSelf(LocalPlayer.Character) end
			addLog("ok", ("%s: OK (%d objek)"):format(NAMES.self, n))
			if #selfConns == 0 then
				strack(LocalPlayer.CharacterAdded:Connect(function(char)
					task.defer(function() if S.self then stripSelf(char) end end)
				end))
			end
		else
			disconnectAll(selfConns)
			addLog("info", NAMES.self .. ": OFF (perubahan permanen sampai rejoin)")
		end
		return
	end
	if key == "loop" then
		if val then
			addLog("ok", ("Loop Cycle: ON (tiap %d detik)"):format(cfg.loopSec))
			startLoop()
		else
			addLog("info", "Loop Cycle: OFF")
		end
		return
	end
	if key == "chars" then
		if val then
			hookAllChars()
		else
			unhookChars()
			addLog("info", NAMES.chars .. ": OFF (yang sudah dihapus tidak kembali)")
		end
		return
	end
	if val then
		if GLOBALS[key] then applyGlobal(key, true) end
		if OBJ[key] then
			pendingLog[key] = true
			refreshWatch()
			scan()
		end
	else
		if UNDO[key] then
			local ok = pcall(UNDO[key])
			addLog(ok and "ok" or "err", NAMES[key] .. (ok and ": OFF (dikembalikan)" or ": OFF (gagal mengembalikan)"))
		else
			addLog("info", NAMES[key] .. ": OFF (perubahan permanen sampai rejoin)")
		end
		if OBJ[key] then refreshWatch() end
	end
end

------------------------------------------------------------------ UI
local C = {
	bg = Color3.fromRGB(22, 22, 26), bar = Color3.fromRGB(38, 38, 46), row = Color3.fromRGB(30, 30, 36),
	text = Color3.fromRGB(232, 232, 238), dim = Color3.fromRGB(150, 150, 160),
	on = Color3.fromRGB(46, 160, 90), off = Color3.fromRGB(110, 55, 55), acc = Color3.fromRGB(60, 110, 200),
	good = Color3.fromRGB(110, 220, 140), bad = Color3.fromRGB(240, 110, 110),
}

local function new(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function txt(cls, props, parent)
	props.TextScaled = true
	props.Font = Enum.Font.Gotham
	local o = new(cls, props)
	new("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 7 }, o)
	o.Parent = parent
	return o
end

gui = new("ScreenGui", { Name = "AFKOpt_" .. math.random(1000, 9999), ResetOnSpawn = false,
	IgnoreGuiInset = true, DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)

local parentName
do
	local candidates = {}
	if type(gethui) == "function" then
		candidates[#candidates + 1] = { "gethui", function() return gethui() end }
	end
	candidates[#candidates + 1] = { "CoreGui", function() return game:GetService("CoreGui") end }
	candidates[#candidates + 1] = { "PlayerGui", function() return LocalPlayer:WaitForChild("PlayerGui") end }
	for _, c in ipairs(candidates) do
		local ok, target = pcall(c[2])
		if ok and target then
			local ok2 = pcall(function() gui.Parent = target end)
			if ok2 and gui.Parent == target then parentName = c[1] break end
		end
	end
end

local function clampPos(obj, x, y)
	local sw, sh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
	if sw <= 0 or sh <= 0 then return end
	local w, h = obj.AbsoluteSize.X, obj.AbsoluteSize.Y
	x = math.clamp(x, 0, math.max(0, sw - w))
	y = math.clamp(y, 0, math.max(0, sh - h))
	obj.Position = UDim2.fromScale(x / sw, y / sh)
end

local function makeDraggable(handle, target, onTap)
	local dragging, moved, startInput, startMouse, startPos = false, false
	track(handle.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging, moved = true, false
			startInput, startMouse, startPos = input, input.Position, target.AbsolutePosition
			local c
			c = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					c:Disconnect()
					dragging = false
					if not moved and onTap then onTap() end
				end
			end)
		end
	end))
	track(UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input == startInput then
			local d = input.Position - startMouse
			if not moved and d.Magnitude < 5 then return end
			moved = true
			clampPos(target, startPos.X + d.X, startPos.Y + d.Y)
		end
	end))
end

-- Icon
local icon = txt("TextButton", { Name = "Icon", Text = "OPT", TextColor3 = C.text, BackgroundColor3 = C.acc,
	AutoButtonColor = false, Size = UDim2.fromScale(0.07, 0.07), Position = UDim2.fromScale(0.01, 0.25), Active = true }, gui)
new("UIAspectRatioConstraint", { AspectRatio = 1 }, icon)
new("UISizeConstraint", { MinSize = Vector2.new(34, 34), MaxSize = Vector2.new(52, 52) }, icon)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, icon)

-- Menu
local menu = new("Frame", { Name = "Menu", BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true,
	Size = UDim2.fromScale(0.44, 0.72), Position = UDim2.fromScale(0.12, 0.14) }, gui)
new("UISizeConstraint", { MinSize = Vector2.new(270, 230), MaxSize = Vector2.new(400, 520) }, menu)
new("UICorner", { CornerRadius = UDim.new(0, 6) }, menu)

local title = new("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.bar, BorderSizePixel = 0, Active = true }, menu)
txt("TextLabel", { Size = UDim2.new(1, -12, 1, -6), Position = UDim2.fromOffset(8, 3), BackgroundTransparency = 1,
	Text = "Optimasi AFK  (geser di sini)", TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left }, title)

local tabs = new("Frame", { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, menu)
local tabFeat = txt("TextButton", { Size = UDim2.new(0.5, -2, 1, -2), Position = UDim2.fromOffset(1, 1), Text = "Fitur",
	TextColor3 = C.text, BackgroundColor3 = C.acc, AutoButtonColor = false }, tabs)
local tabLog = txt("TextButton", { Size = UDim2.new(0.5, -2, 1, -2), Position = UDim2.new(0.5, 1, 0, 1), Text = "Log",
	TextColor3 = C.text, BackgroundColor3 = C.bar, AutoButtonColor = false }, tabs)

local function scroller(parent, props)
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.ScrollBarThickness = 4
	props.CanvasSize = UDim2.new()
	props.AutomaticCanvasSize = Enum.AutomaticSize.Y
	props.ScrollingDirection = Enum.ScrollingDirection.Y
	local s = new("ScrollingFrame", props, parent)
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, s)
	return s
end

local featPage = scroller(menu, { Position = UDim2.new(0, 4, 0, 58), Size = UDim2.new(1, -8, 1, -62) })
local logPage = new("Frame", { Position = UDim2.new(0, 4, 0, 58), Size = UDim2.new(1, -8, 1, -62),
	BackgroundTransparency = 1, Visible = false }, menu)

local function showTab(feat)
	featPage.Visible = feat
	logPage.Visible = not feat
	tabFeat.BackgroundColor3 = feat and C.acc or C.bar
	tabLog.BackgroundColor3 = feat and C.bar or C.acc
end
track(tabFeat.Activated:Connect(function() showTab(true) end))
track(tabLog.Activated:Connect(function() showTab(false) end))

-- baris fitur
local order = 0
local function row(h, color)
	order += 1
	return new("Frame", { Size = UDim2.new(1, -6, 0, h), BackgroundColor3 = color or C.row,
		BorderSizePixel = 0, LayoutOrder = order }, featPage)
end

local function header(text)
	local r = row(22, C.bar)
	txt("TextLabel", { Size = UDim2.new(1, -12, 1, -6), Position = UDim2.fromOffset(6, 3), BackgroundTransparency = 1,
		Text = text, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left }, r)
end

local function addToggle(text, key)
	local r = row(34)
	txt("TextLabel", { Size = UDim2.new(1, -70, 1, -4), Position = UDim2.fromOffset(6, 2), BackgroundTransparency = 1,
		Text = text, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left }, r)
	local b = txt("TextButton", { Size = UDim2.fromOffset(52, 22), Position = UDim2.new(1, -58, 0.5, -11),
		TextColor3 = C.text, AutoButtonColor = false, Text = "OFF", BackgroundColor3 = C.off }, r)
	local function paint()
		b.Text = S[key] and "ON" or "OFF"
		b.BackgroundColor3 = S[key] and C.on or C.off
	end
	track(b.Activated:Connect(function()
		setFeature(key, not S[key])
		paint()
	end))
	paint()
end

local function addNumber(text, key, lo, hi, after)
	local r = row(30)
	txt("TextLabel", { Size = UDim2.new(1, -70, 1, -4), Position = UDim2.fromOffset(6, 2), BackgroundTransparency = 1,
		Text = text, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left }, r)
	local box = txt("TextBox", { Size = UDim2.fromOffset(52, 22), Position = UDim2.new(1, -58, 0.5, -11),
		BackgroundColor3 = C.bar, TextColor3 = C.text, Text = tostring(cfg[key]), ClearTextOnFocus = false }, r)
	track(box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			cfg[key] = math.clamp(math.floor(n), lo, hi)
			after()
		end
		box.Text = tostring(cfg[key])
	end))
end

addToggle("1. Hapus Tekstur & SmoothPlastic", "tex")
addToggle("2. Matikan Partikel, Efek Lighting & Bayangan", "fx")
addToggle("3. Sembunyikan Karakter Pemain Lain", "chars")
addToggle("4. Hapus Dekorasi Non-Solid & Pangkas Render", "deco")
addToggle("   Karakter sendiri ringan (aksesori/tekstur)", "self")
addToggle("5. Loop Cycle (30 detik, re-apply setting)", "loop")
addToggle("   Mode hapus dekorasi (ON=Destroy)", "decoDestroy")
header("6. AFK MODE")
addToggle("Layar Hitam (matikan render 3D)", "black")
addToggle("FPS Cap", "fps")
addNumber("   Nilai FPS cap (1-240)", "fpsCap", 1, 240, function()
	if S.fps then applyGlobal("fps", true) end
end)
addToggle("Mute Semua Suara", "mute")
addToggle("Matikan CoreGui", "core")

-- halaman log
local logBar = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1 }, logPage)
local btnClear = txt("TextButton", { Size = UDim2.new(0.5, -2, 1, 0), Text = "Clear", TextColor3 = C.text,
	BackgroundColor3 = C.bar, AutoButtonColor = false }, logBar)
local btnCopy = txt("TextButton", { Size = UDim2.new(0.5, -2, 1, 0), Position = UDim2.new(0.5, 2, 0, 0), Text = "Copy",
	TextColor3 = C.text, BackgroundColor3 = C.bar, AutoButtonColor = false }, logBar)
local logScroll = scroller(logPage, { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 1, -28) })

local logLabels, logOrder = {}, 0
pushLogUI = function(kind, line)
	logOrder += 1
	local lbl = new("TextLabel", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, TextWrapped = true, TextSize = 12, Font = Enum.Font.Code,
		TextXAlignment = Enum.TextXAlignment.Left, Text = line, LayoutOrder = logOrder,
		TextColor3 = kind == "ok" and C.good or kind == "err" and C.bad or C.dim }, logScroll)
	logLabels[#logLabels + 1] = lbl
	if #logLabels > MAXLOG then
		local old = table.remove(logLabels, 1)
		old:Destroy()
	end
	task.defer(function()
		if alive then logScroll.CanvasPosition = Vector2.new(0, 1e6) end
	end)
end

track(btnClear.Activated:Connect(function()
	for _, l in ipairs(logLabels) do l:Destroy() end
	logLabels = {}
	logLines = {}
end))
track(btnCopy.Activated:Connect(function()
	if has.clip then
		local ok = pcall(setclipboard, table.concat(logLines, "\n"))
		addLog(ok and "ok" or "err", ok and "Log disalin ke clipboard" or "Gagal menyalin log")
	else
		addLog("err", "setclipboard tidak didukung")
	end
end))

-- drag & responsif
makeDraggable(icon, icon, function() menu.Visible = not menu.Visible end)
makeDraggable(title, menu, nil)
track(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	task.defer(function()
		if not alive then return end
		for _, o in ipairs({ icon, menu }) do
			clampPos(o, o.AbsolutePosition.X, o.AbsolutePosition.Y)
		end
	end)
end))

setFeature("self", true)
setFeature("chars", true)
setFeature("deco", true)
setFeature("loop", true)

------------------------------------------------------------------ CLEANUP & INIT
local function cleanup()
	alive = false
	disconnectAll(allConns)
	disconnectAll(watchConns)
	disconnectAll(charConns)
	disconnectAll(selfConns)
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	if gui then pcall(function() gui:Destroy() end) end
end
if getgenv then getgenv().__AFK_OPT = { destroy = cleanup } end

addLog("info", "Skrip siap. Default: 3,4,5 nyala; 1,2 mati.")
addLog(parentName and "ok" or "err", "Parent GUI: " .. tostring(parentName or "GAGAL"))
addLog(has.hidden and "ok" or "err", "sethiddenproperty: " .. (has.hidden and "tersedia" or "tidak ada"))
addLog(has.fps and "ok" or "err", "setfpscap: " .. (has.fps and "tersedia" or "tidak ada"))
addLog(has.clip and "ok" or "err", "setclipboard: " .. (has.clip and "tersedia" or "tidak ada"))
