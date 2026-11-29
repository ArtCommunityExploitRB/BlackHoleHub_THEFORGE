--[[
    BlackHoleHub_THEFORGE v5  |  Rayfield
    Tabs: Auto Farm | Auto Forge | Auto Sell | Player
    Auto Execute: put this file into your executor's autoexecute folder,
    or set SCRIPT_URL (raw link) so it reloads after island teleports.
]]

local SCRIPT_URL = "https://raw.githubusercontent.com/ArtCommunityExploitRB/BlackHoleHub_THEFORGE/refs/heads/main/BlackHoleHub_THEFORGE.lua"
local FOLDER     = "BlackHoleHub_THEFORGE"
local LOCAL_FILE = FOLDER .. "/BlackHoleHub_THEFORGE.lua"

if not game:IsLoaded() then game.Loaded:Wait() end

--// ===== single instance =====
local ENV = (getgenv and getgenv()) or _G
if ENV.BHH_FORGE and ENV.BHH_FORGE.Destroy then pcall(ENV.BHH_FORGE.Destroy) end
local Alive, Conns, Cleanup = true, {}, {}
ENV.BHH_FORGE = { Destroy = function()
    Alive = false
    for _, f in ipairs(Cleanup) do pcall(f) end
    for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
    if ENV.BHH_RAYFIELD then pcall(function() ENV.BHH_RAYFIELD:Destroy() end) end
end }

--// ===== services =====
local Players  = game:GetService("Players")
local RS       = game:GetService("ReplicatedStorage")
local RunSvc   = game:GetService("RunService")
local UIS      = game:GetService("UserInputService")
local VIM      = game:GetService("VirtualInputManager")
local VUser    = game:GetService("VirtualUser")
local GuiSvc   = game:GetService("GuiService")
local TpSvc    = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local LP       = Players.LocalPlayer

--// ===== lists (from world dumps + other hub config) =====
local MOBS = {"Abyss Juggernaut","Abyss Mage","Abyssal Watcher","Asura's Incarnate","AsuraArms","Axe Skeleton","Blazing Slime","Blight Pyromancer","Bomber","Brute Oni","Brute Zombie","Chuthlu","Common Orc","Crystal Centipede","Crystal Golem","Crystal Spider","Deathaxe Skeleton","Delver Zombie","Demonic Queen Spider","Demonic Spider","Diamond Spider","Elite Deathaxe Skeleton","Elite Orc","Elite Rogue Skeleton","EliteZombie","Frostburn Oni","Galaxite Behemoth","Goblin King","Golem","Hellbringer","Hellflame Oni","MinerZombie","Mini Demonic Spider","Monk Panda","Mountain Ape","OldHellbringer","Pale Oni","Prismarine Spider","Reaper","Samurai Ape","Savage Ape","Skeleton King","Skeleton Pirate","Skeleton Rogue","Slime","Spirit Golem","Spirit Mountain Ape","Spirit Savage Ape","Treasure Goblin","Warlord Oni","Yeti","Zombie","Zombie3"}
local ORES = {"Aether Lotus","Aetherit","Aite","Amethyst","Ancienite","Anti Matter","Aqujade","Arcane Crystal","Aurelia-no-Ki","Azuryxite","Bamboo","Bananite","Bismuth","Bizzarite","Blue Crystal","Blue Gem Quill","Boneite","Candy Ore","Cardboardite","Ceyite","Cobalt","Coinite","Copper","Crimson Crystal","Crimsonite","Cryptex","Cuprite","Cyanite Jade","Dark Boneite","Darkryte","Demonite","Diamond","Dorabell","Duquack","Duranite","Earthite","Echotite","Emerald","Etherealite","Evil Eye","Eye Ore","Fichillium","Fichilliumorite","Fierce Jade","Fireite","Frogite","Frost Core","Frost Fossil","Frost Star","Fruite","Galaxite","Galestor","Gargantuan","Gold","Golem Heart","Graphite","Grass","Green Crystal","Gulabite","Heart Of The Island","Heat Steel","Heavenite","Heavenly Orb","Iceite","Iron","Jade","Kitsunite","Kokorite","Kyomutite","Kyubite","Lapis Lazuli","Larimar","Lgarite","Lightite","Lucky Cat","Magenta Crystal","Magit","Magmaite","Malachite","Marblite","Matter","Melonite","Meteorite","Mistvein","Moltenfrost","Moon Stone","Mosasaursit","Mushroomite","Mythril","Neurotite","North Star","Obsidian","Oni Mask","Onite","Onyx","Orange Crystal","Platinum","Poopite","Prismatic Heart","Pumice","Pumpkinite","Quartz","Rainbow Crystal","Rivalite","Rock Seed","Roosite","Root Spire","Royal Boneite","Ruby","Ryuseki","Sakuranite","Sakurite","Sanctis","Sand Stone","Sapphire","Scheelite","Sealed Curse","Seedheart","Sentira","Shikanite","Silver","Singularity","Slimite","Snowite","Star Dust","Starite","Stolen Heart","Stone","Sulfur","Sun Stone","Supermassive Black Hole","Suryafal","Takenokoishi","Takiseki","Tetrinite","Tide Carve","Tiger's Eye","Tin","Titanium","Topaz","Tungsten","Uranium","Vanegos","Velchire","Verdantite","Viridite","Voidfractal","Voidstar","Volcanic Rock","Vooite","Water Stone","Wolfarite","Wraith","Yang","Yeti Heart","Yin","Yin-Yang","Zenstone","Zephyte"}
local ROCKS = {"Bamboo Boulder","Bamboo Pebble","Bamboo Rock","Basalt","Basalt Core","Basalt Rock","Basalt Vein","Blossom Boulder","Boulder","Corruption Crystal","Crimson Crystal","Cursed Altar","Cyan Crystal","Earth Crystal","Floating Crystal","Glowy Rock","Hana Pebble","Heart Of The Island","Iceberg","Icy Boulder","Icy Pebble","Icy Rock","Large Ice Crystal","Large Red Crystal","Lava Rock","Light Crystal","Lucky Block","Medium Ice Crystal","Medium Red Crystal","Pebble","Pumpkin Rock","Rock","Sakura Crystal","Small Ice Crystal","Small Red Crystal","Soul Boulder","Spirit Rock","Thunder Core","Violet Crystal","Volcanic Rock"}

local EXTRA_ITEMS = { "Aetherit","Boneite","Cobalt","Aite","Bananite","Cuprite","Diamond","Frogite","Gold","Graphite","Green Crystal","Iron","Obsidian","Platinum","Poopite","Quartz","Rivalite","Ruby","Slimite","Silver","Sapphire","Sand Stone","Mushroomite","Amethyst","Dark Boneite","Emerald","Volcanic Rock","Sulfur","Titanium","Tungsten","Scheelite","Mistvein","Malachite","Lgarite","Galaxite","Gargantuan","Heavenite","Iceite","Voidstar","Aether Lotus","Fierce Jade","Meteorite" }
local EXTRA_ROCKS = { "Blossom Boulder","Soul Boulder","Small Red Crystal","Spirit Rock","Violet Crystal","Icy Rock","Corruption Crystal","Volcanic Rock","Icy Pebble","Light Crystal","Crimson Crystal","Boulder","Medium Red Crystal","Iceberg","Medium Ice Crystal","Rock","Basalt Rock","Large Red Crystal","Floating Crystal","Large Ice Crystal","Sakura Crystal","Heart Of The Island","Pumpkin Rock","Thunder Core","Icy Boulder","Bamboo Pebble","Earth Crystal","Basalt Core","Cyan Crystal","Hana Pebble","Bamboo Rock","Glowy Rock","Small Ice Crystal","Lava Rock","Basalt Vein","Bamboo Boulder","Basalt","Pebble","Cursed Altar","Lucky Block" }
local function union(...)
    local seen, r = {}, {}
    for _, l in ipairs({ ... }) do for _, v in ipairs(l) do if not seen[v] then seen[v] = true; r[#r+1] = v end end end
    table.sort(r) return r
end
local ROCK_LIST = union(ROCKS, EXTRA_ROCKS)
local ITEM_LIST = union(ORES, EXTRA_ITEMS)

local PLACES = {
    [76558904092080]  = "Island 1",
    [129009554587176] = "Island 2",
    [131884594917121] = "Island 3",
    [74414241680540]  = "Island 4",
}

--// ===== utils =====
local function connect(sig, fn) local c = sig:Connect(fn); table.insert(Conns, c); return c end
local function hrp() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function norm(s) return (tostring(s):lower():gsub("<[^>]->", ""):gsub("[%s_%-'%.]", "")) end
local function baseName(n) return (n:gsub("%d+$", "")) end
local function normset(set) local r = {} for k in pairs(set) do r[norm(k)] = true end return r end
local function clip(s) if setclipboard then pcall(setclipboard, s) end end
local function playerGui() return LP:FindFirstChild("PlayerGui") end

local Knit
local function knit(service, kind, name)
    local ok, r = pcall(function()
        Knit = Knit or RS:WaitForChild("Shared", 15):WaitForChild("Packages", 15):WaitForChild("Knit", 15):WaitForChild("Services", 15)
        return Knit:WaitForChild(service, 15):WaitForChild(kind, 15):WaitForChild(name, 15)
    end)
    return ok and r or nil
end
local ToolActivated, StartBlock, StopBlock
task.spawn(function() ToolActivated = knit("ToolService", "RF", "ToolActivated") end)
task.spawn(function() StartBlock = knit("ToolService", "RF", "StartBlock") end)
task.spawn(function() StopBlock = knit("ToolService", "RF", "StopBlock") end)

local function swing(kind) -- "Pickaxe" | "Weapon"
    if ToolActivated then pcall(function() ToolActivated:InvokeServer(kind) end) end
end

-- tools are real Tools: "Pickaxe" and "Weapon" (hotbar 1 / 2 as fallback)
local KEYS = { Pickaxe = Enum.KeyCode.One, Weapon = Enum.KeyCode.Two }
local function equip(kind)
    local c, h = LP.Character, hum()
    if not c or not h or c:FindFirstChild(kind) then return end
    local bp = LP:FindFirstChild("Backpack")
    local t = bp and bp:FindFirstChild(kind)
    if t then pcall(function() h:EquipTool(t) end); task.wait(0.15) end
    if not c:FindFirstChild(kind) then
        VIM:SendKeyEvent(true, KEYS[kind], false, game); task.wait(0.05)
        VIM:SendKeyEvent(false, KEYS[kind], false, game); task.wait(0.2)
    end
end

--// ===== state =====
local S = {
    rocks = {}, mobs = {}, sellItems = {}, mold = {},
    farmOre = false, farmMob = false, raid = false, parry = false,
    posMode = "Lay", dist = -8, flySpeed = 45, instantTP = 20,
    fMelt = false, fPour = false, fHammer = false, fMold = false,
    sellOn = false, sellEvery = 90,
    speedOn = false, speed = 30, infJump = false, noclip = false,
    antiAfk = true, autoExec = false,
}
local busy, raidAnchor = false, nil
local skip = {} -- rock -> skip until

--// ===== targets =====
local function isMob(m)
    if not m:IsA("Model") or Players:GetPlayerFromCharacter(m) then return false end
    if m.Name:lower():find("dummy") then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") ~= nil
end
local function mobSelected(m)
    if next(S.mobs) == nil then return true end
    local b = norm(baseName(m.Name))
    for name in pairs(S.mobs) do if norm(name) == b then return true end end
    return false
end
local function getMobs(onlySelected, maxDist, origin)
    local out, root, living = {}, hrp(), workspace:FindFirstChild("Living")
    if not root or not living then return out end
    for _, m in ipairs(living:GetChildren()) do
        if isMob(m) and (not onlySelected or mobSelected(m)) then
            local p = m.HumanoidRootPart.Position
            local d = (p - root.Position).Magnitude
            if not maxDist or (p - (origin or root.Position)).Magnitude <= maxDist then out[#out+1] = { m = m, d = d } end
        end
    end
    table.sort(out, function(a, b) return a.d < b.d end)
    return out
end

local function rockHP(rock)
    local a = rock:GetAttribute("Health"); if type(a) == "number" then return a end
    for _, d in ipairs(rock:GetDescendants()) do
        if d:IsA("TextLabel") and d.Name == "rockHP" then
            local n = d.Text:match("([%d,%.]+)")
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
        local any = next(want) ~= nil
        for _, d in ipairs(folder:GetDescendants()) do
            if d.ClassName == "Model" then
                local hb = d:FindFirstChild("Hitbox")
                if hb and hb:IsA("BasePart") and ((not any) or want[norm(d.Name)]) then list[#list+1] = d end
            end
        end
    end
    rockCache = list
    return list
end
local function pickRock()
    local root = hrp(); if not root then return end
    local now, best, bd = os.clock(), nil, nil
    for _, r in ipairs(getRocks()) do
        local hb = r.Parent and r:FindFirstChild("Hitbox")
        if hb and not (skip[r] and skip[r] > now) then
            local d = (hb.Position - root.Position).Magnitude
            if not bd or d < bd then best, bd = r, d end
        end
    end
    return best
end

--// ===== movement: smooth fly -> instant snap when close -> anchor =====
local anchored, laying = false, false
local function release()
    local root, h = hrp(), hum()
    if root and anchored then root.Anchored = false end
    if h and laying then h.PlatformStand = false end
    anchored, laying = false, false
end
table.insert(Cleanup, release)
connect(LP.CharacterAdded, function() anchored, laying = false, false end)

local function poseCF(pos, look)
    local flat = Vector3.new(look.X, pos.Y, look.Z)
    local c = ((flat - pos).Magnitude > 0.1) and CFrame.lookAt(pos, flat) or CFrame.new(pos)
    if S.posMode == "Lay" then c = c * CFrame.Angles(math.rad(90), 0, 0) end
    return c
end
-- where to stand relative to a target
local function standPos(tpos, tcf)
    if S.posMode == "Behind" then
        local look = tcf and tcf.LookVector or Vector3.new(0, 0, 1)
        return tpos - look * math.abs(S.dist)
    end
    return tpos + Vector3.new(0, S.dist, 0) -- negative = below, positive = above
end

local function flyTo(getPos, getLook, valid)
    local root = hrp(); if not root then return false end
    if anchored then root.Anchored = false; anchored = false end
    local h = hum()
    if h then h.PlatformStand = (S.posMode == "Lay"); laying = (S.posMode == "Lay") end
    local frame = 0
    while Alive and valid() do
        root = hrp(); if not root then return false end
        local dt = RunSvc.Heartbeat:Wait()
        local pos = getPos()
        local delta = pos - root.Position
        local dist = delta.Magnitude
        if dist <= 1.5 or (S.instantTP > 0 and dist <= S.instantTP) then
            root.CFrame = poseCF(pos, getLook())
            root.AssemblyLinearVelocity = Vector3.zero
            root.Anchored = true; anchored = true
            return true
        end
        root.CFrame = poseCF(root.Position + delta.Unit * math.min(dist, S.flySpeed * dt), getLook())
        root.AssemblyLinearVelocity = Vector3.zero
        frame = frame + 1
        if frame % 8 == 0 and LP.Character then
            for _, p in ipairs(LP.Character:GetChildren()) do if p:IsA("BasePart") then p.CanCollide = false end end
        end
    end
    return false
end

local function lowHP()
    local h = hum(); return h ~= nil and h.Health > 0 and h.Health < h.MaxHealth * 0.3
end
local function retreat() -- escape up and wait for health
    local root, h = hrp(), hum()
    if not root or not h then return end
    root.Anchored = false
    root.CFrame = root.CFrame + Vector3.new(0, 120, 0)
    root.AssemblyLinearVelocity = Vector3.zero
    root.Anchored = true; anchored = true
    local t0 = os.clock()
    while Alive and h.Health > 0 and h.Health < h.MaxHealth * 0.8 and os.clock() - t0 < 25 do task.wait(0.5) end
end

--// ===== farming =====
local function mineRock(rock)
    local hb = rock:FindFirstChild("Hitbox"); if not hb then return end
    equip("Pickaxe")
    local function valid() return S.farmOre and not S.raid and rock.Parent and hb.Parent and not (S.farmMob and #getMobs(true, 60) > 0) end
    if not flyTo(function() return standPos(hb.Position, hb.CFrame) end, function() return hb.Position end, valid) then return end
    local t0 = os.clock()
    local lastHP, lastChange, lastCheck = rockHP(rock), t0, t0
    while Alive and valid() do
        if lowHP() then retreat() break end
        swing("Pickaxe")
        task.wait(0.12)
        local now = os.clock()
        if now - lastCheck > 2 then
            lastCheck = now
            local hp = rockHP(rock)
            if hp and (not lastHP or hp < lastHP) then lastChange = now end
            if hp then lastHP = hp end
            if (lastHP and now - lastChange > 8) or now - t0 > 40 then skip[rock] = now + 60 break end
        end
    end
end

local function gather(target, list) -- pull nearby mobs into one pile (only mobs we network-own)
    if not isnetworkowner then return end
    local tp = target.HumanoidRootPart.Position
    for _, e in ipairs(list) do
        local mr = e.m:FindFirstChild("HumanoidRootPart")
        if mr and e.m ~= target then
            local ok, own = pcall(isnetworkowner, mr)
            if ok and own then
                mr.CFrame = CFrame.new(tp + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3)))
                mr.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end
end

local function fightMob(mob, raid)
    local h = mob:FindFirstChildOfClass("Humanoid"); if not h then return end
    equip("Weapon")
    local function mr() return mob:FindFirstChild("HumanoidRootPart") end
    local function mpos() local r = mr(); return r and r.Position or (hrp() and hrp().Position or Vector3.zero) end
    local function mcf() local r = mr(); return r and r.CFrame or CFrame.new() end
    local function valid() return (raid and S.raid or (not raid and S.farmMob and not S.raid)) and mob.Parent and h.Health > 0 end
    local t0 = os.clock()
    while Alive and valid() and os.clock() - t0 < 25 do
        if lowHP() then retreat() break end
        local root = hrp(); if not root then break end
        local want = standPos(mpos(), mcf())
        if not anchored or (root.Position - want).Magnitude > 6 then
            if not flyTo(function() return standPos(mpos(), mcf()) end, mpos, valid) then break end
        else
            root.CFrame = poseCF(want, mpos())
        end
        if raid then gather(mob, getMobs(false, 80, raidAnchor)) end
        swing("Weapon")
        task.wait(0.12)
    end
end

task.spawn(function()
    while Alive do
        task.wait(0.2)
        if (S.farmOre or S.farmMob or S.raid) and hrp() then
            if not busy then
                busy = true
                local ok, err = pcall(function()
                    if S.raid then
                        local mobs = getMobs(false, 80, raidAnchor)
                        if #mobs > 0 then fightMob(mobs[1].m, true) else task.wait(0.5) end
                        return
                    end
                    local mobs = S.farmMob and getMobs(true) or {}
                    if #mobs > 0 then fightMob(mobs[1].m, false) return end
                    local rock = S.farmOre and pickRock() or nil
                    if rock then mineRock(rock) else task.wait(0.5) end
                end)
                if not ok then warn("[BHH] farm:", err) end
                busy = false
            end
        elseif (anchored or laying) and not busy then
            release()
        end
    end
end)

--// ===== Auto Parry (reads mob attack animations, then blocks briefly) =====
local lastTrack = setmetatable({}, { __mode = "k" })
local blocking = false
local function parry()
    if blocking or not StartBlock then return end
    blocking = true
    task.spawn(function()
        pcall(function() StartBlock:InvokeServer() end)
        task.wait(0.4)
        if StopBlock then pcall(function() StopBlock:InvokeServer() end) end
        blocking = false
    end)
end
task.spawn(function()
    while Alive do
        task.wait(0.05)
        if S.parry and hrp() and not blocking then
            for _, e in ipairs(getMobs(false, 18)) do
                local h = e.m:FindFirstChildOfClass("Humanoid")
                local an = h and h:FindFirstChildOfClass("Animator")
                if an then
                    for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                        local n = tr.Name:lower()
                        if not (n:find("idle") or n:find("walk") or n:find("run") or n:find("move") or n:find("death") or n:find("spawn") or n:find("stun")) then
                            if tr.TimePosition < 0.2 and os.clock() - (lastTrack[tr] or 0) > 0.6 then
                                lastTrack[tr] = os.clock()
                                parry()
                            end
                        end
                    end
                end
            end
        end
    end
end)

--// ===== GUI helpers =====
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
local function clickText(root, words, avoidName)
    if not root then return false end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextButton") and ready(d) and not (avoidName and d:FindFirstAncestor(avoidName)) then
            local t = norm(d.Text)
            for _, w in ipairs(words) do
                if t ~= "" and t:find(w, 1, true) then click(centerOf(d)) return true end
            end
        end
    end
    return false
end
local function labelsOf(tile)
    local t = { norm(tile.Name) }
    for _, d in ipairs(tile:GetDescendants()) do
        if d:IsA("TextLabel") then t[#t+1] = norm(d.Text) end
    end
    for _, v in pairs(tile:GetAttributes()) do if type(v) == "string" then t[#t+1] = norm(v) end end
    return t
end
local function tileMatches(tile, wantSet)
    for _, s in ipairs(labelsOf(tile)) do
        if wantSet[s] then return true end
        local nm = s:gsub("^x%d+", ""):gsub("x%d+$", "")
        if wantSet[nm] then return true end
    end
    return false
end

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

-- adaptive controller: learns by itself which way the marker moves while the mouse is held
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
    if st.hold and now - st.since > 0.12 and math.abs(vel) > len * 0.03 then st.dir = vel > 0 and 1 or -1 end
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

local function moldWanted() return next(S.mold) ~= nil and normset(S.mold) or nil end
local function isLockedTile(t)
    for _, d in ipairs(t:GetDescendants()) do
        if d:IsA("GuiObject") and d.Visible and d.Name:lower():find("lock") then return true end
    end
    return false
end
local function autoMold(gui)
    local sel = gui:FindFirstChild("OreSelect")
    if ready(sel) then
        local info, picker = sel:FindFirstChild("MoldInfo"), sel:FindFirstChild("MoldPicker")
        if ready(info) then
            local ch = info:FindFirstChild("Choose")
            if ready(ch) then click(centerOf(ch)) return true end
        elseif ready(picker) then
            local list = picker:FindFirstChild("List")
            local want = moldWanted()
            if list then
                for _, t in ipairs(list:GetDescendants()) do
                    if t:IsA("GuiButton") and ready(t) and not isLockedTile(t) and (not want or tileMatches(t, want)) then
                        click(centerOf(t)) return true
                    end
                end
            end
        else
            local fb = sel:FindFirstChild("Forge")
            local locked = fb and fb:FindFirstChild("Locked")
            if ready(fb) and not (locked and locked.Visible) then click(centerOf(fb)) return true end
        end
    end
    local es = gui:FindFirstChild("EndScreen")
    if ready(es) then
        if clickText(es, { "yes", "keep", "accept", "continue", "confirm", "done", "skip", "claim", "collect", "ok" }, "RecycleYesNo") then return true end
    end
    return false
end

local hammerDone, hammerPrev = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local meltSince, moldCool, finishCool = nil, 0, 0
local frames = {}
local function r0(n) return math.floor(n + 0.5) end

task.spawn(function()
    while Alive do
        if not (S.fMelt or S.fPour or S.fHammer or S.fMold) then
            if held then setHold(Vector2.zero, false) end
            task.wait(0.5)
        else
            local gui = forgeGui()
            local active, hold = false, false
            if held and os.clock() - holdStart > 20 then setHold(Vector2.zero, false); holdBlock = os.clock() + 3 end
            if gui then
                pcall(function()
                    local mg, pg, hm = gui:FindFirstChild("MeltMinigame"), gui:FindFirstChild("PourMinigame"), gui:FindFirstChild("HammerMinigame")
                    -- Melt
                    if S.fMelt and ready(mg) and mg:FindFirstChild("Bar") and mg:FindFirstChild("Heater") then
                        local bar, top = mg.Bar, mg.Heater:FindFirstChild("Top")
                        if top and bar:FindFirstChild("Arrow") and bar:FindFirstChild("Area") then
                            meltSince = meltSince or os.clock()
                            active = true
                            if os.clock() >= holdBlock then hold = control("melt", bar, bar.Arrow, bar.Area, centerOf(top)) end
                            -- if melting drags on, press Finish
                            local fin = mg:FindFirstChild("Finish")
                            if os.clock() - meltSince > 10 and os.clock() - finishCool > 3 and ready(fin) then
                                finishCool = os.clock(); setHold(Vector2.zero, false); click(centerOf(fin))
                            end
                            return
                        end
                    else meltSince = nil; Ctl.melt = nil end
                    -- Pour
                    local f = pg and pg:FindFirstChild("Frame")
                    if S.fPour and ready(pg) and f and f:FindFirstChild("Area") then
                        local marker = f:FindFirstChild("Line") or f:FindFirstChild("Arrow")
                        if marker then
                            active = true
                            if os.clock() >= holdBlock then hold = control("pour", f, marker, f.Area, centerOf(pg)) end
                            return
                        end
                    else Ctl.pour = nil end
                    -- Hammer
                    if S.fHammer and ready(hm) then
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
                                    local lead = r + rate * 0.06
                                    if math.abs(r - 1) <= 0.05 or (rate < 0 and r > 1 and lead <= 1.02) or (rate > 0 and r < 1 and lead >= 0.98) then
                                        hammerDone[b] = true
                                        task.spawn(click, centerOf(b))
                                    end
                                end
                            end
                        end
                    end
                    -- Mold / start / result screens
                    if S.fMold and os.clock() - moldCool > 1.0 then
                        if autoMold(gui) then moldCool = os.clock() end
                    end
                end)
                -- keep a short log of minigame state for the dump
                if (ready(gui:FindFirstChild("MeltMinigame")) or ready(gui:FindFirstChild("PourMinigame")) or ready(gui:FindFirstChild("HammerMinigame"))) then
                    local line = { ("[%.1f] held=%s"):format(os.clock() % 1000, tostring(held)) }
                    pcall(function()
                        local mg = gui:FindFirstChild("MeltMinigame")
                        if ready(mg) and mg:FindFirstChild("Bar") then
                            local b = mg.Bar
                            line[#line+1] = ("MELT arrow=%d,%d area=%d,%d/%dx%d bar=%dx%d"):format(r0(b.Arrow.AbsolutePosition.X), r0(b.Arrow.AbsolutePosition.Y),
                                r0(b.Area.AbsolutePosition.X), r0(b.Area.AbsolutePosition.Y), r0(b.Area.AbsoluteSize.X), r0(b.Area.AbsoluteSize.Y), r0(b.AbsoluteSize.X), r0(b.AbsoluteSize.Y))
                        end
                        local pg = gui:FindFirstChild("PourMinigame")
                        if ready(pg) then
                            local t = {}
                            for _, c in ipairs(pg:GetDescendants()) do
                                if c:IsA("GuiObject") and (c.Name == "Line" or c.Name == "Area" or c.Name == "Arrow" or c.Name == "Inside") then
                                    t[#t+1] = ("%s@%d,%d/%dx%d vis=%s"):format(c.Name, r0(c.AbsolutePosition.X), r0(c.AbsolutePosition.Y), r0(c.AbsoluteSize.X), r0(c.AbsoluteSize.Y), tostring(c.Visible))
                                end
                            end
                            line[#line+1] = "POUR " .. table.concat(t, " ")
                        end
                        local hm = gui:FindFirstChild("HammerMinigame")
                        if ready(hm) then
                            for _, b in ipairs(hm:GetDescendants()) do
                                if b:IsA("TextButton") and b.Visible and b.AbsoluteSize.X > 1 then
                                    for _, c in ipairs(b:GetChildren()) do
                                        if c:IsA("ImageLabel") or c:IsA("Frame") then line[#line+1] = ("HAMMER ratio=%.2f"):format(c.AbsoluteSize.X / b.AbsoluteSize.X) break end
                                    end
                                end
                            end
                        end
                    end)
                    frames[#frames+1] = table.concat(line, " | ")
                    if #frames > 300 then table.remove(frames, 1) end
                end
            end
            if not hold and held then setHold(Vector2.zero, false) end
            task.wait(active and 0.03 or 0.2)
        end
    end
end)

local function openForge()
    local prox = workspace:FindFirstChild("Proximity")
    local f = prox and prox:FindFirstChild("Forge")
    local pp = f and f:FindFirstChildWhichIsA("ProximityPrompt", true)
    local part = f and (f:IsA("BasePart") and f or f:FindFirstChildWhichIsA("BasePart", true))
    if not pp or not part then return false end
    local root = hrp(); if not root then return false end
    if (part.Position - root.Position).Magnitude > 12 then
        local ok = flyTo(function() return part.Position + Vector3.new(0, 4, 0) end, function() return part.Position end, function() return Alive end)
        release()
        if not ok then return false end
    end
    if fireproximityprompt then pcall(fireproximityprompt, pp) return true end
    return false
end

--// ===== Auto Sell (real dialogue flow: prompt -> "Yes." -> sell UI -> Accept -> "Deal.") =====
local function sellUI() local pg = playerGui(); return pg and pg:FindFirstChild("Sell") and pg.Sell:FindFirstChild("MiscSell") end
local function dialogueUI() local pg = playerGui(); return pg and pg:FindFirstChild("DialogueUI") end
local function doSell()
    if next(S.sellItems) == nil then return "Select items to sell first" end
    local prox = workspace:FindFirstChild("Proximity")
    local npc = prox and prox:FindFirstChild("Greedy Cey")
    local pp = npc and npc:FindFirstChildWhichIsA("ProximityPrompt", true)
    local part = npc and (npc:IsA("BasePart") and npc or npc:FindFirstChildWhichIsA("BasePart", true))
    if not pp or not part then return "Greedy Cey not found on this island" end
    local wasAnchored = anchored
    if (part.Position - hrp().Position).Magnitude > 12 then
        local ok = flyTo(function() return part.Position + Vector3.new(0, 3, 6) end, function() return part.Position end, function() return Alive end)
        if not ok then release() return "Could not reach Greedy Cey" end
        release()
    end
    if fireproximityprompt then pcall(fireproximityprompt, pp) end
    -- walk the dialogue until the sell UI opens
    local t0 = os.clock()
    while not ready(sellUI()) and os.clock() - t0 < 8 do
        task.wait(0.35)
        local dlg = dialogueUI()
        if dlg then clickText(dlg, { "yes" }) end
    end
    local ms = sellUI()
    if not ready(ms) then return "Sell window did not open (send me a dump)" end
    task.wait(0.4)
    local want, picked = normset(S.sellItems), 0
    for _, d in ipairs(ms:GetDescendants()) do
        if d:IsA("GuiButton") and ready(d) and d.Name ~= "Accept" and d.Name ~= "Close" and d.Name ~= "SelectAll" and d.Name ~= "Clear" then
            if tileMatches(d, want) then click(centerOf(d)); picked = picked + 1; task.wait(0.06) end
        end
    end
    if picked == 0 then
        local close = ms:FindFirstChild("Close", true); if ready(close) then click(centerOf(close)) end
        return "Nothing to sell"
    end
    local acc = ms:FindFirstChild("Accept", true)
    if ready(acc) then click(centerOf(acc)) end
    local t1 = os.clock()
    while os.clock() - t1 < 6 do
        task.wait(0.35)
        local dlg = dialogueUI()
        if dlg and clickText(dlg, { "deal" }) then break end
        local yn = ms:FindFirstChild("YesNo", true)
        if yn and ready(yn) and clickText(yn, { "yes", "confirm", "deal" }) then break end
    end
    return "Sold " .. picked .. " item types"
end

local wantSell, notifyFn = false, function() end
task.spawn(function()
    while Alive do
        local t0 = os.clock()
        while Alive and os.clock() - t0 < S.sellEvery do task.wait(1) end
        if S.sellOn then wantSell = true end
    end
end)
task.spawn(function()
    while Alive do
        task.wait(0.3)
        if wantSell and not busy then
            busy = true; wantSell = false
            local ok, res = pcall(doSell)
            notifyFn(ok and tostring(res) or ("Sell error: " .. tostring(res)))
            release()
            busy = false
        end
    end
end)

--// ===== Dump (F7) =====
local DUMP_GUIS = { Forge = true, Sell = true, DialogueUI = true, YesNoFrame = true, MoldWay = true, Craft = true }
local function lineOf(d, root)
    local rel = d:GetFullName():sub(#root:GetFullName() + 2)
    local s = ("%s [%s] %d,%d %dx%d"):format(rel, d.ClassName, r0(d.AbsolutePosition.X), r0(d.AbsolutePosition.Y), r0(d.AbsoluteSize.X), r0(d.AbsoluteSize.Y))
    if d:IsA("TextLabel") or d:IsA("TextButton") then s = s .. " text=" .. ("%q"):format(d.Text:sub(1, 60)) end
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
    local cam, h = workspace.CurrentCamera, hum()
    if cam then out[#out+1] = ("camera: %s"):format(tostring(cam.CameraType)) end
    if h then out[#out+1] = ("humanoid: state=%s walk=%s"):format(tostring(h:GetState()), tostring(h.WalkSpeed)) end
    local pg = playerGui()
    local names = {}
    if pg then for _, sg in ipairs(pg:GetChildren()) do if sg:IsA("ScreenGui") and sg.Enabled then names[#names+1] = sg.Name end end end
    out[#out+1] = "enabled ScreenGuis: " .. table.concat(names, ", ")
    local fg = forgeGui()
    if fg then
        out[#out+1] = "--- Forge direct children:"
        for _, c in ipairs(fg:GetChildren()) do
            if c:IsA("GuiObject") then out[#out+1] = ("  %s visible=%s size=%dx%d"):format(c.Name, tostring(c.Visible), r0(c.AbsoluteSize.X), r0(c.AbsoluteSize.Y)) end
        end
    end
    if pg then
        for name in pairs(DUMP_GUIS) do
            local sg = pg:FindFirstChild(name)
            if sg and sg:IsA("ScreenGui") then
                out[#out+1] = "--- " .. name
                local n = 0
                for _, d in ipairs(sg:GetDescendants()) do
                    if d:IsA("GuiObject") and visible(d) and onScreen(d) then
                        n = n + 1
                        if n > 400 then out[#out+1] = "  ...cut"; break end
                        out[#out+1] = "  " .. lineOf(d, sg)
                    end
                end
            end
        end
    end
    local c = LP.Character
    if c then
        local t = {}
        for _, x in ipairs(c:GetChildren()) do if x:IsA("Tool") then t[#t+1] = x.Name end end
        out[#out+1] = "equipped tools: " .. table.concat(t, ", ")
    end
    local root = hrp()
    if root then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Parent and d.Parent:IsA("BasePart") and (d.Parent.Position - root.Position).Magnitude < 30 then
                out[#out+1] = ("near prompt: %s (%s)"):format(d:GetFullName(), d.ActionText)
            end
        end
    end
    if #frames > 0 then
        out[#out+1] = "=== MINIGAME FRAMES (" .. #frames .. ") ==="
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

--// ===== Player =====
task.spawn(function()
    while Alive do
        task.wait(0.5)
        if S.speedOn then local h = hum(); if h and h.WalkSpeed > 0 and h.WalkSpeed ~= S.speed then h.WalkSpeed = S.speed end end
    end
end)
local nf = 0
connect(RunSvc.Stepped, function()
    if not S.noclip then return end
    nf = nf + 1
    if nf % 3 ~= 0 or not LP.Character then return end
    for _, p in ipairs(LP.Character:GetChildren()) do if p:IsA("BasePart") then p.CanCollide = false end end
end)
connect(UIS.JumpRequest, function()
    if S.infJump then local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end)
connect(LP.Idled, function()
    if S.antiAfk then VUser:CaptureController(); VUser:ClickButton2(Vector2.new()) end
end)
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

--// ===== UI =====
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

local function multi(tab, title, items, store, flag, withSearch)
    local filter = ""
    local function opts()
        local r = {}
        for _, v in ipairs(items) do if filter == "" or v:lower():find(filter, 1, true) or store[v] then r[#r+1] = v end end
        return r
    end
    local dd
    dd = tab:CreateDropdown({
        Name = title, Options = opts(), CurrentOption = {}, MultipleOptions = true, Flag = flag,
        Callback = function(sel)
            local vis = {}
            for _, v in ipairs(opts()) do vis[v] = true end
            for v in pairs(vis) do store[v] = nil end
            for _, v in ipairs(type(sel) == "table" and sel or { sel }) do if v ~= "" then store[v] = true end end
            rockCacheT = 0
        end,
    })
    if withSearch then
        tab:CreateInput({ Name = "Search", PlaceholderText = "type to filter...", RemoveTextAfterFocusLost = false,
            Callback = function(txt)
                filter = (txt or ""):lower()
                dd:Refresh(opts())
                local cur = {}
                for k in pairs(store) do cur[#cur+1] = k end
                dd:Set(cur)
            end })
    end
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
local function moldNames()
    local r = {}
    pcall(function()
        local data = require(RS.Shared.Data:WaitForChild("Molds", 5))
        if type(data) == "table" then
            for k, v in pairs(data) do
                if type(k) == "string" then r[#r+1] = k
                elseif type(v) == "table" and type(v.Name) == "string" then r[#r+1] = v.Name end
            end
        end
    end)
    table.sort(r)
    return r
end

-- Tab 1: Auto Farm
local TF = Window:CreateTab("Auto Farm", 4483362458)
TF:CreateToggle({ Name = "Auto Farm Ore", CurrentValue = false, Flag = "bhh_ore", Callback = function(v) S.farmOre = v end })
multi(TF, "Select Rocks", ROCK_LIST, S.rocks, "bhh_rocks", false)
TF:CreateToggle({ Name = "Auto Farm Mobs", CurrentValue = false, Flag = "bhh_mobs_on", Callback = function(v) S.farmMob = v end })
multi(TF, "Select Mobs", mobNames(), S.mobs, "bhh_mobs", false)
TF:CreateToggle({ Name = "AutoRaid_Mobs", CurrentValue = false, Flag = "bhh_raid", Callback = function(v)
    S.raid = v
    local r = hrp(); raidAnchor = r and r.Position or nil
end })
TF:CreateToggle({ Name = "Auto Parry", CurrentValue = false, Flag = "bhh_parry", Callback = function(v) S.parry = v end })
TF:CreateDropdown({ Name = "Position", Options = { "Lay", "Above/Below", "Behind" }, CurrentOption = { "Lay" }, MultipleOptions = false, Flag = "bhh_pos",
    Callback = function(o) S.posMode = (type(o) == "table" and o[1] or o) or "Lay" end })
TF:CreateSlider({ Name = "Distance (-40 below / +40 above)", Range = {-40, 40}, Increment = 1, CurrentValue = -8, Flag = "bhh_dist", Callback = function(v) S.dist = v end })
TF:CreateSlider({ Name = "Fly Speed", Range = {10, 300}, Increment = 5, CurrentValue = 45, Flag = "bhh_fly", Callback = function(v) S.flySpeed = v end })
TF:CreateSlider({ Name = "Instant TP when closer than", Range = {0, 60}, Increment = 1, CurrentValue = 20, Flag = "bhh_itp", Callback = function(v) S.instantTP = v end })

-- Tab 2: Auto Forge
local TG = Window:CreateTab("Auto Forge", 4483362458)
TG:CreateButton({ Name = "Open Forge", Callback = function()
    if busy then notify("Busy: stop farming first") return end
    busy = true
    task.spawn(function() pcall(openForge); busy = false end)
end })
TG:CreateToggle({ Name = "Auto Melt",   CurrentValue = false, Flag = "bhh_fmelt",   Callback = function(v) S.fMelt = v end })
TG:CreateToggle({ Name = "Auto Pour",   CurrentValue = false, Flag = "bhh_fpour",   Callback = function(v) S.fPour = v end })
TG:CreateToggle({ Name = "Auto Hammer", CurrentValue = false, Flag = "bhh_fhammer", Callback = function(v) S.fHammer = v end })
TG:CreateToggle({ Name = "Auto Mold",   CurrentValue = false, Flag = "bhh_fmold",   Callback = function(v) S.fMold = v end })
local molds = moldNames()
if #molds > 0 then multi(TG, "Mold to pick (empty = first)", molds, S.mold, "bhh_moldsel", false) end
TG:CreateKeybind({ Name = "Copy Dump (hotkey)", CurrentKeybind = "F7", HoldToInteract = false, Flag = "bhh_dumpkey",
    Callback = function() notify("Dump copied (" .. copyDump() .. " chars)") end })
TG:CreateButton({ Name = "Copy Dump", Callback = function() notify("Dump copied (" .. copyDump() .. " chars)") end })

-- Tab 3: Auto Sell
local TS = Window:CreateTab("Auto Sell", 4483362458)
multi(TS, "Select Ores", ITEM_LIST, S.sellItems, "bhh_sellitems", true)
TS:CreateToggle({ Name = "Auto Sell", CurrentValue = false, Flag = "bhh_sell", Callback = function(v) S.sellOn = v end })
TS:CreateSlider({ Name = "Sell every (sec)", Range = {30, 600}, Increment = 10, CurrentValue = 90, Flag = "bhh_sellevery", Callback = function(v) S.sellEvery = v end })
TS:CreateButton({ Name = "Sell Now", Callback = function() wantSell = true end })

-- Tab 4: Player
local TP = Window:CreateTab("Player", 4483362458)
TP:CreateToggle({ Name = "Speedhack", CurrentValue = false, Flag = "bhh_speedon", Callback = function(v)
    S.speedOn = v; if not v then local h = hum(); if h then h.WalkSpeed = 16 end end
end })
TP:CreateSlider({ Name = "Walk Speed", Range = {16, 120}, Increment = 1, CurrentValue = 30, Flag = "bhh_speed", Callback = function(v) S.speed = v end })
TP:CreateToggle({ Name = "Infinite Jump", CurrentValue = false, Flag = "bhh_inf", Callback = function(v) S.infJump = v end })
TP:CreateToggle({ Name = "Noclip", CurrentValue = false, Flag = "bhh_noclip", Callback = function(v) S.noclip = v end })
TP:CreateToggle({ Name = "Anti AFK", CurrentValue = true, Flag = "bhh_afk", Callback = function(v) S.antiAfk = v end })
TP:CreateToggle({ Name = "Auto Execute", CurrentValue = false, Flag = "bhh_autoexec", Callback = function(v)
    S.autoExec = v
    if v and not queueSelf() then notify("Set SCRIPT_URL at the top of the script (or save a copy to " .. LOCAL_FILE .. ")", 8) end
end })
TP:CreateButton({ Name = "FPS Boost", Callback = function()
    pcall(function() Lighting.GlobalShadows = false end)
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    notify("FPS boost applied")
end })
TP:CreateButton({ Name = "Rejoin", Callback = function() pcall(function() TpSvc:Teleport(game.PlaceId, LP) end) end })

Rayfield:LoadConfiguration()
if S.autoExec then queueSelf() end
notify("Loaded: " .. (PLACES[game.PlaceId] or "The Forge"))
