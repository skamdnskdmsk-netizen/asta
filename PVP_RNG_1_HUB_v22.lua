-- ============================================================
--  PVP HUB v17  (Dice result capture fix)
--  Lang: Roblox Lua 5.1 | Target: any Roblox PvP arena game
--  v19: honest observed-frequency display; deterministic six-color order; minimum sample threshold.
--      auto-respawn, anti-afk, config save/load, notifications.
-- ============================================================

if _G.PVPHUB and _G.PVPHUB.Destroy then pcall(_G.PVPHUB.Destroy) end

local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local UIS         = game:GetService("UserInputService")
local Workspace   = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local GuiService  = game:GetService("GuiService")
local LP          = Players.LocalPlayer

-- ====================== اللغة / LANGUAGE ======================
local LANG = {
    ar = {
        splash_title = "PVP HUB", splash_sub = "اختر اللغة",
        splash_en = "English", splash_ar = "العربية",
        tab_combat = "قتال", tab_move = "حركة", tab_safe = "أمان",
        tab_esp = "كشف", tab_code = "كود", tab_cfg = "حفظ", tab_set = "إعدادات",
        status_target_none = "الهدف: لا يوجد", status_wait = "بانتظار بداية الجولة...", status_target = "الهدف: ",
        tgl_attack = "تشغيل الهجوم (انتقال + ضرب)",
        tgl_push = "وضع الطرد من الحلبة",
        cyc_target = "اختيار الهدف",
        opt_closest = "أقرب لاعب", opt_lowhp = "أقل دم", opt_picked = "لاعب محدد",
        btn_pick_none = "اللاعب المحدد: --", btn_pick_prefix = "اللاعب المحدد: ",
        btn_pick_empty = "ما في لاعبين",
        sld_dist = "المسافة من الخصم", sld_interval = "الفاصل بين الانتقالات",
        tgl_autoequip = "تجهيز الأداة تلقائياً",
        sec_safety = "حماية نفسك من الخروج من الحلبة",
        tgl_safefloor = "ما ينتقل لمكان بدون أرض",
        sld_margin = "البعد عن الحافة",
        tgl_antifall = "رجوع تلقائي لو سقطت",
        btn_returnsafe = "ارجع لآخر مكان آمن",
        tgl_speed = "سبيد (مشي أسرع)", sld_speedpct = "نسبة السبيد %",
        tgl_infjump = "نط لا نهائي",
        tgl_fly = "طيران (WASD + مسافة/Ctrl)", sld_flyspeed = "سرعة الطيران",
        tgl_noclip = "اختراق الجدران (Noclip)",
        tgl_autorespawn = "إحياء تلقائي بعد الموت",
        tgl_antiafk = "منع الطرد بسبب الخمول (Anti-AFK)",
        tgl_esp = "إظهار اللاعبين (اسم + دم)",
        sld_espdist = "أقصى مسافة للكشف",
        tgl_codeon = "استقبال كود الأدمن (use:code)",
        tgl_codeauto = "ضغط Submit تلقائي",
        tgl_codelower = "حروف صغيرة",
        ph_admins = "اسماء الادمن (فاصلة) - فاضي = الكل",
        sld_codewords = "عدد كلمات الكود",
        lbl_codehint = "use:code ثم كلمة لكل رسالة",
        btn_saveconfig = "حفظ الإعدادات", btn_loadconfig = "تحميل الإعدادات",
        notif_saved = "تم حفظ الإعدادات", notif_loaded = "تم تحميل الإعدادات",
        notif_nosave = "الحفظ غير مدعوم في هذا المنفّذ",
        notif_noload = "ما في إعدادات محفوظة",
        notif_respawn = "تم الإحياء التلقائي",
        lbl_hidekey = "اخفاء/اظهار: RightCtrl (PC)",
        btn_closescript = "إغلاق السكربت",
        tgl_antikb = "منع الرجّة (ما تتحرك لو انضربت)", sld_kblock = "مدة التثبيت بعد الضربة (ث)",
        tgl_blind = "هجوم من النقطة العمياء (خلف الخصم)", sld_blindspread = "ميلان الزاوية خلف الخصم",
        tgl_reach = "ريتش (ضرب من بعيد)", sld_reach = "مسافة الريتش",
        tgl_apguard = "حماية خفيفة من الرجّة (تحافظ على الحركة)",
        tgl_win = "وضع الفوز (يفعّل كل شي)", sld_winedge = "يهاجم لما الخصم أقرب للحافة من",
        tgl_predict = "توقّع ضربة الخصم وتجنّبها", sld_kbguess = "توقّع مسافة الرجّة",
        tgl_waitround = "انتظر بداية الجولة (FIGHT!)", sld_apretreat = "تراجع بعد الضربة (ث)",
        tgl_autoplay = "لعب تلقائي (يمشي ويضرب كإنسان)", sld_apedge = "أقل بعد عن الحافة (يبتعد)",
        sld_aprange = "مدى الضرب بالمشي", sld_strikedur = "مدة هجوم الانتقال (ث)", btn_gohome = "ارجع للمركز الآن",
        tgl_muteall = "كتم كل أصوات اللعبة",
        tgl_mute = "كتم أصوات الضرب", sld_hitcd = "أقل فاصل بين الضربات (ث)",
        tgl_hitret = "اضرب وارجع (مركز الحلبة)", sld_retwait = "انتظار قبل الرجوع (ث)",
        sld_hitsvisit = "عدد الضربات في كل زيارة", sld_homewait = "البقاء في المركز (ث)",
        sld_align = "أقصى انحراف عن خط الطرد (درجة)", btn_sethome = "اجعل مكاني الحالي هو المركز",
        tgl_antilag = "🚀 انتي لاج (يخفف الجرافيك ويرفع الفريمات)", tgl_all = "✅ تفعيل الكل (طرد سريع + سبام ضرب + حماية)", sld_feburst = "عدد ضغطات الضرب بكل خطوة (سبام)", tgl_spin = "دوران سريع (فلينج)", sld_spinpow = "قوة الدوران", tgl_antifling = "ضد الفلينج", tgl_hitbtn = "الضرب بزر HIT! (بدل الأداة)", tgl_fast = "⚡ طرد سريع (يوقف عكس الحافة ويضرب بلا توقف)", sld_feint = "سرعة الطرد السريع (ث)", sld_fejit = "انحراف الطرد (درجة)", tgl_fechase = "الطرد السريع: يتبع الخصم + توقع", tgl_hitremote = "ريتش بالريموت (يرسل الضربة على الخصم)",
        btn_learnhit = "تعليم الضربة: اضغط HIT مرة وحدة", tgl_anchorkb = "تثبيت الجسم أثناء الرجّة (Anchor)",
        tgl_urgent = "وضع الاستعجال قبل نهاية الجولة", sld_urgentat = "يبدأ الاستعجال قبل (ث)",
        lbl_urgent = "استعجال! ", lbl_dbg = "ضرب: ",
        btn_ascode = "AS CODE",
        lbl_ascode_on = "شغّال", lbl_ascode_off = "متوقف",
        tab_dice = "dice asta", tgl_dice = "dice asta", btn_dicescan = "فحص الريموتات والنرد",
        btn_diceclear = "مسح التاريخ", lbl_dicehint = "ارمي نرد: لو السيرفر يرسل اللون يطلع قبل الأنيميشن",
        lbl_dicenone = "ما في بيانات بعد", lbl_dicenext = "المتوقع: ", lbl_diceres = "النتيجة: ",
    },
    en = {
        splash_title = "PVP HUB", splash_sub = "Select Language",
        splash_en = "English", splash_ar = "العربية",
        tab_combat = "Combat", tab_move = "Movement", tab_safe = "Safety",
        tab_esp = "ESP", tab_code = "Code", tab_cfg = "Config", tab_set = "Settings",
        status_target_none = "Target: none", status_wait = "Waiting for round start...", status_target = "Target: ",
        tgl_attack = "Enable Attack (teleport + hit)",
        tgl_push = "Ring-out mode",
        cyc_target = "Target select",
        opt_closest = "Closest", opt_lowhp = "Lowest HP", opt_picked = "Picked player",
        btn_pick_none = "Picked: --", btn_pick_prefix = "Picked: ",
        btn_pick_empty = "No players",
        sld_dist = "Distance from target", sld_interval = "Teleport interval",
        tgl_autoequip = "Auto-equip tool",
        sec_safety = "Protect yourself from falling out of the arena",
        tgl_safefloor = "Never teleport onto a floor-less spot",
        sld_margin = "Edge margin",
        tgl_antifall = "Auto-recover on fall",
        btn_returnsafe = "Return to last safe spot",
        tgl_speed = "Speed boost", sld_speedpct = "Speed %",
        tgl_infjump = "Infinite jump",
        tgl_fly = "Fly (WASD + Space/Ctrl)", sld_flyspeed = "Fly speed",
        tgl_noclip = "Noclip",
        tgl_autorespawn = "Auto-respawn on death",
        tgl_antiafk = "Anti-AFK kick prevention",
        tgl_esp = "Player ESP (name + HP)",
        sld_espdist = "Max ESP distance",
        tgl_codeon = "Listen for admin code (use:code)",
        tgl_codeauto = "Auto-press Submit",
        tgl_codelower = "Lowercase code",
        ph_admins = "Admin names (comma) - empty = anyone",
        sld_codewords = "Code word count",
        lbl_codehint = "use:code then one word per message",
        btn_saveconfig = "Save config", btn_loadconfig = "Load config",
        notif_saved = "Config saved", notif_loaded = "Config loaded",
        notif_nosave = "Saving is not supported on this executor",
        notif_noload = "No saved config found",
        notif_respawn = "Auto-respawned",
        lbl_hidekey = "Hide/Show: RightCtrl (PC)",
        btn_closescript = "Close script",
        tgl_antikb = "Anti-knockback (hold position when hit)", sld_kblock = "Hold time after hit (s)",
        tgl_blind = "Blind-spot attack (behind target)", sld_blindspread = "Behind-angle spread",
        tgl_reach = "Reach (hit from afar)", sld_reach = "Reach distance",
        tgl_apguard = "Light knockback guard (keeps movement)",
        tgl_win = "Win mode (enables everything)", sld_winedge = "Strike when opponent is closer to edge than",
        tgl_predict = "Predict opponent hit & avoid it", sld_kbguess = "Expected knockback distance",
        tgl_waitround = "Wait for round start (FIGHT!)", sld_apretreat = "Retreat after hit (s)",
        tgl_autoplay = "Auto Play (walks & fights like a human)", sld_apedge = "Min distance from edge (retreat)",
        sld_aprange = "Walking hit range", sld_strikedur = "Teleport strike duration (s)", btn_gohome = "Return to center now",
        tgl_muteall = "Mute all game sounds",
        tgl_mute = "Mute hit sounds", sld_hitcd = "Min delay between hits (s)",
        tgl_hitret = "Hit & return (arena center)", sld_retwait = "Wait before returning (s)",
        sld_hitsvisit = "Hits per visit", sld_homewait = "Time at center (s)",
        sld_align = "Max angle off push line (deg)", btn_sethome = "Set current position as center",
        tgl_antilag = "🚀 Anti-lag (lower graphics, more FPS)", tgl_all = "✅ Enable all (fast eject + hit spam + protection)", sld_feburst = "Hit presses per step (spam)", tgl_spin = "Fast spin (fling)", sld_spinpow = "Spin power", tgl_antifling = "Anti-fling", tgl_hitbtn = "Hit with the HIT! button (not the tool)", tgl_fast = "⚡ Fast eject (stand opposite the edge, spam hits)", sld_feint = "Fast eject interval (s)", sld_fejit = "Eject angle jitter (deg)", tgl_fechase = "Fast eject: chase + predict", tgl_hitremote = "Remote reach (replay hit on target)",
        btn_learnhit = "Learn hit: press HIT once", tgl_anchorkb = "Anchor body during knockback",
        tgl_urgent = "Urgency mode near round end", sld_urgentat = "Urgency starts at (s left)",
        lbl_urgent = "URGENT! ", lbl_dbg = "Hit: ",
        btn_ascode = "AS CODE",
        lbl_ascode_on = "ON", lbl_ascode_off = "OFF",
        tab_dice = "dice asta", tgl_dice = "dice asta", btn_dicescan = "Scan remotes & dice",
        btn_diceclear = "Clear history", lbl_dicehint = "Roll a die: if the server sends the color it shows before the animation",
        lbl_dicenone = "No data yet", lbl_dicenext = "Next: ", lbl_diceres = "Result: ",
    },
}
local CurrentLang = "ar"
local PendingLang, LangSaved = nil, false
local function T(key) return (LANG[CurrentLang] and LANG[CurrentLang][key]) or key end

-- ====================== الإعدادات ======================
local S = {
    on = false,          -- تشغيل الهجوم
    push = true,         -- وضع الطرد من الحلبة
    radius = 3.5,        -- المسافة من الخصم
    interval = 0.14,     -- كل كم ثانية ينتقل ويضرب
    range = 250,         -- أبعد هدف
    targetMode = 1,      -- 1 أقرب | 2 أقل دم | 3 لاعب محدد
    selected = nil,      -- اللاعب المحدد
    autoEquip = true,
    safeArena = true,    -- ما ينتقل لمكان خطر
    margin = 3,          -- البعد عن الحافة
    antiFall = true,     -- يرجّعك لو سقطت
    esp = false,
    espDist = 300,
    speedOn = false, speedPct = 112,
    infJump = false,
    flyOn = false, flySpeed = 60,
    noclip = false,
    autoRespawn = false,
    antiAfk = false,
    antiKB = true, kbLock = 0.6,      -- منع الرجّة: يثبّتك مكانك بعد الضربة
    blind = true, blindSpread = 25,   -- الهجوم من خلف الخصم (نقطته العمياء)
    reach = false, reachDist = 20,    -- ريتش: ضرب من بعيد
    hitBtn = true,                    -- الضرب بضغط زر HIT! على الشاشة
    hitRemote = false,                -- إعادة إرسال ريموت الضرب على الخصم (ريتش حقيقي)
    anchorKB = true,                  -- تثبيت الجسم (Anchor) أثناء الرجّة
    urgent = true, urgentAt = 20,     -- وضع الاستعجال لما يقرب وقت الجولة
    apGuard = true,                   -- حماية خفيفة من الرجّة وقت اللعب التلقائي (تحافظ على الحركة)
    winMode = false,                  -- وضع الفوز: يفعّل الهجوم + اللعب التلقائي + الطرد معاً
    winEdge = 30,                     -- يبدأ الانتقال والضرب لما الخصم أقرب للحافة من هالمسافة
    predict = true,                   -- يتوقع ضربة الخصم ووين بترميك ويتجنبها
    kbGuess = 14,                     -- توقّع مسافة الرجّة (ستود)
    waitRound = true,                 -- ما يتحرك/يضرب قبل بداية الجولة (FIGHT!)
    apRetreat = 0.3,                  -- بعد كل ضربة يتراجع للمركز شوي (ثانية)
    autoPlay = false,                 -- لعب تلقائي (يمشي ويضرب كإنسان)
    apEdge = 8,                       -- أقل بعد عن الحافة قبل ما يبتعد
    apRange = 9,                      -- مدى الضرب بالمشي
    strikeDur = 1.5,                  -- مدة هجوم الانتقال (ث) قبل الرجوع
    muteAll = true,                   -- كتم كل أصوات اللعبة
    hitCooldown = 0.3,                -- أقل فاصل بين ضغطتين على HIT! (يمنع الصوت المزعج)
    muteSfx = true,                   -- كتم أصوات الضرب (محلي)
    hitReturn = true,                 -- اضرب وارجع: تنتقل للخصم تضربه وترجع لمكانك (مركز الحلبة)
    returnWait = 0.12,                -- انتظار بعد آخر ضربة قبل الرجوع (ث)
    hitsPerVisit = 2,                 -- كم ضربة في كل زيارة
    homeWait = 0.25,                  -- مدة البقاء في المركز بين الزيارات (ث)
    antiLag = false,
    fastEject = false, feBurst = 3, spin = false, spinPow = 4000, antiFling = false,                -- طرد سريع: يقف عكس أقرب حافة ويضرب بلا توقف
    feInterval = 0.03, feJitter = 4, feChase = true, feFreeze = true,
    alignDeg = 15,                    -- أقصى انحراف عن خط (المركز -> الخصم) عشان الدفع يطلعه برا
    asCodeOn = false,    -- AS CODE: سحب أي كود ظاهر على الشاشة
}
local conns, espObjs = {}, {}
local lastAngle, lastT, lastSafe = nil, 0, nil
local edgeCache = {dir = nil, t = 0, who = nil}
local flyBV, flyBG = nil, nil

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude

local gui            -- forward decl: ScreenGui (مبني لاحقاً بقسم الواجهة)
local asCodePanel, asCodeLbl -- forward decl: لوحة AS CODE

-- ====================== أدوات ======================
local function isTeammate(p)
    return p.Team ~= nil and LP.Team ~= nil and p.Team == LP.Team and not p.Neutral
end

local function getChar()
    local c = LP.Character
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then return c, h, r end
end

local function allChars()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then t[#t + 1] = p.Character end
    end
    return t
end

local function validTarget(p)
    if p == LP or isTeammate(p) then return end
    local ch = p.Character
    local r = ch and ch:FindFirstChild("HumanoidRootPart")
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    if r and h and h.Health > 0 then return ch, h, r end
end

local function pickTarget(myRoot)
    if S.targetMode == 3 and S.selected and S.selected.Parent then
        local ch, h, r = validTarget(S.selected)
        if ch then return S.selected, ch, h, r end
    end
    local bestP, bestV, bc, bh, br = nil, math.huge, nil, nil, nil
    for _, p in ipairs(Players:GetPlayers()) do
        local ch, h, r = validTarget(p)
        if ch then
            local d = (r.Position - myRoot.Position).Magnitude
            if d <= S.range then
                local v = (S.targetMode == 2) and h.Health or d
                if v < bestV then bestP, bestV, bc, bh, br = p, v, ch, h, r end
            end
        end
    end
    return bestP, bc, bh, br
end

-- ====================== فحص الأرض والحافات ======================
local function hasFloor(pos, ign)
    rp.FilterDescendantsInstances = ign
    local r = Workspace:Raycast(Vector3.new(pos.X, pos.Y + 4, pos.Z), Vector3.new(0, -60, 0), rp)
    return r ~= nil and r.Instance.CanCollide
end

local function blocked(from, to, ign)
    rp.FilterDescendantsInstances = ign
    local r = Workspace:Raycast(from, to - from, rp)
    return r ~= nil and r.Instance.CanCollide
end

-- اتجاه أقرب حافة من الخصم (هذا اتجاه "الخارج")
local function outwardDir(tPos, ign, who)
    local now = os.clock()
    if edgeCache.who == who and now - edgeCache.t < 0.35 then return edgeCache.dir end
    local bestD, bestDir = math.huge, nil
    for i = 0, 11 do
        local a = i * math.pi / 6
        local dir = Vector3.new(math.cos(a), 0, math.sin(a))
        for d = 3, 90, 3 do
            if not hasFloor(tPos + dir * d, ign) then
                if d < bestD then bestD, bestDir = d, dir end
                break
            end
        end
    end
    edgeCache.dir, edgeCache.t, edgeCache.who = bestDir, now, who
    return bestDir
end

local function isSafe(cand, tPos, ign)
    if not hasFloor(cand, ign) then return false end
    if S.safeArena then
        local m = S.margin
        if not (hasFloor(cand + Vector3.new(m, 0, 0), ign) and hasFloor(cand - Vector3.new(m, 0, 0), ign)
            and hasFloor(cand + Vector3.new(0, 0, m), ign) and hasFloor(cand - Vector3.new(0, 0, m), ign)) then
            return false
        end
    end
    if blocked(tPos, cand, ign) then return false end
    return true
end

local function rotate(v, ang)
    local c, s = math.cos(ang), math.sin(ang)
    return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
end

local function angDiff(a, b)
    return math.abs((a - b + math.pi) % (math.pi * 2) - math.pi)
end

-- يختار مكان الوقوف حول الخصم
-- النقطة العمياء: خلف الخصم (عكس اتجاه نظره) مع ميلان بسيط، مع توقّع حركته
local function blindSpot(tRoot, ign)
    local tPos = tRoot.Position
    local lv = tRoot.CFrame.LookVector
    local look = Vector3.new(lv.X, 0, lv.Z)
    if look.Magnitude < 0.1 then return nil end
    local baseAng = math.atan2(-look.Z, -look.X)
    local spread = math.rad(S.blindSpread)
    local vel = tRoot.AssemblyLinearVelocity
    local lead = Vector3.new(vel.X, 0, vel.Z) * 0.08
    if lead.Magnitude > 4 then lead = lead.Unit * 4 end
    local center = tPos + lead
    local tries = {(math.random() * 2 - 1) * spread, 0, spread * 2, -spread * 2}
    for _, off in ipairs(tries) do
        local ang = baseAng + off
        local cand = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * S.radius
        if isSafe(cand, tPos, ign) then return cand end
    end
    return nil
end

local URG = {active = false, secs = nil, lbl = nil, scanT = 0}
local function chooseSpot(tRoot, tChar, who)
    local ign = allChars()
    if S.blind then
        local bs = blindSpot(tRoot, ign)
        if bs then lastAngle = nil return bs end
    end
    local tPos = tRoot.Position
    local out = (S.push or URG.active) and outwardDir(tPos, ign, who) or nil
    local base = 0
    local spread = math.pi * 2
    if out then
        base = math.atan2(-out.Z, -out.X)
        spread = math.rad(130)
    end
    for _ = 1, 12 do
        local ang
        if out then ang = base + (math.random() - 0.5) * spread else ang = math.random() * math.pi * 2 end
        if (not lastAngle) or angDiff(ang, lastAngle) > math.rad(out and 20 or 70) then
            local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
            local cand = Vector3.new(tPos.X, tPos.Y, tPos.Z) + dir * S.radius
            if isSafe(cand, tPos, ign) then
                lastAngle = ang
                return cand
            end
        end
    end
    return nil
end

-- ====================== الهجوم ======================
local statusSet = function() end

local function equipTool(char, hum)
    local t = char:FindFirstChildOfClass("Tool")
    if t then return t end
    if not S.autoEquip then return end
    local bp = LP:FindFirstChildOfClass("Backpack")
    t = bp and bp:FindFirstChildOfClass("Tool")
    if t then pcall(function() hum:EquipTool(t) end) end
    return t
end


-- ====================== زر HIT! + ريموت الضرب + الاستعجال ======================
local HIT = {btn = nil, scanT = 0, last = "-", remote = nil, args = nil, n = 0, capT = 0, learnT = 0,
             capTargetChar = nil, capTargetPos = nil, replaying = false, hooked = false}
local HIT_PAT = {"hit", "attack", "swing", "punch", "damage", "slash", "bat", "strike"}

local function normTxt(t) return (tostring(t or ""):lower():gsub("[%s%p]", "")) end

-- يدور على زر "HIT!" داخل PlayerGui (بدون واجهتنا)
local function findHitBtn()
    if HIT.btn and HIT.btn.Parent and HIT.btn:IsDescendantOf(game) then return HIT.btn end
    HIT.btn = nil
    local now = os.clock()
    if now - HIT.scanT < 1 then return nil end
    HIT.scanT = now
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("TextLabel")) and not (gui and d:IsDescendantOf(gui)) then
            if normTxt(d.Text) == "hit" then
                local b = d:IsA("GuiButton") and d or d:FindFirstAncestorWhichIsA("GuiButton")
                HIT.btn = b or d
                return HIT.btn
            end
        end
    end
    return nil
end

local function fireEv(ev)
    local okc, list = pcall(getconnections, ev)
    if okc and type(list) == "table" and #list > 0 then
        for _, c in ipairs(list) do pcall(function() c:Fire() end) end
        return true
    end
    return false
end

local lastPressT = 0
local function pressHitBtn()
    local now = os.clock()
    if now - lastPressT < (S.fastEject and 0.06 or S.hitCooldown) then return true end   -- لسه ضمن الفاصل: لا تكرر (يمنع الصوت المزعج)
    local b = findHitBtn()
    if not b then HIT.last = "no-btn" return false end
    local ok = false
    if b:IsA("GuiButton") and getconnections then
        -- حدث واحد فقط (أول حدث له اتصالات) عشان ما تنضغط الضربة 4 مرات
        for _, ev in ipairs({b.Activated, b.MouseButton1Click, b.MouseButton1Down, b.TouchTap}) do
            if fireEv(ev) then ok = true break end
        end
    end
    if not ok and b:IsA("GuiButton") and firesignal then
        pcall(firesignal, b.Activated)
        ok = true
    end
    if not ok then
        ok = pcall(function()
            local vim = game:GetService("VirtualInputManager")
            local p = b.AbsolutePosition + b.AbsoluteSize / 2
            local inset = GuiService:GetGuiInset()
            vim:SendMouseButtonEvent(p.X, p.Y + inset.Y, 0, true, game, 0)
            task.delay(0.03, function() pcall(function() vim:SendMouseButtonEvent(p.X, p.Y + inset.Y, 0, false, game, 0) end) end)
        end)
        if not ok then HIT.last = "btn-fail" return false end
        lastPressT = now
        HIT.last = "btn(vim)"
        return true
    end
    lastPressT = now
    HIT.last = "btn"
    return true
end

-- التقاط ريموت الضرب (hook على FireServer)  — بدون أي استدعاء Namecall داخل الدالة
local function onRemoteCall(self, method, ...)
    if HIT.replaying or method ~= "FireServer" then return end
    local now = os.clock()
    local learning = now < HIT.learnT
    local auto = now < HIT.capT
    if not (learning or auto) then return end
    local name = tostring(self.Name):lower()
    local match = false
    for _, p in ipairs(HIT_PAT) do if name:find(p, 1, true) then match = true break end end
    if learning and not match and HIT.remote then return end
    if auto and not learning and HIT.remote and not match then return end
    HIT.remote = self
    HIT.args = table.pack(...)
    HIT.n = HIT.args.n
    HIT.capTargetChar = HIT.curTargetChar
    HIT.capTargetPos = HIT.curTargetPos
    HIT.last = "remote:" .. tostring(self.Name)
end
_G.PVPHUB_ONCALL = onRemoteCall

local function installHook()
    if HIT.hooked then return end
    HIT.hooked = true
    if _G.PVPHUB_HOOKED then return end
    if not (hookmetamethod and getnamecallmethod) then return end
    local okh = pcall(function()
        local old
        local fn = function(self, ...)
            local m = getnamecallmethod()
            if m == "FireServer" then
                local cb = _G.PVPHUB_ONCALL
                if cb then pcall(cb, self, m, ...) end
            end
            return old(self, ...)
        end
        old = hookmetamethod(game, "__namecall", newcclosure and newcclosure(fn) or fn)
    end)
    if okh then _G.PVPHUB_HOOKED = true end
end

-- يبدّل أهداف الضربة المسجّلة بالخصم الحالي
local function subst(a, tChar, tRoot, tPlayer)
    local t = typeof(a)
    if t == "Instance" then
        if a:IsA("Player") then return tPlayer end
        if a:IsA("Humanoid") then return tChar:FindFirstChildOfClass("Humanoid") or a end
        if a:IsA("Model") and a:FindFirstChildOfClass("Humanoid") then return tChar end
        if a:IsA("BasePart") then
            local anc = a:FindFirstAncestorOfClass("Model")
            if anc and anc:FindFirstChildOfClass("Humanoid") then
                return tChar:FindFirstChild(a.Name) or tRoot
            end
        end
        return a
    elseif t == "Vector3" then
        if HIT.capTargetPos and (a - HIT.capTargetPos).Magnitude < 14 then
            return tRoot.Position + (a - HIT.capTargetPos)
        end
        return a
    elseif t == "CFrame" then
        if HIT.capTargetPos and (a.Position - HIT.capTargetPos).Magnitude < 14 then
            return a - HIT.capTargetPos + tRoot.Position
        end
        return a
    end
    return a
end

local function replayHit(tChar, tRoot, tPlayer)
    if not (HIT.remote and HIT.remote.Parent and HIT.args) then return false end
    local out = {}
    for i = 1, HIT.n do out[i] = subst(HIT.args[i], tChar, tRoot, tPlayer) end
    HIT.replaying = true
    local ok = pcall(function() HIT.remote:FireServer(table.unpack(out, 1, HIT.n)) end)
    HIT.replaying = false
    if ok then HIT.last = "remote✓" end
    return ok
end

-- قراءة مؤقت الجولة (أعلى نص بشكل m:ss)
local function readTimer()
    local now = os.clock()
    if now - URG.scanT < 0.4 then return URG.secs end
    URG.scanT = now
    if URG.lbl and URG.lbl.Parent then
        local m, sec = URG.lbl.Text:match("^%s*(%d+):(%d%d)%s*$")
        if m then URG.secs = tonumber(m) * 60 + tonumber(sec) return URG.secs end
    end
    URG.lbl, URG.secs = nil, nil
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local bestY
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextLabel") and d.Visible and not (gui and d:IsDescendantOf(gui)) then
            local m, sec = d.Text:match("^%s*(%d+):(%d%d)%s*$")
            if m then
                local y = d.AbsolutePosition.Y
                if not bestY or y < bestY then bestY, URG.lbl = y, d URG.secs = tonumber(m) * 60 + tonumber(sec) end
            end
        end
    end
    return URG.secs
end

local function urgencyStep()
    if not S.urgent then URG.active = false return false end
    local secs = readTimer()
    URG.active = secs ~= nil and secs <= S.urgentAt
    return URG.active
end

-- هل الجولة شغّالة؟ المؤقت ينزل = شغّالة. المؤقت واقف = عد تنازلي أو نهاية جولة. FIGHT! تفتح مباشرة.
local RL = {live = false, lastSecs = nil, changeT = 0, fightT = 0, scanT = 0, first = os.clock(), dbg = ""}
local function roundLive()
    if not S.waitRound then return true end
    local now = os.clock()
    if now - RL.scanT < 0.2 then return RL.live end
    RL.scanT = now
    local secs = readTimer()
    if secs ~= RL.lastSecs then
        if secs and RL.lastSecs then
            if secs < RL.lastSecs then RL.changeT = now
            elseif secs > RL.lastSecs then RL.fightT = 0 RL.changeT = 0 end   -- جولة جديدة
        end
        RL.lastSecs = secs
    end
    -- ابحث عن FIGHT! بس لو المؤقت واقف
    if now - RL.changeT > 0.8 then
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        if pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if d:IsA("TextLabel") and d.Visible and d.TextTransparency < 0.5 and d.AbsoluteSize.X > 4
                    and not (gui and d:IsDescendantOf(gui)) and d.Text:lower():find("fight", 1, true) then
                    RL.fightT = now
                    break
                end
            end
        end
    end
    if RL.lastSecs == nil then
        RL.live = now - RL.first > 4          -- ما لقينا مؤقت: لا نعطّل السكربت
    else
        RL.live = RL.lastSecs > 0 and ((now - RL.changeT < 1.6) or (now - RL.fightT < 3))
    end
    RL.dbg = tostring(RL.lastSecs)
    return RL.live
end

-- ====================== كتم أصوات الضرب (محلي فقط) ======================
local MUTE = {orig = {}, conn = nil, t = 0}
local MUTE_PAT = {"swing", "hit", "slash", "whoosh", "click", "punch", "attack", "bat", "axe", "impact", "smack", "equip", "tap"}
local function shouldMute(snd)
    if S.muteAll then return true end
    local n = snd.Name:lower()
    for _, p in ipairs(MUTE_PAT) do if n:find(p, 1, true) then return true end end
    local ch = LP.Character
    if ch and snd:IsDescendantOf(ch) and not n:find("step") and not n:find("run") and not n:find("walk") then return true end
    return false
end
local function muteSnd(snd)
    if MUTE.orig[snd] == nil then MUTE.orig[snd] = snd.Volume end
    snd.Volume = 0
end
local function setMute(on)
    if MUTE.conn then MUTE.conn:Disconnect() MUTE.conn = nil end
    if on then
        for _, d in ipairs(game:GetDescendants()) do
            if d:IsA("Sound") and not (gui and d:IsDescendantOf(gui)) and shouldMute(d) then pcall(muteSnd, d) end
        end
        MUTE.conn = game.DescendantAdded:Connect(function(d)
            if d:IsA("Sound") then task.defer(function() if (S.muteSfx or S.muteAll) and d.Parent and shouldMute(d) then pcall(muteSnd, d) end end) end
        end)
    else
        for snd, v in pairs(MUTE.orig) do
            pcall(function() if snd.Parent then snd.Volume = v end end)
            MUTE.orig[snd] = nil
        end
    end
end
local function muteStep()
    if not (S.muteSfx or S.muteAll) then return end
    local now = os.clock()
    if now - MUTE.t < 0.3 then return end
    MUTE.t = now
    for snd in pairs(MUTE.orig) do
        if snd.Parent then
            if snd.Volume > 0 then snd.Volume = 0 end
        else
            MUTE.orig[snd] = nil
        end
    end
end

-- ====================== منع الرجّة (Anti-Knockback) ======================
-- يمنع الراغدول + يشيل قوى الدفع + يثبّتك مكانك فترة بعد كل ضربة (أو قفزة سرعة مفاجئة)
local AK = {buf = {}, lockCF = nil, untilT = 0, lastHp = nil, stChar = nil, anchored = false, lastPos = nil, skipDisp = 0}
local KB_STATES = {Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.PlatformStanding}
local MOVERS = {BodyVelocity = true, BodyForce = true, BodyThrust = true, BodyPosition = true,
    BodyAngularVelocity = true, LinearVelocity = true, VectorForce = true, AlignPosition = true}

local function purgeMover(d)
    if S.flyOn or not MOVERS[d.ClassName] or d == flyBV or d == flyBG then return end
    pcall(function() d:Destroy() end)
end

function AK.hook(char)
    table.insert(conns, char.DescendantAdded:Connect(function(d)
        if S.antiKB then purgeMover(d) end
    end))
end

-- نادها بعد أي انتقال من السكربت عشان القفل ما يرجّعك
function AK.rebase(cf)
    AK.buf = {}
    AK.lastPos = cf.Position
    AK.skipDisp = os.clock() + 0.25      -- لا تعتبر انتقالنا "رجّة"
    if os.clock() < AK.untilT then AK.lockCF = cf end
end

local function akRelease(root)
    if AK.anchored then
        AK.anchored = false
        if root and root.Parent then
            pcall(function() root.Anchored = false end)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

-- قبل الفيزياء: صفّر السرعة أثناء القفل
function AK.pre()
    if not S.antiKB or os.clock() >= AK.untilT then return end
    local _, _, root = getChar()
    if root and not AK.anchored then root.AssemblyLinearVelocity = Vector3.zero end
end

function AK.step()
    local char, hum, root = getChar()
    if not S.antiKB then
        AK.untilT = 0 AK.buf = {}
        akRelease(root)
        return
    end
    if not char then AK.buf = {} AK.stChar = nil AK.anchored = false return end
    if S.flyOn then AK.buf = {} AK.untilT = 0 akRelease(root) return end
    local now = os.clock()
    if AK.stChar ~= char then
        AK.stChar = char
        AK.anchored = false
        for _, st in ipairs(KB_STATES) do pcall(function() hum:SetStateEnabled(st, false) end) end
        for _, d in ipairs(char:GetDescendants()) do purgeMover(d) end
        AK.lastHp, AK.buf, AK.untilT, AK.lastPos = hum.Health, {}, 0, root.Position
    end
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
    if hum.PlatformStand then hum.PlatformStand = false end

    local hp = hum.Health
    local hit = AK.lastHp ~= nil and hp < AK.lastHp - 0.01
    AK.lastHp = hp
    local v = root.AssemblyLinearVelocity
    local jp = hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * Workspace.Gravity * hum.JumpHeight)
    local ownSpeed = math.max(hum.WalkSpeed, 16) * (S.speedOn and S.speedPct / 100 or 1)
    local spike = Vector3.new(v.X, 0, v.Z).Magnitude > ownSpeed * 1.4 + 8 or v.Y > math.max(jp, 50) * 1.6
    -- قفزة مكان مفاجئة (snap) بدون انتقال منّا = رجّة من السيرفر
    local disp = false
    if AK.lastPos and now > AK.skipDisp and not AK.anchored then
        disp = (root.Position - AK.lastPos).Magnitude > 14
    end
    AK.lastPos = root.Position

    if now >= AK.untilT then
        if AK.anchored then akRelease(root) end
        AK.buf[#AK.buf + 1] = {t = now, cf = root.CFrame}
        while #AK.buf > 0 and now - AK.buf[1].t > 0.18 do table.remove(AK.buf, 1) end
        if hit or spike or disp then
            local cf = AK.buf[1] and AK.buf[1].cf or root.CFrame   -- مكانك قبل الضربة بـ 0.18 ثانية
            -- فحص الأرض: لو المكان القديم بدون أرض، ارجع لآخر مكان آمن
            if not hasFloor(cf.Position, allChars()) and lastSafe then
                cf = CFrame.new(lastSafe + Vector3.new(0, 3, 0))
            end
            AK.lockCF = cf
            AK.untilT = now + S.kbLock
            root.CFrame = cf
            AK.lastPos = cf.Position
            AK.skipDisp = now + 0.25
        end
    elseif hit or spike then
        AK.untilT = now + S.kbLock   -- انضربت مرة ثانية: مدّد القفل
    end

    if now < AK.untilT and AK.lockCF then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if S.anchorKB then
            if not AK.anchored then
                root.CFrame = AK.lockCF
                AK.anchored = true
            end
            if not root.Anchored then root.Anchored = true end
        else
            root.CFrame = AK.lockCF
        end
    end
end

-- ====================== ريتش (ضرب من بعيد) ======================
-- 1) يكبّر هتبوكس Handle الأداة (يشتغل مع الأدوات اللي تعتمد على Touched)
-- 2) يطلق firetouchinterest على الخصم لما يكون ضمن المسافة
local reachOrig = {}
local reachVis = {}   -- الشفافية الأصلية لأجزاء الأداة (نخفيها عشان ما تغطي الكاميرا)

local function restoreReach(onlyDetached, char)
    for part, o in pairs(reachOrig) do
        if (not onlyDetached) or not (part.Parent and char and part:IsDescendantOf(char)) then
            pcall(function()
                if part.Parent then part.Size = o.size part.CanCollide = o.cc part.Massless = o.ml end
            end)
            for d, tr in pairs(reachVis) do
                pcall(function() if d.Parent then d.Transparency = tr end end)
                reachVis[d] = nil
            end
            reachOrig[part] = nil
        end
    end
end

local function reachStep()
    local char = LP.Character
    if not S.reach then
        if next(reachOrig) then restoreReach(false) end
        return
    end
    if not char then return end
    restoreReach(true, char)
    local tool = char:FindFirstChildOfClass("Tool")
    local h = tool and tool:FindFirstChild("Handle")
    if not (h and h:IsA("BasePart")) then return end
    local o = reachOrig[h]
    if not o then
        o = {size = h.Size, cc = h.CanCollide, ml = h.Massless}
        reachOrig[h] = o
    end
    local side = math.clamp(S.reachDist * 2, 4, 150)
    local want = Vector3.new(math.max(o.size.X, side), math.max(o.size.Y, side), math.max(o.size.Z, side))
    if h.Size ~= want then h.Size = want end
    -- إخفاء الهتبوكس الكبير (محلياً) عشان ما يغطي الشاشة
    for _, d in ipairs(tool:GetDescendants()) do
        if (d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture")) and reachVis[d] == nil then
            reachVis[d] = d.Transparency
        end
    end
    for d in pairs(reachVis) do
        if d.Parent and d.Transparency < 1 then d.Transparency = 1 end
    end
    if h.CanCollide then h.CanCollide = false end
    if not h.Massless then h.Massless = true end
end

local function reachTouch(tool, tChar, tRoot)
    if not firetouchinterest then return end
    local h = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
    if not h then return end
    if (h.Position - tRoot.Position).Magnitude > S.reachDist + 8 then return end
    local parts = {tRoot}
    local ut = tChar:FindFirstChild("UpperTorso") or tChar:FindFirstChild("Torso")
    if ut then parts[2] = ut end
    for _, part in ipairs(parts) do
        pcall(firetouchinterest, h, part, 0)
        task.delay(0.04, function()
            if h.Parent and part.Parent then pcall(firetouchinterest, h, part, 1) end
        end)
    end
end

local dbgSet = function() end
local lastAttackT = 0

-- ===== اضرب وارجع =====
local HR = {phase = "home", t = 0, hits = 0, lastHitT = 0, home = nil}

local function tp(root, cf)
    root.CFrame = cf
    root.AssemblyLinearVelocity = Vector3.zero
    AK.rebase(cf)
end

-- مركز الحلبة: نقيس المسافة لأقرب حافة بـ 12 اتجاه ونأخذ متوسط نقاط الحافة
local function computeHome(root)
    local ign = allChars()
    local o = root.Position
    local sum, n = Vector3.zero, 0
    for i = 0, 11 do
        local a = i * math.pi / 6
        local dir = Vector3.new(math.cos(a), 0, math.sin(a))
        local last
        for d = 4, 140, 4 do
            if hasFloor(o + dir * d, ign) then last = d else break end
        end
        if last and last < 140 then sum = sum + (o + dir * last) n = n + 1 end
    end
    if n < 6 then return o end
    local c = sum / n
    c = Vector3.new(c.X, o.Y, c.Z)
    if hasFloor(c, ign) then return c end
    return o
end

-- مكان الضربة: من الجهة الداخلية على خط (الحافة -> الخصم) مع انحراف صغير، عشان الدفع يطلعه برا
local function alignedSpot(tRoot, tChar, who)
    local ign = allChars()
    local tPos = tRoot.Position
    local out = outwardDir(tPos, ign, who)
    if not out then return chooseSpot(tRoot, tChar, who) end
    local base = math.atan2(-out.Z, -out.X)
    local dev = math.rad(S.alignDeg)
    local tries = {(math.random() * 2 - 1) * dev, 0, dev, -dev}
    local function cand(off, r)
        local ang = base + off
        return Vector3.new(tPos.X, tPos.Y, tPos.Z) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
    end
    -- 1) مكان آمن كامل
    for _, off in ipairs(tries) do
        local c = cand(off, S.radius)
        if isSafe(c, tPos, ign) then return c end
    end
    -- 2) مكان عادي حول الخصم
    local c2 = chooseSpot(tRoot, tChar, who)
    if c2 then return c2 end
    -- 3) أخف شرط: أرض تحت المكان + بدون جدار، بمسافات أقرب
    for _, r in ipairs({S.radius, S.radius * 0.7, 2.2}) do
        for _, off in ipairs({0, dev, -dev, dev * 2, -dev * 2}) do
            local c = cand(off, r)
            if hasFloor(c, ign) and not blocked(tPos, c, ign) then return c end
        end
    end
    return nil
end

local function doHit(char, hum, p, tChar, tRoot)
    local did = false
    if S.hitBtn then
        if S.hitRemote and not HIT.remote then HIT.capT = os.clock() + 0.35 end
        did = pressHitBtn()
    end
    if S.hitRemote and HIT.remote then
        if replayHit(tChar, tRoot, p) then did = true end
    end
    if S.reach then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then reachTouch(tool, tChar, tRoot) end
    end
    if not did then
        local tool = equipTool(char, hum)
        if tool and tool.Parent == char then
            pcall(function() tool:Activate() end)
            if S.reach then reachTouch(tool, tChar, tRoot) end
            HIT.last = "tool"
        end
    end
    HIT.last = HIT.last or "-"
    dbgSet(HIT.last)
    return did
end

local function flatLook(from, to)
    return CFrame.lookAt(from, Vector3.new(to.X, from.Y, to.Z))
end

-- معلومات الحافة: اتجاه + مسافة أقرب حافة (مع كاش قصير)
local EDGE = {}
local function edgeInfo(pos, ign, key)
    local c = EDGE[key]
    local now = os.clock()
    if c and now - c.t < 0.2 then return c.dir, c.d end
    local bestD, bestDir = math.huge, nil
    for i = 0, 7 do
        local a = i * math.pi / 4
        local dir = Vector3.new(math.cos(a), 0, math.sin(a))
        for d = 3, 45, 3 do
            if not hasFloor(pos + dir * d, ign) then
                if d < bestD then bestD, bestDir = d, dir end
                break
            end
        end
    end
    EDGE[key] = {t = now, dir = bestDir, d = bestD}
    return bestDir, bestD
end


-- ===== طرد سريع: أقصر طريق للحافة =====
local FE = {t = 0, dir = nil, dt = 0, lastTgt = nil}
local function feEdge(pos, ign)
    local now = os.clock()
    if FE.dir and now - FE.dt < 0.04 and FE.lastTgt and (FE.lastTgt - pos).Magnitude < 2 then return FE.dir, FE.d end
    local bestD, bestDir = math.huge, nil
    for i = 0, 11 do
        local a = i * math.pi / 6
        local dir = Vector3.new(math.cos(a), 0, math.sin(a))
        for d = 2, 40, 2 do
            if not hasFloor(pos + dir * d, ign) then
                if d < bestD then bestD, bestDir = d, dir end
                break
            end
        end
    end
    FE.dir, FE.d, FE.dt, FE.lastTgt = bestDir, bestD, now, pos
    return bestDir, bestD
end

local function fastEjectStep(now, char, hum, root, p, tChar, tRoot)
    if now - FE.t < S.feInterval then return end
    FE.t = now
    local ign = allChars()
    local tPos = tRoot.Position
    if S.feChase then
        local v = tRoot.AssemblyLinearVelocity
        tPos = tPos + Vector3.new(v.X, 0, v.Z) * 0.08
    end
    if not hasFloor(tRoot.Position, ign) then   -- الخصم برا الأرض: خلاص طلع، لا تلحقه
        HIT.last = "ejected"
        return
    end
    local dir = feEdge(tPos, ign)
    if not dir then dir = (tPos - root.Position).Unit end
    dir = Vector3.new(dir.X, 0, dir.Z).Unit
    local j = math.rad((math.random() * 2 - 1) * S.feJitter)
    dir = Vector3.new(dir.X * math.cos(j) - dir.Z * math.sin(j), 0, dir.X * math.sin(j) + dir.Z * math.cos(j))
    local spot = tPos - dir * math.max(S.radius - 1, 2)
    spot = Vector3.new(spot.X, tRoot.Position.Y, spot.Z)
    if not hasFloor(spot, ign) then
        spot = tPos - dir * 2                    -- قريب أكثر لو الداخل ما فيه أرض
        spot = Vector3.new(spot.X, tRoot.Position.Y, spot.Z)
        if not hasFloor(spot, ign) then return end
    end
    tp(root, flatLook(spot, tRoot.Position))
    for _ = 1, S.feBurst do          -- سبام ضرب: عدة ضغطات بنفس الخطوة
        lastPressT = 0
        doHit(char, hum, p, tChar, tRoot)
    end
    if S.antiKB then AK.rebase(root.CFrame) end
end

-- هجوم الانتقال: يقعد في مكانه، ثم ينتقل ويضرب بشكل متواصل (مثل v5) لمدة strikeDur، ثم يرجع مكانه
local function hitReturnStep(now, char, hum, root, p, tChar, tRoot, urg)
    local tPos = tRoot.Position
    local wScale = urg and 0.5 or 1

    if HR.phase == "home" then
        if not S.autoPlay then
            if not HR.home then HR.home = computeHome(root) end
            if (root.Position - HR.home).Magnitude > 3 then tp(root, flatLook(HR.home, tPos)) end
            root.CFrame = flatLook(root.Position, tPos)
        end
        if now - HR.t < S.homeWait * wScale then return end
        if S.winMode then
            -- وضع الفوز: ما ننتقل إلا لما الخصم قريب من الحافة، وقبلها اللعب التلقائي يدفعه للحافة
            local _, te = edgeInfo(tPos, allChars(), "t")
            if te > S.winEdge then return end
        end
        HR.ret = S.autoPlay and root.Position or HR.home
        HR.phase, HR.t, HR.nextTp = "strike", now, 0
        return
    end

    -- phase == strike
    local el = now - HR.t
    local interval = urg and math.min(S.interval, 0.08) or S.interval
    if now >= (HR.nextTp or 0) then
        HR.nextTp = now + interval
        local ign = allChars()
        local _, te = edgeInfo(tPos, ign, "t")
        local spot
        if S.push or te < 30 then spot = alignedSpot(tRoot, tChar, p) else spot = chooseSpot(tRoot, tChar, p) end
        if spot then tp(root, flatLook(spot, tPos)) else HIT.last = "no-spot" end
        doHit(char, hum, p, tChar, tRoot)
        HR.te = te
    end
    local dur = S.strikeDur
    if S.winMode and HR.te and HR.te < 15 then dur = math.max(dur, 3.5) end   -- قريب جداً من الحافة: كمّل لين يطلع
    if el >= dur then
        local ret = HR.ret or HR.home
        if ret and hasFloor(ret, allChars()) then tp(root, flatLook(ret, tPos)) end
        HR.phase, HR.t = "home", now
    end
end

-- ===== لعب تلقائي: يمشي ويضرب كإنسان، يتوقع حركة الخصم، ويحمي نفسه من الحافة =====
local AP = {strafe = 1, strafeT = 0, dodgeUntil = 0, dodgeSign = 1, jumpT = 0, center = nil, centerT = 0, retreatUntil = 0}

local function perp(v) return Vector3.new(-v.Z, 0, v.X) end
local function rotY(v, ang)
    local c, sn = math.cos(ang), math.sin(ang)
    return Vector3.new(v.X * c - v.Z * sn, 0, v.X * sn + v.Z * c)
end

-- هل لو انضربت من 'from' بتنرمي لمكان آمن (فيه أرض وبعيد عن الحافة)؟
local function landingSafe(p, from, ign)
    local d = Vector3.new(p.X - from.X, 0, p.Z - from.Z)
    if d.Magnitude < 0.1 then return true end
    local u = d.Unit
    local kb = S.kbGuess
    return hasFloor(p + u * (kb * 0.5), ign) and hasFloor(p + u * kb, ign) and hasFloor(p + u * (kb + 4), ign)
end

local ESC = {t = 0, dir = nil}
-- أقرب اتجاه هروب يخلي الرجّة المتوقعة آمنة (يفضّل اللي أقرب للمركز)
local function escapeDir(me, oppPos, ign, prefer)
    local now = os.clock()
    if now - ESC.t < 0.1 then return ESC.dir end
    ESC.t = now
    local best, bestScore
    for i = 0, 7 do
        local a = i * math.pi / 4
        local dir = Vector3.new(math.cos(a), 0, math.sin(a))
        local c = me + dir * 5
        if hasFloor(c, ign) and landingSafe(c, oppPos, ign) then
            local sc = (c - prefer).Magnitude
            if not bestScore or sc < bestScore then best, bestScore = dir, sc end
        end
    end
    ESC.dir = best
    return best
end

-- حماية خفيفة: لو انضربت (سرعة أفقية أكبر بكثير من مشيك) رجّع سرعتك لاتجاه مشيك بدل ما تنرمي
local function apGuardStep()
    if not (S.autoPlay and S.apGuard) then return end
    local char, hum, root = getChar()
    if not char then return end
    local v = root.AssemblyLinearVelocity
    local flat = Vector3.new(v.X, 0, v.Z)
    local own = math.max(hum.WalkSpeed, 16) * (S.speedOn and S.speedPct / 100 or 1) * 1.15
    local launchedUp = v.Y > math.max(hum.JumpPower, 50) * 1.5
    if flat.Magnitude > own * 1.5 or launchedUp then
        local md = hum.MoveDirection
        local nv = md.Magnitude > 0.1 and md.Unit * own or Vector3.zero
        root.AssemblyLinearVelocity = Vector3.new(nv.X, launchedUp and 0 or v.Y, nv.Z)
    end
end

local function apStep()
    if not S.autoPlay then return end
    local char, hum, root = getChar()
    if not char then return end
    local now = os.clock()
    if not roundLive() then
        AP.center = nil
        hum:Move(Vector3.zero, false)
        return
    end
    if now < AK.untilT then return end                   -- أثناء قفل الرجّة لا تتحرك
    if HR.phase == "strike" and S.on and S.hitReturn then return end  -- أثناء هجوم الانتقال
    local p, tChar, tHum, tRoot = pickTarget(root)
    if not p then hum:Move(Vector3.zero, false) return end

    local ign = allChars()
    local me, tPos = root.Position, tRoot.Position
    local flatD = Vector3.new(tPos.X - me.X, 0, tPos.Z - me.Z)
    local dist = flatD.Magnitude
    if dist < 0.1 then return end
    local fwd = flatD.Unit
    local speed = math.max(hum.WalkSpeed, 16)
    local tv = tRoot.AssemblyLinearVelocity
    local tvf = Vector3.new(tv.X, 0, tv.Z)
    local pred = tPos + tvf * math.clamp(dist / speed, 0, 0.6)       -- توقع مكان الخصم

    local myOut, myEdge = edgeInfo(me, ign, "me")
    local tOut, tEdge = edgeInfo(tPos, ign, "t")
    local move
    local danger = myOut ~= nil and myEdge < S.apEdge
    if not AP.center or now - AP.centerT > 8 then AP.center = computeHome(root) AP.centerT = now end
    local toC = Vector3.new(AP.center.X - me.X, 0, AP.center.Z - me.Z)

    -- توقّع ضربة الخصم: هو يواجهني وقريب؟ وين بترميني؟
    local oppLook = tRoot.CFrame.LookVector
    oppLook = Vector3.new(oppLook.X, 0, oppLook.Z)
    if oppLook.Magnitude > 0.1 then oppLook = oppLook.Unit end
    local threat = S.predict and dist < 13 and oppLook:Dot(-fwd) > 0.35
    local unsafeLanding = threat and not landingSafe(me, tPos + tvf * 0.15, ign)
    local esc = unsafeLanding and escapeDir(me, tPos + tvf * 0.15, ign, AP.center) or nil

    if danger then
        move = toC.Magnitude > 1 and toC or ((myOut and -myOut) or Vector3.zero)   -- ارجع للمركز أول شي
    elseif unsafeLanding then
        -- الضربة الجاية بترميني برا: اهرب لمكان رميته آمنة (أو للمركز لو ما في)
        move = esc or (toC.Magnitude > 1 and toC or Vector3.zero)
        if hum.FloorMaterial ~= Enum.Material.Air and math.random() < 0.08 then hum.Jump = true end
    elseif now < AP.retreatUntil then
        -- ضربة وتراجع: ابتعد عن الخصم باتجاه المركز
        local back = -fwd + (toC.Magnitude > 1 and toC.Unit or Vector3.zero)
        move = back.Magnitude > 0.05 and back or Vector3.zero
    else
        -- مكان الدفع: الجهة الداخلية من الخصم (عكس أقرب حافة له)
        local spot
        if tOut and tEdge < 40 then spot = pred - tOut * S.radius else spot = pred - fwd * S.radius end
        if not hasFloor(spot, ig
