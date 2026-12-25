-- luau | PrimeAntiDrop.lua | roblox pc, xeno executor | prime anti-drop panel (standalone)
-- assumption: anti-drop = keep the humanoid out of ragdoll / knockdown states so a hit can't make you drop.
-- the first half of your original script (the part above "tagFrame.Visible = false") wasn't in the upload,
-- so the guard below is my own. -- FILL: if your original has its own core logic, paste it inside apply_guard().
repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

-- re-exec guard: kill the previous instance so loops and connections don't stack
local env = (type(getgenv) == "function" and getgenv()) or _G
if env.__PRIME_STOP then pcall(env.__PRIME_STOP) end

local GUI_NAME = "PrimeAntiDropSolo"
local TAG_NAME = "PrimeAntiDropTag"
local TAG_TEXT = "3mk KURDO"
local BG_IMAGE = "rbxassetid://106050493494582"
local HEIGHT_OPEN, HEIGHT_CLOSED = 96, 30

local BLOCKED = {
	Enum.HumanoidStateType.Ragdoll,
	Enum.HumanoidStateType.FallingDown,
	Enum.HumanoidStateType.Physics,
}

local active = false
local guard, tag_gui, tag_conn
local conns = {}

-- ===================== MOUNT =====================
-- gethui (hidden from the game) > CoreGui > PlayerGui, first one that accepts the parent wins
local function gui_roots()
	local roots = {}
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and typeof(h) == "Instance" then table.insert(roots, h) end
	end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then table.insert(roots, cg) end
	table.insert(roots, LP:WaitForChild("PlayerGui"))
	return roots
end

local function mount(gui)
	for _, r in ipairs(gui_roots()) do
		if pcall(function() gui.Parent = r end) and gui.Parent == r then return true end
	end
	return false
end

local function destroy_old(name)
	for _, r in ipairs(gui_roots()) do
		pcall(function()
			local o = r:FindFirstChild(name)
			if o then o:Destroy() end
		end)
	end
end

-- ===================== ANTI-DROP CORE =====================
local function get_hum(char)
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function apply_guard(char)
	local hum = get_hum(char)
	if not hum then return end
	-- states disabled = the engine can't put us into them at all, heartbeat guard below covers server-forced ones
	for _, s in ipairs(BLOCKED) do
		pcall(function() hum:SetStateEnabled(s, false) end)
	end
end

local function restore_guard(char)
	local hum = get_hum(char)
	if not hum then return end
	for _, s in ipairs(BLOCKED) do
		pcall(function() hum:SetStateEnabled(s, true) end)
	end
end

local function guard_start()
	if guard then return end
	guard = RunService.Heartbeat:Connect(function()
		local hum = get_hum(LP.Character)
		if not hum then return end
		if hum.PlatformStand then hum.PlatformStand = false end
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Ragdoll
			or st == Enum.HumanoidStateType.FallingDown
			or st == Enum.HumanoidStateType.Physics then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end

local function guard_stop()
	if guard then guard:Disconnect() guard = nil end
end

-- ===================== NAME TAG =====================
local function clear_tag()
	if tag_conn then tag_conn:Disconnect() tag_conn = nil end
	if tag_gui then tag_gui:Destroy() tag_gui = nil end
end

local function create_tag(char)
	clear_tag()
	if not char then return end
	local head = char:WaitForChild("Head", 5)
	if not head then return end

	local gui = Instance.new("ScreenGui")
	gui.Name = TAG_NAME
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true -- WorldToScreenPoint ignores the topbar inset, so match it
	gui.DisplayOrder = 998
	mount(gui)
	tag_gui = gui

	local frame = Instance.new("Frame", gui)
	frame.Size = UDim2.new(0, 100, 0, 20)
	frame.BackgroundTransparency = 1
	frame.Visible = false

	local label = Instance.new("TextLabel", frame)
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = TAG_TEXT
	label.TextColor3 = Color3.fromRGB(255, 0, 0)
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 10
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0.3

	-- RenderStepped so the tag tracks the camera without a one-frame lag
	tag_conn = RunService.RenderStepped:Connect(function()
		if not active or not gui.Parent or not head.Parent then
			frame.Visible = false
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local pos, on_screen = cam:WorldToScreenPoint(head.Position)
		if on_screen then
			local dist = (cam.CFrame.Position - head.Position).Magnitude
			label.TextSize = math.clamp(math.floor(250 / (dist * 0.4)), 7, 12)
			frame.Position = UDim2.new(0, pos.X - 50, 0, pos.Y - 35)
			frame.Visible = true
		else
			frame.Visible = false
		end
	end)
end

local function set_active(on)
	active = on
	_G.PrimeAntiDropActive = on
	if on then
		apply_guard(LP.Character)
		guard_start()
		task.spawn(create_tag, LP.Character)
	else
		guard_stop()
		restore_guard(LP.Character)
		clear_tag()
	end
end

-- states reset on respawn, so re-apply
table.insert(conns, LP.CharacterAdded:Connect(function(c)
	task.wait(0.2)
	if active then
		apply_guard(c)
		create_tag(c)
	end
end))

-- ===================== GUI =====================
destroy_old(GUI_NAME)

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
mount(gui)

local main = Instance.new("Frame", gui)
main.Name = "Main"
main.Size = UDim2.new(0, 160, 0, HEIGHT_OPEN)
main.Position = UDim2.new(0.5, -80, 0.4, -48)
main.BackgroundColor3 = Color3.fromRGB(15, 5, 5)
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local main_stroke = Instance.new("UIStroke", main)
main_stroke.Color = Color3.fromRGB(230, 0, 0)
main_stroke.Thickness = 1.5

local cat_bg = Instance.new("ImageLabel", main)
cat_bg.Size = UDim2.new(1, 0, 1, 0)
cat_bg.BackgroundTransparency = 1
cat_bg.Image = BG_IMAGE
cat_bg.ScaleType = Enum.ScaleType.Crop
cat_bg.ImageTransparency = 0.45
Instance.new("UICorner", cat_bg).CornerRadius = UDim.new(0, 12)

-- drag: mouse + touch, whole panel
do
	local dragging, drag_start, start_pos = false, nil, nil
	main.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging = true
			drag_start = input.Position
			start_pos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	table.insert(conns, UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
			local d = input.Position - drag_start
			main.Position = UDim2.new(start_pos.X.Scale, start_pos.X.Offset + d.X, start_pos.Y.Scale, start_pos.Y.Offset + d.Y)
		end
	end))
end

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, -30, 0, 30)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "PRIME"
title.TextColor3 = Color3.fromRGB(230, 0, 0)
title.Font = Enum.Font.GothamBlack
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left

local min_btn = Instance.new("TextButton", main)
min_btn.Size = UDim2.new(0, 20, 0, 20)
min_btn.Position = UDim2.new(1, -26, 0, 5)
min_btn.BackgroundTransparency = 1
min_btn.Text = "▼"
min_btn.TextColor3 = Color3.fromRGB(230, 0, 0)
min_btn.Font = Enum.Font.GothamBlack
min_btn.TextSize = 12

local collapsed = false
min_btn.Activated:Connect(function()
	collapsed = not collapsed
	min_btn.Text = collapsed and "▲" or "▼"
	TS:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 160, 0, collapsed and HEIGHT_CLOSED or HEIGHT_OPEN),
	}):Play()
end)

local drop_btn = Instance.new("TextButton", main)
drop_btn.Size = UDim2.new(1, -20, 0, 36)
drop_btn.Position = UDim2.new(0, 10, 0, 45)
drop_btn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
drop_btn.Text = "ANTI-DROP: OFF"
drop_btn.TextColor3 = Color3.fromRGB(255, 255, 255)
drop_btn.Font = Enum.Font.GothamBlack
drop_btn.TextSize = 11
drop_btn.AutoButtonColor = false
Instance.new("UICorner", drop_btn).CornerRadius = UDim.new(0, 8)

drop_btn.Activated:Connect(function()
	set_active(not active)
	drop_btn.Text = active and "ANTI-DROP: ON" or "ANTI-DROP: OFF"
	TS:Create(drop_btn, TweenInfo.new(0.15), {
		BackgroundColor3 = active and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(80, 80, 80),
	}):Play()
end)

-- ===================== SHUTDOWN =====================
env.__PRIME_STOP = function()
	active = false
	guard_stop()
	restore_guard(LP.Character)
	clear_tag()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	destroy_old(GUI_NAME)
	destroy_old(TAG_NAME)
end

print("PRIME anti-drop loaded")
