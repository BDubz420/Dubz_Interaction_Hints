--====================================================
-- Dubz Interaction Hints (Center Screen)
--====================================================
if not CLIENT then return end

Dubz = Dubz or {}
Dubz.InteractionHints = Dubz.InteractionHints or {}

local IH = Dubz.InteractionHints

--====================================================
-- CONFIG
--====================================================
IH.Config = {
    Enabled = true,
    MaxDistance = 220,
    FadeSpeed = 10,

    -- Screen position (relative to center)
    Offset = {
        x = 0,
        y = 28
    },

    -- Visual style (matches HUD hint look)
    KeyWidth    = 26,
    KeyHeight   = 18,
    KeyCorner   = 5,
    TextSpacing = 8,
    Opacity     = 220,

    -- Entity interaction definitions
    Entities = {
        ["snow_moneybrick"] = {
            key    = "E",
            action = "Cut"
        },

        ["snow_cut_brick"] = {
            key    = "E",
            action = "Cut"
        },

        ["snow_cur_brick_2"] = {
            key    = "E",
            action = "Cut"
        },

        ["dubz_stash_spot"] = {
            key    = "E",
            action = "Open"
        },

        ["dubz_trash_recycler"] = {
            key    = "E",
            action = "Recycle",
            check = function(ent, ply)
                -- Hide while processing
                if ent:GetNWBool("Processing", false) then
                    return false
                end

                -- Hide if empty
                if ent:GetNWInt("StoredValue", 0) <= 0 then
                    return false
                end

                return true
            end
        }
    }
}

--====================================================
-- INTERNAL STATE
--====================================================
local fade = 0
local lastHint = nil

--====================================================
-- HELPERS
--====================================================
local function GetHint(ent, ply)
    if not IsValid(ent) then return nil end

    local data = IH.Config.Entities[ent:GetClass()]
    if not data then return nil end

    if isfunction(data.check) then
        local ok, result = pcall(data.check, ent, ply)
        if not ok or result ~= true then
            return nil
        end
    end

    return data
end

--====================================================
-- DRAW
--====================================================
hook.Add("HUDPaint", "Dubz_DrawInteractionHint_Center", function()
    if not IH.Config.Enabled then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local tr = ply:GetEyeTrace()
    if not tr then return end

    local ent  = tr.Entity
    local hint = GetHint(ent, ply)

    local shouldShow =
        hint and
        tr.Hit and
        tr.HitPos:DistToSqr(ply:GetShootPos()) <= IH.Config.MaxDistance ^ 2

    -- Cache & instant swap when changing valid entities
    if shouldShow then
        if lastHint ~= hint then
            fade = 1 -- instant update when switching entities
        end
        lastHint = hint
    end

    -- Smooth fade
    fade = Lerp(FrameTime() * IH.Config.FadeSpeed, fade, shouldShow and 1 or 0)

    if fade < 0.01 then
        lastHint = nil
        return
    end

    if not lastHint then return end

    local a = fade * IH.Config.Opacity

    surface.SetFont("DubzHUD_Small")
    local label = tostring(lastHint.action or "")
    local key   = tostring(lastHint.key or "?")
    local tw,_  = surface.GetTextSize(label)

    local groupW = IH.Config.KeyWidth + IH.Config.TextSpacing + tw

    local cx = ScrW() / 2 - groupW / 2 + (IH.Config.Offset.x or 0)
    local cy = ScrH() / 2 + (IH.Config.Offset.y or 0)

    local accent = Dubz.GetAccentColor and Dubz.GetAccentColor() or Color(80,120,255)
    accent = Color(accent.r, accent.g, accent.b, a)

    -- Key box
    draw.RoundedBox(
        IH.Config.KeyCorner,
        cx,
        cy,
        IH.Config.KeyWidth,
        IH.Config.KeyHeight,
        accent
    )

    draw.SimpleText(
        key,
        "DubzHUD_Small",
        cx + IH.Config.KeyWidth / 2,
        cy + IH.Config.KeyHeight / 2,
        Color(255,255,255,a),
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER
    )

    -- Action text
    draw.SimpleText(
        label,
        "DubzHUD_Small",
        cx + IH.Config.KeyWidth + IH.Config.TextSpacing,
        cy + IH.Config.KeyHeight / 2 - 1,
        Color(230,230,230,a),
        TEXT_ALIGN_LEFT,
        TEXT_ALIGN_CENTER
    )
end)
