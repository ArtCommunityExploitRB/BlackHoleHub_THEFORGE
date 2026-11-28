--[[
    BlackHoleHub_THEFORGE v4  |  Rayfield
    Вкладки: Auto Farm / Auto Forge / Auto Sell / Player
    • Фарм: тип камня, приоритет, цель (ближайший / мин. HP / макс. HP), зона фарма, плавный полёт, лёжа, пропуск "зависших" камней
    • Forge: Melt / Pour (сами определяют направление), Perfect Hammer, Mold, Open Forge, ДАМП во время крафта (F7)
    • Sell: выбор предметов (мульти), авто-продажа, Sell Now
    • Без изменения мобов и без хуков по умолчанию (хук включается только в режиме обучения Kill Aura)

    Auto Execute: положи файл в autoexecute эксплойта или укажи SCRIPT_URL (raw-ссылка).
]]

local SCRIPT_URL = "" -- "https://raw.githubusercontent.com/USER/REPO/main/BlackHoleHub_THEFORGE.lua"
local FOLDER     = "BlackHoleHub_THEFORGE"
local LOCAL_FILE = FOLDER .. "/BlackHoleHub_THEFORGE.lua"

if not game:IsLoaded() then game.Loaded:Wait() end

--// ===== защита от двойного запуска =====
local ENV = (getgenv and getgenv()) or _G
if ENV.BHH_FORGE and ENV.BHH_FORGE.Destroy then pcall(ENV.BHH_FORGE.Destroy) end
local Alive, Conns, Cleanup = true, {}, {}
ENV.BHH_FORGE = { Destroy = function()
    Alive = false
    for _, f in ipairs(Cleanup) do pcall(f) end
    for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
    if ENV.BHH_RAYFIELD then pcall(function() ENV.BHH_RAYFIELD:Destroy() end) end
end }

--// ===== сервисы =====
local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local RunSvc  = game:GetService("RunService")
local UIS     = game:GetService("UserInputService")
local VIM     = game:GetService("VirtualInputManager")
local VUser   = game:GetService("VirtualUser")
local GuiSvc  = game:GetService("GuiService")
local LP      = Players.LocalPlayer

--// ===== списки (из дампов 4 островов + конфиг другого хаба) =====
local MOBS = {"Abyss Juggernaut","Abyss Mage","Abyssal Watcher","Asura's Incarnate","AsuraArms","Axe Skeleton","Blazing Slime","Blight Pyromancer","Bomber","Brute Oni","Brute Zombie","Chuthlu","Common Orc","Crystal Centipede","Crystal Golem","Crystal Spider","Deathaxe Skeleton","Delver Zombie","Demonic Queen Spider","Demonic Spider","Diamond Spider","Elite Deathaxe Skeleton","Elite Orc","Elite Rogue Skeleton","EliteZombie","Frostburn Oni","Galaxite Behemoth","Goblin King","Golem","Hellbringer","Hellflame Oni","MinerZombie","Mini Demonic Spider","Monk Panda","Mountain Ape","OldHellbringer","Pale Oni","Prismarine Spider","Reaper","Samurai Ape","Savage Ape","Skeleton King","Skeleton Pirate","Skeleton Rogue","Slime","Spirit Golem","Spirit Mountain Ape","Spirit Savage Ape","Treasure Goblin","Warlord Oni","Yeti","Zombie","Zombie3"}
local ORES = {"Aether Lotus","Aetherit","Aite","Amethyst","Ancienite","Anti Matter","Aqujade","Arcane Crystal","Aurelia-no-Ki","Azuryxite","Bamboo","Bananite","Bismuth","Bizzarite","Blue Crystal","Blue Gem Quill","Boneite","Candy Ore","Cardboardite","Ceyite","Cobalt","Coinite","Copper","Crimson Crystal","Crimsonite","Cryptex","Cuprite","Cyanite Jade","Dark Boneite","Darkryte","Demonite","Diamond","Dorabell","Duquack","Duranite","Earthite","Echotite","Emerald","Etherealite","Evil Eye","Eye Ore","Fichillium","Fichilliumorite","Fierce Jade","Fireite","Frogite","Frost Core","Frost Fossil","Frost Star","Fruite","Galaxite","Galestor","Gargantuan","Gold","Golem Heart","Graphite","Grass","Green Crystal","Gulabite","Heart Of The Island","Heat Steel","Heavenite","Heavenly Orb","Iceite","Iron","Jade","Kitsunite","Kokorite","Kyomutite","Kyubite","Lapis Lazuli","Larimar","Lgarite","Lightite","Lucky Cat","Magenta Crystal","Magit","Magmaite","Malachite","Marblite","Matter","Melonite","Meteorite","Mistvein","Moltenfrost","Moon Stone","Mosasaursit","Mushroomite","Mythril","Neurotite","North Star","Obsidian","Oni Mask","Onite","Onyx","Orange Crystal","Platinum","Poopite","Prismatic Heart","Pumice","Pumpkinite","Quartz","Rainbow Crystal","Rivalite","Rock Seed","Roosite","Root Spire","Royal Boneite","Ruby","Ryuseki","Sakuranite","Sakurite","Sanctis","Sand Stone","Sapphire","Scheelite","Sealed Curse","Seedheart","Sentira","Shikanite","Silver","Singularity","Slimite","Snowite","Star Dust","Starite","Stolen Heart","Stone","Sulfur","Sun Stone","Supermassive Black Hole","Suryafal","Takenokoishi","Takiseki","Tetrinite","Tide Carve","Tiger's Eye","Tin","Titanium","Topaz","Tungsten","Uranium","Vanegos","Velchire","Verdantite","Viridite","Voidfractal","Voidstar","Volcanic Rock","Vooite","Water Stone","Wolfarite","Wraith","Yang","Yeti Heart","Yin","Yin-Yang","Zenstone","Zephyte"}
local ROCKS = {"Bamboo Boulder","Bamboo Pebble","Bamboo Rock","Basalt","Basalt Core","Basalt Rock","Basalt Vein","Blossom Boulder","Boulder","Corruption Crystal","Crimson Crystal","Cursed Altar","Cyan Crystal","Earth Crystal","Floating Crystal","Glowy Rock","Hana Pebble","Heart Of The Island","Iceberg","Icy Boulder","Icy Pebble","Icy Rock","Large Ice Crystal","Large Red Crystal","Lava Rock","Light Crystal","Lucky Block","Medium Ice Crystal","Medium Red Crystal","Pebble","Pumpkin Rock","Rock","Sakura Crystal","Small Ice Crystal","Small Red Crystal","Soul Boulder","Spirit Rock","Thunder Core","Violet Crystal","Volcanic Rock"}

local EXTRA_ITEMS = { "Aetherit","Boneite","Cobalt","Aite","Bananite","Cuprite","Diamond","Frogite","Gold","Graphite","Green Crystal","Iron","Obsidian","Platinum","Poopite","Quartz","Rivalite","Ruby","Slimite","Silver","Sapphire","Sand Stone","Mushroomite","Amethyst","Dark Boneite","Emerald","Volcanic Rock","Sulfur","Titanium","Tungsten","Scheelite","Mistvein","Malachite","Lgarite","Galaxite","Gargantuan","Heavenite","Iceite","Voidstar" }
local EXTRA_ROCKS = { "Blossom Boulder","Soul Boulder","Small Red Crystal","Spirit Rock","Violet Crystal","Icy Rock","Corruption Crystal","Volcanic Rock","Icy Pebble","Light Crystal","Crimson Crystal","Boulder","Medium Red Crystal","Iceberg","Medium Ice Crystal","Rock","Basalt Rock","Large Red Crystal","Floating Crystal","Large Ice Crystal","Sakura Crystal","Heart Of The Island","Pumpkin Rock","Thunder Core","Icy Boulder","Bamboo Pebble","Earth Crystal","Basalt Core","Cyan Crystal","Hana Pebble","Bamboo Rock","Glowy Rock","Small Ice Crystal","Lava Rock","Basalt Vein","Bamboo Boulder","Basalt","Pebble","Cursed Altar","Lucky Block" }
local function union(...)
    local seen, r = {}, {}
    for _, l in ipairs({ ... }) do for _, v in ipairs(l) do if not seen[v] then seen[v] = true; r[#r+1] = v end end end
    table.sort(r) return r
end
local ROCK_LIST = union(ROCKS, EXTRA_ROCKS)
local ITEM_LIST = union(ORES, EXTRA_ITEMS)

local PLACES = {
    [76558904092080]  = "Island 1 - Stoneworks",
    [129009554587176] = "Island 2 - Forgotten Kingdom",
    [131884594917121] = "Island 3 - Frostspire",
    [74414241680540]  = "Island 4 - Crimson Sakura",
}

--// ===== утилиты =====
local function connect(sig, fn) local c = sig:Connect(fn); table.insert(Conns, c); return c end
local function hrp() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function norm(s) return (tostring(s):lower():gsub("[%s_%-']", "")) end
local function baseName(n) return (n:gsub("%d+$", "")) end
local function list2set(l) local r = {} for _, v in ipairs(l or {}) do r[v] = true end return r end
local function normset(set) local r = {} for k in pairs(set) do r[norm(k)] = true end return r end
local function clip(s) if setclipboard then pcall(setclipboard, s) end end
local function playerGui() return LP:FindFirstChild("PlayerGui") end

local ToolActivated
task.spawn(function()
    pcall(function()
        ToolActivated = RS:WaitForChild("Shared", 15):WaitForChild("Packages", 15):WaitForChild("Knit", 15)
            :WaitForChild("Services", 15):WaitForChild("ToolService", 15):WaitForChild("RF", 15):WaitForChild("ToolActivated", 15)
    end)
end)
local function swing(kind) -- "Pickaxe" | "Weapon"
    if ToolActivated then
        pcall(function() ToolActivated:InvokeServer(kind) end)
    else -- запасной вариант: обычный клик по экрану
        local cam = workspace.CurrentCamera
        if cam then
            local v = cam.ViewportSize
            VIM:SendMouseButtonEvent(v.X / 2, v.Y / 2, 0, true, game, 0); task.wait(0.02)
            VIM:SendMouseButtonEvent(v.X / 2, v.Y / 2, 0, false, game, 0)
        end
    end
end

local KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
               Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine }
local lastSlot
local function equipSlot(n)
    if not n or n < 1 or n > 9 or lastSlot == n then return end
    VIM:SendKeyEvent(true, KEYS[n], false, game); task.wait(0.05)
    VIM:SendKeyEvent(false, KEYS[n], false, game)
    lastSlot = n
    task.wait(0.25)
end

--// ===== состояние =====
local S = {
    -- farm
    rocks = {}, rockPriority = {}, oresInside = {}, mobs = {},
    weaponSlot = 1, pickSlot = 2,
    farmOre = false, farmMob = false, lay = true,
    offsetY = -8, flySpeed = 45, swingDelay = 0.12,
    rockTarget = "Nearest", mobTarget = "Nearest",
    zoneOn = false, zoneRadius = 300, zoneCenter = nil,
    -- forge
    forgeMelt = false, forgePour = false, forgeHammer = false, forgeMold = false, record = false,
    -- sell
    sellItems = {}, sellOn = false, sellInterval = 120, excludeFav = true,
    -- player
    kaOn = false, kaRange = 30, learn = false,
    speedOn = false, speed = 30, infJump = false, antiAfk = true, autoExec = false,
}
local busy = false
local skip = {} -- rock -> до какого времени пропускаем

--// ===== карта руда -> камни (однократно из Shared.Data.Rock) =====
local oreToRocks = {}
task.spawn(function()
    pcall(function()
        local rockData = require(RS.Shared.Data:WaitForChild("Rock", 8))
        if type(rockData) ~= "table" then return end
        local oreSet = list2set(ORES)
        local function scan(t, rock, depth, seen)
            if depth > 6 or seen[t] then return end
            seen[t] = true
            for k, v in pairs(t) do
                if type(k) == "string" and oreSet[k] then oreToRocks[k] = oreToRocks[k] or {}; oreToRocks[k][norm(rock)] = true end
                if type(v) == "string" and oreSet[v] then oreToRocks[v] = oreToRocks[v] or {}; oreToRocks[v][norm(rock)] = true end
                if type(v) == "table" then scan(v, rock, depth + 1, seen) end
            end
        end
        for rockName, info in pairs(rockData) do
            if type(rockName) == "string" and type(info) == "table" then scan(info, rockName, 0, {}) end
        end
    end)
end)

--// ===== цели =====
local function isMob(m)
    if not m:IsA("Model") or Players:GetPlayerFromCharacter(m) then return false end
    if m.Name:lower():find("dummy") then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") ~= nil
end
local function mobSelected(m)
    if next(S.mobs) == nil then return true end -- пусто = все мобы
    local b = norm(baseName(m.Name))
    for name in pairs(S.mobs) do if norm(name) == b then return true end end
    return false
end
local function inZone(pos)
    return not S.zoneOn or not S.zoneCenter or (pos - S.zoneCenter).Magnitude <= S.zoneRadius
end
local function getMobs(onlySelected, maxDist)
    local out, root, living = {}, hrp(), workspace:FindFirstChild("Living")
    if not root or not living then return out end
    for _, m in ipairs(living:GetChildren()) do
        if isMob(m) and (not onlySelected or mobSelected(m)) then
            local p = m.HumanoidRootPart.Position
            local d = (p - root.Position).Magnitude
            if (not maxDist or d <= maxDist) and (not onlySelected or inZone(p)) then
                out[#out+1] = { m = m, d = d, hp = m:FindFirstChildOfClass("Humanoid").Health }
            end
        end
    end
    if S.mobTarget == "Lowest HP" then table.sort(out, function(a, b) return a.hp < b.hp end)
    else table.sort(out, function(a, b) return a.d < b.d end) end
    return out
end

local function rockHP(rock)
    local a = rock:GetAttribute("Health"); if type(a) == "number" then return a end
    for _, d in ipairs(rock:GetDescendants()) do
        if d:IsA("TextLabel") then
            local n = d.Text:match("([%d,%.]+)%s*HP")
            if n then return tonumber((n:gsub(",", ""))) end
        end
    end
end

local rockCache, rockCacheT = {}, 0
local function getRocks()
    if os.clock() - rockCacheT < 3 then return rockCache end
    rockCacheT = os.clock()
    local list, folder = {}, workspace:FindFirstChild("Rocks")
    if folder then
        local want = normset(S.rocks)
        local anyRock = next(want) ~= nil
        local insideAllowed, anyInside = {}, next(S.oresInside) ~= nil
        local haveMap = next(oreToRocks) ~= nil
        if anyInside and haveMap then
            for o in pairs(S.oresInside) do if oreToRocks[o] then for r in pairs(oreToRocks[o]) do insideAllowed[r] = true end end end
        end
        for _, d in ipairs(folder:GetDescendants()) do
            if d.ClassName == "Model" then
                local hb = d:FindFirstChild("Hitbox")
                if hb and hb:IsA("BasePart") then
                    local n = norm(d.Name)
                    local ok = (not anyRock) or want[n]
                    if ok and anyInside and haveMap then ok = insideAllowed[n] == true end
                    if ok then list[#list+1] = d end
                end
            end
        end
    end
    rockCache = list
    return list
end

local function pickRock()
    local root = hrp(); if not root then return end
    local now, cands = os.clock(), {}
    local pri = normset(S.rockPriority)
    for _, r in ipairs(getRocks()) do
        local hb = r.Parent and r:FindFirstChild("Hitbox")
        if hb and not (skip[r] and skip[r] > now) and inZone(hb.Position) then
            cands[#cands+1] = { r = r, d = (hb.Position - root.Position).Magnitude, p = pri[norm(r.Name)] and 0 or 1 }
        end
    end
    if #cands == 0 then return end
    table.sort(cands, function(a, b) if a.p ~= b.p then return a.p < b.p end return a.d < b.d end)
    if S.rockTarget ~= "Nearest" then
        local top = {}
        for i = 1, math.min(#cands, 15) do
            if cands[i].p == cands[1].p then cands[i].hp = rockHP(cands[i].r) or math.huge; top[#top+1] = cands[i] end
        end
        if S.rockTarget == "Lowest HP" then table.sort(top, function(a, b) return a.hp < b.hp end)
        else table.sort(top, function(a, b) return (a.hp ~= math.huge and a.hp or -1) > (b.hp ~= math.huge and b.hp or -1) end) end
        return top[1].r
    end
    return cands[1].r
end

--// ===== движение: плавный полёт, затем якорь; лёжа =====
local anchored, laying = false, false
local function release()
    local root, h = hrp(), hum()
    if root and anchored then root.Anchored = false end
    if h and laying then h.PlatformStand = false end
    anchored, laying = false, false
end
table.insert(Cleanup, release)

local function pose(pos, look)
    local flat = Vector3.new(look.X, pos.Y, look.Z)
    local c = ((flat - pos).Magnitude > 0.1) and CFrame.lookAt(pos, flat) or CFrame.new(pos)
    if S.lay then c = c * CFrame.Angles(math.rad(90), 0, 0) end
    return c
end
local function applyLay() local h = hum(); if h then h.PlatformStand = S.lay; laying = S.lay end end

local function flyTo(getTarget, getLook, valid)
    local root = hrp(); if not root then return false end
    if anchored then root.Anchored = false; anchored = false end
    applyLay()
    local frame = 0
    while Alive and valid() do
        root = hrp(); if not root then return false end
        local dt = RunSvc.Heartbeat:Wait()
        local pos = getTarget()
        local delta = pos - root.Position
        local dist = delta.Magnitude
        if dist <= 1.5 then
            root.CFrame = pose(pos, getLook())
            root.AssemblyLinearVelocity = Vector3.zero
            root.Anchored = true; anchored = true
            return true
        end
        root.CFrame = pose(root.Position + delta.Unit * math.min(dist, S.flySpeed * dt), getLook())
        root.AssemblyLinearVelocity = Vector3.zero
        frame = frame + 1
        if frame % 8 == 0 and LP.Character then
            for _, p in ipairs(LP.Character:GetChildren()) do if p:IsA("BasePart") then p.CanCollide = false end end
        end
    end
    return false
end
local function offsetPos(c) return c + Vector3.new(0, S.offsetY, 0) end -- минус = под целью, плюс = над

--// ===== фарм =====
local function mineRock(rock)
    local hb = rock:FindFirstChild("Hitbox"); if not hb then return end
    equipSlot(S.pickSlot)
    local function valid() return S.farmOre and rock.Parent and hb.Parent and not (S.farmMob and #getMobs(true, 60) > 0) end
    if not flyTo(function() return offsetPos(hb.Position) end, function() return hb.Position end, valid) then return end
    local t0 = os.clock()
    local lastHP, lastChange, lastCheck = rockHP(rock), t0, t0
    while Alive and valid() do
        swing("Pickaxe")
        task.wait(S.swingDelay)
        local now = os.clock()
        if now - lastCheck > 2 then
            lastCheck = now
            local hp = rockHP(rock)
            if hp and (not lastHP or hp < lastHP) then lastChange = now end
            if hp then lastHP = hp end
            -- камень не ломается: пропускаем его на минуту
            if (lastHP and now - lastChange > 8) or now - t0 > 40 then skip[rock] = now + 60 break end
        end
    end
end

local function fightMob(mob)
    local h = mob:FindFirstChildOfClass("Humanoid"); if not h then return end
    equipSlot(S.weaponSlot)
    local function mpos() local r = mob:FindFirstChild("HumanoidRootPart"); return r and r.Position or (hrp() and hrp().Position or Vector3.zero) end
    local function valid() return S.farmMob and mob.Parent and h.Health > 0 end
    local t0 = os.clock()
    while Alive and valid() and os.clock() - t0 < 25 do
        local root = hrp(); if not root then break end
        local want = offsetPos(mpos())
        if not anchored or (root.Position - want).Magnitude > 6 then
            if not flyTo(function() return offsetPos(mpos()) end, mpos, valid) then break end
        else
            root.CFrame = pose(want, mpos())
        end
        swing("Weapon")
        task.wait(S.swingDelay)
    end
end

--// ===== Open Forge / продавец =====
local function findPrompt(namePart)
    local prox = workspace:FindFirstChild("Proximity")
    if not prox then return end
    for _, d in ipairs(prox:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            local o = d
            while o and o ~= prox do
                if o.Name:lower():find(namePart, 1, true) then
                    local part = d.Parent:IsA("BasePart") and d.Parent or (o:IsA("BasePart") and o) or o:FindFirstChildWhichIsA("BasePart", true)
                    return d, part
                end
                o = o.Parent
            end
        end
    end
end
local function goAndPrompt(namePart)
    local pp, part = findPrompt(namePart)
    if not pp or not part then return false end
    local root = hrp(); if not root then return false end
    if (part.Position - root.Position).Magnitude > 12 then
        local ok = flyTo(function() return part.Position + Vector3.new(0, 3, 0) end, function() return part.Position end, function() return Alive end)
        release()
        if not ok then return false end
    end
    if fireproximityprompt then pcall(fireproximityprompt, pp) return true end
    return false
end

--// ===== GUI-утилиты =====
local function visible(g)
    local o = g
    while o and not o:IsA("LayerCollector") do
        if o:IsA("GuiObject") and not o.Visible then return false end
        o = o.Parent
    end
    return o == nil or o.Enabled ~= false
end
local function onScreen(g)
    local cam = workspace.CurrentCamera; if not cam then return false end
    local v, s, p = cam.ViewportSize, g.AbsoluteSize, g.AbsolutePosition
    return s.X > 1 and s.Y > 1 and p.X < v.X and p.Y < v.Y and p.X + s.X > 0 and p.Y + s.Y > 0
end
local function ready(g) return g ~= nil and visible(g) and onScreen(g) end
local function centerOf(g)
    local sg = g:FindFirstAncestorWhichIsA("ScreenGui")
    local inset = (sg and sg.IgnoreGuiInset) and Vector2.zero or GuiSvc:GetGuiInset()
    return g.AbsolutePosition + g.AbsoluteSize / 2 + inset
end
local function click(pos)
    VIM:SendMouseMoveEvent(pos.X, pos.Y, game)
    VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
    task.wait(0.03)
    VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
end
local function clickText(root, words)
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextButton") and d.Visible and ready(d) then
            local t = (d.Text or ""):lower()
            for _, w in ipairs(words) do
                if t ~= "" and t:find(w, 1, true) then click(centerOf(d)) return true end
            end
        end
    end
    return false
end

--// ===== Auto Sell (через GUI продавца) =====
local function tileIsFavorite(tile)
    for _, d in ipairs(tile:GetDescendants()) do
        if d:IsA("GuiObject") and d.Visible then
            local n = d.Name:lower()
            if n:find("fav") or n:find("lock") or n:find("star") then return true end
        end
    end
    return false
end
local function doSell()
    if next(S.sellItems) == nil then return "Выбери предметы для продажи" end
    local pg = playerGui(); if not pg then return end
    local ms = pg:FindFirstChild("Sell") and pg.Sell:FindFirstChild("MiscSell")
    if not ready(ms) then
        if not goAndPrompt("greedy") then return "Не нашёл Greedy Cey (подойди к нему)" end
        local t0 = os.clock()
        repeat task.wait(0.2); ms = pg:FindFirstChild("Sell") and pg.Sell:FindFirstChild("MiscSell") until ready(ms) or os.clock() - t0 > 4
        if not ready(ms) then return "Окно продажи не открылось" end
    end
    local want, clicked = normset(S.sellItems), 0
    for _, d in ipairs(ms:GetDescendants()) do
        if d:IsA("TextLabel") and d.Visible and want[norm(d.Text)] then
            local tile = d:FindFirstAncestorWhichIsA("GuiButton") or (d.Parent and d.Parent:FindFirstChildWhichIsA("GuiButton"))
            if tile and ready(tile) and not (S.excludeFav and tileIsFavorite(tile)) then
                click(centerOf(tile)); clicked = clicked + 1; task.wait(0.06)
            end
        end
    end
    if clicked == 0 then
        local close = ms:FindFirstChild("Close", true); if close and ready(close) then click(centerOf(close)) end
        return "Нечего продавать"
    end
    local acc = ms:FindFirstChild("Accept", true)
    if acc and ready(acc) then click(centerOf(acc)); task.wait(0.4) end
    clickText(ms, { "yes", "confirm", "sell" })
    return "Продано позиций: " .. clicked
end

--// ===== главный цикл =====
local wantSell, notifyFn = false, function() end
task.spawn(function()
    while Alive do
        task.wait(0.2)
        if wantSell and not busy then
            busy = true; wantSell = false
            local ok, res = pcall(doSell)
            notifyFn(ok and tostring(res or "") or ("Sell: " .. tostring(res)))
            busy = false
        end
        if (S.farmOre or S.farmMob) and hrp() then
            if not busy then
                busy = true
                local ok, err = pcall(function()
                    local mobs = S.farmMob and getMobs(true) or {}
                    local rock = (S.farmOre and #mobs == 0) and pickRock() or nil
                    if #mobs > 0 then fightMob(mobs[1].m)
                    elseif rock then mineRock(rock)
                    else task.wait(0.5) end
                end)
                if not ok then warn("[BHH] farm:", err) end
                busy = false
            end
        elseif (anchored or laying) and not busy then
            release()
        end
    end
end)
task.spawn(function()
    while Alive do
        task.wait(1)
        local t0 = os.clock()
        while Alive and os.clock() - t0 < S.sellInterval do task.wait(1) end
        if S.sellOn then wantSell = true end
    end
end)

--// ===== Learn-режим для Kill Aura (хук включается только по тумблеру) =====
local learned
local lastWeaponSwing = 0
local hookInstalled = false
local function mobFromInst(i)
    local living = workspace:FindFirstChild("Living"); if not living then return end
    local c = i
    while c and c.Parent ~= living do c = c.Parent end
    if c and c:IsA("Model") and not Players:GetPlayerFromCharacter(c) then return c end
end
local function findMobIn(v, d)
    if typeof(v) == "Instance" then return mobFromInst(v) end
    if type(v) == "table" and d < 4 then
        for _, x in pairs(v) do local m = findMobIn(x, d + 1); if m then return m end end
    end
end
local function toTemplate(v, mob, rp, d)
    local tv = typeof(v)
    if tv == "Instance" then
        if v == mob or v:IsDescendantOf(mob) then
            local path, c = {}, v
            while c and c ~= mob do table.insert(path, 1, c.Name); c = c.Parent end
            return { __mob = true, path = path }
        end
        return v
    elseif tv == "Vector3" then
        if v.Magnitude > 1.01 and (v - rp).Magnitude < 80 then return { __vec = true, off = v - rp } end
        return v
    elseif tv == "CFrame" then
        if (v.Position - rp).Magnitude < 80 then return { __cf = true, off = v.Position - rp, rot = v - v.Position } end
        return v
    elseif tv == "table" and d < 4 then
        local r = {}
        for k, x in pairs(v) do r[k] = toTemplate(x, mob, rp, d + 1) end
        return r
    end
    return v
end
local function fromTemplate(t, mob, root)
    if type(t) ~= "table" then return t end
    if t.__mob then
        local cur = mob
        for _, n in ipairs(t.path) do cur = cur and cur:FindFirstChild(n) end
        return cur or root
    end
    if t.__vec then return root.Position + t.off end
    if t.__cf then return CFrame.new(root.Position + t.off) * t.rot end
    local r = {}
    for k, x in pairs(t) do r[k] = fromTemplate(x, mob, root) end
    return r
end
local onLearned
local function onRemote(self, method, ...)
    local name = self.Name
    local args = table.pack(...)
    local now = os.clock()
    if name == "ToolActivated" then if args[1] == "Weapon" then lastWeaponSwing = now end return end
    local ln = name:lower()
    if now - lastWeaponSwing < 1.5 or ln:find("hit") or ln:find("damage") then
        local mob = findMobIn(args, 0)
        local mr = mob and mob:FindFirstChild("HumanoidRootPart")
        if mr then
            local first = not learned
            learned = { remote = self, method = method, name = name, args = toTemplate(args, mob, mr.Position, 0) }
            if first and onLearned then task.defer(onLearned, name) end
        end
    end
end
local function installHook()
    if hookInstalled then return true end
    if not (hookmetamethod and getnamecallmethod and checkcaller and newcclosure) then return false end
    local old
    local ok = pcall(function()
        old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            if S.learn then
                local m = getnamecallmethod()
                if (m == "FireServer" or m == "InvokeServer") and not checkcaller() and typeof(self) == "Instance"
                   and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction") or self:IsA("UnreliableRemoteEvent")) then
                    pcall(onRemote, self, m, ...)
                end
            end
            return old(self, ...)
        end))
    end)
    hookInstalled = ok
    return ok
end
local function fireHit(mob)
    local L = learned; if not L then return end
    local root = mob:FindFirstChild("HumanoidRootPart"); if not root then return end
    local a = fromTemplate(L.args, mob, root)
    task.spawn(function()
        pcall(function()
            if L.method == "FireServer" then L.remote:FireServer(unpack(a, 1, a.n or #a))
            else L.remote:InvokeServer(unpack(a, 1, a.n or #a)) end
        end)
    end)
end

--// ===== Kill Aura =====
task.spawn(function()
    while Alive do
        task.wait(math.max(S.swingDelay, 0.08))
        if S.kaOn and hrp() then
            local mobs = getMobs(false, S.kaRange)
            if #mobs > 0 then
                if not busy then equipSlot(S.weaponSlot) end
                swing("Weapon")
                if learned then for i = 1, math.min(#mobs, 25) do fireHit(mobs[i].m) end end
            end
        end
    end
end)

--// ===== Auto Forge =====
local function forgeGui() local pg = playerGui(); return pg and pg:FindFirstChild("Forge") end
local held, heldPos, holdStart, holdBlock = false, nil, 0, 0
local function setHold(pos, state)
    if state == held then return end
    if state then
        heldPos, holdStart = pos, os.clock()
        VIM:SendMouseMoveEvent(pos.X, pos.Y, game)
        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
    else
        local p = heldPos or pos
        VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
    end
    held = state
end
table.insert(Cleanup, function() setHold(Vector2.zero, false) end)

-- Адаптивный регулятор: сам определяет, в какую сторону двигается маркер при зажатии
local Ctl = {}
local function control(key, bar, marker, area, pressPos)
    local st = Ctl[key]; if not st then st = { hold = false, since = 0 }; Ctl[key] = st end
    local horiz = bar.AbsoluteSize.X >= bar.AbsoluteSize.Y
    local mc, ac = marker.AbsolutePosition + marker.AbsoluteSize / 2, area.AbsolutePosition + area.AbsoluteSize / 2
    local m, a = horiz and mc.X or mc.Y, horiz and ac.X or ac.Y
    local len = horiz and bar.AbsoluteSize.X or bar.AbsoluteSize.Y
    local now = os.clock()
    local vel = (st.last and now > st.lastT) and (m - st.last) / (now - st.lastT) or 0
    st.last, st.lastT = m, now
    if st.hold and now - st.since > 0.12 and math.abs(vel) > len * 0.03 then
        st.dir = vel > 0 and 1 or -1 -- при зажатии координата растёт (1) или падает (-1)
    end
    local want
    if not st.dir then want = true
    else
        local predicted = (a - m) - vel * 0.12
        want = (st.dir == 1) and predicted > 0 or predicted < 0
    end
    if want ~= st.hold then st.hold = want; st.since = now end
    setHold(pressPos, want)
    return want
end

local hammerDone, hammerPrev = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local moldCool = 0
task.spawn(function()
    while Alive do
        if not (S.forgeMelt or S.forgePour or S.forgeHammer or S.forgeMold) then
            if held then setHold(Vector2.zero, false) end
            task.wait(0.5)
        else
            local gui = forgeGui()
            local active, hold = false, false
            if held and os.clock() - holdStart > 20 then setHold(Vector2.zero, false); holdBlock = os.clock() + 3 end
            if gui then
                pcall(function()
                    local mg = gui:FindFirstChild("MeltMinigame")
                    local pg = gui:FindFirstChild("PourMinigame")
                    local hm = gui:FindFirstChild("HammerMinigame")
                    if S.forgeMelt and os.clock() >= holdBlock and ready(mg) and mg:FindFirstChild("Bar") and mg:FindFirstChild("Heater") then
                        local bar, top = mg.Bar, mg.Heater:FindFirstChild("Top")
                        if top and bar:FindFirstChild("Arrow") and bar:FindFirstChild("Area") then
                            active = true; hold = control("melt", bar, bar.Arrow, bar.Area, centerOf(top)); return
                        end
                    else Ctl.melt = nil end
                    local f = pg and pg:FindFirstChild("Frame")
                    if S.forgePour and os.clock() >= holdBlock and ready(pg) and f and f:FindFirstChild("Area") then
                        local marker = f:FindFirstChild("Line") or f:FindFirstChild("Arrow")
                        if marker then
                            active = true; hold = control("pour", f, marker, f.Area, centerOf(pg)); return
                        end
                    else Ctl.pour = nil end
                    if S.forgeHammer and ready(hm) then
                        active = true
                        for _, b in ipairs(hm:GetDescendants()) do
                            if b:IsA("TextButton") and b.Visible and b.AbsoluteSize.X > 1 and not hammerDone[b] then
                                local inner
                                for _, c in ipairs(b:GetChildren()) do if c:IsA("ImageLabel") or c:IsA("Frame") then inner = c break end end
                                if inner then
                                    local r = inner.AbsoluteSize.X / b.AbsoluteSize.X
                                    local prev = hammerPrev[b]
                                    local rate = prev and (r - prev.r) / math.max(os.clock() - prev.t, 0.001) or 0
                                    hammerPrev[b] = { r = r, t = os.clock() }
                                    local lead = r + rate * 0.06 -- упреждение на задержку
                                    if math.abs(r - 1) <= 0.05 or (rate < 0 and r > 1 and lead <= 1.02) or (rate > 0 and r < 1 and lead >= 0.98) then
                                        hammerDone[b] = true
                                        task.spawn(click, centerOf(b))
                                    end
                                end
                            end
                        end
                    end
                    if S.forgeMold and os.clock() - moldCool > 1.2 then
                        local sel = gui:FindFirstChild("OreSelect")
                        local picker = sel and sel:FindFirstChild("MoldPicker")
                        local done = ready(picker) and clickText(picker, { "choose" })
                        local es = gui:FindFirstChild("EndScreen")
                        if not done and ready(es) then done = clickText(es, { "keep", "accept", "continue", "collect" }) end
                        if done then moldCool = os.clock() end
                    end
                end)
            end
            if not hold and held then setHold(Vector2.zero, false) end
            task.wait(active and 0.03 or 0.2)
        end
    end
end)

--// ===== ДАМП (во время крафта) =====
local NOISY = { Hotbar = true, Minimap = true, Compass = true, Notifications = true, TopbarMenu = true, StatusHud = true,
                HudLayout = true, MobileButtons = true, PlayerList = true, Waypoints = true, RegionTitle = true, BiomeUi = true }
local frames = {}
local function r0(n) return math.floor(n + 0.5) end
local function lineOf(d, root, depth)
    local rel = d:GetFullName():sub(#root:GetFullName() + 2)
    local s = ("%s%s [%s] pos=%d,%d size=%dx%d"):format(string.rep(" ", math.min(depth, 6)), rel ~= "" and rel or d.Name, d.ClassName,
        r0(d.AbsolutePosition.X), r0(d.AbsolutePosition.Y), r0(d.AbsoluteSize.X), r0(d.AbsoluteSize.Y))
    if d:IsA("TextLabel") or d:IsA("TextButton") then s = s .. " text=" .. ("%q"):format(d.Text:sub(1, 60)) end
    if d:IsA("ImageLabel") or d:IsA("ImageButton") then s = s .. " img=" .. tostring(d.Image):sub(1, 40) end
    local at = d:GetAttributes()
    if next(at) then
        local p = {}
        for k, v in pairs(at) do p[#p+1] = k .. "=" .. tostring(v) end
        s = s .. " attrs{" .. table.concat(p, ",") .. "}"
    end
    return s
end
local function buildDump()
    local out = { ("=== BHH DUMP | place %s | %s ==="):format(game.PlaceId, os.date("%H:%M:%S")) }
    local cam = workspace.CurrentCamera
    if cam then out[#out+1] = ("camera: type=%s subject=%s"):format(tostring(cam.CameraType), tostring(cam.CameraSubject)) end
    local h = hum()
    if h then out[#out+1] = ("humanoid: state=%s walk=%s platformStand=%s"):format(tostring(h:GetState()), tostring(h.WalkSpeed), tostring(h.PlatformStand)) end
    for k, v in pairs(LP:GetAttributes()) do out[#out+1] = "playerAttr " .. k .. "=" .. tostring(v) end
    local pg = playerGui()
    local names = {}
    if pg then
        for _, sg in ipairs(pg:GetChildren()) do if sg:IsA("ScreenGui") and sg.Enabled then names[#names+1] = sg.Name end end
        out[#out+1] = "enabled ScreenGuis: " .. table.concat(names, ", ")
        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and sg.Enabled and not NOISY[sg.Name] then
                out[#out+1] = "--- " .. sg.Name
                local n = 0
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("GuiObject") and visible(d) and onScreen(d) then
                        n = n + 1
                        if n > 350 then out[#out+1] = "  ...обрезано"; break end
                        local depth = 0
                        local o = d
                        while o and o ~= sg do depth = depth + 1; o = o.Parent end
                        out[#out+1] = lineOf(d, sg, depth)
                    end
                end
            end
        end
    end
    local prox = workspace:FindFirstChild("Proximity")
    local fp = prox and prox:FindFirstChild("Forge")
    if fp then out[#out+1] = "Proximity.Forge: " .. fp.ClassName .. " " .. tostring(fp:IsA("BasePart") and fp.Position or "") end
    if #frames > 0 then
        out[#out+1] = "=== ЗАПИСЬ КАДРОВ (" .. #frames .. ") ==="
        for _, f in ipairs(frames) do out[#out+1] = f end
    end
    return table.concat(out, "\n")
end
local function copyDump()
    local s = buildDump()
    clip(s)
    if writefile then pcall(writefile, FOLDER .. "/dump.txt", s) end
    return #s
end
task.spawn(function() -- запись параметров мини-игр (когда включена)
    while Alive do
        task.wait(0.2)
        if S.record then
            local gui = forgeGui()
            if gui then
                local line = { ("[%.1f] held=%s"):format(os.clock() % 1000, tostring(held)) }
                pcall(function()
                    local mg = gui:FindFirstChild("MeltMinigame")
                    if ready(mg) and mg:FindFirstChild("Bar") then
                        local b = mg.Bar
                        line[#line+1] = ("MELT bar=%dx%d arrow=%d,%d area=%d,%d/%dx%d"):format(r0(b.AbsoluteSize.X), r0(b.AbsoluteSize.Y),
                            r0(b.Arrow.AbsolutePosition.X), r0(b.Arrow.AbsolutePosition.Y), r0(b.Area.AbsolutePosition.X), r0(b.Area.AbsolutePosition.Y),
                            r0(b.Area.AbsoluteSize.X), r0(b.Area.AbsoluteSize.Y))
                    end
                    local pg = gui:FindFirstChild("PourMinigame")
                    local f = pg and pg:FindFirstChild("Frame")
                    if ready(pg) and f then
                        local t = {}
                        for _, c in ipairs(f:GetChildren()) do if c:IsA("GuiObject") then t[#t+1] = ("%s@%d,%d/%dx%d"):format(c.Name, r0(c.AbsolutePosition.X), r0(c.AbsolutePosition.Y), r0(c.AbsoluteSize.X), r0(c.AbsoluteSize.Y)) end end
                        line[#line+1] = "POUR " .. table.concat(t, " ")
                    end
                    local hm = gui:FindFirstChild("HammerMinigame")
                    if ready(hm) then
                        for _, b in ipairs(hm:GetDescendants()) do
                            if b:IsA("TextButton") and b.Visible and b.AbsoluteSize.X > 1 then
                                local inner
                                for _, c in ipairs(b:GetChildren()) do if c:IsA("ImageLabel") or c:IsA("Frame") then inner = c break end end
                                if inner then line[#line+1] = ("HAMMER %s ratio=%.2f"):format(b:GetFullName():sub(-30), inner.AbsoluteSize.X / b.AbsoluteSize.X) end
                            end
                        end
                    end
                end)
                if #line > 1 then
                    frames[#frames+1] = table.concat(line, " | ")
                    if #frames > 400 then table.remove(frames, 1) end
                end
            end
        end
    end
end)

--// ===== Player: speed, jump, anti AFK =====
task.spawn(function()
    while Alive do
        task.wait(0.5)
        if S.speedOn then local h = hum(); if h and h.WalkSpeed ~= S.speed then h.WalkSpeed = S.speed end end
    end
end)
connect(UIS.JumpRequest, function()
    if S.infJump then local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end)
connect(LP.Idled, function()
    if S.antiAfk then VUser:CaptureController(); VUser:ClickButton2(Vector2.new()) end
end)
connect(LP.CharacterAdded, function() anchored, laying, lastSlot = false, false, nil end)

local function queueSelf()
    local q = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
    if not q then return false end
    local code
    if SCRIPT_URL ~= "" then code = ("loadstring(game:HttpGet(%q))()"):format(SCRIPT_URL)
    elseif isfile and isfile(LOCAL_FILE) then code = ("loadstring(readfile(%q))()"):format(LOCAL_FILE) end
    if not code then return false end
    pcall(q, code)
    return true
end
connect(LP.OnTeleport, function() if S.autoExec then queueSelf() end end)

--// ===== интерфейс =====
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
ENV.BHH_RAYFIELD = Rayfield
if makefolder and not (isfolder and isfolder(FOLDER)) then pcall(makefolder, FOLDER) end

local Window = Rayfield:CreateWindow({
    Name = "BlackHoleHub_THEFORGE",
    LoadingTitle = "BlackHoleHub", LoadingSubtitle = PLACES[game.PlaceId] or "The Forge",
    ConfigurationSaving = { Enabled = true, FolderName = FOLDER, FileName = "config" },
    KeySystem = false,
})
local function notify(t, d) Rayfield:Notify({ Title = "BlackHoleHub", Content = t, Duration = d or 4 }) end
notifyFn = notify

local function multi(tab, title, items, store, flag, after)
    tab:CreateDropdown({
        Name = title, Options = items, CurrentOption = {}, MultipleOptions = true, Flag = flag,
        Callback = function(opt)
            for k in pairs(store) do store[k] = nil end
            for _, v in ipairs(type(opt) == "table" and opt or { opt }) do if v ~= "" then store[v] = true end end
            rockCacheT = 0
            if after then after() end
        end,
    })
end
local function single(tab, title, items, default, flag, setter)
    tab:CreateDropdown({
        Name = title, Options = items, CurrentOption = { default }, MultipleOptions = false, Flag = flag,
        Callback = function(opt) setter(type(opt) == "table" and opt[1] or opt) end,
    })
end
local function mobNames()
    local seen, r = {}, {}
    for _, m in ipairs(MOBS) do seen[m] = true; r[#r+1] = m end
    local living = workspace:FindFirstChild("Living")
    if living then for _, m in ipairs(living:GetChildren()) do
        local b = baseName(m.Name)
        if isMob(m) and not seen[b] then seen[b] = true; r[#r+1] = b end
    end end
    table.sort(r) return r
end

--// --- Auto Farm ---
local TF = Window:CreateTab("Auto Farm", 4483362458)
TF:CreateSection("Mining")
TF:CreateToggle({ Name = "Auto Mine", CurrentValue = false, Flag = "bhh_farmore", Callback = function(v) S.farmOre = v; lastSlot = nil end })
multi(TF, "Ore Type (тип камня; пусто = любые)", ROCK_LIST, S.rocks, "bhh_rocks")
multi(TF, "Mining Priority (камни в первую очередь)", ROCK_LIST, S.rockPriority, "bhh_rockpri")
multi(TF, "Ores Inside (опционально)", ORES, S.oresInside, "bhh_inside")
single(TF, "Target Type", { "Nearest", "Lowest HP", "Highest HP" }, "Nearest", "bhh_rocktarget", function(v) S.rockTarget = v end)
TF:CreateSlider({ Name = "Слот кирки", Range = {1, 9}, Increment = 1, CurrentValue = 2, Flag = "bhh_pslot", Callback = function(v) S.pickSlot = v; lastSlot = nil end })
TF:CreateSection("Combat")
TF:CreateToggle({ Name = "Auto Fight Mobs", CurrentValue = false, Flag = "bhh_farmmob", Callback = function(v) S.farmMob = v; lastSlot = nil end })
multi(TF, "Select Mobs (пусто = все)", mobNames(), S.mobs, "bhh_mobs")
single(TF, "Mob Target Type", { "Nearest", "Lowest HP" }, "Nearest", "bhh_mobtarget", function(v) S.mobTarget = v end)
TF:CreateSlider({ Name = "Слот оружия", Range = {1, 9}, Increment = 1, CurrentValue = 1, Flag = "bhh_wslot", Callback = function(v) S.weaponSlot = v; lastSlot = nil end })
TF:CreateSection("Position")
TF:CreateSlider({ Name = "Снизу (-) / Сверху (+)", Range = {-40, 40}, Increment = 1, CurrentValue = -8, Flag = "bhh_offy", Callback = function(v) S.offsetY = v end })
TF:CreateSlider({ Name = "Teleport Speed", Range = {10, 300}, Increment = 5, CurrentValue = 45, Flag = "bhh_fly", Callback = function(v) S.flySpeed = v end })
TF:CreateToggle({ Name = "Лёжа", CurrentValue = true, Flag = "bhh_lay", Callback = function(v) S.lay = v end })
TF:CreateSection("Farm Zone")
TF:CreateToggle({ Name = "Enable Farm Zone", CurrentValue = false, Flag = "bhh_zone", Callback = function(v) S.zoneOn = v; rockCacheT = 0 end })
TF:CreateButton({ Name = "Set Center (текущая позиция)", Callback = function()
    local r = hrp(); if r then S.zoneCenter = r.Position; notify("Центр зоны установлен") end
end })
TF:CreateSlider({ Name = "Farm Zone Radius", Range = {20, 1500}, Increment = 10, CurrentValue = 300, Flag = "bhh_zonerad", Callback = function(v) S.zoneRadius = v end })

--// --- Auto Forge ---
local TG = Window:CreateTab("Auto Forge", 4483362458)
TG:CreateButton({ Name = "Open Forge", Callback = function()
    if busy then notify("Подожди: фарм занят") return end
    busy = true
    task.spawn(function()
        local ok = pcall(goAndPrompt, "forge")
        busy = false
        if not ok then notify("Не удалось открыть кузницу") end
    end)
end })
TG:CreateToggle({ Name = "Auto Melt",   CurrentValue = false, Flag = "bhh_fmelt",   Callback = function(v) S.forgeMelt = v end })
TG:CreateToggle({ Name = "Auto Pour",   CurrentValue = false, Flag = "bhh_fpour",   Callback = function(v) S.forgePour = v end })
TG:CreateToggle({ Name = "Perfect Hammer Game", CurrentValue = false, Flag = "bhh_fhammer", Callback = function(v) S.forgeHammer = v end })
TG:CreateToggle({ Name = "Auto Mold", CurrentValue = false, Flag = "bhh_fmold", Callback = function(v) S.forgeMold = v end })
TG:CreateSection("Дамп (для настройки крафта)")
TG:CreateKeybind({ Name = "Горячая клавиша дампа (во время крафта)", CurrentKeybind = "F7", HoldToInteract = false, Flag = "bhh_dumpkey",
    Callback = function() local n = copyDump(); notify("Дамп скопирован (" .. n .. " симв.)") end })
TG:CreateButton({ Name = "Копировать дамп сейчас", Callback = function() local n = copyDump(); notify("Дамп скопирован (" .. n .. " симв.)") end })
TG:CreateToggle({ Name = "Записывать кадры мини-игр", CurrentValue = false, Flag = "bhh_record", Callback = function(v) S.record = v end })
TG:CreateButton({ Name = "Очистить запись", Callback = function() frames = {}; notify("Запись очищена") end })

--// --- Auto Sell ---
local TS = Window:CreateTab("Auto Sell", 4483362458)
multi(TS, "Select Ores (предметы на продажу)", ITEM_LIST, S.sellItems, "bhh_sellitems")
TS:CreateToggle({ Name = "Auto Sell Selected Ores", CurrentValue = false, Flag = "bhh_sell", Callback = function(v) S.sellOn = v end })
TS:CreateToggle({ Name = "Exclude Favorited", CurrentValue = true, Flag = "bhh_exfav", Callback = function(v) S.excludeFav = v end })
TS:CreateSlider({ Name = "Интервал продажи (сек)", Range = {30, 900}, Increment = 10, CurrentValue = 120, Flag = "bhh_sellint", Callback = function(v) S.sellInterval = v end })
TS:CreateButton({ Name = "Sell Now", Callback = function() wantSell = true end })

--// --- Player ---
local TP = Window:CreateTab("Player", 4483362458)
TP:CreateSection("Kill Aura")
TP:CreateToggle({ Name = "Kill Aura", CurrentValue = false, Flag = "bhh_ka", Callback = function(v) S.kaOn = v; lastSlot = nil end })
TP:CreateSlider({ Name = "Радиус Kill Aura", Range = {10, 300}, Increment = 5, CurrentValue = 30, Flag = "bhh_karange", Callback = function(v) S.kaRange = v end })
local kaLabel = TP:CreateLabel("Дальний удар: включи обучение и ударь любого моба вручную 1 раз")
onLearned = function(name) pcall(function() kaLabel:Set("Kill Aura обучена: " .. name) end); notify("Kill Aura обучена: " .. name) end
TP:CreateToggle({ Name = "Обучение Kill Aura (хук)", CurrentValue = false, Callback = function(v)
    if v and not installHook() then notify("Эксплойт не поддерживает hookmetamethod", 6) S.learn = false return end
    S.learn = v
end })
TP:CreateSection("Movement")
TP:CreateToggle({ Name = "Speedhack", CurrentValue = false, Flag = "bhh_speedon", Callback = function(v)
    S.speedOn = v; if not v then local h = hum(); if h then h.WalkSpeed = 16 end end
end })
TP:CreateSlider({ Name = "Скорость бега", Range = {16, 120}, Increment = 1, CurrentValue = 30, Flag = "bhh_speed", Callback = function(v) S.speed = v end })
TP:CreateToggle({ Name = "Infinite Jump", CurrentValue = false, Flag = "bhh_inf", Callback = function(v) S.infJump = v end })
TP:CreateSection("Система")
TP:CreateToggle({ Name = "Anti AFK", CurrentValue = true, Flag = "bhh_afk", Callback = function(v) S.antiAfk = v end })
TP:CreateToggle({ Name = "Auto Execute", CurrentValue = false, Flag = "bhh_autoexec", Callback = function(v)
    S.autoExec = v
    if v and not queueSelf() then notify("Укажи SCRIPT_URL в начале скрипта или положи копию в " .. LOCAL_FILE, 8) end
end })

Rayfield:LoadConfiguration()
if S.autoExec then queueSelf() end
notify("Загружено: " .. (PLACES[game.PlaceId] or "The Forge"))
