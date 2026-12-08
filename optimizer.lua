--[[
  Optimizer3 (Delta) - manual apply  [versi ringan]
  Toggle cuma memilih opsi. Semua fitur baru dijalankan setelah tombol EKSEKUSI.
  Perubahan umumnya one-way (butuh rejoin untuk kembali),
  kecuali sub-fitur AFK Mode (Layar Hitam, FPS Cap, Mute volume, CoreGui) yang bisa dikembalikan.
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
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
local S = { chars = true, deco = true, loop = true, self = true,
	black = false, fps = false, mute = false, core = false, decoDestroy = true }
local A = {} -- yang sudah benar-benar diterapkan lewat tombol Eksekusi
local cfg = { loopSec = 30, fpsCap = 10 }
local NAMES = {
	chars = "Sembunyikan Karakter", deco = "Hapus Dekorasi & Pangkas Render",
	loop = "Loop Cycle", self = "Karakter Sendiri Ringan",
	black = "Layar Hitam", fps = "FPS Cap", mute = "Mute Suara", core = "Matikan CoreGui",
}
local alive = true
local gui
local allConns, charConns, selfConns = {}, {}, {}
local watchConn

local function track(c) allConns[#allConns + 1] = c return c end
local function strack(c) selfConns[#selfConns + 1] = c return c end
local function disconnectAll(list)
	for i = #list, 1, -1 do pcall(list[i].Disconnect, list[i]) list[i] = nil end
end

-- koneksi per-karakter: buang yang sudah mati supaya tabel tidak membengkak tiap respawn
local charLimit = 48
local function ctrack(c)
	local n = #charConns + 1
	charConns[n] = c
	if n >= charLimit then
		local w = 0
		for k = 1, n do
			local x = charConns[k]
			if x.Connected then
				w += 1
				charConns[w] = x
			end
		end
		for k = w + 1, n do charConns[k] = nil end
		charLimit = math.max(48, w * 2)
	end
	return c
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
	if not pcall(f) then fails[#fails + 1] = label end
end

------------------------------------------------------------------ KARAKTER SENDIRI
local SMOOTH = Enum.Material.SmoothPlastic
local PERF = Enum.RenderFidelity.Performance
local KILL = { Accessory = true, Hat = true, Shirt = true, Pants = true, ShirtGraphic = true,
	SurfaceAppearance = true, Decal = true, Texture = true }

local function clearTex(d)
	if d.TextureID ~= "" then d.TextureID = "" end
end

local function stripSelf(char)
	local n = 0
	for _, d in char:GetDescendants() do
		if KILL[d.ClassName] then
			d:Destroy()
			n += 1
		elseif d:IsA("BasePart") then
			if d.Material ~= SMOOTH then d.Material = SMOOTH end
			if d.Reflectance ~= 0 then d.Reflectance = 0 end
			if d.CastShadow then d.CastShadow = false end
			if d:IsA("MeshPart") then
				pcall(clearTex, d)
				if d.RenderFidelity ~= PERF then d.RenderFidelity = PERF end
			end
			n += 1
		end
	end
	return n
end

------------------------------------------------------------------ CULL JARAK RENDER
local CULL_R = 20 -- stud; 20 stud ~= 5.6 m. ganti 6 kalau mau benar-benar 6 stud
local CULL_R2 = CULL_R * CULL_R
local CULL_BUDGET = 0.0004 -- detik kerja per frame (0.4ms)
local weak = { __mode = "k" }
local cullParts, cullN, cullCursor = {}, 0, 1
local cullSet, cullHidden, cullOrig = setmetatable({}, weak), setmetatable({}, weak), setmetatable({}, weak)

local function cullAdd(i)
	if cullSet[i] then return end
	cullSet[i] = true
	cullN += 1
	cullParts[cullN] = i
end

local function cullOrigin()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then return hrp.Position end
	local cam = workspace.CurrentCamera
	return cam and cam.CFrame.Position
end

local function cullStep()
	if cullN == 0 then return end
	local origin = cullOrigin()
	if not origin then return end
	local t0, k, c = os.clock(), 0, cullCursor
	while c <= cullN do
		local i = cullParts[c]
		if i.Parent then
			c += 1
			local d = i.Position - origin
			if d:Dot(d) > CULL_R2 then
				if not cullHidden[i] then
					cullHidden[i] = true
					local t = i.Transparency
					if t < 1 then
						if cullOrig[i] == nil then cullOrig[i] = t end
						i.Transparency = 1
					end
				end
			elseif cullHidden[i] then
				cullHidden[i] = nil
				local o = cullOrig[i]
				if o ~= nil then
					i.Transparency = o
					cullOrig[i] = nil
				end
			end
		else
			-- objek sudah hilang: buang O(1) (swap-remove), tanpa pass kompaksi besar
			cullSet[i] = nil
			cullParts[c] = cullParts[cullN]
			cullParts[cullN] = nil
			cullN -= 1
		end
		k += 1
		if k >= 32 then
			k = 0
			if os.clock() - t0 > CULL_BUDGET then break end
		end
	end
	if c > cullN then c = 1 end
	cullCursor = c
end

-- kembalikan transparansi & kosongkan daftar (dipakai saat deco OFF / cleanup)
local function cullReset()
	for i in pairs(cullHidden) do
		local o = cullOrig[i]
		if o ~= nil and i.Parent then i.Transparency = o end
		cullOrig[i] = nil
		cullHidden[i] = nil
	end
	table.clear(cullParts)
	table.clear(cullSet)
	cullN, cullCursor = 0, 1
end

------------------------------------------------------------------ DEKORASI
local KEEP = { TouchTransmitter = true, ProximityPrompt = true, ClickDetector = true, DragDetector = true }
local SEAT = { Seat = true, VehicleSeat = true, SpawnLocation = true }

local function hasImportantChild(p)
	for _, c in p:GetChildren() do
		if KEEP[c.ClassName] or c.Name == "TouchInterest"
			or c:IsA("LuaSourceContainer") or c:IsA("Constraint") or c:IsA("JointInstance") then
			return true
		end
	end
	return false
end

-- cek murah dulu, mahal belakangan
local function removable(i)
	if i.CanCollide or i.Transparency >= 1 then return false end
	if SEAT[i.ClassName] then return false end
	local sz = i.Size
	if sz.X * sz.Y * sz.Z > 8 then return false end -- zona trigger besar dibiarkan; naikkan bila dekorasi besar ikut hilang
	if hasImportantChild(i) then return false end
	local a = i.Parent
	while a and a ~= workspace do
		if (a:IsA("Model") and a:FindFirstChildOfClass("Humanoid"))
			or a:IsA("BackpackItem") or a:IsA("Accoutrement") then
			return false
		end
		a = a.Parent
	end
	return true
end

local function doDeco(i)
	if i == Terrain or not i:IsA("BasePart") then return false end
	if removable(i) then
		if A.decoDestroy then i:Destroy() else i.Transparency = 1 end
		return true
	end
	-- part yang selamat ikut daftar cull (part transparan tidak perlu dicull)
	if i.Transparency < 1 or cullHidden[i] then cullAdd(i) end
	return false
end

local decoCnt, decoErr, decoFirstErr = 0, 0, nil
local function processDeco(i)
	local ok, r = pcall(doDeco, i)
	if ok then
		if r then decoCnt += 1 end
	else
		decoErr += 1
		decoFirstErr = decoFirstErr or tostring(r)
	end
end

------------------------------------------------------------------ SCAN (traversal bertahap, budget waktu)
local BUDGET = 0.002
local scanning, rescan, pendingLog = false, false, false

local function scan()
	if scanning then rescan = true return end
	scanning = true
	task.spawn(function()
		repeat
			rescan = false
			decoCnt, decoErr, decoFirstErr = 0, 0, nil
			local stack, sp = {}, 0
			for _, c in workspace:GetChildren() do
				sp += 1
				stack[sp] = c
			end
			local t0, k = os.clock(), 0
			while sp > 0 and alive and A.deco do
				local i = stack[sp]
				stack[sp] = nil
				sp -= 1
				if i.Parent then
					processDeco(i)
					if i.Parent then
						for _, c in i:GetChildren() do
							sp += 1
							stack[sp] = c
						end
					end
				end
				k += 1
				if k >= 32 then
					k = 0
					if os.clock() - t0 > BUDGET then
						task.wait()
						t0 = os.clock()
					end
				end
			end
		until not rescan or not alive
		scanning = false
		if pendingLog and A.deco then
			pendingLog = false
			if decoErr > 0 then
				addLog("err", ("%s: %d objek gagal (%s)"):format(NAMES.deco, decoErr, decoFirstErr or "?"))
			else
				addLog("ok", ("%s: OK (%d objek)"):format(NAMES.deco, decoCnt))
			end
		end
	end)
end

-- antrean objek baru (hanya aktif saat deco ON)
local queue, qh, qt = {}, 1, 0
local function refreshWatch()
	if A.deco then
		if not watchConn then
			watchConn = workspace.DescendantAdded:Connect(function(i)
				qt += 1
				queue[qt] = i
			end)
		end
	elseif watchConn then
		watchConn:Disconnect()
		watchConn = nil
		table.clear(queue)
		qh, qt = 1, 0
		cullReset()
	end
end

-- satu worker untuk antrean + cull; tidur panjang saat deco OFF
task.spawn(function()
	while alive do
		if A.deco then
			if qh <= qt then
				local t0 = os.clock()
				repeat
					local i = queue[qh]
					queue[qh] = nil
					qh += 1
					if i.Parent then processDeco(i) end
				until qh > qt or os.clock() - t0 > BUDGET
				if qh > qt then qh, qt = 1, 0 end
			end
			cullStep()
			task.wait()
		else
			task.wait(0.5)
		end
	end
end)

------------------------------------------------------------------ KARAKTER PEMAIN LAIN
local function stripChar(char)
	local n = 0
	for _, c in char:GetChildren() do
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
		for _, p in Players:GetPlayers() do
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

------------------------------------------------------------------ GLOBAL SETTING (dipakai juga oleh loop)
-- hanya menulis kalau nilainya memang beda (loop memanggil ini berulang)
local origVolume

local GLOBALS = {
	deco = { name = NAMES.deco, fn = function(f)
		try(f, "QualityLevel", function()
			local r = settings().Rendering
			if r.QualityLevel ~= Enum.QualityLevel.Level01 then r.QualityLevel = Enum.QualityLevel.Level01 end
		end)
		try(f, "MeshPartDetailLevel", function()
			local r = settings().Rendering
			if r.MeshPartDetailLevel ~= Enum.MeshPartDetailLevel.Level04 then
				r.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
			end
		end)
		try(f, "Fog", function()
			if Lighting.FogStart ~= 0 then Lighting.FogStart = 0 end
			if Lighting.FogEnd ~= CULL_R then Lighting.FogEnd = CULL_R end
		end)
	end },
	mute = { name = NAMES.mute, fn = function(f)
		try(f, "MasterVolume", function()
			local gs = UserSettings():GetService("UserGameSettings")
			if origVolume == nil then origVolume = gs.MasterVolume end
			if gs.MasterVolume ~= 0 then gs.MasterVolume = 0 end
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
local LOOP_KEYS = { "deco", "mute", "black", "fps", "core" }

local function startLoop()
	loopToken += 1
	local my = loopToken
	task.spawn(function()
		local lastOk
		local cyc = 0
		while true do
			task.wait(cfg.loopSec) -- satu kali tidur, bukan bangun tiap detik
			if not (alive and A.loop and my == loopToken) then break end
			cyc += 1
			local n, bad = 0, {}
			for _, k in ipairs(LOOP_KEYS) do
				if A[k] then
					n += 1
					if #applyGlobal(k, false) > 0 then bad[#bad + 1] = NAMES[k] end
				end
			end
			if A.chars then
				for _, p in Players:GetPlayers() do
					if p ~= LocalPlayer and p.Character then pcall(stripChar, p.Character) end
				end
				n += 1
			end
			if A.self and LocalPlayer.Character then
				pcall(stripSelf, LocalPlayer.Character)
				n += 1
			end
			if cyc % 5 == 0 and A.deco then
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
local function setFeature(key, val)
	S[key] = val
	addLog("info", (NAMES[key] or "Mode dekorasi")
		.. (val and ": dipilih ON (tekan Eksekusi)" or ": dipilih OFF (tekan Eksekusi)"))
end

local function applyFeature(key)
	local was = A[key]
	A[key] = S[key]
	if key == "decoDestroy" then
		if was ~= S.decoDestroy then
			addLog("info", "Mode dekorasi: " .. (S.decoDestroy and "DESTROY" or "TRANSPARAN"))
		end
		return
	end
	if key == "self" then
		if S.self then
			local n = 0
			if LocalPlayer.Character then n = stripSelf(LocalPlayer.Character) end
			addLog("ok", ("%s: OK (%d objek)"):format(NAMES.self, n))
			if #selfConns == 0 then
				strack(LocalPlayer.CharacterAdded:Connect(function(char)
					task.defer(function() if A.self then stripSelf(char) end end)
				end))
			end
		else
			disconnectAll(selfConns)
			addLog("info", NAMES.self .. ": OFF (perubahan permanen sampai rejoin)")
		end
		return
	end
	if key == "chars" then
		if S.chars then
			if not was then hookAllChars() end
		else
			disconnectAll(charConns)
			addLog("info", NAMES.chars .. ": OFF (yang sudah dihapus tidak kembali)")
		end
		return
	end
	if key == "loop" then
		if S.loop then
			addLog("ok", ("Loop Cycle: ON (tiap %d detik)"):format(cfg.loopSec))
			startLoop()
		else
			addLog("info", "Loop Cycle: OFF")
		end
		return
	end
	if S[key] then
		if GLOBALS[key] then applyGlobal(key, true) end
		if key == "deco" then
			pendingLog = true
			refreshWatch()
			scan()
		end
	else
		if UNDO[key] then
			local ok = pcall(UNDO[key])
			addLog(ok and "ok" or "err", NAMES[key] .. (ok and ": OFF (dikembalikan)" or ": OFF (gagal mengembalikan)"))
		elseif NAMES[key] then
			addLog("info", NAMES[key] .. ": OFF (perubahan permanen sampai rejoin)")
		end
		if key == "deco" then refreshWatch() end -- sekaligus mengembalikan transparansi cull
	end
end

-- decoDestroy di depan deco agar modenya sudah terpasang sebelum scan
local EXEC_KEYS = { "self", "chars", "decoDestroy", "deco", "black", "fps", "mute", "core", "loop" }
local function executeAll()
	addLog("info", "Eksekusi pilihan...")
	for _, k in ipairs(EXEC_KEYS) do applyFeature(k) end
	addLog("ok", "Eksekusi selesai")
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

-- TextSize tetap (bukan TextScaled): tanpa hitung ulang teks & tanpa UITextSizeConstraint per elemen
local function txt(cls, props, parent)
	props.TextSize = 12
	props.Font = Enum.Font.Gotham
	if cls == "TextLabel" then props.TextWrapped = true end
	return new(cls, props, parent)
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

-- InputChanged global hanya tersambung selama drag berlangsung (bukan selamanya)
local function makeDraggable(handle, target, onTap)
	track(handle.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
		local moved = false
		local startMouse, startPos = input.Position, target.AbsolutePosition
		local mv, en
		mv = UIS.InputChanged:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseMovement or i == input then
				local d = i.Position - startMouse
				if not moved and d.Magnitude < 5 then return end
				moved = true
				clampPos(target, startPos.X + d.X, startPos.Y + d.Y)
			end
		end)
		en = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				mv:Disconnect()
				en:Disconnect()
				if not moved and onTap then onTap() end
			end
		end)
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

local function addButton(text, fn)
	local r = row(36)
	local b = txt("TextButton", { Size = UDim2.new(1, -8, 1, -6), Position = UDim2.fromOffset(4, 3),
		BackgroundColor3 = C.acc, TextColor3 = C.text, AutoButtonColor = false, Text = text }, r)
	track(b.Activated:Connect(fn))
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

header("PILIH FITUR, LALU EKSEKUSI")
addButton("EKSEKUSI", executeAll)
addToggle("1. Sembunyikan Karakter Pemain Lain", "chars")
addToggle("2. Hapus Dekorasi & Pangkas Render", "deco")
addToggle("   Karakter sendiri ringan (aksesori/tekstur)", "self")
addToggle("3. Loop Cycle (30 detik, re-apply)", "loop")
addToggle("   Mode hapus dekorasi (ON=Destroy)", "decoDestroy")
header("AFK MODE")
addToggle("Layar Hitam (matikan render 3D)", "black")
addToggle("FPS Cap", "fps")
addNumber("   Nilai FPS cap (1-240)", "fpsCap", 1, 240, function()
	addLog("info", "FPS cap: " .. cfg.fpsCap .. " (tekan Eksekusi)")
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
		table.remove(logLabels, 1):Destroy()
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

-- tidak auto apply: pilih toggle, lalu tekan EKSEKUSI

------------------------------------------------------------------ CLEANUP & INIT
local function cleanup()
	alive = false
	disconnectAll(allConns)
	disconnectAll(charConns)
	disconnectAll(selfConns)
	if watchConn then
		watchConn:Disconnect()
		watchConn = nil
	end
	pcall(cullReset) -- kembalikan transparansi part yang sempat dicull
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	if gui then pcall(gui.Destroy, gui) end
end
if getgenv then getgenv().__AFK_OPT = { destroy = cleanup } end

addLog("info", "Skrip siap. Pilih fitur, lalu tekan EKSEKUSI.")
addLog(parentName and "ok" or "err", "Parent GUI: " .. tostring(parentName or "GAGAL"))
addLog(has.hidden and "ok" or "err", "sethiddenproperty: " .. (has.hidden and "tersedia" or "tidak ada"))
addLog(has.fps and "ok" or "err", "setfpscap: " .. (has.fps and "tersedia" or "tidak ada"))
addLog(has.clip and "ok" or "err", "setclipboard: " .. (has.clip and "tersedia" or "tidak ada"))
