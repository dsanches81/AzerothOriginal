-- Nomes originais de habilidades, talentos e especializações (opcional).
--
-- Os dados (DataHabilidades.lua) trazem só ID -> nome em inglês. O nome
-- traduzido vem do próprio cliente, então a tabela "nome local -> inglês" é
-- montada aqui, no idioma do jogador, e bate exatamente com o que ele vê.
--
-- A troca só acontece onde o texto é com certeza uma habilidade: título das
-- tooltips, livro de habilidades, talentos e treinadores. E só quando o texto
-- inteiro é o nome (nunca no meio de frases), para "Medo" não virar "Fear"
-- num diálogo. Barra de conjuração e log de combate ficam de fora.
local ADDON, ns = ...

local legivel = ns.legivel
local mapa = {}            -- "Bola de Fogo" -> "Fireball"
local total = 0
local pronto, montando = false, false

local function ligado()
    local db = AzerothOriginalDB
    return db and db.enabled and db.habilidades and true or false
end
ns.HabilidadesLigadas = ligado

local nomeDaHabilidade = (C_Spell and C_Spell.GetSpellName)
    or function(id) return (GetSpellInfo(id)) end

local emIngles = {}         -- nomes já trocados (para o diagnóstico)

local function registrar(local_, en)
    emIngles[en] = true
    if not legivel(local_) or local_ == en or mapa[local_] then return end
    mapa[local_] = en
    total = total + 1
    -- o modo abrangente pode já ter trocado um pedaço ("Portal: Ventobravo"
    -- -> "Portal: Stormwind"); guarda essa forma também
    local t = ns.Translate and ns.Translate(local_)
    if t and t ~= local_ and t ~= en and not mapa[t] then mapa[t] = en end
end

-- Monta em pedaços para não travar o login
local function montar(aoTerminar)
    if pronto or montando or not ns.habilidades then return end
    montando = true
    -- títulos (especializações, classes, árvores heroicas) pelo nome local;
    -- o Retail mostra vários em MAIÚSCULAS ("SANGUE", "CAVALEIRO DA MORTE")
    local rot = (ns.rotulosLocais or ns.especializacoesLocais or {})[ns.LOCALE] or {}
    for local_, en in pairs(rot) do
        registrar(local_, en)
        if ns.Maiusculas then registrar(ns.Maiusculas(local_), en:upper()) end
    end
    -- primeiro as habilidades de classe e talentos atuais, depois as de
    -- número antigo; em caso de nome repetido, vence o primeiro
    local fila = {}
    for _, tab in ipairs({ ns.habilidades, ns.habilidadesAntigas or {} }) do
        local ids = {}
        for id in pairs(tab) do ids[#ids + 1] = id end
        table.sort(ids)
        for _, id in ipairs(ids) do fila[#fila + 1] = { id, tab[id] } end
    end
    local ids = fila
    local i = 1
    local function passo()
        local fim = math.min(i + 3000, #ids)
        for k = i, fim do
            local id, en = ids[k][1], ids[k][2]
            local ok, n = pcall(nomeDaHabilidade, id)
            if ok and n then registrar(n, en) end
        end
        i = fim + 1
        if i <= #ids then
            C_Timer.After(0, passo)
        else
            if GetSpecializationInfoByID then
                for id, en in pairs(ns.especializacoes or {}) do
                    local ok, _, n = pcall(GetSpecializationInfoByID, id)
                    if ok and n then registrar(n, en) end
                end
            end
            pronto, montando = true, false
            if aoTerminar then aoTerminar() end
        end
    end
    passo()
end

-- Tira ícones e cores para comparar: "|T...|t |cffff0000Incitar Terror|r"
local function semCodigos(t)
    t = t:gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|cn[^:]*:", "")
    t = t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return (t:match("^%s*(.-)%s*$"))
end

-- O texto inteiro (fora ícones e cores) tem que ser o nome. Devolve o texto
-- com o nome trocado e os códigos preservados, ou nil.
local function trocar(texto)
    local en = mapa[texto]
    if en then return en end
    if not texto:find("|", 1, true) then return nil end
    local limpo = semCodigos(texto)
    en = limpo and mapa[limpo]
    if not en then return nil end
    local a, b = texto:find(limpo, 1, true)
    if not a then return nil end
    return texto:sub(1, a - 1) .. en .. texto:sub(b + 1)
end

-- Para a busca ao contrário (Busca.lua)
function ns.MapaHabilidades() return pronto and mapa or nil end

-- Usado também pela tooltip no Core.lua: só o texto inteiro, nunca pedaços
function ns.NomeHabilidade(texto)
    if not pronto or not ligado() or not legivel(texto) then return nil end
    return trocar(texto)
end

----------------------------------------------------------------------
-- Livro de habilidades, talentos e treinadores
----------------------------------------------------------------------
local QUADROS = {
    "PlayerSpellsFrame",                       -- Retail: livro, talentos e especializações
    "SpellBookFrame", "PlayerTalentFrame", "TalentFrame",   -- Forever
    "ClassTrainerFrame",                       -- treinadores (os dois)
}

local comGancho = setmetatable({}, { __mode = "k" })
local reescrevendo = false

local function aoMudar(fs)
    if reescrevendo or not ligado() or not pronto then return end
    local ok, t = pcall(fs.GetText, fs)
    if not ok or not legivel(t) then return end
    local en = trocar(t)
    if en and en ~= t then
        reescrevendo = true
        pcall(fs.SetText, fs, en)
        reescrevendo = false
    end
end

local function tratar(fs)
    if not comGancho[fs] then
        comGancho[fs] = true
        hooksecurefunc(fs, "SetText", aoMudar)
        if fs.SetFormattedText then hooksecurefunc(fs, "SetFormattedText", aoMudar) end
    end
    aoMudar(fs)
end

local function varrer(f, d)
    if not f or d > 14 or (f.IsForbidden and f:IsForbidden()) then return end
    for _, r in ipairs({ f:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "FontString" then tratar(r) end
    end
    for _, c in ipairs({ f:GetChildren() }) do
        if c.IsShown and c:IsShown() then varrer(c, d + 1) end
    end
end

local function varrerTudo()
    if not ligado() or not pronto or InCombatLockdown() then return end
    for _, nome in ipairs(QUADROS) do
        local f = _G[nome]
        if f and f.IsShown and f:IsShown() then
            local ok, err = pcall(varrer, f, 0)
            if not ok and ns.erros and #ns.erros < 20 then
                table.insert(ns.erros, "habilidades: " .. tostring(err))
            end
        end
    end
end

-- listas com rolagem criam linhas aos poucos: revisa enquanto estão abertas
local t = 0
local revisor = CreateFrame("Frame")
revisor:SetScript("OnUpdate", function(_, dt)
    t = t + dt
    if t < 0.5 then return end
    t = 0
    varrerTudo()
end)

local function hookQuadros()
    for _, nome in ipairs(QUADROS) do
        local f = _G[nome]
        if f and not f.azoHab then
            f.azoHab = true
            f:HookScript("OnShow", function() C_Timer.After(0, varrerTudo); C_Timer.After(0.2, varrerTudo) end)
        end
    end
end

----------------------------------------------------------------------
-- Retail: tooltips de habilidade pelo número (caminho oficial da Blizzard)
----------------------------------------------------------------------
local function tituloPorId(tt, data)
    if not ligado() or not pronto or not data then return end
    local id = data.id
    if id == nil or (issecretvalue and issecretvalue(id)) then return end
    local en = ns.habilidades[id] or (ns.habilidadesAntigas and ns.habilidadesAntigas[id])
    local nome = tt.GetName and tt:GetName()
    local fs = nome and _G[nome .. "TextLeft1"]
    if not fs then return end
    local t = fs:GetText()
    if not legivel(t) then return end
    local novo
    local loc = en and nomeDaHabilidade(id)
    if loc and legivel(loc) and loc ~= en then
        local a, b = t:find(loc, 1, true)
        if a then novo = t:sub(1, a - 1) .. en .. t:sub(b + 1) end
    end
    novo = novo or trocar(t)
    if novo and novo ~= t then fs:SetText(novo) end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(tt, data)
        pcall(tituloPorId, tt, data)
    end)
end

----------------------------------------------------------------------
-- /azo habilidades diag: mostra o que está nas janelas e se foi reconhecido
----------------------------------------------------------------------
function ns.HabDiag()
    print(format("|cff33ff99Azeroth Original|r: habilidades %s, %d nomes, pronto=%s, dados=%s",
        ligado() and "ligadas" or "desligadas", total, tostring(pronto), tostring(ns.habilidades ~= nil)))
    local vistos, n = {}, 0
    local function lista(f, d)
        if not f or d > 14 or n >= 20 or (f.IsForbidden and f:IsForbidden()) then return end
        for _, r in ipairs({ f:GetRegions() }) do
            if n < 20 and r.GetObjectType and r:GetObjectType() == "FontString" and r:IsShown() then
                local t = r:GetText()
                if not legivel(t) then
                    if t ~= nil and not vistos["<secreto>"] then vistos["<secreto>"] = true; n = n + 1; print("  (texto secreto)") end
                elseif #t > 2 and #t < 60 and not vistos[t] then
                    vistos[t] = true; n = n + 1
                    local en = trocar(t)
                    local limpo = t:find("|", 1, true) and semCodigos(t) or t
                    print("  \"" .. t:gsub("|", "||") .. "\"" .. (en and (" -> " .. en)
                          or (emIngles[limpo] and "  |cff33ff33(já em inglês)|r") or "  (não reconhecido)")
                          .. (comGancho[r] and "" or "  [sem gancho]"))
                end
            end
        end
        for _, c in ipairs({ f:GetChildren() }) do
            if c.IsShown and c:IsShown() then lista(c, d + 1) end
        end
    end
    local algum = false
    for _, nome in ipairs(QUADROS) do
        local f = _G[nome]
        if f and f.IsShown and f:IsShown() then
            algum = true
            print("  " .. nome .. ":")
            pcall(lista, f, 0)
        end
    end
    if not algum then print("  Abra o livro de habilidades ou os talentos e repita.") end
end

----------------------------------------------------------------------
-- API para o Core e a janela
----------------------------------------------------------------------
function ns.HabStatus()
    return { total = total, pronto = pronto, dados = ns.habilidades ~= nil }
end

function ns.AtivarHabilidades()
    if ligado() then montar(varrerTudo) end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            if AzerothOriginalDB and AzerothOriginalDB.habilidades == nil then
                AzerothOriginalDB.habilidades = false
            end
        end
        hookQuadros()   -- Blizzard_PlayerSpells, Blizzard_TalentUI, Blizzard_TrainerUI
    else
        hookQuadros()
        -- espera o índice principal (Translate) e o cache de habilidades do jogo
        C_Timer.After(2, ns.AtivarHabilidades)
    end
end)
