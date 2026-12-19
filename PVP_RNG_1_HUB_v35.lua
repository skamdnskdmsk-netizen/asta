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
        tgl_antilag = "🚀 انتي لاج (يخفف الجرافيك ويرفع الفريمات)", tgl_all = "✅ تفعيل الكل (طرد سريع + سبام ضرب + حماية)",
        sld_underdepth = "عمق ضربة V1 تحت الأرض", sld_underoff = "بعد V1 الأفقي عن الخصم", sld_feburst = "عدد ضغطات الضرب بكل خطوة (سبام)", tgl_spin = "دوران سريع (فلينج)", sld_spinpow = "قوة الدوران", tgl_antifling = "ضد الفلينج", tgl_hitbtn = "الضرب بزر HIT! (بدل الأداة)", tgl_fast = "⚡ طرد سريع (يوقف عكس الحافة ويضرب بلا توقف)", sld_feint = "سرعة الطرد السريع (ث)", sld_fejit = "انحراف الطرد (درجة)", tgl_fechase = "الطرد السريع: يتبع الخصم + توقع", tgl_hitremote = "ريتش بالريموت (يرسل الضربة على الخصم)",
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
        tgl_antilag = "🚀 Anti-lag (lower graphics, more FPS)", tgl_all = "✅ Enable all (fast eject + hit spam + protection)",
        sld_underdepth = "V1 strike depth below floor", sld_underoff = "V1 horizontal offset from target", sld_feburst = "Hit presses per step (spam)", tgl_spin = "Fast spin (fling)", sld_spinpow = "Spin power", tgl_antifling = "Anti-fling", tgl_hitbtn = "Hit with the HIT! button (not the tool)", tgl_fast = "⚡ Fast eject (stand opposite the edge, spam hits)", sld_feint = "Fast eject interval (s)", sld_fejit = "Eject angle jitter (deg)", tgl_fechase = "Fast eject: chase + predict", tgl_hitremote = "Remote reach (replay hit on target)",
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
    aimV1 = false, aimV2 = false, behind = false,   -- ايمبوت V1 (ضرب آمن من الجهة الداخلية + من ظهر الخصم) / V2
    antiKB = false, kbLock = 0.6,      -- منع الرجّة: يثبّتك مكانك بعد الضربة
    blind = true, blindSpread = 25,   -- الهجوم من خلف الخصم (نقطته العمياء)
    reach = false, reachDist = 20,    -- ريتش: ضرب من بعيد
    hitBtn = true,                    -- الضرب بضغط زر HIT! على الشاشة
    hitRemote = false,                -- إعادة إرسال ريموت الضرب على الخصم (ريتش حقيقي)
    anchorKB = false,                 -- تثبيت الجسم (Anchor) أثناء الرجّة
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
    muteAll = false,                  -- كتم كل أصوات اللعبة
    hitCooldown = 0.3,                -- أقل فاصل بين ضغطتين على HIT! (يمنع الصوت المزعج)
    muteSfx = false,                  -- كتم أصوات الضرب (محلي)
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
    if now - lastPressT < ((S.fastEject or S.aimV1) and 0.06 or S.hitCooldown) then return true end   -- لسه ضمن الفاصل: لا تكرر (يمنع الصوت المزعج)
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
    if S.behind then
        -- V1: ابقَ على الجهة الداخلية (رجّته تدفعك للمركز) واختر أبعد زاوية عن اتجاه نظر الخصم (ظهره)
        local look = tRoot.CFrame.LookVector
        look = Vector3.new(look.X, 0, look.Z)
        if look.Magnitude > 0.1 then look = look.Unit end
        local wide = math.rad(math.max(S.alignDeg, 55))
        tries = {}
        for k = -3, 3 do tries[#tries + 1] = wide * k / 3 end
        table.sort(tries, function(x, y)
            local dx = look:Dot(Vector3.new(math.cos(base + x), 0, math.sin(base + x)))
            local dy = look:Dot(Vector3.new(math.cos(base + y), 0, math.sin(base + y)))
            return dx < dy       -- الأقل = أبعد عن وجهه
        end)
    end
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
        if not hasFloor(spot, ign) then spot = pred - fwd * S.radius end
        local toSpot = Vector3.new(spot.X - me.X, 0, spot.Z - me.Z)
        if toSpot.Magnitude > 2.5 then move = toSpot else move = Vector3.zero end

        -- تحرّك بشري: تقوّس جانبي عشوائي قريب من الخصم
        if now > AP.strafeT then AP.strafe = -AP.strafe AP.strafeT = now + 0.5 + math.random() * 0.7 end
        if dist < 14 and move.Magnitude > 0 then move = rotY(move.Unit, math.rad(20) * AP.strafe) end

        -- مراوغة: لو الخصم يقترب بسرعة، خطوة جانبية + نطة
        local closing = tvf:Dot(-fwd)
        if closing > 22 and dist < 12 and now > AP.dodgeUntil then
            AP.dodgeUntil = now + 0.35
            AP.dodgeSign = (math.random() < 0.5) and 1 or -1
            if hum.FloorMaterial ~= Enum.Material.Air then hum.Jump = true end
        end
        if now < AP.dodgeUntil then move = perp(fwd) * AP.dodgeSign end

        -- نطة عشوائية أحياناً قريب من الخصم
        if dist < 12 and now > AP.jumpT then
            AP.jumpT = now + 1.2 + math.random() * 2
            if math.random() < 0.35 and hum.FloorMaterial ~= Enum.Material.Air then hum.Jump = true end
        end
    end

    -- لا تمشي أبداً باتجاه فراغ
    if move.Magnitude > 0.05 then
        local u = move.Unit
        if not hasFloor(me + u * 5, ign) then
            move = (myOut and -myOut) or Vector3.zero
        end
    end

    hum:Move(move.Magnitude > 0.05 and move.Unit or Vector3.zero, false)

    -- واجه الخصم واضرب لو ضمن المدى
    if dist <= S.apRange and now >= AP.retreatUntil then
        root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tPos.X, root.Position.Y, tPos.Z))
        HIT.curTargetChar, HIT.curTargetPos = tChar, tPos
        local before = lastPressT
        doHit(char, hum, p, tChar, tRoot)
        if S.apRetreat > 0 and lastPressT ~= before then AP.retreatUntil = now + S.apRetreat end
    end
end

local function attackStep()
    if not S.on then
        if HR.home or HR.phase ~= "home" then
            local _, _, root = getChar()
            if root and HR.phase == "strike" and HR.home then tp(root, CFrame.new(HR.home)) end
            HR.home, HR.phase = nil, "home"
        end
        return
    end
    local now = os.clock()
    local urg = urgencyStep()
    local char, hum, root = getChar()
    if not char then return end
    if not roundLive() then
        HR.phase, HR.t = "home", now
        statusSet(T("status_wait") .. " [" .. RL.dbg .. "]")
        return
    end
    local p, tChar, tHum, tRoot = pickTarget(root)
    if not p then
        statusSet(T("status_target_none"))
        if HR.phase == "strike" and HR.home then tp(root, CFrame.new(HR.home)) HR.phase = "home" HR.t = now end
        return
    end
    lastAttackT = now
    statusSet((urg and T("lbl_urgent") or "") .. T("status_target") .. p.Name)
    HIT.curTargetChar, HIT.curTargetPos = tChar, tRoot.Position

    if S.fastEject then
        fastEjectStep(now, char, hum, root, p, tChar, tRoot)
        return
    end
    if S.hitReturn then
        hitReturnStep(now, char, hum, root, p, tChar, tRoot, urg)
        return
    end
    HR.home, HR.phase = nil, "home"

    local interval = urg and math.min(S.interval, 0.08) or S.interval
    if now - lastT < interval then return end
    lastT = now

    local dist = (tRoot.Position - root.Position).Magnitude
    local inReach = S.reach and dist <= S.reachDist
    local spot = nil
    if S.blind or not inReach then spot = chooseSpot(tRoot, tChar, p) end
    if spot then
        tp(root, CFrame.lookAt(spot, Vector3.new(tRoot.Position.X, spot.Y, tRoot.Position.Z)))
    elseif inReach then
        root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tRoot.Position.X, root.Position.Y, tRoot.Position.Z))
        AK.rebase(root.CFrame)
    end
    doHit(char, hum, p, tChar, tRoot)
end

-- ====================== حماية السقوط ======================
local function safetyStep()
    do return end   -- الإنقاذ/الرجوع للحلبة محذوف: ما له فايدة (الخروج = خسارة الجولة)
    local nowS = os.clock()
    local windowOn = S.on or S.autoPlay or (nowS - lastAttackT < 4) or (nowS < AK.untilT)
    local char, hum, root = getChar()
    if not char then return end
    local ign = allChars()
    rp.FilterDescendantsInstances = ign
    local r = Workspace:Raycast(root.Position, Vector3.new(0, -10, 0), rp)
    if r and r.Instance.CanCollide then
        lastSafe = root.Position
    elseif lastSafe and windowOn then
        local fallen = lastSafe.Y - root.Position.Y
        if fallen > 18 or (root.AssemblyLinearVelocity.Y < -60 and fallen > 8) then
            root.CFrame = CFrame.new(lastSafe + Vector3.new(0, 3, 0))
            root.AssemblyLinearVelocity = Vector3.zero
            AK.rebase(root.CFrame)
        end
    end
end

-- ====================== سبيد (مشي أسرع شوي) ======================
local BAD = {
    [Enum.HumanoidStateType.Climbing] = true, [Enum.HumanoidStateType.Seated] = true,
    [Enum.HumanoidStateType.Swimming] = true, [Enum.HumanoidStateType.Dead] = true,
    [Enum.HumanoidStateType.Ragdoll] = true, [Enum.HumanoidStateType.PlatformStanding] = true,
}
local function speedStep(dt)
    if not S.speedOn then return end
    local char, hum, root = getChar()
    if not char or hum.Sit or BAD[hum:GetState()] then return end
    local md = hum.MoveDirection
    local flat = Vector3.new(md.X, 0, md.Z)
    if flat.Magnitude < 0.1 or hum.WalkSpeed <= 0 then return end
    local extra = hum.WalkSpeed * (S.speedPct - 100) / 100 * math.min(dt, 0.1)
    if extra > 0 then root.CFrame = root.CFrame + flat.Unit * extra end
end

-- ====================== طيران (Fly) ======================
local cam = Workspace.CurrentCamera
local function setupFly(root)
    if flyBG and flyBG.Parent then return end
    flyBG = Instance.new("BodyGyro", root)
    flyBG.MaxTorque = Vector3.new(1e9, 1e9, 1e9); flyBG.D = 100
    flyBV = Instance.new("BodyVelocity", root)
    flyBV.MaxForce = Vector3.new(1e9, 1e9, 1e9); flyBV.Velocity = Vector3.zero
end
local function teardownFly()
    if flyBG then pcall(function() flyBG:Destroy() end) end
    if flyBV then pcall(function() flyBV:Destroy() end) end
    flyBG, flyBV = nil, nil
end
local function flyStep()
    if not S.flyOn then return end
    local char, hum, root = getChar()
    if not char then return end
    setupFly(root)
    if not (flyBV and flyBV.Parent) then return end
    cam = Workspace.CurrentCamera
    local vel = Vector3.zero
    local spd = S.flySpeed
    if UIS:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.CFrame.LookVector * spd end
    if UIS:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.CFrame.LookVector * spd end
    if UIS:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.CFrame.RightVector * spd end
    if UIS:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.CFrame.RightVector * spd end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, spd, 0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, spd, 0) end
    flyBV.Velocity = vel
    flyBG.CFrame = cam.CFrame
end

-- ====================== اختراق الجدران (Noclip) ======================
local function noclipStep()
    if not S.noclip then return end
    local char = LP.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end

-- ====================== إحياء تلقائي + Anti-AFK ======================
local function hookRespawn()
    table.insert(conns, LP.CharacterAdded:Connect(function(char)
        AK.hook(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then
            table.insert(conns, hum.Died:Connect(function()
                if S.autoRespawn then
                    task.delay(1, function()
                        if S.autoRespawn then pcall(function() LP:LoadCharacter() end) end
                    end)
                end
            end))
        end
    end))
end

local lastAfk = 0
local function antiAfkStep()
    if not S.antiAfk then return end
    local now = os.clock()
    if now - lastAfk < 55 then return end
    lastAfk = now
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end

-- ====================== ESP ======================
local function clearEsp(p)
    local o = espObjs[p]
    if o then
        pcall(function() o.hl:Destroy() end)
        pcall(function() o.bb:Destroy() end)
        espObjs[p] = nil
    end
end

local espT = 0
local function espStep()
    local now = os.clock()
    if now - espT < 0.25 then return end
    espT = now
    if not S.esp then
        for p in pairs(espObjs) do clearEsp(p) end
        return
    end
    local _, _, myRoot = getChar()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local ch = p.Character
            local head = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local root = ch and ch:FindFirstChild("HumanoidRootPart")
            local inRange = (not myRoot or not root) or (root.Position - myRoot.Position).Magnitude <= S.espDist
            local o = espObjs[p]
            if head and hum and hum.Health > 0 and inRange then
                if o and o.ch ~= ch then clearEsp(p) o = nil end
                if not o then
                    local hl = Instance.new("Highlight")
                    hl.FillTransparency = 0.6
                    hl.OutlineColor = Color3.new(1, 1, 1)
                    hl.Adornee = ch
                    hl.Parent = ch
                    local bb = Instance.new("BillboardGui")
                    bb.Size = UDim2.fromOffset(120, 30)
                    bb.StudsOffset = Vector3.new(0, 3, 0)
                    bb.AlwaysOnTop = true
                    bb.Adornee = head
                    bb.Parent = head
                    local tl = Instance.new("TextLabel")
                    tl.Size = UDim2.fromScale(1, 1)
                    tl.BackgroundTransparency = 1
                    tl.TextColor3 = Color3.new(1, 1, 1)
                    tl.TextStrokeTransparency = 0.4
                    tl.Font = Enum.Font.GothamBold
                    tl.TextSize = 12
                    tl.Parent = bb
                    o = {hl = hl, bb = bb, tl = tl, ch = ch}
                    espObjs[p] = o
                end
                o.hl.FillColor = isTeammate(p) and Color3.fromRGB(60, 200, 90) or Color3.fromRGB(230, 60, 60)
                o.tl.Text = p.Name .. " [" .. math.floor(hum.Health) .. "]"
            else
                clearEsp(p)
            end
        end
    end
end

-- ====================== كود الأدمن ======================
S.codeOn = true
S.codeWords = 3
S.codeLower = false
S.codeAuto = true
S.codeTrigger = "use:code"
S.codeTimeout = 45
S.admins = {}            -- FILL: أسماء الأدمن {"name1","name2"} . فاضي = أي لاعب
local codeState = {armed = false, words = {}, t = 0, who = nil}
local codeLastText, codeSeen = "---", "---"
local codeStatus = function(t) codeLastText = t end
local function stripTags(x)
    local r = tostring(x or ""):gsub("<[^>]->", "")
    r = r:gsub("&nbsp;", " "):gsub("&amp;", "&")
    return r
end

local function isAdmin(name)
    if #S.admins == 0 then return true end
    for _, a in ipairs(S.admins) do
        if a:lower() == name:lower() then return true end
    end
    return false
end

-- ---------- لقط خانة الكود + زر الإرسال (يشتغل حتى لو الـ Placeholder مو "code") ----------
local SUBMIT_WORDS = {"submit", "redeem", "claim", "confirm", "apply", "enter", "use", "ok", "go", "send", "تأكيد", "ارسال", "إرسال", "استخدام", "valider", "validar", "valide", "validate", "verify", "enviar", "canjear", "resgatar", "redimir", "تفعيل"}
local BAD_WORDS = {"close", "cancel", "back", "x", "اغلاق", "إغلاق"}

local function cleanText(t)
    local r = stripTags(t or ""):lower():gsub("[%s%p]", "")
    return r
end

local function isShown(o)
    local ok, shown = pcall(function()
        local g = o:FindFirstAncestorWhichIsA("ScreenGui")
        if g and not g.Enabled then return false end
        local p = o
        while p and p:IsA("GuiObject") do
            if not p.Visible then return false end
            p = p.Parent
        end
        return true
    end)
    return ok and shown
end

local function isSubmitText(t)
    if t == "" then return false end
    for _, w in ipairs(BAD_WORDS) do if t == w then return false end end
    for _, w in ipairs(SUBMIT_WORDS) do
        if t == w or (#w >= 5 and t:find(w, 1, true)) then return true end
    end
    return false
end

-- زر الإرسال: أول نص "Submit/Redeem/..." قريب من الخانة، وإلا أقرب زر تحتها
local function findSubmitFor(box)
    local anc = box.Parent
    for _ = 1, 5 do
        if not anc or anc:IsA("PlayerGui") then break end
        for _, b in ipairs(anc:GetDescendants()) do
            if b ~= box and (b:IsA("TextButton") or b:IsA("TextLabel")) and isSubmitText(cleanText(b.Text)) then
                return b:IsA("GuiButton") and b or (b:FindFirstAncestorWhichIsA("GuiButton") or b)
            end
        end
        anc = anc.Parent
    end
    -- ما لقينا نص: أقرب زر تحت الخانة
    anc = box.Parent
    for _ = 1, 3 do
        if not anc or anc:IsA("PlayerGui") then break end
        local best, bestD
        local bc = box.AbsolutePosition + box.AbsoluteSize / 2
        for _, b in ipairs(anc:GetDescendants()) do
            if b:IsA("GuiButton") and b ~= box and not b:IsDescendantOf(box) then
                local t = b:IsA("TextButton") and cleanText(b.Text) or ""
                local bad = false
                for _, w in ipairs(BAD_WORDS) do if t == w then bad = true end end
                if not bad then
                    local c = b.AbsolutePosition + b.AbsoluteSize / 2
                    if c.Y >= bc.Y - 4 then
                        local d = (c - bc).Magnitude
                        if not bestD or d < bestD then best, bestD = b, d end
                    end
                end
            end
        end
        if best then return best end
        anc = anc.Parent
    end
    return nil
end

local function boxScore(d)
    local t = (tostring(d.PlaceholderText) .. " " .. tostring(d.Text) .. " " .. d.Name):lower()
    local base = 0
    if t:find("code", 1, true) or t:find("كود", 1, true) or t:find("promo", 1, true) or t:find("redeem", 1, true) then
        base = 5
    elseif findSubmitFor(d) then
        base = 2   -- خانة جنبها زر إرسال
    end
    if base == 0 then return 0 end
    if isShown(d) then base = base + 4 end
    return base
end

local function findCodeUI()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil, nil, 0 end
    local best, bestScore, n = nil, 0, 0
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextBox") and not (gui and d:IsDescendantOf(gui)) then
            n = n + 1
            local sc = boxScore(d)
            if sc > bestScore then best, bestScore = d, sc end
        end
    end
    if not best then return nil, nil, n end
    return best, findSubmitFor(best), n
end

local function press(btn)
    local fired = false
    if btn:IsA("GuiButton") and getconnections then
        for _, ev in ipairs({btn.Activated, btn.MouseButton1Click, btn.MouseButton1Down}) do
            local okc, list = pcall(getconnections, ev)
            if okc and type(list) == "table" and #list > 0 then
                for _, c in ipairs(list) do pcall(function() c:Fire() end) end
                fired = true
                break
            end
        end
    end
    if not fired and btn:IsA("GuiButton") and firesignal then
        pcall(firesignal, btn.Activated)
        fired = true
    end
    if not fired then
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            local p = btn.AbsolutePosition + btn.AbsoluteSize / 2
            local inset = GuiService:GetGuiInset()
            vim:SendMouseButtonEvent(p.X, p.Y + inset.Y, 0, true, game, 0)
            task.delay(0.05, function() pcall(function() vim:SendMouseButtonEvent(p.X, p.Y + inset.Y, 0, false, game, 0) end) end)
        end)
    end
end

-- افتح نافذة الكود لو مقفولة (زر اسمه Code / Codes / Redeem ...)
local function openCodeWindow()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return false end
    local names = {code = true, codes = true, usecode = true, redeem = true, redeemcode = true, entercode = true, promocode = true, promocodes = true}
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextButton") or d:IsA("TextLabel")) and not (gui and d:IsDescendantOf(gui)) then
            if names[cleanText(d.Text)] and isShown(d) then
                local b = d:IsA("GuiButton") and d or d:FindFirstAncestorWhichIsA("GuiButton")
                if b then press(b) return true end
            end
        end
    end
    return false
end

local lastCode = nil
local CU = {}
local function cuOk() return CU.box and CU.box.Parent and CU.box:IsDescendantOf(game) end
local function prelocate()
    if cuOk() then return end
    local b, bt = findCodeUI()
    if not b and openCodeWindow() then
        for _ = 1, 20 do
            task.wait(0.1)
            b, bt = findCodeUI()
            if b then break end
        end
    end
    CU.box, CU.btn = b, bt
end
local function pretype(txt)
    if cuOk() then pcall(function() CU.box.Text = txt end) end
end
local function redeem(code)
    lastCode = code
    task.spawn(function() pcall(function() if setclipboard then setclipboard(code) end end) end)
    if cuOk() then      -- مسار سريع: بدون انتظار
        local box, btn = CU.box, CU.btn
        if not (btn and btn.Parent) then local _, b2 = findCodeUI() btn = b2 CU.btn = b2 end
        pcall(function() box.Text = code end)
        if box.Text ~= code then pcall(function() box.Text = code end) end
        if S.codeAuto and btn then
            pcall(function() box:ReleaseFocus(false) end)
            press(btn)
            task.spawn(function() for _ = 1, 3 do task.wait(0.04) pcall(press, btn) end end)   -- ضغط متكرر سريع
            codeStatus("✓ fast Submit: " .. code)
            return
        end
    end
    local box, btn, n = findCodeUI()
    if not box then
        if openCodeWindow() then
            for _ = 1, 12 do
                task.wait(0.15)
                box, btn, n = findCodeUI()
                if box then break end
            end
        end
    end
    if not box then codeStatus("✗ no code box (TB:" .. tostring(n) .. ") " .. code) return end

    -- اكتب الكود داخل الخانة
    pcall(function() box:CaptureFocus() end)
    task.wait(0.06)
    pcall(function() box.Text = code end)
    task.wait(0.08)
    if box.Text ~= code then            -- اللعبة غيّرت النص: كرر
        pcall(function() box.Text = code end)
        task.wait(0.05)
    end

    local how = "typed"
    if S.codeAuto and btn then
        pcall(function() box:ReleaseFocus(false) end)
        task.wait(0.06)
        press(btn)
        how = "typed + Submit"
    else
        -- ما في زر: أرسله بـ Enter (FocusLost مع enterPressed = true)
        pcall(function() box:ReleaseFocus(true) end)
        if S.codeAuto and getconnections then
            local okc, list = pcall(getconnections, box.FocusLost)
            if okc and type(list) == "table" and #list > 0 then
                for _, c in ipairs(list) do pcall(function() c:Fire(true) end) end
                how = "typed + Enter"
            end
        end
    end
    codeStatus("✓ " .. how .. ": " .. code)
end

-- يرسل كل كلمة لحالها، وحدة ورا وحدة — مو ملزّقة بكلمة وحدة
local CODE_GAP = 0.6
local function redeemSequence(words)
    for i, w in ipairs(words) do
        codeStatus("(" .. i .. "/" .. #words .. ") " .. w)
        redeem(w)
        if i < #words then task.wait(CODE_GAP) end
    end
end

local lastMsg, lastMsgT = nil, 0
local function onChat(name, text)
    text = stripTags(text)
    codeSeen = tostring(name) .. ": " .. text
    if not S.codeOn or not isAdmin(name) then return end
    local t = text:match("^%s*(.-)%s*$")
    if lastMsg == t and os.clock() - lastMsgT < 0.8 then return end
    lastMsg, lastMsgT = t, os.clock()
    if (t:lower():gsub("[^%w]", "")) == (S.codeTrigger:lower():gsub("[^%w]", "")) then
        codeState = {armed = true, words = {}, t = os.clock(), who = name:lower()}
        codeStatus("…")
        task.spawn(prelocate)
        return
    end
    if not codeState.armed then return end
    if #S.admins == 0 and name:lower() ~= codeState.who then return end
    if os.clock() - codeState.t > S.codeTimeout then
        codeState.armed = false
        return
    end
    for w in t:gmatch("%S+") do
        if #codeState.words < S.codeWords then codeState.words[#codeState.words + 1] = w end
    end
    local lastWord = codeState.words[#codeState.words]
    if lastWord then pretype(S.codeLower and lastWord:lower() or lastWord) end
    codeStatus(#codeState.words .. "/" .. S.codeWords)
    if #codeState.words >= S.codeWords then
        codeState.armed = false
        local queue = {}
        for i, w in ipairs(codeState.words) do queue[i] = S.codeLower and w:lower() or w end
        task.spawn(redeemSequence, queue)
    end
end

do
    local TCS = game:GetService("TextChatService")
    pcall(function()
        table.insert(conns, TCS.MessageReceived:Connect(function(m)
            local src = m.TextSource
            local pl = src and Players:GetPlayerByUserId(src.UserId)
            local who = pl and pl.Name
            if not who then
                who = stripTags(m.PrefixText or ""):gsub("[:%s]+$", ""):gsub("^%s+", "")
            end
            if who and who ~= "" then pcall(onChat, who, m.Text) end
        end))
    end)
    local function hook(p) table.insert(conns, p.Chatted:Connect(function(msg) pcall(onChat, p.Name, msg) end)) end
    for _, p in ipairs(Players:GetPlayers()) do hook(p) end
    table.insert(conns, Players.PlayerAdded:Connect(hook))
end

do
    local seen = {}
    local function watch(l)
        local function check()
            local tx = stripTags(l.Text):match("^%s*(.-)%s*$")
            if tx == "" or #tx > 120 then return end
            local who, msg = tx:match("^%[?([^:%[%]]-)%]?%s*:%s*(.-)$")
            if who then who = who:match("^%s*(.-)%s*$") end
            if not who or who == "" or #who > 24 or who:find("%s") or msg == "" then
                -- اسم اللاعب لو كان في label ثاني جنبه (مثلاً "JumpScare:" و "STREAM")
                local par = l.Parent
                local found
                if par then
                    for _, sib in ipairs(par:GetChildren()) do
                        if sib ~= l and sib:IsA("TextLabel") then
                            local nm = stripTags(sib.Text):match("^%s*%[?([%w_]+)%]?%s*:%s*$")
                            if nm then found = nm break end
                        end
                    end
                end
                if not found then return end
                who, msg = found, tx
            end
            local key = who .. "|" .. msg
            if os.clock() - (seen[key] or -9) < 0.8 then return end
            seen[key] = os.clock()
            pcall(onChat, who, msg)
        end
        check()
        table.insert(conns, l:GetPropertyChangedSignal("Text"):Connect(check))
    end
    local function watchRoot(root)
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do if d:IsA("TextLabel") then watch(d) end end
        table.insert(conns, root.DescendantAdded:Connect(function(d) if d:IsA("TextLabel") then watch(d) end end))
    end
    watchRoot(LP:FindFirstChildOfClass("PlayerGui"))
    pcall(function() watchRoot(game:GetService("CoreGui")) end)
end

-- ====================== AS CODE: سحب أي كود ظاهر على الشاشة ======================
-- فكرتها: تمسح كل TextLabel/TextButton/TextBox داخل PlayerGui (مو واجهتنا) وتدوّر على
-- أي كلمة شكلها "كود" (أحرف+أرقام بدون مسافات، طول 4-24) + خانة الكود نفسها لو مفتوحة.
local function looksLikeCode(s)
    if not s or #s < 4 or #s > 24 then return false end
    if s:find("%s") then return false end
    if not (s:find("%d") or s:find("%u")) then return false end
    return s:match("^[%w_%-]+$") ~= nil
end

local function scanScreenCodes()
    local found = {}
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if pg then
        for _, d in ipairs(pg:GetDescendants()) do
            if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox"))
                and not (gui and d:IsDescendantOf(gui)) then
                for w in tostring(d.Text):gmatch("%S+") do
                    if looksLikeCode(w) then found[w] = true end
                end
            end
        end
    end
    local box = findCodeUI()
    if box and box.Text ~= "" and looksLikeCode(box.Text) then found[box.Text] = true end
    local list = {}
    for w in pairs(found) do list[#list + 1] = w end
    table.sort(list)
    return table.concat(list, "، ")
end

local asCodeT = 0
local function asCodeStep()
    if not S.asCodeOn or not asCodeLbl then return end
    local now = os.clock()
    if now - asCodeT < 0.3 then return end
    asCodeT = now
    local prog = codeState.armed and ("▶ " .. table.concat(codeState.words, " ")) or ""
    asCodeLbl.Text = prog .. "\n" .. codeLastText .. "\n" .. codeSeen:sub(1, 40)
end

-- ====================== DICE ASTA ======================
local diceAstaLoaded = false
local function runDiceAsta()
    -- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
    -- ┃                                               ┃
    -- ┃           O S A M A   D U M P E R             ┃
    -- ┃                                               ┃
    -- ┃      https://discord.gg/R6vnkNQNbP            ┃
    -- ┃                                               ┃
    -- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local UserInputService = game:GetService("UserInputService")
    local localPlayer = Players.LocalPlayer
    local playerGui = localPlayer:WaitForChild("PlayerGui")
    local rng = Random.new()
    local COLORS = { Yellow = Color3.fromRGB(255, 214, 10), Red = Color3.fromRGB(235, 64, 52), Blue = Color3.fromRGB(56, 132, 255), Purple = Color3.fromRGB(168, 85, 247), Orange = Color3.fromRGB(249, 115, 22), Green = Color3.fromRGB(34, 197, 94), }
    local COLOR_NAMES = { "Yellow", "Red", "Blue", "Purple", "Orange", "Green" }
    local VALID_COLOR = {}
    for _i, colorName in ipairs(COLOR_NAMES) do
    	VALID_COLOR[colorName] = true
    end
    for _j, oldGuiName in ipairs({ "WinzyyPredictor", "WinzyyPredictor2", "dice asta" }) do
    	local oldGui = playerGui:FindFirstChild(oldGuiName)
    	if oldGui then
    		oldGui:Destroy()
    	end
    end

    local history = {}
    local dominantHistory = {}
    local currentMatchId = nil
    local loggedRounds = 0
    local phase = "Idle"
    local hotColor, coldColor = "Yellow", "Red"

    local function addCorner(cornerTarget, cornerRadius)
    	local corner = Instance.new("UICorner")
    	corner.CornerRadius = UDim.new(0, cornerRadius)
    	corner.Parent = cornerTarget
    	return corner
    end
    local function addStroke(strokeTarget, strokeColor, strokeThickness, strokeTransparency)
    	local stroke = Instance.new("UIStroke")
    	stroke.Color = strokeColor
    	stroke.Thickness = strokeThickness or 1
    	stroke.Transparency = strokeTransparency or 0.25
    	stroke.Parent = strokeTarget
    	return stroke
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "dice asta"
    screenGui.ResetOnSpawn = false
    screenGui.DisplayOrder = 2147483647
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = playerGui
    local root = Instance.new("Frame")
    root.Name = "Root"
    root.Position = UDim2.new(0, 10, 0, 82)
    root.Size = UDim2.new(0, 204, 0, 162)
    root.BackgroundColor3 = Color3.fromRGB(15, 20, 32)
    root.BackgroundTransparency = 0.04
    root.BorderSizePixel = 0
    root.Active = true
    root.Parent = screenGui
    addCorner(root, 8)
    local rootGradient = Instance.new("UIGradient", root)
    rootGradient.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 29, 46)), ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 16, 25)), })
    rootGradient.Rotation = 135
    local rootStroke = addStroke(root, Color3.fromRGB(56, 132, 255), 1.5, 0.15)
    local titleBar = Instance.new("Frame", root)
    titleBar.Size = UDim2.new(1, 0, 0, 24)
    titleBar.BackgroundColor3 = Color3.fromRGB(24, 34, 56)
    titleBar.BorderSizePixel = 0
    titleBar.Active = true
    addCorner(titleBar, 8)
    local titleBarFill = Instance.new("Frame", titleBar)
    titleBarFill.Position = UDim2.new(0, 0, 0.5, 0)
    titleBarFill.Size = UDim2.new(1, 0, 0.5, 0)
    titleBarFill.BackgroundColor3 = Color3.fromRGB(24, 34, 56)
    titleBarFill.BorderSizePixel = 0
    local statusDot = Instance.new("Frame", titleBar)
    statusDot.Position = UDim2.new(0, 8, 0.5, -3)
    statusDot.Size = UDim2.new(0, 6, 0, 6)
    statusDot.BackgroundColor3 = Color3.fromRGB(56, 132, 255)
    statusDot.BorderSizePixel = 0
    addCorner(statusDot, 99)
    local titleLabel = Instance.new("TextLabel", titleBar)
    titleLabel.Position = UDim2.new(0, 18, 0, 0)
    titleLabel.Size = UDim2.new(1, -66, 1, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 10
    titleLabel.TextColor3 = Color3.fromRGB(235, 242, 255)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Text = "dice asta"
    local clearButton = Instance.new("TextButton", titleBar)
    clearButton.AnchorPoint = Vector2.new(1, 0.5)
    clearButton.Position = UDim2.new(1, -24, 0.5, 0)
    clearButton.Size = UDim2.new(0, 24, 0, 15)
    clearButton.BackgroundColor3 = Color3.fromRGB(210, 58, 58)
    clearButton.BorderSizePixel = 0
    clearButton.Font = Enum.Font.GothamBold
    clearButton.TextSize = 8
    clearButton.TextColor3 = Color3.new(1, 1, 1)
    clearButton.Text = "CLR"
    addCorner(clearButton, 4)
    local minimizeButton = Instance.new("TextButton", titleBar)
    minimizeButton.AnchorPoint = Vector2.new(1, 0.5)
    minimizeButton.Position = UDim2.new(1, -4, 0.5, 0)
    minimizeButton.Size = UDim2.new(0, 16, 0, 15)
    minimizeButton.BackgroundColor3 = Color3.fromRGB(56, 132, 255)
    minimizeButton.BorderSizePixel = 0
    minimizeButton.Font = Enum.Font.GothamBold
    minimizeButton.TextSize = 10
    minimizeButton.TextColor3 = Color3.new(1, 1, 1)
    minimizeButton.Text = "-"
    addCorner(minimizeButton, 4)
    local body = Instance.new("Frame", root)
    body.Position = UDim2.new(0, 0, 0, 24)
    body.Size = UDim2.new(1, 0, 1, -24)
    body.BackgroundTransparency = 1
    body.ClipsDescendants = true
    local statusLabel = Instance.new("TextLabel", body)
    statusLabel.Position = UDim2.new(0, 8, 0, 3)
    statusLabel.Size = UDim2.new(1, -16, 0, 12)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamSemibold
    statusLabel.TextSize = 8.5
    statusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Text = "Resolving ColorDice/State..."
    local predictionBox = Instance.new("Frame", body)
    predictionBox.Position = UDim2.new(0, 8, 0, 18)
    predictionBox.Size = UDim2.new(1, -16, 0, 58)
    predictionBox.BackgroundColor3 = Color3.fromRGB(19, 26, 40)
    predictionBox.BorderSizePixel = 0
    addCorner(predictionBox, 6)
    local predictionStroke = addStroke(predictionBox, Color3.fromRGB(56, 132, 255), 1, 0.35)
    local swatchHot = Instance.new("Frame", predictionBox)
    swatchHot.Position = UDim2.new(0, 7, 0.5, -13)
    swatchHot.Size = UDim2.new(0, 26, 0, 26)
    swatchHot.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    swatchHot.BorderSizePixel = 0
    swatchHot.Visible = false
    addCorner(swatchHot, 5)
    addStroke(swatchHot, Color3.new(1, 1, 1), 1, 0.4)
    local swatchCold = Instance.new("Frame", predictionBox)
    swatchCold.Position = UDim2.new(0, 37, 0.5, -13)
    swatchCold.Size = UDim2.new(0, 26, 0, 26)
    swatchCold.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    swatchCold.BorderSizePixel = 0
    swatchCold.Visible = false
    addCorner(swatchCold, 5)
    addStroke(swatchCold, Color3.new(1, 1, 1), 1, 0.4)
    local resultLabel = Instance.new("TextLabel", predictionBox)
    resultLabel.Position = UDim2.new(0, 70, 0, 9)
    resultLabel.Size = UDim2.new(1, -76, 0, 16)
    resultLabel.BackgroundTransparency = 1
    resultLabel.Font = Enum.Font.GothamBlack
    resultLabel.TextSize = 10.5
    resultLabel.TextColor3 = Color3.fromRGB(241, 245, 249)
    resultLabel.TextXAlignment = Enum.TextXAlignment.Left
    resultLabel.Text = "—"
    local detailLabel = Instance.new("TextLabel", predictionBox)
    detailLabel.Position = UDim2.new(0, 70, 0, 27)
    detailLabel.Size = UDim2.new(1, -76, 0, 22)
    detailLabel.BackgroundTransparency = 1
    detailLabel.Font = Enum.Font.GothamMedium
    detailLabel.TextSize = 8.5
    detailLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    detailLabel.TextXAlignment = Enum.TextXAlignment.Left
    detailLabel.TextWrapped = true
    detailLabel.Text = "Waiting duel..."
    local historyBox = Instance.new("Frame", body)
    historyBox.Position = UDim2.new(0, 8, 0, 81)
    historyBox.Size = UDim2.new(1, -16, 0, 50)
    historyBox.BackgroundColor3 = Color3.fromRGB(19, 26, 40)
    historyBox.BorderSizePixel = 0
    addCorner(historyBox, 6)
    local historyStroke = addStroke(historyBox, Color3.fromRGB(56, 132, 255), 1, 0.35)
    local emptyHistoryLabel = Instance.new("TextLabel", historyBox)
    emptyHistoryLabel.Size = UDim2.new(1, 0, 1, 0)
    emptyHistoryLabel.BackgroundTransparency = 1
    emptyHistoryLabel.Font = Enum.Font.Gotham
    emptyHistoryLabel.TextSize = 8.5
    emptyHistoryLabel.TextColor3 = Color3.fromRGB(100, 116, 139)
    emptyHistoryLabel.Text = "No history yet..."
    local historyGrid = Instance.new("Frame", historyBox)
    historyGrid.Position = UDim2.new(0, 6, 0, 5)
    historyGrid.Size = UDim2.new(1, -12, 1, -10)
    historyGrid.BackgroundTransparency = 1
    local gridLayout = Instance.new("UIGridLayout", historyGrid)
    gridLayout.CellSize = UDim2.new(0, 9, 0, 9)
    gridLayout.CellPadding = UDim2.new(0, 2, 0, 2)
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.FillDirectionMaxCells = 16

    local function dominantColor(round)
    	local counts = {}
    	for _k, name1 in ipairs(COLOR_NAMES) do
    		counts[name1] = 0
    	end
    	for _m, color1 in ipairs(round) do
    		if counts[color1] then
    			counts[color1] += 1
    		end
    	end
    	local bestColor, bestCount = nil, -1
    	for _n, name2 in ipairs(COLOR_NAMES) do
    		if counts[name2] > bestCount then
    			bestCount = counts[name2]
    			bestColor = name2
    		end
    	end
    	return bestColor or "Yellow"
    end
    local function predictColors()
    	if #dominantHistory == 0 then
    		return COLOR_NAMES[rng:NextInteger(1, #COLOR_NAMES)], COLOR_NAMES[rng:NextInteger(1, #COLOR_NAMES)]
    	end
    	local score = {}
    	for _o, name3 in ipairs(COLOR_NAMES) do
    		score[name3] = 0
    	end
    	for _p, seenColor in ipairs(dominantHistory) do
    		if score[seenColor] then
    			score[seenColor] += 1
    		end
    	end
    	for recentIdx = math.max(1, #dominantHistory - 3), #dominantHistory do
    		local recentColor = dominantHistory[recentIdx]
    		if score[recentColor] then
    			score[recentColor] += 3
    		end
    	end
    	if #dominantHistory >= 3 then
    		local secondLast = dominantHistory[#dominantHistory - 1]
    		local lastDominant = dominantHistory[#dominantHistory]
    		for patternIdx = 1, #dominantHistory - 2 do
    			if dominantHistory[patternIdx] == secondLast and dominantHistory[patternIdx + 1] == lastDominant then
    				local followedBy = dominantHistory[patternIdx + 2]
    				if score[followedBy] then
    					score[followedBy] += 10
    				end
    			end
    		end
    	end
    	local lastColor = dominantHistory[#dominantHistory]
    	local streak = 0
    	for streakIdx = #dominantHistory, 1, -1 do
    		if dominantHistory[streakIdx] ~= lastColor then
    			break
    		end
    		streak += 1
    	end
    	if streak >= 2 and score[lastColor] then
    		score[lastColor] = -9999
    	end
    	local hotPick, hotScore = nil, -9999
    	for _q, name4 in ipairs(COLOR_NAMES) do
    		if score[name4] > hotScore then
    			hotScore = score[name4]
    			hotPick = name4
    		end
    	end
    	local coldPick, coldScore = nil, 9999
    	for _r, name5 in ipairs(COLOR_NAMES) do
    		if name5 ~= hotPick and score[name5] > -9999 and score[name5] < coldScore then
    			coldScore = score[name5]
    			coldPick = name5
    		end
    	end
    	return hotPick or COLOR_NAMES[1], coldPick or COLOR_NAMES[2]
    end

    local function render(mode, data)
    	root.BackgroundColor3 = Color3.fromRGB(15, 20, 32)
    	rootStroke.Color = Color3.fromRGB(56, 132, 255)
    	statusDot.BackgroundColor3 = Color3.fromRGB(56, 132, 255)
    	for _s, cellOld in ipairs(historyGrid:GetChildren()) do
    		if cellOld:IsA("Frame") then
    			cellOld:Destroy()
    		end
    	end
    	if #history == 0 then
    		emptyHistoryLabel.Visible = true
    	else
    		emptyHistoryLabel.Visible = false
    		local startIdx = math.max(1, #history - 12 + 1)
    		for roundIdx = startIdx, #history do
    			for cellIdx = 1, 4 do
    				local cellColorName = history[roundIdx][cellIdx]
    				if cellColorName then
    					local cell = Instance.new("Frame")
    					cell.Size = UDim2.new(0, 9, 0, 9)
    					cell.BackgroundColor3 = COLORS[cellColorName] or Color3.new(1, 1, 1)
    					cell.BorderSizePixel = 0
    					cell.Parent = historyGrid
    					addCorner(cell, 2)
    				end
    			end
    		end
    	end
    	if mode == "color" then
    		local isSideA = (data and data.A and data.A.UserId == localPlayer.UserId)
    		local mySide = isSideA and "A" or "B"
    		local hasPicked = data and data.Picked and data.Picked[mySide]
    		swatchHot.Visible = true
    		if hasPicked then
    			swatchCold.Visible = false
    			swatchHot.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
    			resultLabel.Text = "LOCKED"
    			resultLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
    			detailLabel.Text = "Waiting opp..."
    			predictionBox.BackgroundColor3 = Color3.fromRGB(16, 40, 28)
    			predictionStroke.Color = Color3.fromRGB(34, 197, 94)
    			statusDot.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
    		else
    			local hotRGB = COLORS[hotColor] or Color3.new(1, 1, 1)
    			local coldRGB = COLORS[coldColor] or Color3.new(1, 1, 1)
    			swatchCold.Visible = true
    			swatchHot.BackgroundColor3 = hotRGB
    			swatchCold.BackgroundColor3 = coldRGB
    			resultLabel.Text = string.upper(hotColor) .. " / " .. string.upper(coldColor)
    			resultLabel.TextColor3 = Color3.new(1, 1, 1)
    			detailLabel.Text = "1: Hot 2: Cold"
    			predictionBox.BackgroundColor3 = Color3.fromRGB(22, 30, 48)
    			predictionStroke.Color = hotRGB
    			rootStroke.Color = hotRGB
    			statusDot.BackgroundColor3 = hotRGB
    		end
    		return
    	end
    	swatchHot.Visible = false
    	swatchCold.Visible = false
    	if mode == "rolling" then
    		local roundsList = (data and data.Result and data.Result.Rounds) or {}
    		local latestRound = roundsList[#roundsList]
    		local isSideA2 = (data and data.A and data.A.UserId == localPlayer.UserId)
    		local mySide2 = isSideA2 and "A" or "B"
    		local iWon = (data and data.Result and data.Result.Winner == mySide2)
    		if latestRound then
    			if iWon then
    				rootStroke.Color = Color3.fromRGB(34, 197, 94)
    				statusDot.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
    				resultLabel.Text = "WIN"
    				resultLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
    				predictionBox.BackgroundColor3 = Color3.fromRGB(16, 40, 28)
    				predictionStroke.Color = Color3.fromRGB(34, 197, 94)
    			else
    				rootStroke.Color = Color3.fromRGB(239, 68, 68)
    				statusDot.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
    				resultLabel.Text = "LOSE"
    				resultLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
    				predictionBox.BackgroundColor3 = Color3.fromRGB(42, 18, 22)
    				predictionStroke.Color = Color3.fromRGB(239, 68, 68)
    			end
    			local letters = {}
    			for letterIdx = 1, 4 do
    				if latestRound[letterIdx] then
    					table.insert(letters, string.sub(tostring(latestRound[letterIdx]), 1, 1))
    				end
    			end
    			detailLabel.Text = table.concat(letters, " · ")
    			detailLabel.TextColor3 = Color3.new(1, 1, 1)
    		else
    			resultLabel.Text = "ROLLING..."
    			resultLabel.TextColor3 = Color3.fromRGB(250, 204, 21)
    			detailLabel.Text = "Wait server..."
    			predictionBox.BackgroundColor3 = Color3.fromRGB(22, 30, 48)
    			predictionStroke.Color = Color3.fromRGB(56, 132, 255)
    		end
    		return
    	end
    	resultLabel.Text = "—"
    	resultLabel.TextColor3 = Color3.fromRGB(203, 213, 225)
    	detailLabel.Text = "Waiting duel..."
    	predictionBox.BackgroundColor3 = Color3.fromRGB(19, 26, 40)
    	predictionStroke.Color = Color3.fromRGB(56, 132, 255)
    end

    local function logRounds(state)
    	local rounds = state and state.Result and state.Result.Rounds
    	if type(rounds) ~= "table" or #rounds == 0 then
    		return
    	end
    	local matchId = tostring(state.Id or "unknown")
    	if matchId ~= currentMatchId then
    		currentMatchId = matchId
    		loggedRounds = 0
    	end
    	if loggedRounds < #rounds then
    		for roundNo = loggedRounds + 1, #rounds do
    			local roundData = rounds[roundNo]
    			local roundColors = {}
    			if type(roundData) == "table" then
    				for slot = 1, 4 do
    					if VALID_COLOR[roundData[slot]] then
    						table.insert(roundColors, roundData[slot])
    					end
    				end
    			end
    			if #roundColors == 4 then
    				table.insert(history, roundColors)
    				table.insert(dominantHistory, dominantColor(roundColors))
    				statusLabel.Text = string.format("R%d · %d logged", roundNo, #history)
    				statusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
    			end
    		end
    		loggedRounds = #rounds
    		render("rolling", state)
    	end
    end

    local function findStateRemote()
    	local packages = ReplicatedStorage:FindFirstChild("Packages")
    	local netFolder = packages and packages:FindFirstChild("Net")
    	if netFolder then
    		local requireOk, netModule = pcall(require, netFolder)
    		if requireOk and type(netModule) == "table" and type(netModule.RemoteEvent) == "function" then
    			for _t, remoteName in ipairs({ "ColorDice/State", "RE_ColorDice/State" }) do
    				local remoteOk, remoteFound = pcall(netModule.RemoteEvent, netModule, remoteName)
    				if remoteOk and remoteFound then
    					return remoteFound
    				end
    			end
    		end
    	end
    	for _u, descendant in ipairs(ReplicatedStorage:GetDescendants()) do
    		if descendant:IsA("RemoteEvent") then
    			local lowerName = string.lower(descendant.Name)
    			if string.find(lowerName, "colordice", 1, true) and string.find(lowerName, "state", 1, true) then
    				return descendant
    			end
    		end
    	end
    	return nil
    end

    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(inputBegan)
    	if inputBegan.UserInputType == Enum.UserInputType.MouseButton1 or inputBegan.UserInputType == Enum.UserInputType.Touch then
    		dragging = true
    		dragStart = inputBegan.Position
    		startPos = root.Position
    	end
    end)
    titleBar.InputEnded:Connect(function(inputEnded)
    	if inputEnded.UserInputType == Enum.UserInputType.MouseButton1 or inputEnded.UserInputType == Enum.UserInputType.Touch then
    		dragging = false
    	end
    end)
    UserInputService.InputChanged:Connect(function(inputChanged)
    	if dragging and (inputChanged.UserInputType == Enum.UserInputType.MouseMovement or inputChanged.UserInputType == Enum.UserInputType.Touch) then
    		local delta = inputChanged.Position - dragStart
    		root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    	end
    end)
    local minimized = false
    minimizeButton.Activated:Connect(function()
    	minimized = not minimized
    	root.Size = minimized and UDim2.new(0, 204, 0, 24) or UDim2.new(0, 204, 0, 162)
    	body.Visible = not minimized
    	minimizeButton.Text = minimized and "+" or "-"
    end)
    clearButton.Activated:Connect(function()
    	table.clear(history)
    	table.clear(dominantHistory)
    	loggedRounds = 0
    	phase = "Idle"
    	statusLabel.Text = "Reset"
    	statusLabel.TextColor3 = Color3.fromRGB(96, 165, 250)
    	render("idle", nil)
    end)

    task.spawn(function()
    	local stateRemote = findStateRemote()
    	while not stateRemote do
    		statusLabel.Text = "Finding remote..."
    		statusLabel.TextColor3 = Color3.fromRGB(250, 204, 21)
    		task.wait(2)
    		stateRemote = findStateRemote()
    	end
    	statusLabel.Text = "Linked: ColorDice/State"
    	statusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
    	stateRemote.OnClientEvent:Connect(function(payload)
    		if type(payload) ~= "table" then
    			return
    		end
    		if payload.Phase == "Color" then
    			if phase ~= "Color" then
    				hotColor, coldColor = predictColors()
    			end
    			phase = "Color"
    			render("color", payload)
    		elseif payload.Phase == "Rolling" then
    			phase = "Rolling"
    			logRounds(payload)
    			render("rolling", payload)
    		else
    			phase = "Idle"
    			render("idle", payload)
    		end
    	end)
    end)
    render("idle", nil)
    print("[dice asta] Loaded.")
end
local function diceAstaGui()
    local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
    return pg and pg:FindFirstChild("dice asta")
end
local function setDiceAsta(on)
    if on and not diceAstaLoaded then
        diceAstaLoaded = true
        local ok, err = pcall(runDiceAsta)
        if not ok then diceAstaLoaded = false warn("[dice asta] " .. tostring(err)) end
    end
    local g = diceAstaGui()
    if g then g.Enabled = on end
end


-- ====================== حفظ / تحميل الإعدادات ======================
local CFG_FOLDER = "PVPHub"
local CFG_FILE = CFG_FOLDER .. "/config.json"

-- ====================== انتي لاج: يخفف حمل الرسم عندك فقط ======================
local AL = {saved = nil, off = {}, conn = nil}
local AL_KINDS = {ParticleEmitter = true, Trail = true, Beam = true, Smoke = true, Fire = true, Sparkles = true,
    BlurEffect = true, BloomEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true, ColorCorrectionEffect = true, Atmosphere = true}
local function alKill(o)
    if AL_KINDS[o.ClassName] and o.Enabled ~= false then
        local ok = pcall(function() o.Enabled = false end)
        if ok then AL.off[#AL.off + 1] = o end
    elseif o:IsA("BasePart") then
        pcall(function() o.CastShadow = false end)
    end
end
local function applyAntiLag(on)
    local Lighting = game:GetService("Lighting")
    if on and not AL.saved then
        AL.saved = {shadows = Lighting.GlobalShadows, fog = Lighting.FogEnd}
        local r = settings().Rendering
        AL.saved.q = r.QualityLevel
        pcall(function() r.QualityLevel = Enum.QualityLevel.Level01 end)
        pcall(function() Lighting.GlobalShadows = false end)
        pcall(function() if setfpscap then setfpscap(0) end end)
        task.spawn(function()
            local n = 0
            for _, o in ipairs(workspace:GetDescendants()) do
                alKill(o)
                n = n + 1
                if n % 400 == 0 then task.wait() end
            end
            for _, o in ipairs(Lighting:GetDescendants()) do alKill(o) end
            for _, o in ipairs(Lighting:GetChildren()) do alKill(o) end
        end)
        AL.conn = workspace.DescendantAdded:Connect(function(o) if S.antiLag then alKill(o) end end)
        table.insert(conns, AL.conn)
    elseif not on and AL.saved then
        pcall(function() settings().Rendering.QualityLevel = AL.saved.q end)
        pcall(function() Lighting.GlobalShadows = AL.saved.shadows end)
        for _, o in ipairs(AL.off) do pcall(function() o.Enabled = true end) end
        AL.off = {}
        if AL.conn then pcall(function() AL.conn:Disconnect() end) AL.conn = nil end
        AL.saved = nil
    end
end

local SAVE_KEYS = {
    "push", "radius", "interval", "targetMode", "autoEquip", "safeArena", "margin",
    "antiFall", "esp", "espDist", "speedOn", "speedPct", "infJump", "flyOn", "flySpeed",
    "noclip", "autoRespawn", "antiAfk", "codeOn", "codeAuto", "codeLower", "codeWords", "range", "asCodeOn",
    "antiKB", "kbLock", "blind", "blindSpread", "reach", "reachDist",
    "hitBtn", "hitRemote", "anchorKB", "urgent", "urgentAt",
    "apGuard", "winEdge", "predict", "kbGuess", "waitRound", "apRetreat", "hitCooldown", "muteSfx", "muteAll", "apEdge", "apRange", "strikeDur", "hitReturn", "returnWait", "hitsPerVisit", "homeWait", "alignDeg", "fastEject", "antiLag", "feBurst", "spin", "spinPow", "antiFling", "feInterval", "feJitter", "feChase",
}
local notifyFn = function() end

local function saveConfig()
    if not (writefile and isfolder and makefolder) then notifyFn(T("notif_nosave")) return end
    pcall(function()
        if not isfolder(CFG_FOLDER) then makefolder(CFG_FOLDER) end
        local out = {}
        for _, k in ipairs(SAVE_KEYS) do out[k] = S[k] end
        out.lang = PendingLang or CurrentLang
        out.admins = table.concat(S.admins or {}, ",")
        out.selectedName = S.selected and S.selected.Name or ""
        writefile(CFG_FILE, HttpService:JSONEncode(out))
    end)
    notifyFn(T("notif_saved"))
end

local loadedCfg = nil
local HUB_DISABLE_ALL = function() end
local hubFirstBuild = true
local function loadConfig()
    if not (readfile and isfile) then notifyFn(T("notif_nosave")) return end
    local ok, data = pcall(function()
        if not isfile(CFG_FILE) then return nil end
        return HttpService:JSONDecode(readfile(CFG_FILE))
    end)
    if not ok or not data then notifyFn(T("notif_noload")) return end
    for _, k in ipairs(SAVE_KEYS) do
        if data[k] ~= nil then S[k] = data[k] end
    end
    if type(data.admins) == "string" then
        S.admins = {}
        for n in data.admins:gmatch("[^,%s]+") do S.admins[#S.admins + 1] = n end
    end
    if type(data.selectedName) == "string" and data.selectedName ~= "" then
        S.selected = Players:FindFirstChild(data.selectedName)
    end
    if type(data.lang) == "string" and LANG[data.lang] then CurrentLang = data.lang end
    loadedCfg = data
    notifyFn(T("notif_loaded"))
    return data
end

-- تحميل الإعدادات المحفوظة قبل بناء الواجهة حتى تظهر القيم الصحيحة من البداية
pcall(function()
    if readfile and isfile and isfile(CFG_FILE) then
        local data = HttpService:JSONDecode(readfile(CFG_FILE))
        if type(data) == "table" then
            for _, k in ipairs(SAVE_KEYS) do
                if data[k] ~= nil then S[k] = data[k] end
            end
            if type(data.admins) == "string" then
                S.admins = {}
                for n in data.admins:gmatch("[^,%s]+") do S.admins[#S.admins + 1] = n end
            end
            if type(data.lang) == "string" and LANG[data.lang] then CurrentLang = data.lang LangSaved = true end
            if type(data.selectedName) == "string" and data.selectedName ~= "" then
                S.selected = Players:FindFirstChild(data.selectedName)
            end
        end
    end
end)

-- ============================================================
--  الواجهة / UI  (built after language is chosen)
-- ============================================================
local parent = (gethui and gethui()) or game:GetService("CoreGui")
if not pcall(function() return parent.Name end) then parent = LP:WaitForChild("PlayerGui") end

local C = {
    bg = Color3.fromRGB(16, 17, 24), side = Color3.fromRGB(22, 23, 33), item = Color3.fromRGB(30, 31, 44),
    text = Color3.fromRGB(230, 230, 245), sub = Color3.fromRGB(150, 150, 175),
    accent = Color3.fromRGB(110, 90, 255), on = Color3.fromRGB(60, 190, 110), off = Color3.fromRGB(70, 70, 90),
    red = Color3.fromRGB(200, 60, 60),
}
local FONT = Enum.Font.GothamBold

local function new(class, props, par)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = par
    if class == "TextButton" then
        o.Activated:Connect(function()
            pcall(function()
                local sound = Instance.new("Sound")
                sound.SoundId = "rbxassetid://6895079853"
                sound.Volume = 0.35
                sound.Parent = gui or Workspace
                sound:Play()
                sound.Ended:Connect(function() sound:Destroy() end)
                task.delay(2, function() if sound.Parent then sound:Destroy() end end)
            end)
        end)
    end
    return o
end
local function corner(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o) end

-- خلفية مخصصة مدمجة داخل الملف؛ يحاول المنفّذ حفظها كصورة محلية
local BG_DATA = [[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]]
local BG_ASSET = nil
pcall(function()
    if writefile and getcustomasset then
        if not isfolder or not isfolder("PVPHub") then
            if makefolder then makefolder("PVPHub") end
        end
        writefile("PVPHub/background2.jpg", game:GetService("HttpService"):Base64Decode(BG_DATA))
        BG_ASSET = getcustomasset("PVPHub/background2.jpg")
    end
end)


local BG_MOSAIC = {
    "090203090303090303090303090203090303090303090303090303090303090303090303090302090302040101080302090302090302080303040101020101060202090303090303090203090303090303090303090303090303080202080303090303090303090203080202000000030101090303090303",
    "921917931a17931a17931a17931a17941a16931915941915941a16941a16931a17931a179017178715166410119015179116189116169316147011110d04056d1215921918921916921916941a16941a16941a16941a16941a16921916841616931a17931a17931a176411112709097f17178e1817961917",
    "9419169519169519169519169519169519169619159518149619159619159619159217148b15159316169315169113159315179315149515137111111506073d0a0c9117169418159518159619159619159619159619159619159518158b17168d1816951916951916400b0c801616931817961916971816",
    "9419169519169519169519169519169619169619159619159518149619159217159117159417169416169315169114159315169315159315149215156f13123b0b0c3a080a911816951815961915961915961915961915951814951815951916851615951916741312611211951916961816981816961916",
    "951916941817951916951916951916961916961915961915951814921715911717951815941617971d1d9216169115159315169315159114149215168115148816152c07095a0f0e9619159619159619159619159619159518149619149519169118168615152507078e1817951916961816981816961916",
    "951916941818941916951916951916961916961915961915921716972322981b1a951815941616921717962624992d2d981f1e8b16158f1414941716931c1a8f16156d1211180506881613841613951814951814951814961913961914951916951916620f10420d0e971816951916951916961916951916",
    "9519199519199419179519169519169519169619159418158e1716941b18a03634a03b379e2d2a9015159316159325249f5e5bc29494bb7071cb918ecca09dac6160a4504f7c20213a0a0a6b11109318159518149518149619139619158f18159319163e0a0b801515981816951916951916951916951916",
    "9519199519199418169519169619169619159619158e17179519179619159518149116149d3432aa5b58b47675e0d4d4ae8b8a8a45468327288f4141a26d6f9f6262a16160b575768b62645549487b19199518159619159619129619158a17146711115c11118b1516981715951916951916951916951916",
    "951919951919951918931817951915961915911815921817961915961915961915911613871412a66161e0d6d7b06d6d723734841a1c470f12441113731d1f8b15147714138d16186a2020857b7aa97f809d2d29971a139619119018147714131705058e18179318188f1514961817971818961816961816",
    "9519199519199519199318199519179619158e1715961915961915921714961914881413934543ede3e3b789889626295d0e112e0e11170f15341117431314711315391211441113831416872c30b9b2af8b6462991f1d9a201c9519165b100f0d04038917179517178c1515981816991719981816981816",
    "9519199519199519189519199418179118169419169619159519169418158814128715138a2624eae1e1a562637a11144c0f13230d11160d124c12146412153310123712143515188b2627933d3cd6c4c587767a6014149619129418153e0b0b5510118617169518178f1417961716991718981816981816",
    "9519199519199519189519189418188f1715951916951915951916951916821a188f1614761f20a38f8fa771708821244912131810110e0e0f1f0f11230f11140e10451116220f135e1c1d944343dcd0d18a595a2506087d1614601412440e0c8216159318169619179917198d1516981816981817981816",
    "7112139519199519189519199017179418159619159619149216148514138714129117134d1313c7a0a08371713a11152b0f131010111110100f0f0f0f0f0f100e0f190e122410135e1d1fa45d5ce9e1e28a2d2d6b13143009092f080a6612129418169419169618169918188d1516981816981816971816",
    "5a1011951918951918951919901717941714961915961914881412881413941814711111391514762826241617100d111010121312131d1b1d161516191919121112100d0f100e0f462528d4b5b4dbcdcf9032318c1715540e0f0903037a15169318169519169519169718168d1616951817971817951817",
    "9318199519169519189419198f17159518149418139518148715138413118c16135712114e1818541615251b1c110f1116161620201e32312c33322e242320181617100f100d0e10171515565253631b1d8b16178415142406051506065a0f109418189519169519169519169419168b171795191892181a",
    "9519199519169519189118189518169518149015118d15128914128d16127c12114e12122210111e13131310121716172b2a28464542605f5a57574e44433d2c2c261e1d1b1011120e0e0e120f0e4c1a1b881718640e0f300909841717460d0e6610129519179519169519169519168b1616951916941819",
    "9519179519169519168f17179518159518149417137d12108f16138916137114116414131b0d0f1010101616173a39377a7975acaca94e4e4871716c90908c64645f3b3a351516151010101511122f16164d13131905067a15139318169018172107087012139519169519169519168a1616951917951919",
    "9519169519169519169018199518159518149518148113118613128313118317141f0e0e1210111413142626268e8d89e4e3e0b2b0ad464339515148d8d8d6e8e8e7bebebc4f4f4d1d1d1d121010100f0f2610112b2322620f0f9116159317156f12142306079118179519169519168b1616951917951918",
    "9519169519179318189217199518159216138b15138b15138a15138915128c1815140e0d0f0f0f1c1a1b595855e1e1e0e1e1df7d7b762e2a242d29235e5e5b7475749a9a9a8283822727281314140d100f220f113411127a1311851412951916951916731414400a0c8c17178c17169018178e1716951916",
    "93181993181a8f17189519199518159317147f12128f15158714129016145817142210101314142e2e2cc0bfbbcfcfce77777735322e26221e1b161436332d30302f3535353839393636361b1b1b1315161b12133e10134610108015149519169519169519165910112407076911139519178a1617951916",
    "94181993181a9017199519199518149518147e1311700f0e650f0d7f151372131336121414151546454093928d5c5e5c282827221f1c211e1a1e191627211d1e1d1c1c1c1c2021213939391f1f201416170e0f101a0e0f4010134d1213931916941917951917921818160405510e10951917891517951919",
    "9418199519188e1617951919951814941714720f0f9316135b121172131384171862151821212055544f4544402222211b1b1b1b16141b14122018181d17161e19191616161718182727272323231314150d0d0e0f0c0f4712142910118f16159519179519197f15164b0e0f2b0808621011891518951919",
    "8e17189519189017189519189417138514118c1413670d0d510f0f521010681111351514292826302f2b21201d1716151716161f1615221716221714231a191e1817231e1c1d1b1a1818181515151313130d0c0c0f0b0e280e0f3212117415159519189519197012127614157c151430080b620f12951919",
    "580e109217188f16169217179217148413128112127e13136d0e0f44100f5b1011141010201f1c32312d1615131717151a16141b14131a1416191412201717221b1927211f27231f1b1b1b1313131111110c0c0c0d0b0c130d0e5f12115c13139519179519197f15168d17189418196211112807098b1717",
    "1d05068d17178e15179318189418157c1211811313821313650d0e280f0f140c10110f111b1a1a1a1919141414181515201915241d1c382e2c39302a271f1d29221f251f1c231e1b1f1d1a1010100c0c0c0c0c0c0c0c0c180d0f5411125e121390151693171891161892171992181a9418195a0f11420b0c",
    "5a10115a0f107814149217199518157d13128b1415600d0d190c0a1a0b0d0f0e0f110f10120f11100e0f1715141c1815231d1a352f2b36302b302b253a332e2a241f27221e241f1c25231d10100f0c0c0c0c0c0c0c0c0c0e0c0d3e0e112f0e119017199418199117198f15179117199317188915165f0f11",
    "9318173d0b0a3108097212138f15157c12117611116d14130e0c0d110b0d0c0c0c0d0b0c0e0b0d120f111816151d181629231e2f292229241e2b2720342e28352e282b251f231f1a2926201413110c0c0c0c0c0c0c0c0c0c0c0c0d0a0c160d108216189318189218199017189419189519188d1616801416",
    "8a17163a0b0b1105059018199317198414145212104b1311210f0f120b0d0d0a0c0d0a0c0d0a0c141314171615211e1a2c271f26221b302a23312b222e2a22342f25302a22221d1b2b261f1c19170d0d0d0c0c0c0c0c0c0c0c0c0d0a0c110b0f4a10149418169517199116189519169519168f17157b1316",
    "931818821516340a0b6c12149218197d13153b11116d13152c0f100f0b0c0d0a0c0d0a0c0d0a0c131313191817221f1a2621192a27213a352d3a322938322a302a23332d26221e1b29231d1d1a181010100c0c0c0c0c0c0c0c0c0d0a0c0d0a0c270e119418159418188e16159519169519169117158e1517",
    "9418187e15169218182f08097f13166b1315160f0f5a12121d0e0e0d0b0c0d0a0c0d0a0c0d0a0c1514151b19161e1b1927211b37312b49433c4a443b443d35362f26332d24231e1b2b241d1b18141010100c0c0c0c0c0c0c0c0c0d0a0c0d0a0c370f129418159418159017169519169519169218168c1516",
    "921818911718941718621011280708721112140e0f4a11120f0b0d0d0b0c0d0a0c0d0a0c0d0a0c1817171d1b181b1916302a22423c354e4841453f374e4840423a33342d25221e1a322d251f1b170f0f0f0c0c0c0c0b0c0d0b0c0c0a0b0f0a0e4710139418159418169117179519169519169218168d1516",
    "9218188f17169518199117193b0a0c530c0e2f0f10190d0f100c0e0d0b0c0d0a0c0d0a0c0f0c0e1918171e1c19211e1a39332c403a3239342c38332a3d3730443e3638322b25211d36302926211d1312110c0b0c0c0b0c0d0b0c0e0a0c130b0f3810129418159418169017169519169519169017158e1617",
    "9218188f171793181992181a6a12132205076412150c0b0c0c0c0c0d0b0c0d0a0c0d0a0c0f0c0e1b19171e1d19221f1b36312936312936312838332a37322a3a342c3b362e24211b38322b2b26201a1916110f100e0e0e0c0c0c140c0c120b0d370f119417179418179017179418159418158e1614911719",
    "9217158f161692171992181a9117193c0a0a3a090b2d0c0e0d0d0d0d0c0d0d0b0c0d0b0d1413131e1c1a23211d1a1715312c2539332b3e38303e39313d372f37312a302b2427231e39342e302b25201f1a1d1a1a1414140f0d0d230b0c0f0d0d4f121395171a9417199217179418159418158a161393171a",
    "9417198f1618901717921616901414821314170405070707160c0d210c0e0d0a0c14121322201d221f1e24211e1f1a1a25201d3b372d413c34423c35423d353c362f28241f2c2823322c26332f27221e1a1615131414140e0d0d0f0a0b380f117b151695171a91161892181894181694181588161395161a",
    "9517199218188916169418159417157712133d0b0d070505120c0e140b0d0f0c0e1918181917171f1c1b1b19172a2421231f2038332c423c354540374540363d3830211c192f29222a241e2e2a2325221d28241f1615120d0c0d0d090b240d0f6e14169316188d1516911618921617921617881514941618",
    "9318198d17156310109418169317167e13146f1113150708230a0e0e0a0c110e101b19162724211d1b1910110f2f2a252c2623322d29443e374741394540363f3932241f1d2c261f241e19241f1925221e2f2b231817130d0c0d0c0a0b150c0d68141795171990171794171a95171a9516198a1516961817",
    "9218189218189218199418169117178914156a1112340f110604050c0a0b0f0d0f211d1b231f1f1918180c0e0d28241f302a262f2b2a413c3545423c4441393c373027252128221d211d191b19141110101e1b171612100c0b0c0b0b0b100d0e7715189518178f161795171a95171a95171a891517941818",
    "941815941815941718941815911616921718731314300f1011090d0504050d0b0c1c19170e0b0c0d0b0c0e0f0e211f1d312a26312d2c46413b47433f47423e39342e2a262229241f1e1b1513120f0c0c0c0d0c0c0f0e0d0d0d0d0e0d0d230e108e171a9418178f161895171a95171a9717198a1517921817",
    "9418159418159418169418159218179217188614164d1112180b110c03050a08090d0c0d0d0a0c0e0b0d1414141f1d1d2b2523312c2a49433f4c48424a46423e39352b282327221e28251e1414130d0d0d0c0c0c0e0c0c100d0f25101153111495171a94171990161995171a94171a9216188c16187e1416",
    "9418159418159418159418159218189217178212147a1313270f1113090e0503040d0a0c0d0a0c120f11171415211e1c231f1d2e292747433e4e4842514c47413c382b2824241f1b34312a1615140f0f0f0c0c0c0c0c0c0e0c0d24101188161995171a91161990161995171a941719871415600f114c0c0e",
    "9418159017159418159418159218189016168f14168313148316171d0c100707070705060c090b15121416131527231f1f1b1a2925224440394e48414e4944413c3729262125201d3d3b341b1a190f0f0f0c0c0c0c0c0c1f0c0e56121283161895171a8f161995171a9717199517198e15175d0f11010201",
    "9517167b14149117159517189218189217179016178614145f1112110c0f0c0c0c03030305040513121216141522221f201d1c2a2422433f384f49424d4740423c3525211d2a24223f3b36211f1d0e0e0e0c0c0c0f0b0d1b0c0d31101092171a95171a8f151896171995181996171a690f121e0505360b0d",
    "640e10230d0c3911109517189116189016179016188614143e0f10120d0f0c0b0c060405010101191817181516242120221e1d2d2724423f374f49424e4841423c3528241f2a24203e393423201e0e0e0e0c0c0c0d0b0c0e0d0d65141695171a95161a91161995171996171a5e0d101e0607691213711115",
    "200809090a0a0f0b0b7b15179115189116188f14178212142d10115312160e0c0d0c0a0b050404171613211f1d161412272422332d2a423f384a443e514b45403b332a2521322c28342e2a27231f0f0f0f0d0b0c0d0a0c2b0e1171131695171a91151885151795171a7010112c090a500e10971619851417",
    "0a0a0a0909090a090a370c0e7d13149016189015178a15176e14165e1014240d0f0b0a0b0d0a0c0404041716151716152a262438322d44413b453f3949433d3f39322d2824332d282f2a262a25210e0d0e0d0a0c0d0a0c400e133911139416198f15187913168914171a04042c07088d1518971518971619",
    "0a0a0a0a0a0a0a0a0a13070832080b5d0e119015187b13158c16173e10120f0c0d0d0a0c0e0b0d0d0b0c0a08091311112b28233d373144413b443c3748423d3f3933302b263a3430312c272a25210e0c0d0d0a0c0e0b0d170b0e360f14931618771215210506260708821416641011901518971618981519",
    "0a0a0a0a0a0a0a0a0a1f0d0d420a0d1704055a0d0f4a0f0f611010691314180b0e0d0a0c0e0b0d1a18190c0a0b100f102a28253f39334341394640394a453c3f39332f2a263c3632322d2928251f0e0d0e0d0a0c0e0b0d210e1080161990161a8513160702025d0f109a14189b15199b15199a15199a1418",
    "0a0a0a0909090909090a0a0a6f14157813153b0b0b0d0b0b5e12137d1516160d0e0d0a0c0f0d0e1a1817151414090909272624423c3644413948433a4a463c403a342f2a26423c3730292728241e1110100d0a0c120b0e6a1516941719640f0f2e08084b0d0f7311159a15189b15199b15199b15199b1519",
    "0b0b0b0a0a0a0a0a0a0a0a0a6014149116184510100e0d0e1c05085d0e103f10120f0d0e110f101616142625211a18161c1b1b37322e423e374a473e4c473e423c36322d2a46403a30292627221d1312120d0a0c150c0f881619500c0c1c05067a141580131793141a9a15199b15199b15199b15199b1519",
    "0a0a0a0b0b0b0a0a0a0a0a0a5614147e15160e0c0d0c0d0d74151739090a140708121111131012100d0f29242123201d090909181614403a354e49414a443d443e3738332f433e3729221f221d191513130e0b0d551215610e1034080b5d0f119616199715189914199b15199b15199b15199c161a9c161a",
    "0a0a0a0b0b0b0b0b0b0a0a0a3610124110110b0c0d0d0b0c6a14168c1617240d0d151312120f11151013221c18272320100f0d181715443e384d47404a443d443e3836312e403a332c2623211b181412120c090b4f0c0e1404055a0f119516189716189615189714179b15199b15199b15199c161a9b161a",
    "0a0a0a0c0c0c0b0b0b0b0b0b130c0d1a0d0d0d0a0c0d0a0c320f11761415140f0e1310121410121711152019171f19182b28241b1a1936312d4a443d48423a403a3338322d4540382923201a18161110100604051c05067a14149616189715189715189715189815189a15199b15199b15199b15199a1519",
    "0a0a0a0b0b0b0a0a0a0d0d0d0c0c0c0c0c0c0d0a0c0d0a0c180d0e1c13121512111512141511121d17171b16161e18162a221c2623220d0c0b3e383448423b3b352d3a342f47413a2b26221212110c0c0c0904043f0b0d9516189715189815189715189715189815189a15199b15199b15199b15199b1519",
    "0a0a0a0b0b0b0b0b0b0c0c0c0c0c0c0c0b0c0d0b0c0d0b0d151312171715120f101210111410121c15142a1e18291f1b251d1828201a1a18181a1817413a353731293f3832423c352823210a0a0a0505053f0f0f8f16198a15179616189616199715189715189815189a14199b15199b15199b15199b1519",
    "0a0a0a0d0d0d0b0b0b0c0c0c0c0b0c0d0a0c0e0c0d0d0c0d0f0d0e101010221f1e131112161314261e192b1f1930241d2b2018251e1a241e1a0e0d0d1b1815261f18362f282f2822120e0c0605051412112c101196161995171795171a9616199715189715189915199a14199b15199b15199c161a9c161a",
    "0a0a0a0d0d0b0c0b0a0c0c0c0c0b0c0d0a0c0e0d0e0d0a0c0d0a0c2726253b36311f1c19261e1a241b182e221b2c22192a1f182b221a2e231a12100f0a09081b130e271e1719130e050403110f0e1915131910118f171694161795171a9616199715189715189915189b15199a15189c161a9b15199c161a",
    "0a0a0a0d0c0b0e0d0b0b0a080d0a0c0d0a0c1b1919100e0f1f1c1c575049302c292d2b261e1816281d192b1f19221a172b1e192c221a32251b2d221a0706050906051e17120b08071b16141815131915131613116814149417159517199715189715189715189915189c16179a15189b161a9c161a9b1619",
    "0505050606060706060505040605060605061312120a090a1816142a27222623211313110a090a1d1816150f0d0f0c0a1a1310110e0b140f0b130e0b0a0807000000010101120f0d1b15100c0a0a0d0b0a0b09081a09094b0d0c4b0c0e4c0c0d4c0c0d4c0c0d4d0c0d4f0c0d4f0c0d4f0c0e4f0c0e4e0d0d",
    "000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
}

-- خلفية الصورة بدون أي دعم من المنفّذ: شرائح ملوّنة بتدرّج (UIGradient) مبنية من الصورة نفسها
local function buildMosaic(parentFrame)
    local R = #BG_MOSAIC
    local cont = new("Frame", {Name = "HubWallpaper", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 0}, parentFrame)
    corner(cont, 12)
    for r = 1, R do
        local row = BG_MOSAIC[r]
        local cols = #row // 6
        local half = cols // 2
        for h = 0, 1 do
            local keys = {}
            for k = 0, half - 1 do
                local i = (h * half + k) * 6 + 1
                local c = Color3.fromRGB(tonumber(row:sub(i, i + 1), 16), tonumber(row:sub(i + 2, i + 3), 16), tonumber(row:sub(i + 4, i + 5), 16))
                keys[#keys + 1] = ColorSequenceKeypoint.new(k / (half - 1), c)
            end
            local f = new("Frame", {Size = UDim2.new(0.5, 1, 1 / R, 1), Position = UDim2.new(h * 0.5, 0, (r - 1) / R, 0),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 0}, cont)
            new("UIGradient", {Color = ColorSequence.new(keys)}, f)
        end
    end
    -- طبقة تعتيم خفيفة عشان النصوص تبقى مقروءة فوق الأحمر
    new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5,
        BorderSizePixel = 0, ZIndex = 0}, cont)
    return cont
end

-- ---------- تنبيهات (Notifications) ----------
gui = Instance.new("ScreenGui")
gui.Name = "PVPHubGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = parent

local notifStack = {}
notifyFn = function(text)
    local n = new("Frame", {Size = UDim2.fromOffset(240, 46), BackgroundColor3 = C.item, BorderSizePixel = 0}, gui)
    corner(n, 8)
    new("UIStroke", {Color = C.accent, Thickness = 1}, n)
    new("TextLabel", {Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
        Text = text, TextWrapped = true, TextColor3 = C.text, Font = FONT, TextSize = 12}, n)
    table.insert(notifStack, n)
    local function restack()
        for i, nf in ipairs(notifStack) do nf.Position = UDim2.new(1, -254, 1, -58 * i) end
    end
    n.Position = UDim2.new(1, 10, 1, -58)
    restack()
    task.delay(2.4, function()
        local idx = table.find(notifStack, n)
        if idx then table.remove(notifStack, idx) end
        pcall(function() n:Destroy() end)
        restack()
    end)
end

-- ---------- Splash: اختيار اللغة ----------
local splash = new("Frame", {Size = UDim2.fromOffset(300, 160), Position = UDim2.new(0.5, -150, 0.5, -80),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true}, gui)
corner(splash, 14)
new("UIStroke", {Color = C.accent, Thickness = 1.5}, splash)
new("TextLabel", {Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 16), BackgroundTransparency = 1,
    Text = "PVP HUB", TextColor3 = C.accent, Font = Enum.Font.GothamBlack, TextSize = 26}, splash)
local subLbl = new("TextLabel", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 56), BackgroundTransparency = 1,
    Text = "اختر اللغة / Select Language", TextColor3 = C.sub, Font = FONT, TextSize = 12}, splash)

local function makeLangBtn(x, label)
    local b = new("TextButton", {Size = UDim2.fromOffset(120, 42), Position = UDim2.fromOffset(x, 92),
        BackgroundColor3 = C.item, Text = label, TextColor3 = C.text, Font = FONT, TextSize = 14, BorderSizePixel = 0}, splash)
    corner(b, 8)
    new("UIStroke", {Color = C.off, Thickness = 1}, b)
    return b
end
local btnAr = makeLangBtn(16, LANG.ar.splash_ar)
local btnEn = makeLangBtn(164, LANG.en.splash_en)

local buildMain -- forward decl

local function chooseLang(code)
    CurrentLang = code
    pcall(function() splash:Destroy() end)
    buildMain()
end
btnAr.MouseButton1Click:Connect(function() chooseLang("ar") end)
btnEn.MouseButton1Click:Connect(function() chooseLang("en") end)
if LangSaved then task.defer(function() if splash and splash.Parent then chooseLang(CurrentLang) end end) end   -- لغة محفوظة: بدون شاشة اختيار

-- ============================================================
--  بناء الواجهة الرئيسية بعد اختيار اللغة
-- ============================================================
buildMain = function()
    local W, H = 350, 300
    local main = new("Frame", {Size = UDim2.fromOffset(W, H), Position = UDim2.new(0, 16, 0.5, -H / 2),
        BackgroundColor3 = C.bg, BackgroundTransparency = 1, BorderSizePixel = 0, Active = true}, gui)
    corner(main, 12)
    if not BG_ASSET then
        local okm = pcall(buildMosaic, main)
        if not okm then main.BackgroundTransparency = 0 end
    end
    -- خلّي الأزرار والصفوف شبه شفافة عشان الصورة تبان من وراها
    local function soften(o)
        if (o:IsA("Frame") or o:IsA("TextButton")) and o.BackgroundTransparency == 0 and o.Name ~= "HubWallpaper"
            and (o.BackgroundColor3 == C.item or o.BackgroundColor3 == C.side) then
            o.BackgroundTransparency = 0.3
        end
    end
    main.DescendantAdded:Connect(function(d) task.defer(soften, d) end)
    if BG_ASSET then
        local wallpaper = new("ImageLabel", {
            Name = "HubWallpaper", Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0),
            BackgroundTransparency = 1, Image = BG_ASSET, ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = 0.3, ZIndex = 0
        }, main)
        corner(wallpaper, 12)
    end

    local header = new("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.side, BorderSizePixel = 0, Active = true}, main)
    corner(header, 12)
    new("TextLabel", {Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
        Text = T("splash_title"), TextColor3 = C.text, Font = FONT, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left}, header)

    local minBtn = new("TextButton", {Size = UDim2.fromOffset(24, 20), Position = UDim2.new(1, -58, 0, 5), BackgroundColor3 = C.off,
        Text = "-", TextColor3 = Color3.new(1, 1, 1), Font = FONT, TextSize = 14, BorderSizePixel = 0}, header)
    corner(minBtn, 6)

    local body = new("Frame", {Size = UDim2.new(1, 0, 1, -30), Position = UDim2.fromOffset(0, 30), BackgroundTransparency = 1}, main)
    local sidebar = new("Frame", {Size = UDim2.new(0, 78, 1, -8), Position = UDim2.new(1, -82, 0, 4), BackgroundColor3 = C.side, BorderSizePixel = 0}, body)
    corner(sidebar, 8)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)
    new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}, sidebar)

    local pages, tabBtns = {}, {}
    local function showPage(name)
        for n, pg in pairs(pages) do pg.Visible = (n == name) end
        for n, b in pairs(tabBtns) do b.BackgroundColor3 = (n == name) and C.accent or C.item end
    end

    local order = 0
    local function addPage(name, label)
        order = order + 1
        local pg = new("ScrollingFrame", {Size = UDim2.new(1, -92, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, body)
        new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, pg)
        pages[name] = pg
        local b = new("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.item, Text = label, TextColor3 = C.text,
            Font = FONT, TextSize = 12, BorderSizePixel = 0, LayoutOrder = order}, sidebar)
        corner(b, 6)
        tabBtns[name] = b
        b.MouseButton1Click:Connect(function() showPage(name) end)
        return pg
    end

    local function Section(pg, text)
        new("TextLabel", {Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1, Text = text, TextColor3 = C.sub, Font = FONT,
            TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right}, pg)
    end

    local function Label(pg, text)
        local l = new("TextLabel", {Size = UDim2.new(1, -6, 0, 24), BackgroundColor3 = C.item, Text = text, TextColor3 = C.text,
            Font = FONT, TextSize = 12, BorderSizePixel = 0}, pg)
        corner(l, 6)
        return l
    end

    local function Toggle(pg, text, def, cb)
        local b = new("TextButton", {Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.item, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, pg)
        corner(b, 6)
        new("TextLabel", {Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(52, 0), BackgroundTransparency = 1, Text = text,
            TextColor3 = C.text, Font = FONT, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right}, b)
        local pill = new("Frame", {Size = UDim2.fromOffset(36, 18), Position = UDim2.fromOffset(8, 6), BorderSizePixel = 0}, b)
        corner(pill, 9)
        local dot = new("Frame", {Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, pill)
        corner(dot, 7)
        local state = def
        local function render()
            pill.BackgroundColor3 = state and C.on or C.off
            dot.Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
        end
        render()
        b.MouseButton1Click:Connect(function() state = not state render() cb(state) end)
        cb(state)
        return function(v) state = v render() end
    end

    local function Button(pg, text, cb)
        local b = new("TextButton", {Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.accent, Text = text, TextColor3 = Color3.new(1, 1, 1),
            Font = FONT, TextSize = 12, BorderSizePixel = 0}, pg)
        corner(b, 6)
        b.MouseButton1Click:Connect(function() cb(b) end)
        return b
    end

    local function Cycle(pg, text, options, def, cb)
        local idx = def
        local b = new("TextButton", {Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.item, Text = "", BorderSizePixel = 0}, pg)
        corner(b, 6)
        new("TextLabel", {Size = UDim2.new(0.5, -6, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 1, Text = text,
            TextColor3 = C.text, Font = FONT, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right}, b)
        local val = new("TextLabel", {Size = UDim2.new(0.5, -4, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
            Text = options[idx], TextColor3 = C.accent, Font = FONT, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, b)
        b.MouseButton1Click:Connect(function()
            idx = idx % #options + 1
            val.Text = options[idx]
            cb(idx)
        end)
        cb(idx)
        return function(i) idx = i val.Text = options[idx] end
    end

    local function Slider(pg, text, min, max, def, step, cb)
        local f = new("Frame", {Size = UDim2.new(1, -6, 0, 44), BackgroundColor3 = C.item, BorderSizePixel = 0}, pg)
        corner(f, 6)
        new("TextLabel", {Size = UDim2.new(0.6, -8, 0, 20), Position = UDim2.new(0.4, 0, 0, 2), BackgroundTransparency = 1, Text = text,
            TextColor3 = C.text, Font = FONT, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right}, f)
        local valL = new("TextLabel", {Size = UDim2.new(0.4, -8, 0, 20), Position = UDim2.fromOffset(8, 2), BackgroundTransparency = 1,
            Text = "", TextColor3 = C.accent, Font = FONT, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, f)
        local bar = new("Frame", {Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 28), BackgroundColor3 = C.off, BorderSizePixel = 0}, f)
        corner(bar, 4)
        local fill = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent, BorderSizePixel = 0}, bar)
        corner(fill, 4)
        local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, bar)
        corner(knob, 7)
        local function setV(v, fire)
            v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
            local rel = (v - min) / (max - min)
            fill.Size = UDim2.fromScale(rel, 1)
            knob.Position = UDim2.new(rel, 0, 0.5, 0)
            valL.Text = tostring(math.floor(v * 100 + 0.5) / 100)
            if fire then cb(v) end
        end
        setV(def, true)
        local dragging = false
        local function fromX(x)
            local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            setV(min + rel * (max - min), true)
        end
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                pg.ScrollingEnabled = false
                fromX(i.Position.X)
            end
        end)
        table.insert(conns, UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                fromX(i.Position.X)
            end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                pg.ScrollingEnabled = true
            end
        end))
        return setV
    end

    -- ---------- صفحة القتال ----------
    local combat = addPage("combat", T("tab_combat"))
    local hid = Instance.new("Frame")   -- حاوية مخفية: الميزات شغالة بس ما تظهر
    hid.Visible = false
    hid.Size = UDim2.fromOffset(1, 1)
    hid.Parent = gui
    local statusLbl = Label(combat, T("status_target_none"))
    statusSet = function(t) if statusLbl.Text ~= t then statusLbl.Text = t end end
    local setOnUI, setHRUI, setPushUI, setAPUI, applyAutoPlay
    local setAntiKbUI, setAnchorUI
    local UIS2 = {}
    setOnUI = Toggle(hid, T("tgl_attack"), S.on, function(v) S.on = v end)
    UIS2.win = Toggle(hid, T("tgl_win"), S.winMode, function(v)
        S.winMode = v
        if v then
            S.on, S.hitReturn, S.push, S.predict, S.waitRound = true, true, true, true, true
            if setOnUI then setOnUI(true) end
            if setHRUI then setHRUI(true) end
            if setPushUI then setPushUI(true) end
            if applyAutoPlay then applyAutoPlay(true) end
            if setAPUI then setAPUI(true) end
        end
    end)
    Slider(hid, T("sld_winedge"), 10, 60, S.winEdge, 1, function(v) S.winEdge = v end)
    UIS2.wait = Toggle(hid, T("tgl_waitround"), S.waitRound, function(v) S.waitRound = v end)
    applyAutoPlay = function(v)
        S.autoPlay = v
        if v then
            -- اللعب التلقائي يحتاج حرية الحركة: نطفي منع الرجّة والتثبيت لحالهم
            S.antiKB, S.anchorKB = false, false
            if setAntiKbUI then setAntiKbUI(false) end
            if setAnchorUI then setAnchorUI(false) end
            local _, _, r = getChar()
            akRelease(r)
        else
            local _, h = getChar() if h then h:Move(Vector3.zero, false) end
        end
    end
    setAPUI = Toggle(combat, T("tgl_autoplay"), S.autoPlay, applyAutoPlay)
    local floatRenders = {}
    local function renderFloats() for _, f in ipairs(floatRenders) do pcall(f) end end

    -- V2 (طرد سريع + سبام ضرب + حماية) = اللي كان "تفعيل الكل"
    local function enableAll()
        S.on, S.fastEject, S.push, S.hitBtn, S.urgent, S.waitRound, S.autoEquip = true, true, true, true, true, true, true
        S.feChase, S.antiKB, S.anchorKB, S.antiFling = true, true, true, true
        S.hitReturn, S.autoPlay, S.winMode, S.spin, S.aimV1, S.aimV2, S.behind = false, false, false, false, false, true, false
        S.muteSfx, S.muteAll = true, true
        pcall(setMute, false) pcall(setMute, true)
        S.feBurst = math.max(S.feBurst, 3)
        S.feInterval = math.min(S.feInterval, 0.04)
        S.hitRemote = true
        installHook()
        HR.home, HR.phase = nil, "home"
        if setOnUI then setOnUI(true) end
        if setHRUI then setHRUI(false) end
        if setPushUI then setPushUI(true) end
        if setAPUI then setAPUI(false) end
        if setAntiKbUI then setAntiKbUI(true) end
        if setAnchorUI then setAnchorUI(true) end
        renderFloats()
    end

    -- كل شي مطفي: ما يشتغل ولا شي (الوضع الطبيعي)
    local function disableAll()
        S.on, S.fastEject, S.aimV1, S.aimV2, S.behind = false, false, false, false, false
        S.antiFling, S.antiKB, S.anchorKB, S.hitRemote, S.winMode, S.spin = false, false, false, false, false, false
        S.hitReturn, S.autoPlay = false, false
        S.muteSfx, S.muteAll = false, false
        pcall(setMute, false)
        do
            local _, h, r = getChar()
            akRelease(r)
            if h then pcall(function() h:Move(Vector3.zero, false) end) end
        end
        HR.home, HR.phase = nil, "home"
        if setOnUI then setOnUI(false) end
        if setHRUI then setHRUI(false) end
        if setAPUI then setAPUI(false) end
        if setAntiKbUI then setAntiKbUI(false) end
        if setAnchorUI then setAnchorUI(false) end
        renderFloats()
    end
    HUB_DISABLE_ALL = disableAll

    -- V1: ايمبوت عادي وآمن: ينتقل للجهة الداخلية وخلف الخصم، يضرب، ويرجع. + حماية من الرجّة
    local function enableV1()
        disableAll()
        S.aimV1, S.on, S.hitReturn, S.push, S.behind = true, true, true, true, true
        S.hitBtn, S.urgent, S.waitRound, S.autoEquip, S.predict = true, true, true, true, true
        S.antiKB, S.anchorKB, S.antiFling = true, true, true
        S.muteSfx, S.muteAll = true, true
        pcall(setMute, true)
        HR.home, HR.phase = nil, "home"
        if setOnUI then setOnUI(true) end
        if setHRUI then setHRUI(true) end
        if setPushUI then setPushUI(true) end
        if setAPUI then setAPUI(false) end
        if setAntiKbUI then setAntiKbUI(true) end
        if setAnchorUI then setAnchorUI(true) end
        renderFloats()
    end

    -- أزرار عائمة على اليمين (تتحرك بالسحب، وتشغّل/توقف بالنقر)
    local function floatBtn(label, pos, isOn, toggle)
        local b = new("TextButton", {Size = UDim2.fromOffset(74, 74), Position = pos, BackgroundColor3 = Color3.fromRGB(14, 14, 16),
            Text = label, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextSize = 13, TextWrapped = true,
            AutoButtonColor = false, ZIndex = 50, Active = true, BorderSizePixel = 0}, gui)
        corner(b, 37)
        local st = new("UIStroke", {Color = Color3.fromRGB(190, 40, 40), Thickness = 2.5}, b)
        local function render()
            local on = isOn()
            b.BackgroundColor3 = on and Color3.fromRGB(140, 18, 18) or Color3.fromRGB(14, 14, 16)
            st.Color = on and Color3.fromRGB(90, 255, 130) or Color3.fromRGB(190, 40, 40)
        end
        floatRenders[#floatRenders + 1] = render
        render()
        local dragging, moved, startIn, startPos = false, false, nil, nil
        b.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, moved, startIn, startPos = true, false, i.Position, b.Position
            end
        end)
        table.insert(conns, UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - startIn
                if d.Magnitude > 8 then moved = true end
                if moved then
                    b.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                end
            end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                if not moved then toggle() renderFloats() end
            end
        end))
        return b
    end
    floatBtn("AIMBOT\nV1", UDim2.new(1, -92, 0.28, 0), function() return S.aimV1 end, function()
        if S.aimV1 then disableAll() else enableV1() end
    end)
    floatBtn("AIMBOT\nV2", UDim2.new(1, -92, 0.28, 86), function() return S.aimV2 end, function()
        if S.aimV2 then disableAll() else disableAll() enableAll() end
    end)


    -- أول مرة: كل شي مطفي. عند إعادة بناء الواجهة (تغيير اللغة) نخلي الحالة كما هي
    if hubFirstBuild then
        hubFirstBuild = false
        disableAll()
    else
        renderFloats()
    end

    -- ---------- صفحة الحركة (سبيد + نط + طيران + نوكليب) ----------
    local move = addPage("move", T("tab_move"))
    Toggle(move, T("tgl_speed"), S.speedOn, function(v) S.speedOn = v end)
    Slider(move, T("sld_speedpct"), 100, 150, S.speedPct, 1, function(v) S.speedPct = v end)
    Toggle(move, T("tgl_infjump"), S.infJump, function(v) S.infJump = v end)
    Toggle(move, T("tgl_fly"), S.flyOn, function(v)
        S.flyOn = v
        if not v then teardownFly() end
    end)
    Slider(move, T("sld_flyspeed"), 20, 150, S.flySpeed, 5, function(v) S.flySpeed = v end)
    Toggle(move, T("tgl_noclip"), S.noclip, function(v) S.noclip = v end)

    -- ---------- صفحة الأمان ----------
    local safe = addPage("safe", T("tab_safe"))
    Toggle(safe, T("tgl_antilag"), S.antiLag, function(v) S.antiLag = v applyAntiLag(v) end)
    if S.antiLag then applyAntiLag(true) end
    setAntiKbUI = Toggle(safe, T("tgl_antikb"), S.antiKB, function(v) S.antiKB = v end)
    setAnchorUI = Toggle(safe, T("tgl_anchorkb"), S.anchorKB, function(v) S.anchorKB = v end)
    Slider(safe, T("sld_kblock"), 0.2, 1.5, S.kbLock, 0.1, function(v) S.kbLock = v end)
    Section(safe, T("sec_safety"))
    Toggle(safe, T("tgl_safefloor"), S.safeArena, function(v) S.safeArena = v end)
    Slider(safe, T("sld_margin"), 1, 8, S.margin, 0.5, function(v) S.margin = v end)
    Toggle(safe, T("tgl_autorespawn"), S.autoRespawn, function(v)
        S.autoRespawn = v
        if v then notifyFn(T("notif_respawn")) end
    end)
    Toggle(safe, T("tgl_antiafk"), S.antiAfk, function(v) S.antiAfk = v end)

    -- ---------- صفحة ESP ----------
    local esp = addPage("esp", T("tab_esp"))
    Toggle(esp, T("tgl_esp"), S.esp, function(v) S.esp = v end)
    Slider(esp, T("sld_espdist"), 50, 1000, S.espDist, 10, function(v) S.espDist = v end)

    -- ---------- صفحة الكود ----------
    local code = addPage("code", T("tab_code"))
    local codeLbl = Label(code, "--")
    codeStatus = function(t) codeLastText = t if codeLbl.Text ~= t then codeLbl.Text = t end end
    Toggle(code, T("tgl_codeon"), S.codeOn, function(v) S.codeOn = v codeState.armed = false end)
    Toggle(code, T("tgl_codeauto"), S.codeAuto, function(v) S.codeAuto = v end)
    Toggle(code, T("tgl_codelower"), S.codeLower, function(v) S.codeLower = v end)
    local admBox = new("TextBox", {Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.item, TextColor3 = C.text, PlaceholderText = T("ph_admins"),
        PlaceholderColor3 = C.sub, Text = "", Font = FONT, TextSize = 11, ClearTextOnFocus = false, BorderSizePixel = 0}, code)
    corner(admBox, 6)
    admBox.Text = table.concat(S.admins or {}, ", ")
    admBox.FocusLost:Connect(function()
        S.admins = {}
        for n in admBox.Text:gmatch("[^,%s]+") do S.admins[#S.admins + 1] = n end
    end)
    Slider(code, T("sld_codewords"), 1, 6, S.codeWords, 1, function(v) S.codeWords = v end)
    Button(code, "▶ Type + Submit last code", function()
        if lastCode then task.spawn(redeem, lastCode) else codeStatus("no code yet") end
    end)
    Label(code, T("lbl_codehint"))

    -- ---------- لوحة AS CODE (تظهر على الشاشة، تنسحب، تشتغل/تطفى) ----------
    local function buildAsCodePanel()
        if asCodePanel then asCodePanel.Visible = true return end
        asCodePanel = new("Frame", {Size = UDim2.fromOffset(190, 112), Position = UDim2.fromOffset(190, 60),
            BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true}, gui)
        corner(asCodePanel, 10)
        new("UIStroke", {Color = C.accent, Thickness = 1.5}, asCodePanel)

        local hdr = new("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.side, BorderSizePixel = 0, Active = true}, asCodePanel)
        corner(hdr, 10)
        new("TextLabel", {Size = UDim2.new(1, -26, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
            Text = "AS CODE", TextColor3 = C.accent, Font = FONT, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, hdr)
        local hideBtn = new("TextButton", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -20, 0, 2),
            BackgroundColor3 = C.red, Text = "X", TextColor3 = Color3.new(1, 1, 1), Font = FONT, TextSize = 11, BorderSizePixel = 0}, hdr)
        corner(hideBtn, 5)
        hideBtn.MouseButton1Click:Connect(function() asCodePanel.Visible = false end)

        local pill = new("TextButton", {Size = UDim2.fromOffset(36, 16), Position = UDim2.fromOffset(8, 30), BorderSizePixel = 0, Text = ""}, asCodePanel)
        corner(pill, 8)
        local dot = new("Frame", {Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, pill)
        corner(dot, 6)
        local onLbl = new("TextLabel", {Size = UDim2.fromOffset(120, 16), Position = UDim2.fromOffset(50, 30), BackgroundTransparency = 1,
            Text = "", TextColor3 = C.sub, Font = FONT, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left}, asCodePanel)

        asCodeLbl = new("TextLabel", {Size = UDim2.new(1, -12, 0, 60), Position = UDim2.fromOffset(6, 50), BackgroundTransparency = 1,
            Text = "---", TextWrapped = true, TextColor3 = C.text, Font = FONT, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top}, asCodePanel)

        local function render()
            pill.BackgroundColor3 = S.asCodeOn and C.on or C.off
            dot.Position = S.asCodeOn and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
            onLbl.Text = S.asCodeOn and T("lbl_ascode_on") or T("lbl_ascode_off")
            if not S.asCodeOn then asCodeLbl.Text = "---" end
        end
        pill.MouseButton1Click:Connect(function()
            S.asCodeOn = not S.asCodeOn
            if S.asCodeOn then S.codeOn, S.codeAuto = true, true end
            render()
        end)
        render()

        local dragging, dragStart, startPos
        hdr.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, i.Position, asCodePanel.Position
            end
        end)
        table.insert(conns, UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - dragStart
                asCodePanel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end))
    end
    Button(code, T("btn_ascode"), function() buildAsCodePanel() end)

    -- ---------- صفحة dice ----------
    local dicePg = addPage("dice", T("tab_dice"))
    Toggle(dicePg, T("tgl_dice"), false, function(v)
        setDiceAsta(v)
    end)

    -- ---------- صفحة الحفظ ----------
    local cfg = addPage("cfg", T("tab_cfg"))
    local function switchLang(code)
        if CurrentLang == code then PendingLang = code saveConfig() return end
        CurrentLang, PendingLang = code, code
        task.defer(function()
            pcall(function() gui:ClearAllChildren() end)   -- يمسح الواجهة القديمة ويبنيها من جديد باللغة الجديدة
            buildMain()
            pcall(saveConfig)
        end)
    end
    Button(cfg, "🌐 اللغة: عربي", function() switchLang("ar") end)
    Button(cfg, "🌐 Language: English", function() switchLang("en") end)
    Button(cfg, T("btn_saveconfig"), function() saveConfig() end)
    Button(cfg, T("btn_loadconfig"), function()
        local data = loadConfig()
        if data then
            admBox.Text = table.concat(S.admins, ", ")
            pcall(HUB_DISABLE_ALL)
        end
    end)

    -- ---------- صفحة الإعدادات ----------
    local set = addPage("set", T("tab_set"))
    Label(set, T("lbl_hidekey"))

    showPage("combat")

    -- تصغير / إغلاق / سحب
    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        main.Size = minimized and UDim2.fromOffset(W, 30) or UDim2.fromOffset(W, H)
    end)

    do
        local dragging, dragStart, startPos
        header.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, i.Position, main.Position
            end
        end)
        table.insert(conns, UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        table.insert(conns, UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end))
    end

    table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == Enum.KeyCode.RightControl then main.Visible = not main.Visible end
    end))
    table.insert(conns, UIS.JumpRequest:Connect(function()
        if S.infJump then
            local c, h = getChar()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))

end

hookRespawn()
if LP.Character then AK.hook(LP.Character) end
-- (الكتم يشتغل بس مع الأيمبوت)

-- ====================== التشغيل ======================
local function fxStep()
    local _, _, root = getChar()
    if not root then return end
    if S.spin and S.on and os.clock() - lastAttackT < 0.4 then
        root.AssemblyAngularVelocity = Vector3.new(0, S.spinPow, 0)
    elseif S.antiFling and root.AssemblyAngularVelocity.Magnitude > 60 then
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

local function antiFlingStep()
    if not S.antiFling or S.spin then return end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            for _, part in ipairs(pl.Character:GetChildren()) do
                if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
            end
        end
    end
end

table.insert(conns, RunService.Heartbeat:Connect(function(dt)
    local ok, err = pcall(function()
        attackStep()
        fxStep()
        apGuardStep()
        muteStep()
        safetyStep()
        AK.step()
        reachStep()
        speedStep(dt)
        espStep()
        flyStep()
        antiAfkStep()
        asCodeStep()
    end)
    if not ok then warn("[PVPHUB] " .. tostring(err)) end
end))
pcall(function() RunService:UnbindFromRenderStep("PVPHubAP") end)
RunService:BindToRenderStep("PVPHubAP", Enum.RenderPriority.Input.Value + 2, function()
    local ok, err = pcall(apStep)
    if not ok then warn("[PVPHUB-AP] " .. tostring(err)) end
end)
table.insert(conns, RunService.Stepped:Connect(function()
    local ok, err = pcall(function() noclipStep() AK.pre() apGuardStep() antiFlingStep() end)
    if not ok then warn("[PVPHUB] " .. tostring(err)) end
end))

_G.PVPHUB = {
    Destroy = function()
        S.on = false
        S.autoPlay = false
        pcall(function() RunService:UnbindFromRenderStep("PVPHubAP") end)
        _G.PVPHUB_ONCALL = nil
        pcall(setMute, false)
        do local _, _, r = getChar() akRelease(r) end
        restoreReach(false)
        teardownFly()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for p in pairs(espObjs) do clearEsp(p) end
        pcall(function() gui:Destroy() end)
        pcall(function() local g = diceAstaGui() if g then g:Destroy() end end)
        _G.PVPHUB = nil
    end
}
