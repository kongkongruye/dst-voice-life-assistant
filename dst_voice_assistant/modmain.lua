-- DST Voice Life Assistant -- self-contained client-only mod.
-- Reads the local player's replicated health / hunger / sanity and plays bundled
-- Chinese voice lines (self-built FMOD event projects dsv_*) at the right moment.
-- No Python companion, no file bridge, no network, and never changes game values.

local G = GLOBAL
local math = G.math
local table = G.table
local string = G.string
local tonumber = G.tonumber
local tostring = G.tostring
local type = G.type
local pcall = G.pcall
local ipairs = G.ipairs
local os_time = G.os.time

local function cfg_bool(name, default)
    local v = GetModConfigData(name)
    if v == nil then return default end
    return v == true
end

Assets = {
    Asset("SOUNDPACKAGE", "sound/dsv_hunger_warn.fev"),
    Asset("SOUND", "sound/dsv_hunger_warn.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_hunger_crit.fev"),
    Asset("SOUND", "sound/dsv_hunger_crit.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_hunger_early.fev"),
    Asset("SOUND", "sound/dsv_hunger_early.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_hunger_recovered.fev"),
    Asset("SOUND", "sound/dsv_hunger_recovered.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_health_warn.fev"),
    Asset("SOUND", "sound/dsv_health_warn.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_health_crit.fev"),
    Asset("SOUND", "sound/dsv_health_crit.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_health_early.fev"),
    Asset("SOUND", "sound/dsv_health_early.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_health_recovered.fev"),
    Asset("SOUND", "sound/dsv_health_recovered.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_sanity_warn.fev"),
    Asset("SOUND", "sound/dsv_sanity_warn.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_sanity_crit.fev"),
    Asset("SOUND", "sound/dsv_sanity_crit.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_sanity_early.fev"),
    Asset("SOUND", "sound/dsv_sanity_early.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_sanity_recovered.fev"),
    Asset("SOUND", "sound/dsv_sanity_recovered.fsb"),
    Asset("SOUNDPACKAGE", "sound/dsv_dusk_warn.fev"),
    Asset("SOUND", "sound/dsv_dusk_warn.fsb"),
}

-- Event paths: <project>/<event group>/<event name>.
-- These 13 FEV/FSB pairs are our own projects built with FMOD Designer 4.44.7
-- (one one-shot event in project dsv_<clip>, group "alerts", event "play").
local VOICE_EVENTS = {
    hunger_warn = "dsv_hunger_warn/alerts/play",
    hunger_crit = "dsv_hunger_crit/alerts/play",
    hunger_early = "dsv_hunger_early/alerts/play",
    hunger_recovered = "dsv_hunger_recovered/alerts/play",

    health_warn = "dsv_health_warn/alerts/play",
    health_crit = "dsv_health_crit/alerts/play",
    health_early = "dsv_health_early/alerts/play",
    health_recovered = "dsv_health_recovered/alerts/play",

    sanity_warn = "dsv_sanity_warn/alerts/play",
    sanity_crit = "dsv_sanity_crit/alerts/play",
    sanity_early = "dsv_sanity_early/alerts/play",
    sanity_recovered = "dsv_sanity_recovered/alerts/play",

    dusk_warn = "dsv_dusk_warn/alerts/play",
}

local STATS = { "hunger", "health", "sanity" }
local TICK_INTERVAL = 0.5
local VOICE_HANDLE = "dsv_alert_voice"

-- Mod configuration (modinfo.lua -> configuration_options)
local MASTER_ENABLED = cfg_bool("MASTER_ENABLE", true)
local STAT_ENABLED = {
    hunger = cfg_bool("ALERT_HUNGER", true),
    health = cfg_bool("ALERT_HEALTH", true),
    sanity = cfg_bool("ALERT_SANITY", true),
}

-- DeepSeek TTS clips are all normalized to the same loudness and are played with
-- one shared gain. Raise/lower this number if you want the whole assistant louder/quieter.
local VOICE_VOLUME = 2.4

-- Editable thresholds (same defaults as the earlier Python assistant)
local THRESHOLDS = {
    hunger = { warn = 35, critical = 15, rearm = 45 },
    health = { warn = 55, critical = 25, rearm = 65 },
    sanity = { warn = 35, critical = 15, rearm = 45 },
}
-- 报警不设“定时重复”：每次跌破只报一次，恶化到严重级别再报一次；
-- 回到 rearm 安全线以后才重置，下次再跌破才会重新提醒。
-- 趋势预警用冷却防止重复念（单位：秒）。
local COOLDOWN_EARLY = 90

local EARLY_ENABLED = cfg_bool("TREND_EARLY", true)
local EARLY_LEAD_SECONDS = 45
local EARLY_WINDOW_SECONDS = 25
local EARLY_MIN_SAMPLES = 10
local EARLY_MIN_SLOPE = 0.03       -- percent per second
local ANNOUNCE_RECOVERY = cfg_bool("ANNOUNCE_RECOVERY", true)
local ANNOUNCE_DUSK = cfg_bool("ANNOUNCE_DUSK", true)

local ALERT_TAIL = {
    hunger = "快吃点东西。",
    health = "注意回血，别硬拼。",
    sanity = "留意暗影怪和梦魇。",
}
local EARLY_TEXT = {
    hunger = "饥饿值正在下降，快接近警戒线了，先准备吃点东西。",
    health = "生命值正在快速下降，小心，注意躲开伤害。",
    sanity = "理智值正在下降，快接近警戒线了，注意保持理智。",
}
local RECOVERY_TEXT = {
    hunger = "饥饿值已经回到安全范围。",
    health = "生命值已经回到安全范围。",
    sanity = "理智值已经回到安全范围。",
}
local DUSK_TEXT = "天快黑了，记得待在光里。"

local CN = { hunger = "饥饿", health = "生命", sanity = "理智" }

local STATE = nil
local LAST_EVENT = "none"
local ERROR_PRINTED = false

local function clamp(v)
    if type(v) ~= "number" or v ~= v then return 0 end
    if v < 0 then return 0 end
    if v > 100 then return 100 end
    return v
end

local function now_seconds()
    local ok, t = pcall(function() return G.TheSim:GetRealTime() end)
    -- GetRealTime() returns milliseconds since app start; all our windows are seconds.
    if ok and type(t) == "number" then return t / 1000 end
    return os_time()
end

local function new_state()
    local st = {
        severity = {},
        streak = {},
        last_alert = {},
        last_early = {},
        hist = {},
        prev_dusk = nil,
        last_tick = nil,
    }
    for i = 1, #STATS do
        local n = STATS[i]
        st.severity[n] = 0
        st.streak[n] = 0
        st.hist[n] = {}
    end
    return st
end

local function play_voice(key)
    local event = VOICE_EVENTS[key]
    local player = G.ThePlayer
    if event == nil or player == nil then return end
    local ok, err = pcall(function()
        local se = player.SoundEmitter
        if se == nil then return end
        se:KillSound(VOICE_HANDLE)
        se:PlaySound(event, VOICE_HANDLE, VOICE_VOLUME)
    end)
    if not ok and not ERROR_PRINTED then
        ERROR_PRINTED = true
        print("[DST Voice Assistant] play_voice error: " .. tostring(err))
    end
end

local function emit(kind, stat, clip_key, text, eta)
    -- A stat switch controls all clips for that stat (low, critical, early, recovery).
    -- The type switches and the master switch can silence clips on top of that.
    if not MASTER_ENABLED
        or (stat ~= nil and STAT_ENABLED[stat] ~= true)
        or (kind == "early" and not EARLY_ENABLED)
        or (kind == "recovery" and not ANNOUNCE_RECOVERY)
        or (kind == "dusk" and not ANNOUNCE_DUSK) then
        LAST_EVENT = "muted:" .. clip_key
        print("[DST Voice Assistant] muted " .. kind .. " " .. tostring(stat or "") .. " (config)")
        return
    end
    LAST_EVENT = clip_key
    local extra = ""
    if eta ~= nil then
        extra = string.format(" (eta %.0fs)", eta)
    end
    print("[DST Voice Assistant] " .. kind .. " " .. tostring(stat or "") .. " " .. text .. extra)
    play_voice(clip_key)
end

local function linear_slope(h, now)
    local n = #h
    if n < 2 then return nil end
    local sumx, sumy = 0, 0
    for i = 1, n do
        sumx = sumx + (h[i].t - now)
        sumy = sumy + h[i].v
    end
    local mx = sumx / n
    local my = sumy / n
    local num, den = 0, 0
    for i = 1, n do
        local dx = (h[i].t - now) - mx
        num = num + dx * (h[i].v - my)
        den = den + dx * dx
    end
    if den <= 0 then return nil end
    return num / den
end

local function write_diag(vals, dead)
    local ok = pcall(function()
        local diag = string.format(
            '{"source":"dst_voice_assistant","version":1,"ts":%d,"health":%.1f,"hunger":%.1f,"sanity":%.1f,"dead":%s,"last":"%s"}',
            os_time(), vals.health, vals.hunger, vals.sanity,
            dead and "true" or "false", LAST_EVENT
        )
        G.TheSim:SetPersistentString("ds_voice_assist_state", diag, false)
    end)
    return ok
end

local function tick()
    local player = G.ThePlayer
    if player == nil or not player:IsValid() then return end
    local replica = player.replica
    if replica == nil then return end
    local hr = replica.health
    local hu = replica.hunger
    local sa = replica.sanity
    if hr == nil or hu == nil or sa == nil then return end

    local vals = {
        hunger = clamp((tonumber(hu:GetPercent()) or 0) * 100),
        health = clamp((tonumber(hr:GetPercent()) or 0) * 100),
        sanity = clamp((tonumber(sa:GetPercent()) or 0) * 100),
    }

    local dead = false
    local okd, dd = pcall(function() return hr:IsDead() end)
    if okd then dead = dd == true end

    local now = now_seconds()
    local st = STATE
    if st == nil then
        st = new_state()
        STATE = st
    end
    if st.last_tick ~= nil and now - st.last_tick > 2.0 then
        -- long pause / return from loading screen: old slope history is meaningless
        for i = 1, #STATS do
            local n = STATS[i]
            st.hist[n] = {}
            st.streak[n] = 0
        end
        st.prev_dusk = nil
    end
    st.last_tick = now

    if dead then
        write_diag(vals, true)
        return
    end

    for i = 1, #STATS do
        local n = STATS[i]
        local v = vals[n]
        local t = THRESHOLDS[n]
        local sev = 0
        if v < t.critical then sev = 2 elseif v < t.warn then sev = 1 end
        if sev > 0 then st.streak[n] = st.streak[n] + 1 else st.streak[n] = 0 end

        local restored = false
        if st.severity[n] > 0 and v >= t.rearm then
            st.severity[n] = 0
            restored = true
            if ANNOUNCE_RECOVERY then
                emit("recovery", n, n .. "_recovered", RECOVERY_TEXT[n])
            end
            st.hist[n] = {}
        end

        if sev > 0 and st.streak[n] >= 2 then
            local prev = st.severity[n]
            local newsev = prev
            if sev > newsev then newsev = sev end
            -- One announcement per threshold crossing. Do not repeat periodically
            -- while the bar stays low; escalate once if it becomes critical.
            if prev == 0 or sev > prev then
                local word = "偏低，"
                local clip = n .. "_warn"
                if sev >= 2 then
                    word = "严重偏低！"
                    clip = n .. "_crit"
                end
                local text = CN[n] .. word .. ALERT_TAIL[n]
                emit("alert", n, clip, text)
                st.last_alert[n] = now
            end
            st.severity[n] = newsev
        end

        local h = st.hist[n]
        if not restored then
            h[#h + 1] = { t = now, v = v }
        end
        while #h > 0 and h[1].t < now - EARLY_WINDOW_SECONDS do
            table.remove(h, 1)
        end

        if EARLY_ENABLED and not restored and st.severity[n] == 0 and sev == 0
                and #h >= EARLY_MIN_SAMPLES then
            local span = now - h[1].t
            if span >= 5.0 and span >= EARLY_WINDOW_SECONDS * 0.5 then
                local slope = linear_slope(h, now)
                if slope ~= nil and slope <= -EARLY_MIN_SLOPE and v > t.warn then
                    local eta = (v - t.warn) / (-slope)
                    if eta <= EARLY_LEAD_SECONDS then
                        local last = st.last_early[n] or -1e9
                        if (now - last) >= COOLDOWN_EARLY then
                            st.last_early[n] = now
                            emit("early", n, n .. "_early", EARLY_TEXT[n], eta)
                        end
                    end
                end
            end
        end
    end

    local world = G.TheWorld
    local ws = world ~= nil and world.state or nil
    if ws ~= nil then
        local is_dusk = ws.isdusk == true
        if st.prev_dusk == nil then
            st.prev_dusk = is_dusk
        elseif is_dusk and not st.prev_dusk and ANNOUNCE_DUSK then
            emit("dusk", nil, "dusk_warn", DUSK_TEXT)
        end
        st.prev_dusk = is_dusk
    end

    write_diag(vals, false)
end

local function safe_tick()
    local ok, err = pcall(tick)
    if not ok and not ERROR_PRINTED then
        ERROR_PRINTED = true
        print("[DST Voice Assistant] tick error: " .. tostring(err))
    end
end

AddSimPostInit(function()
    local world = G.TheWorld
    if world == nil or world._dst_voice_assistant_started then return end
    world._dst_voice_assistant_started = true
    STATE = new_state()
    print(string.format(
        "[DST Voice Assistant] loaded (master=%s health=%s hunger=%s sanity=%s early=%s recovery=%s dusk=%s)",
        tostring(MASTER_ENABLED), tostring(STAT_ENABLED.health), tostring(STAT_ENABLED.hunger),
        tostring(STAT_ENABLED.sanity), tostring(EARLY_ENABLED),
        tostring(ANNOUNCE_RECOVERY), tostring(ANNOUNCE_DUSK)
    ))
    world:DoPeriodicTask(TICK_INTERVAL, safe_tick)
    safe_tick()
end)
