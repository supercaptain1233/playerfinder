--[[ FindIt 3 - protected build ]]
-- protection: silent boot, guarded callbacks, supervised loops, guardian, respawn recovery
local VER = "1.2"
local TAG = "[findit3]"
local LOUD = false
local ERRS = 0
local LASTERR = ""
local function log(m) pcall(function() print(TAG .. " " .. tostring(m)) end) end
local function note(e)
 ERRS = ERRS + 1
 LASTERR = tostring(e)
 log("swallowed: " .. LASTERR)
end
local function guard(fn)
 return function(...)
  local r = table.pack(pcall(fn, ...))
  if not r[1] then note(r[2]) end
  return table.unpack(r, 2, r.n)
 end
end
if getgenv().FINDIT then pcall(function() getgenv().FINDIT.destroy() end) end
local function fatal(e)
 if not LOUD then return end
 pcall(function()
  local sg = Instance.new("ScreenGui")
  sg.IgnoreGuiInset = true
  sg.ResetOnSpawn = false
  sg.DisplayOrder = 999
  sg.Parent = (gethui and gethui()) or game:GetService("CoreGui")
  local f = Instance.new("Frame")
  f.Size = UDim2.new(0, 300, 0, 170)
  f.Position = UDim2.new(0.5, -150, 0.5, -85)
  f.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
  f.BorderSizePixel = 0
  f.Parent = sg
  local u = Instance.new("UICorner")
  u.CornerRadius = UDim.new(0, 10)
  u.Parent = f
  local t = Instance.new("TextLabel")
  t.Size = UDim2.new(1, -16, 1, -16)
  t.Position = UDim2.new(0, 8, 0, 8)
  t.BackgroundTransparency = 1
  t.TextColor3 = Color3.fromRGB(255, 118, 118)
  t.TextXAlignment = Enum.TextXAlignment.Left
  t.TextYAlignment = Enum.TextYAlignment.Top
  t.TextWrapped = true
  t.Font = Enum.Font.Code
  t.TextSize = 12
  t.Text = tostring(e)
  t.Parent = f
 end)
end
local function boot()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local WS = game:GetService("Workspace")
local CORE = (gethui and gethui()) or game:GetService("CoreGui")
local V3 = Vector3.new
local C3 = Color3.fromRGB
local UD2 = UDim2.new
local UD = UDim.new
local LP = Players.LocalPlayer
local waited = 0
while not LP and waited < 60 do
 task.wait(0.1)
 LP = Players.LocalPlayer
 waited = waited + 1
end
if not LP then error("no LocalPlayer") end
local CAM = WS.CurrentCamera
local function cam()
 if WS.CurrentCamera then CAM = WS.CurrentCamera end
 return CAM
end
waited = 0
while not cam() and waited < 60 do
 task.wait(0.1)
 waited = waited + 1
end
local function clamp(v, lo, hi)
 if v < lo then return lo end
 if v > hi then return hi end
 return v
end
local function d2(a, b)
 local dx = a.X - b.X
 local dz = a.Z - b.Z
 return math.sqrt(dx * dx + dz * dz)
end
local function easeInOut(t)
 if t < 0.5 then return 2 * t * t end
 return 1 - math.pow(-2 * t + 2, 2) / 2
end
local function viewport()
 local c = cam()
 if c then return c.ViewportSize end
 return Vector2.new(800, 600)
end
local CFG = {
 boxW = 258,
 boxH = 268,
 circleSize = 56,
 tpTime = 0.85,
 tpArc = 3.2,
 scanRate = 0.35,
 maxResults = 12,
}
local ST = {
 alive = true,
 moveMode = false,
 busy = false,
 selected = nil,
 results = {},
 lastScan = 0,
 lastType = 0,
 registry = {},
 heartbeat = 0,
}
local RED = C3(214, 62, 62)
local GREEN = C3(58, 208, 108)
local BG = C3(16, 17, 22)
local FG = C3(232, 236, 242)
local MUT = C3(126, 134, 148)
local CHIP = C3(30, 33, 40)
local gui = Instance.new("ScreenGui")
gui.Name = "FINDIT"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 880
local function attachGui()
 local okp = pcall(function() gui.Parent = CORE end)
 if not okp or not gui.Parent then
  pcall(function() gui.Parent = game:GetService("CoreGui") end)
 end
end
for i = 1, 8 do
 attachGui()
 if gui.Parent then break end
 task.wait(0.15)
end
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() if protectgui then protectgui(gui) end end)
local function corner(inst, r)
 local c = Instance.new("UICorner")
 c.CornerRadius = r
 c.Parent = inst
 return c
end
local function stroke(inst, col, th, tr)
 local s = Instance.new("UIStroke")
 s.Color = col
 s.Thickness = th
 s.Transparency = tr or 0
 s.Parent = inst
 return s
end
local function pad(inst, a)
 local p = Instance.new("UIPadding")
 p.PaddingTop = UD(0, a)
 p.PaddingBottom = UD(0, a)
 p.PaddingLeft = UD(0, a)
 p.PaddingRight = UD(0, a)
 p.Parent = inst
 return p
end
local function dragOf(frame, handle, onlyWhen)
 local on = false
 local sp = nil
 local sm = nil
 handle.InputBegan:Connect(guard(function(i)
  if onlyWhen and not onlyWhen() then return end
  if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
   on = true
   sp = frame.Position
   sm = i.Position
  end
 end))
 UIS.InputChanged:Connect(guard(function(i)
  if not on then return end
  if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
   local vp = viewport()
   local dl = i.Position - sm
   frame.Position = UD2(0, clamp(sp.X.Offset + dl.X, -30, vp.X - 50), 0, clamp(sp.Y.Offset + dl.Y, -30, vp.Y - 50))
  end
 end))
 UIS.InputEnded:Connect(guard(function(i)
  if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
   on = false
  end
 end))
end
local panel = Instance.new("Frame")
panel.Size = UD2(0, CFG.boxW, 0, CFG.boxH)
panel.Position = UD2(0, 16, 0, 96)
panel.BackgroundColor3 = BG
panel.BackgroundTransparency = 0.04
panel.BorderSizePixel = 0
panel.Parent = gui
corner(panel, UD(0, 14))
local panelStroke = stroke(panel, C3(70, 78, 92), 1, 0.55)
local header = Instance.new("Frame")
header.Size = UD2(1, 0, 0, 34)
header.BackgroundTransparency = 1
header.Parent = panel
local title = Instance.new("TextLabel")
title.Size = UD2(1, -104, 1, 0)
title.Position = UD2(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "TP to Player"
title.TextColor3 = FG
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = header
local function headerBtn(glyph, xOff, col)
 local b = Instance.new("TextButton")
 b.Size = UD2(0, 26, 0, 24)
 b.Position = UD2(1, xOff, 0, 5)
 b.BackgroundColor3 = CHIP
 b.BorderSizePixel = 0
 b.Text = glyph
 b.TextColor3 = col or FG
 b.TextSize = 14
 b.Font = Enum.Font.GothamBold
 b.AutoButtonColor = false
 b.Parent = header
 corner(b, UD(0, 7))
 return b
end
local bMove = headerBtn("+", -94, C3(120, 200, 255))
local bCircle = headerBtn("o", -64, C3(190, 190, 200))
local bClose = headerBtn("x", -34, C3(255, 150, 150))
local body = Instance.new("Frame")
body.Size = UD2(1, -20, 1, -44)
body.Position = UD2(0, 10, 0, 38)
body.BackgroundTransparency = 1
body.Parent = panel
local searchWrap = Instance.new("Frame")
searchWrap.Size = UD2(1, 0, 0, 36)
searchWrap.BackgroundColor3 = C3(24, 26, 32)
searchWrap.BorderSizePixel = 0
searchWrap.Parent = body
corner(searchWrap, UD(0, 9))
stroke(searchWrap, C3(58, 64, 76), 1, 0.5)
local search = Instance.new("TextBox")
search.Size = UD2(1, -66, 1, -8)
search.Position = UD2(0, 30, 0, 4)
search.BackgroundTransparency = 1
search.Text = ""
search.PlaceholderText = "type a name or 2 letters"
search.PlaceholderColor3 = C3(96, 102, 114)
search.TextColor3 = FG
search.TextXAlignment = Enum.TextXAlignment.Left
search.Font = Enum.Font.Gotham
search.TextSize = 13
search.ClearTextOnFocus = false
search.Parent = searchWrap
local clearBtn = Instance.new("TextButton")
clearBtn.Size = UD2(0, 24, 0, 24)
clearBtn.Position = UD2(1, -30, 0, 6)
clearBtn.BackgroundColor3 = C3(44, 48, 56)
clearBtn.BorderSizePixel = 0
clearBtn.Text = "x"
clearBtn.TextColor3 = C3(230, 230, 235)
clearBtn.TextSize = 12
clearBtn.Font = Enum.Font.GothamBold
clearBtn.Visible = false
clearBtn.Parent = searchWrap
corner(clearBtn, UD(0, 7))
local results = Instance.new("ScrollingFrame")
results.Size = UD2(1, 0, 0, 118)
results.Position = UD2(0, 44, 0, 0)
results.BackgroundColor3 = C3(12, 13, 17)
results.BorderSizePixel = 0
results.ScrollBarThickness = 3
results.ScrollBarImageColor3 = C3(90, 150, 210)
results.CanvasSize = UD2(0, 0, 0, 0)
results.AutomaticCanvasSize = Enum.AutomaticSize.Y
results.Parent = body
corner(results, UD(0, 9))
local rList = Instance.new("UIListLayout")
rList.Padding = UD(0, 4)
rList.SortOrder = Enum.SortOrder.LayoutOrder
rList.Parent = results
pad(results, 5)
local info = Instance.new("TextLabel")
info.Size = UD2(1, 0, 0, 20)
info.Position = UD2(0, 44, 0, 122)
info.BackgroundTransparency = 1
info.Text = " ok"
info.TextColor3 = MUT
info.TextXAlignment = Enum.TextXAlignment.Left
info.Font = Enum.Font.Code
info.TextSize = 11
info.Parent = body
local action = Instance.new("TextButton")
action.Size = UD2(1, 0, 0, 40)
action.Position = UD2(0, 0, 1, -40)
action.BackgroundColor3 = RED
action.BorderSizePixel = 0
action.Text = "TELEPORT"
action.TextColor3 = C3(255, 255, 255)
action.Font = Enum.Font.GothamBold
action.TextSize = 14
action.AutoButtonColor = false
action.Parent = body
corner(action, UD(0, 10))
local chip = Instance.new("TextButton")
chip.Size = UD2(0, 30, 0, 30)
chip.Position = UD2(0, 16, 0, 96)
chip.BackgroundColor3 = BG
chip.Text = "F"
chip.TextColor3 = C3(120, 200, 255)
chip.TextSize = 14
chip.Font = Enum.Font.GothamBold
chip.BorderSizePixel = 0
chip.Visible = false
chip.Parent = gui
corner(chip, UD(0, 15))
stroke(chip, C3(70, 78, 92), 1, 0.4)
local ball = Instance.new("TextButton")
ball.Size = UD2(0, CFG.circleSize, 0, CFG.circleSize)
ball.Position = UD2(0, 16, 0, 96)
ball.BackgroundColor3 = BG
ball.Text = "TP"
ball.TextColor3 = C3(255, 140, 140)
ball.TextSize = 15
ball.Font = Enum.Font.GothamBold
ball.BorderSizePixel = 0
ball.AutoButtonColor = false
ball.Visible = false
ball.Parent = gui
corner(ball, UD(1, 0))
stroke(ball, RED, 2, 0.2)
dragOf(panel, header, function() return ST.moveMode end)
dragOf(panel, panel, function() return ST.moveMode end)
dragOf(ball, ball)
dragOf(chip, chip)
local function setStatus(t)
 pcall(function() info.Text = " " .. tostring(t) end)
end
local function refreshClear()
 pcall(function() clearBtn.Visible = search.Text ~= "" end)
end
local function pulse(btn, on)
 local target = RED
 if on then target = GREEN end
 pcall(function()
  TweenService:Create(btn, TweenInfo.new(0.25), { BackgroundColor3 = target }):Play()
 end)
end
local function rowOf(name, sub, plr)
 local b = Instance.new("TextButton")
 b.Size = UD2(1, 0, 0, 38)
 b.BackgroundColor3 = C3(22, 24, 30)
 b.BorderSizePixel = 0
 b.Text = ""
 b.AutoButtonColor = false
 b.Parent = results
 corner(b, UD(0, 8))
 local n = Instance.new("TextLabel")
 n.Size = UD2(1, -12, 0, 18)
 n.Position = UD2(0, 8, 0, 3)
 n.BackgroundTransparency = 1
 n.Text = name
 n.TextColor3 = FG
 n.TextXAlignment = Enum.TextXAlignment.Left
 n.Font = Enum.Font.GothamSemibold
 n.TextSize = 12
 n.Parent = b
 local s = Instance.new("TextLabel")
 s.Size = UD2(1, -12, 0, 14)
 s.Position = UD2(0, 8, 0, 20)
 s.BackgroundTransparency = 1
 s.Text = sub
 s.TextColor3 = MUT
 s.TextXAlignment = Enum.TextXAlignment.Left
 s.Font = Enum.Font.Code
 s.TextSize = 10
 s.Parent = b
 b.MouseButton1Click:Connect(guard(function()
  ST.selected = plr
  setStatus("selected " .. plr.Name)
  for _, c in ipairs(results:GetChildren()) do
   if c:IsA("TextButton") then c.BackgroundColor3 = C3(22, 24, 30) end
  end
  b.BackgroundColor3 = C3(34, 52, 42)
 end))
 return b
end
local function clearRows()
 for _, c in ipairs(results:GetChildren()) do
  if c:IsA("TextButton") then c:Destroy() end
 end
end
local function subseq(q, t)
 local qi = 1
 for i = 1, #t do
  if t:sub(i, i) == q:sub(qi, qi) then
   qi = qi + 1
   if qi > #q then return true end
  end
 end
 return false
end
local function scoreOne(q, t)
 if q == "" then return 0 end
 local ql = string.lower(q)
 local tl = string.lower(t)
 if tl == ql then return 1000 end
 if string.sub(tl, 1, #ql) == ql then return 820 - #tl end
 local pos = string.find(tl, ql, 1, true)
 if pos then return 640 - pos - #tl * 0.4 end
 if subseq(ql, tl) then return 380 - #tl * 0.5 end
 return 0
end
local function scorePlayer(q, plr)
 local best = 0
 local a = scoreOne(q, plr.Name)
 if a > best then best = a end
 local b = scoreOne(q, plr.DisplayName) * 0.94
 if b > best then best = b end
 local c = scoreOne(q, tostring(plr.UserId)) * 0.8
 if c > best then best = c end
 return best
end
local function rebuildResults()
 clearRows()
 ST.results = {}
 refreshClear()
 local q = search.Text
 if q == "" then
  setStatus("type a name")
  return
 end
 local scored = {}
 for _, p in ipairs(Players:GetPlayers()) do
  if p ~= LP then
   local sc = scorePlayer(q, p)
   if sc > 0 then table.insert(scored, { plr = p, score = sc }) end
  end
 end
 table.sort(scored, function(a, b) return a.score > b.score end)
 local n = math.min(#scored, CFG.maxResults)
 for i = 1, n do
  local e = scored[i]
  local rec = ST.registry[e.plr]
  local sub = "not seen"
  if rec and rec.state then
   sub = rec.state .. "  " .. string.format("%.0f", rec.speed) .. " spd"
  end
  table.insert(ST.results, e.plr)
  rowOf(e.plr.Name .. "  (" .. e.plr.DisplayName .. ")", sub, e.plr)
 end
 if n == 0 then
  setStatus("no match")
 else
  setStatus(n .. " match" .. (n == 1 and "" or "es"))
 end
 if not ST.selected or not table.find(ST.results, ST.selected) then
  ST.selected = ST.results[1]
 end
end
local function rootOf(plr)
 local ch = plr.Character
 if not ch then return nil end
 return ch:FindFirstChild("HumanoidRootPart")
end
local function classify(hum, vel)
 if not hum then return "gone" end
 local st = hum:GetState()
 if st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall then return "air" end
 if st == Enum.HumanoidStateType.Dead then return "dead" end
 if vel > 1.6 then return "moving" end
 return "standing"
end
local function animNames(hum)
 local out = {}
 local anim = hum:FindFirstChild("Animator")
 if not anim then return out end
 local okT, tracks = pcall(function() return anim:GetPlayingAnimationTracks() end)
 if not okT or not tracks then return out end
 for _, t in ipairs(tracks) do
  pcall(function()
   local nm = t.Animation and t.Animation.Name or "?"
   table.insert(out, nm)
  end)
 end
 return out
end
local function recordPlayer(plr)
 local rec = ST.registry[plr] or {}
 rec.name = plr.Name
 rec.nick = plr.DisplayName
 local ch = plr.Character
 local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
 local hum = ch and ch:FindFirstChildOfClass("Humanoid")
 if hrp then
  rec.pos = hrp.Position
  rec.lastSeen = os.clock()
  local v = hrp.AssemblyLinearVelocity
  rec.speed = V3(v.X, 0, v.Z).Magnitude
  rec.state = classify(hum, rec.speed)
  rec.anims = animNames(hum)
  rec.live = true
 else
  rec.speed = 0
  rec.state = "offline"
  rec.live = false
  rec.anims = {}
 end
 ST.registry[plr] = rec
 return rec
end
local function prune()
 for plr in pairs(ST.registry) do
  if not plr.Parent then ST.registry[plr] = nil end
 end
end
local function scanOnce()
 local n = 0
 for _, p in ipairs(Players:GetPlayers()) do
  if p ~= LP then
   recordPlayer(p)
   n = n + 1
  end
 end
 prune()
 ST.lastScan = os.clock()
 return n
end
local function trackPos(plr)
 local h = rootOf(plr)
 if h then return h.Position end
 local rec = ST.registry[plr]
 if rec and rec.pos then return rec.pos end
 return nil
end
local function arcPos(a, b, t)
 local base = a:Lerp(b, easeInOut(t))
 local lift = math.sin(t * math.pi) * CFG.tpArc
 return base + V3(0, lift, 0)
end
local function smoothTP(plr)
 local root = rootOf(LP)
 if not root then
  setStatus("no character")
  return false
 end
 local dest = trackPos(plr)
 if not dest then
  setStatus("target gone")
  return false
 end
 local startCF = root.CFrame
 local charRef = LP.Character
 local hum = charRef and charRef:FindFirstChildOfClass("Humanoid")
 local startT = os.clock()
 while ST.alive do
  local t = clamp((os.clock() - startT) / CFG.tpTime, 0, 1)
  if LP.Character ~= charRef then
   setStatus("swapped")
   return false
  end
  local live = trackPos(plr)
  if live then dest = live end
  local goal = CFrame.new(arcPos(startCF.Position, dest, t))
  goal = CFrame.lookAt(goal.Position, V3(dest.X, goal.Position.Y, dest.Z))
  root.CFrame = goal
  if t >= 1 then break end
  RunService.RenderStepped:Wait()
 end
 if root and root.Parent then
  local live = trackPos(plr) or dest
  root.CFrame = CFrame.new(live + V3(0, 3, 0))
  if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
 end
 return true
end
local function hardTP(plr)
 local root = rootOf(LP)
 local dest = trackPos(plr)
 if not root or not dest then return false end
 root.CFrame = CFrame.new(dest + V3(0, 3, 0))
 return true
end
local function runAction()
 if ST.busy then return end
 if search.Text == "" then
  setStatus("search first")
  pulse(action, true)
  task.delay(0.4, function() pulse(action, false) end)
  return
 end
 local target = ST.selected
 if not target or not target.Parent then
  rebuildResults()
  target = ST.selected
 end
 if not target then
  setStatus("no target")
  pulse(action, true)
  task.delay(0.4, function() pulse(action, false) end)
  return
 end
 ST.busy = true
 pulse(action, true)
 action.Text = "FINDING"
 setStatus("locating " .. target.Name)
 scanOnce()
 if not ST.registry[target] or not ST.registry[target].live then
  local tries = 0
  while tries < 12 do
   scanOnce()
   if ST.registry[target] and ST.registry[target].live then break end
   tries = tries + 1
   task.wait(0.25)
  end
 end
 local rec = ST.registry[target]
 if not rec or not rec.live then
  action.Text = "NOT FOUND"
  setStatus("not in world")
  task.wait(0.8)
  action.Text = "TELEPORT"
  pulse(action, false)
  ST.busy = false
  return
 end
 setStatus("tp " .. rec.name .. " (" .. rec.state .. ")")
 action.Text = "GOING"
 local okTp = pcall(smoothTP, target)
 if not okTp then pcall(hardTP, target) end
 local d = 0
 local r = rootOf(LP)
 local fin = trackPos(target)
 if r and fin then d = d2(r.Position, fin) end
 action.Text = "DONE"
 setStatus("arrived " .. string.format("%.0f", d))
 task.wait(0.7)
 action.Text = "TELEPORT"
 pulse(action, false)
 ST.busy = false
end
search:GetPropertyChangedSignal("Text"):Connect(guard(function()
 refreshClear()
 local now = os.clock()
 if now - ST.lastType > 0.12 then
  ST.lastType = now
  rebuildResults()
 end
end))
search.Focused:Connect(guard(function() ST.moveMode = false end))
search.FocusLost:Connect(guard(function(enter)
 if enter then runAction() end
 rebuildResults()
end))
clearBtn.MouseButton1Click:Connect(guard(function()
 search.Text = ""
 ST.selected = nil
 clearRows()
 setStatus("cleared")
 pcall(function() search:CaptureFocus() end)
end))
action.MouseButton1Click:Connect(guard(runAction))
bMove.MouseButton1Click:Connect(guard(function()
 ST.moveMode = not ST.moveMode
 if ST.moveMode then
  bMove.Text = "#"
  panelStroke.Color = C3(120, 200, 255)
  panelStroke.Thickness = 2
  setStatus("move on")
 else
  bMove.Text = "+"
  panelStroke.Color = C3(70, 78, 92)
  panelStroke.Thickness = 1
  setStatus("move off")
 end
end))
local function toCircle()
 panel.Visible = false
 ball.Visible = true
 ball.Position = UD2(0, panel.Position.X.Offset, 0, panel.Position.Y.Offset)
end
local function toPanel()
 ball.Visible = false
 panel.Visible = true
 panel.Position = UD2(0, ball.Position.X.Offset, 0, ball.Position.Y.Offset)
end
bCircle.MouseButton1Click:Connect(guard(toCircle))
ball.MouseButton1Click:Connect(guard(function()
 if ST.busy then return end
 toPanel()
end))
bClose.MouseButton1Click:Connect(guard(function()
 panel.Visible = false
 ball.Visible = false
 chip.Visible = true
 chip.Position = UD2(0, panel.Position.X.Offset, 0, panel.Position.Y.Offset)
end))
chip.MouseButton1Click:Connect(guard(function()
 chip.Visible = false
 panel.Visible = true
end))
local function supervise(name, fn)
 task.spawn(function()
  while ST.alive do
   local okRun = pcall(fn)
   if not okRun and ST.alive then
    note(name .. " loop died")
    task.wait(0.6)
   else
    task.wait(0.05)
   end
  end
 end)
end
supervise("scan", function()
 if ST.busy then return end
 if os.clock() - ST.lastScan >= CFG.scanRate then
  scanOnce()
  if search.Text ~= "" and #ST.results == 0 then rebuildResults() end
 end
 task.wait(0.1)
end)
supervise("guardian", function()
 ST.heartbeat = ST.heartbeat + 1
 if not gui.Parent then attachGui() end
 if not panel.Visible and not ball.Visible and not chip.Visible then panel.Visible = true end
 if ERRS > 25 then
  ERRS = 0
  ST.busy = false
  clearRows()
  action.Text = "TELEPORT"
  pulse(action, false)
  setStatus("recovered")
 end
 local rec = ST.selected and ST.registry[ST.selected]
 if rec and rec.live then
  ball.TextColor3 = C3(160, 255, 190)
 else
  ball.TextColor3 = C3(255, 140, 140)
 end
 if info.Text ~= " ok" and not ST.busy then
  setStatus("ok")
 end
 task.wait(0.45)
end)
LP.CharacterAdded:Connect(guard(function()
 ST.busy = false
 ST.selected = nil
 clearRows()
 setStatus("ok")
 task.wait(1)
 pcall(scanOnce)
end))
local function destroy()
 ST.alive = false
 ST.busy = false
 pcall(function() gui:Destroy() end)
 getgenv().FINDIT = nil
 log("unloaded")
end
getgenv().FINDIT = { destroy = destroy, version = VER }
setStatus("ok")
log("loaded v" .. VER)
end
local ok, err = xpcall(boot, function(e)
 note(e)
 return e
end)
if not ok then
 fatal(err)
 log("retrying boot")
 task.delay(1, function()
  pcall(boot)
 end)
end
