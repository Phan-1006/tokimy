-- Lance une configuration conky existante en mode texte, avec des marqueurs que WidgetConky.qml sait dessiner.
-- Le fichier de l'utilisateur n'est jamais modifié.
-- \1c couleur \2   \1f police \2   \1r\2 à droite   \1a\2 centré   \1g x \2 colonne   \1h\2 trait
-- \1b dimensions \2 pourcentage \3 barre   \1s dimensions \2 valeur \3 graphique   \1fin\2 fin d'une mise à jour
local fichier = os.getenv("TOKIMY_CONKY")

local charge, erreur = loadfile(fichier)
if charge then
    charge()
else
    -- ancienne syntaxe (avant conky 1.10) : le convertisseur fourni avec conky
    local converti
    for _, c in ipairs({ "/usr/share/doc/conky/convert.lua", "/usr/share/doc/conky-all/convert.lua", "/usr/share/doc/conky-std/convert.lua" }) do
        local f = loadfile(c)
        if f then
            local ok, r = pcall(f, fichier)
            converti = ok and (type(r) == "function" and r or type(r) == "string" and load(r))
            break
        end
    end
    if not converti then error(erreur) end
    converti()
end

local c = conky.config
for _, sortie in ipairs({ "x", "wayland", "ncurses", "http", "stderr" }) do c["out_to_" .. sortie] = nil end
c.output_backend = nil
c.out_to_x, c.out_to_wayland, c.out_to_console = false, false, true
c.background, c.total_run_times = false, 0
c.lua_draw_hook_pre, c.lua_draw_hook_post = nil, nil
c.update_interval = math.max(0.5, tonumber(c.update_interval) or 1)
c.console_graph_ticks, c.console_bar_fill, c.console_bar_unfill = nil, nil, nil

-- x devant une couleur hexadécimale : pour conky, # commence un commentaire
local function couleur(n)
    n = n:gsub("^%s+", ""):gsub("%s+$", "")
    if n:match("^%d$") then n = c["color" .. n] or "" end
    if n:match("^%x%x%x%x%x%x$") or n:match("^%x%x%x$") then n = "x" .. n end
    return "\1c" .. n .. "\2"
end

-- « 6,120 /home » : dimensions puis le reste
local function separer(a)
    local dim, reste = a:match("^%s*(%d+%s*,%s*%d+)%s*(.*)$")
    if not dim then dim, reste = a:match("^%s*(%d+)%s*(.*)$") end
    return (dim or ""):gsub("%s", ""), (reste or a):gsub("^%s+", "")
end
local function mesure(genre, dim, valeur) return "\1" .. genre .. dim .. "\2" .. valeur .. "\3" end
local function cpu(variable)
    return function(genre, a)
        local n, reste = a:match("^%s*(cpu%d+)%s*(.*)$")
        return mesure(genre, separer(reste or a), "${cpu " .. (n or "cpu0") .. "}")
    end
end
local function simple(valeur) return function(genre, a) return mesure(genre, separer(a), valeur) end end
local function avec(variable)
    return function(genre, a)
        local nom, dim = a:match("^%s*(%a%S*)%s*(.*)$") -- « eth0 20,100 »
        local d, reste = separer(nom and dim or a)
        nom = nom or reste:match("^%S+") or ""
        return mesure(genre, d, "${" .. variable .. " " .. nom .. "}")
    end
end
local mesures = {
    cpubar = { "b", cpu() }, cpugraph = { "s", cpu() },
    membar = { "b", simple("${memperc}") }, memgraph = { "s", simple("${memperc}") },
    swapbar = { "b", simple("${swapperc}") }, loadgraph = { "s", simple("${loadavg 1}") },
    battery_bar = { "b", avec("battery_percent") },
    downspeedgraph = { "s", avec("downspeedf") }, upspeedgraph = { "s", avec("upspeedf") },
    fs_bar = { "b", function(genre, a)
        local d, reste = separer(a)
        return mesure(genre, d, "${fs_used_perc " .. (reste:match("^/%S*") or "/") .. "}")
    end },
    execbar = { "b", function(genre, a) return mesure(genre, "", "${exec " .. a .. "}") end },
    execibar = { "b", function(genre, a) return mesure(genre, "", "${execi " .. a .. "}") end },
}

local function marquer(t)
    t = t:gsub("%${%s*color(%d)%s*}", couleur):gsub("%${%s*color%s*([^}]*)}", couleur):gsub("%$color(%d?)", couleur)
    t = t:gsub("%${%s*font%s*([^}]*)}", "\1f%1\2"):gsub("%$font%f[^%w_]", "\1f\2")
    t = t:gsub("%${%s*alignr[^}]*}", "\1r\2"):gsub("%$alignr%f[^%w_]", "\1r\2")
    t = t:gsub("%${%s*alignc[^}]*}", "\1a\2"):gsub("%$alignc%f[^%w_]", "\1a\2")
    t = t:gsub("%${%s*goto%s+(%d+)%s*}", "\1g%1\2")
    t = t:gsub("%${%s*s?t?i?p?p?l?e?d?_?hr[^}]*}", "\1h\2"):gsub("%$hr%f[^%w_]", "\1h\2")
    t = t:gsub("%${%s*[vh]?offset[^}]*}", ""):gsub("%${%s*image[^}]*}", "")
    t = t:gsub("%${%s*([%a_]+)([^{}]*)}", function(nom, a)
        local m = mesures[nom]
        if m then return m[2](m[1], a) end
    end)
    t = t:gsub("%$([%a_]+)", function(nom)
        local m = mesures[nom]
        if m then return m[2](m[1], "") end
    end)
    return t
end

for i = 0, 9 do
    local m = "template" .. i
    if type(c[m]) == "string" then c[m] = marquer(c[m]) end
end
-- conky saute les lignes vides en mode texte : une espace les garde
for _ = 1, 2 do conky.text = conky.text:gsub("\n[ \t]*\n", "\n \n") end
conky.text = "\1m" .. (tonumber(c.minimum_width) or 0) .. ";" .. tostring(c.font or "") .. "\2" .. marquer(conky.text) .. "\n\1fin\2"
