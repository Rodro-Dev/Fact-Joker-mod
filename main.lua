-- Fact Joker
-- Steamodded mod. Uses Steamodded's Scoring_Parameter API to modify Mult.
-- Amulet/Talisman-style big-number support is used when to_big is available.

local function is_boss_blind()
    if not (G and G.GAME and G.GAME.blind) then return false end
    local blind = G.GAME.blind
    if blind.boss == true or blind.is_boss == true then return true end
    local def = blind.config and blind.config.blind
    if def and (def.boss == true or def.is_boss == true or def.boss_blind == true) then
        return true
    end
    local key = (def and def.key) or blind.key
    local registered = key and G.P_BLINDS and G.P_BLINDS[key]
    return registered and (registered.boss == true or registered.is_boss == true or registered.boss_blind == true) or false
end

local function big(n)
    if type(to_big) == 'function' then return to_big(n) end
    return n
end

-- Gamma function via Lanczos, allowing non-integer Mult values as well.
local function gamma(z)
    local p = {
        676.5203681218851, -1259.1392167224028, 771.32342877765313,
        -176.61502916214059, 12.507343278686905, -0.13857109526572012,
        9.9843695780195716e-6, 1.5056327351493116e-7
    }
    if z < 0.5 then return math.pi / (math.sin(math.pi * z) * gamma(1 - z)) end
    z = z - 1
    local x = 0.99999999999980993
    for i = 1, #p do x = x + p[i] / (z + i) end
    local t = z + 7.5
    return math.sqrt(2 * math.pi) * t ^ (z + 0.5) * math.exp(-t) * x
end

local function as_number(v)
    if type(v) == 'number' then return v end
    local ok, n = pcall(function() return tonumber(tostring(v)) end)
    if ok then return n end
    return nil
end

local function factorial(value)
    local n = as_number(value)
    if not n or n ~= n or n == math.huge or n == -math.huge or n < 0 then return nil end
    local whole = math.floor(n)
    local fraction = n - whole
    local result = big(gamma(fraction + 1))
    for i = 1, whole do
        result = result * big(i + fraction)
    end
    return result
end

SMODS.Atlas({
    key = 'fact_joker',
    path = 'fact_joker.png',
    px = 71,
    py = 95
},
{   key = "modicon",
    path = "icon.png",
    px = 34,
    py = 34
})

SMODS.Joker({
    key = 'fact_joker',
    loc_txt = {
        name = 'Fact Joker',
        text = {
            'At the end of scoring,',
            'sets the current Mult to Mult!',
            'Only active during Boss Blinds.'
        }
    },
    rarity = 4,
    cost = 20,
    atlas = 'fact_joker',
    pos = {
        x = 0,
        y = 0
    },
    display_size = {
        w = 71 * 1, 
        h = 95 * 1
    },
    soul_pos = {
        x = 1,
        y = 0
    },
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,

    calculate = function(self, card, context)
        if context.final_scoring_step and context.cardarea == G.jokers
            and not context.blueprint and is_boss_blind() then

            -- `mult` is the live scoring variable in Balatro/Steamodded.
            -- `context.mult` is NOT a documented field and is nil here.
            local current_mult = mult
            local new_mult = factorial(current_mult)
            if new_mult == nil then return nil end

            -- Modify the live scoring parameter by the difference, so the
            -- resulting Mult becomes exactly factorial(current_mult).
            local delta = new_mult - big(current_mult)
            SMODS.Scoring_Parameters.mult:modify(delta)

            card_eval_status_text(card, 'extra', nil, nil, nil, {
                message = 'Fact!',
                colour = G.C.MULT
            })
            return nil
        end
    end
})
