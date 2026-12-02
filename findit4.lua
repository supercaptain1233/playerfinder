--[[ FindIt 4 - protected, corroborated, wall-dodging ]]
-- layers: guard, supervise, guardian, watchdog, budget, restore, respawn
local VER = "1.3"
local TAG = "[findit4]"
local LOUD = false
local ERRS = 0
local LASTERR = ""
local function log(m) pcall(function() print(TAG .. " " .. tostring(m)) end) end
local function note(e)
 ERRS = ERRS + 1
 LASTERR = tostring(e)
 log("swallowed " .. LASTERR)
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
while not LP and waited < 80 do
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
while not cam() and waited < 80 do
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
local function nowT() return os.clock() end
local CFG = {
 boxW = 258,
 boxH = 268,
 circleSize = 56,
 tpTime = 0.9,
 tpArc = 3.2,
 scanRate = 0.3,
 maxResults = 12,
 histMax = 40,
 avoidFan = 9,
 avoidSpread = 90,
 clearance = 2.2,
 verifyFresh = 1.4,
 verifyTries = 14,
}
local ST = {
 alive = true,
 moveMode = false,
 busy = false,
 selected = nil,
 verified = nil,
 results = {},
 lastScan = 0,
 lastType = 0,
 registry = {},
 heartbeat = 0,
 busyAt = 0,
 hist = {},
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
   frame.Position = UD2(0, clamp(sp.X.Offset + dl.X, -40, vp.X - 40), 0, clamp(sp.Y.Offset + dl.Y, -40, vp.Y - 40))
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
local hist = Instance.new("Frame")
hist.Size = UD2(0, 176, 0, 150)
hist.Position = UD2(0, 16, 0, 380)
hist.BackgroundColor3 = BG
hist.BackgroundTransparency = 0.04
hist.BorderSizePixel = 0
hist.Parent = gui
corner(hist, UD(0, 12))
stroke(hist, C3(70, 78, 92), 1, 0.55)
local histHead = Instance.new("Frame")
histHead.Size = UD2(1, 0, 0, 26)
histHead.BackgroundTransparency = 1
histHead.Parent = hist
local histTitle = Instance.new("TextLabel")
histTitle.Size = UD2(1, -30, 1, 0)
histTitle.Position = UD2(0, 10, 0, 0)
histTitle.BackgroundTransparency = 1
histTitle.Text = "Recent"
histTitle.TextColor3 = MUT
histTitle.TextXAlignment = Enum.TextXAlignment.Left
histTitle.Font = Enum.Font.GothamBold
histTitle.TextSize = 11
histTitle.Parent = histHead
local histHide = Instance.new("TextButton")
histHide.Size = UD2(0, 22, 0, 20)
histHide.Position = UD2(1, -26, 0, 3)
histHide.BackgroundColor3 = CHIP
histHide.BorderSizePixel = 0
histHide.Text = "-"
histHide.TextColor3 = FG
histHide.TextSize = 12
histHide.Font = Enum.Font.GothamBold
histHide.Parent = histHead
corner(histHide, UD(0, 6))
local histList = Instance.new("ScrollingFrame")
histList.Size = UD2(1, -12, 1, -32)
histList.Position = UD2(0, 6, 0, 28)
histList.BackgroundTransparency = 1
histList.BorderSizePixel = 0
histList.ScrollBarThickness = 3
histList.ScrollBarImageColor3 = C3(90, 150, 210)
histList.CanvasSize = UD2(0, 0, 0, 0)
histList.AutomaticCanvasSize = Enum.AutomaticSize.Y
histList.Parent = hist
local hList = Instance.new("UIListLayout")
hList.Padding = UD(0, 3)
hList.SortOrder = Enum.SortOrder.LayoutOrder
hList.Parent = histList
local modal = Instance.new("Frame")
modal.Size = UD2(0, 236, 0, 128)
modal.Position = UD2(0.5, -118, 0.5, -64)
modal.BackgroundColor3 = BG
modal.BorderSizePixel = 0
modal.Visible = false
modal.Parent = gui
corner(modal, UD(0, 14))
stroke(modal, C3(90, 150, 210), 1, 0.4)
local mText = Instance.new("TextLabel")
mText.Size = UD2(1, -24, 0, 62)
mText.Position = UD2(0, 12, 0, 10)
mText.BackgroundTransparency = 1
mText.Text = ""
mText.TextColor3 = FG
mText.TextWrapped = true
mText.TextXAlignment = Enum.TextXAlignment.Center
mText.TextYAlignment = Enum.TextYAlignment.Center
mText.Font = Enum.Font.Gotham
mText.TextSize = 13
mText.Parent = modal
local mYes = Instance.new("TextButton")
mYes.Size = UD2(0, 96, 0, 34)
mYes.Position = UD2(0, 14, 1, -46)
mYes.BackgroundColor3 = GREEN
mYes.BorderSizePixel = 0
mYes.Text = "YES"
mYes.TextColor3 = C3(255, 255, 255)
mYes.Font = Enum.Font.GothamBold
mYes.TextSize = 13
mYes.Parent = modal
corner(mYes, UD(0, 9))
local mNo = Instance.new("TextButton")
mNo.Size = UD2(0, 96, 0, 34)
mNo.Position = UD2(1, -110, 1, -46)
mNo.BackgroundColor3 = RED
mNo.BorderSizePixel = 0
mNo.Text = "NO"
mNo.TextColor3 = C3(255, 255, 255)
mNo.Font = Enum.Font.GothamBold
mNo.TextSize = 13
mNo.Parent = modal
corner(mNo, UD(0, 9))
dragOf(panel, header, function() return ST.moveMode end)
dragOf(panel, panel, function() return ST.moveMode end)
dragOf(ball, ball)
dragOf(chip, chip)
dragOf(hist, histHead)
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
local function pushHist(plr)
 table.insert(ST.hist, 1, { name = plr.Name, uid = plr.UserId, t = nowT() })
 while #ST.hist > CFG.histMax do
  table.remove(ST.hist)
 end
 pcall(function() hist.Visible = true end)
end
local function renderHist()
 for _, c in ipairs(histList:GetChildren()) do
  if c:IsA("TextButton") then c:Destroy() end
 end
 for i, e in ipairs(ST.hist) do
  local b = Instance.new("TextButton")
  b.Size = UD2(1, 0, 0, 24)
  b.BackgroundColor3 = C3(22, 24, 30)
  b.BorderSizePixel = 0
  b.Text = "  " .. e.name
  b.TextColor3 = FG
  b.TextXAlignment = Enum.TextXAlignment.Left
  b.Font = Enum.Font.Gotham
  b.TextSize = 11
  b.AutoButtonColor = false
  b.LayoutOrder = i
  b.Parent = histList
  corner(b, UD(0, 6))
  b.MouseButton1Click:Connect(guard(function()
   ST.pendingName = e.name
   mText.Text = "Change the box name to\n" .. e.name .. " ?"
   modal.Visible = true
  end))
 end
end
local function askClear()
 modal.Visible = false
end
mYes.MouseButton1Click:Connect(guard(function()
 if ST.pendingName then
  search.Text = ST.pendingName
  ST.pendingName = nil
  modal.Visible = false
  rebuildResults()
  setStatus("name set")
 end
end))
mNo.MouseButton1Click:Connect(guard(function()
 ST.pendingName = nil
 modal.Visible = false
end))
histHide.MouseButton1Click:Connect(guard(function()
 if histList.Visible then
  histList.Visible = false
  histHide.Text = "+"
  hist.Size = UD2(0, 176, 0, 32)
 else
  histList.Visible = true
  histHide.Text = "-"
  hist.Size = UD2(0, 176, 0, 150)
 end
end))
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
local function subseq(q
