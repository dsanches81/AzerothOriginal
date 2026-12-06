-- Busca ao contrário: quem vê "Death Grip" digita "Death Grip", mas a busca do
-- jogo procura "Vice da Morte". Quando uma caixa de busca recebe um nome em
-- inglês conhecido (inteiro, ou um pedaço que só combina com um nome), o
-- texto é trocado pelo nome no idioma do jogo e a busca funciona.
--
-- Só age com nomes de itens ou de habilidades ligados, e só em caixas de
-- busca (as que usam o modelo de busca da Blizzard, com a lupa).
local ADDON, ns = ...

local legivel = ns.legivel
local QUADROS_HAB = { PlayerSpellsFrame = true, SpellBookFrame = true, PlayerTalentFrame = true,
                      TalentFrame = true, ClassTrainerFrame = true }
local PAUSA = 0.6          -- espera o jogador parar de digitar antes de tentar um pedaço
local MINIMO = 3           -- pedaços menores que isso não são procurados

local function db() return AzerothOriginalDB or {} end
local function ativo()
    local d = db()
    return d.enabled and (d.itens or d.habilidades) and true or false
end

----------------------------------------------------------------------
-- Tabelas invertidas: "death grip" -> "Vice da Morte"
----------------------------------------------------------------------
local cache = {}

local function inverter(origem, destino)
    for loc, en in pairs(origem) do
        if type(loc) == "string" and type(en) == "string" then
            local k = en:lower()
            local atual = destino[k]
            -- prefere a forma normal à forma em MAIÚSCULAS ("Sangue", não "SANGUE")
            if not atual or (atual == atual:upper() and loc ~= loc:upper()) then destino[k] = loc end
        end
    end
end

local function tabelaHab()
    if not db().habilidades or not ns.MapaHabilidades then return nil end
    local m = ns.MapaHabilidades()
    if not m then return nil end
    if cache.habFonte ~= m then
        cache.hab, cache.habFonte = {}, m
        inverter(m, cache.hab)
    end
    return cache.hab
end

local function tabelaItens()
    if not db().itens then return nil end
    local rd = AzerothOriginalRetailData
    local chave = (ns.itens and 1 or 0) + (rd and rd.itens and 2 or 0)
    if chave == 0 then return nil end
    if cache.itensChave ~= chave then
        cache.itens, cache.itensChave = {}, chave
        if rd and rd.itens then inverter(rd.itens, cache.itens) end
        if ns.itens then inverter(ns.itens, cache.itens) end
    end
    return cache.itens
end

-- Que tipo de nome procurar nesta caixa
local function tabelasPara(caixa)
    local f, nomes = caixa, ""
    for _ = 1, 15 do
        f = f.GetParent and f:GetParent()
        if not f then break end
        local n = f.GetName and f:GetName()
        if n then
            if QUADROS_HAB[n] then return { tabelaHab() } end
            nomes = nomes .. " " .. n
        end
    end
    if nomes:find("Auction") or nomes:find("Bag") or nomes:find("Bank") or nomes:find("Container")
       or nomes:find("Profession") or nomes:find("TradeSkill") then
        return { tabelaItens() }
    end
    return { tabelaItens(), tabelaHab() }
end

----------------------------------------------------------------------
-- Troca
----------------------------------------------------------------------
local function normalizar(t)
    t = t:gsub("|H.-|h%[?(.-)%]?|h", "%1")         -- link: fica só o nome
    t = t:gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|cn[^:]*:", "")
    t = t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    t = t:gsub("^%[(.*)%]$", "%1")
    return (t:match("^%s*(.-)%s*$") or ""):lower()
end

local mudando = false

local function resolver(caixa, aceitarPedaco)
    local t = caixa:GetText()
    if not legivel(t) or t == "" then return false end
    local q = normalizar(t)
    if #q < MINIMO then return false end
    local tabs = tabelasPara(caixa)
    local achado
    for i = 1, 2 do
        local tab = tabs[i]
        if tab and tab[q] then achado = tab[q]; break end
    end
    if not achado and aceitarPedaco then
        local n = #q
        for i = 1, 2 do
            local tab = tabs[i]
            if tab then
                for k, loc in pairs(tab) do
                    if k:sub(1, n) == q then
                        if achado and achado ~= loc then return false end   -- mais de um: não adivinha
                        achado = loc
                    end
                end
            end
        end
    end
    if not achado or achado == t then return false end
    mudando = true
    caixa:SetText(achado)
    if caixa.SetCursorPosition then caixa:SetCursorPosition(#achado) end
    mudando = false
    return true
end

local comGancho = setmetatable({}, { __mode = "k" })
local rodada = setmetatable({}, { __mode = "k" })

local function aoMudar(caixa)
    if mudando or not ativo() then return end
    local ok, trocou = pcall(resolver, caixa, false)       -- nome inteiro: na hora
    if not ok then mudando = false end
    if ok and trocou then return end
    local n = (rodada[caixa] or 0) + 1
    rodada[caixa] = n
    C_Timer.After(PAUSA, function()
        if rodada[caixa] == n and ativo() then
            if not pcall(resolver, caixa, true) then mudando = false end
        end
    end)
end

local function ehBusca(f)
    if not f.GetObjectType or f:GetObjectType() ~= "EditBox" then return false end
    if f.IsForbidden and f:IsForbidden() then return false end
    return (f.searchIcon or f.SearchIcon or (f.Instructions and (f.clearButton or f.ClearButton))) and true or false
end

local function varrer()
    local f = EnumerateFrames()
    while f do
        if not comGancho[f] and ehBusca(f) then
            comGancho[f] = true
            f:HookScript("OnTextChanged", aoMudar)
        end
        f = EnumerateFrames(f)
    end
end

local agendado = false
local function agendarVarredura()
    if agendado then return end
    agendado = true
    C_Timer.After(1, function()
        agendado = false
        pcall(varrer)
    end)
end

ns.BuscaCaixas = function()
    local n = 0
    for _ in pairs(comGancho) do n = n + 1 end
    return n
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", agendarVarredura)
