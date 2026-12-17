-- Janela de opções do Azeroth Original (/azo) e entrada no menu Opções > AddOns.
local ADDON, ns = ...

local L = ns.L
local LARGURA, ALTURA = 460, 742
local janela

local function criarFrame()
    local ok, f = pcall(CreateFrame, "Frame", "AzerothOriginalFrame", UIParent, "BasicFrameTemplateWithInset")
    if not ok then
        f = CreateFrame("Frame", "AzerothOriginalFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate")
        if f.SetBackdrop then
            f:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
                            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
                            tile = true, tileSize = 32, edgeSize = 32,
                            insets = { left = 8, right = 8, top = 8, bottom = 8 } })
        end
        local fechar = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        fechar:SetPoint("TOPRIGHT", -4, -4)
    end
    f:SetSize(LARGURA, ALTURA)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f:Hide()
    tinsert(UISpecialFrames, "AzerothOriginalFrame") -- fecha com ESC
    return f
end

local function texto(pai, fonte, str)
    local fs = pai:CreateFontString(nil, "OVERLAY", fonte or "GameFontHighlight")
    fs:SetJustifyH("LEFT")
    if str then fs:SetText(str) end
    return fs
end

local function caixa(pai, rotulo, dica, aoMudar)
    local cb = CreateFrame("CheckButton", nil, pai, "UICheckButtonTemplate")
    cb:SetSize(26, 26)
    local fs = texto(pai, "GameFontHighlight", rotulo)
    fs:SetPoint("LEFT", cb, "RIGHT", 4, 1)
    cb.rotulo = fs
    cb:SetScript("OnClick", function(self) aoMudar(self:GetChecked() and true or false) end)
    if dica then
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(rotulo, 1, 1, 1)
            GameTooltip:AddLine(dica, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return cb
end

local function construir()
    local f = criarFrame()
    local db = AzerothOriginalDB

    local titulo = f.TitleText or f.title or texto(f, "GameFontNormal")
    if not (f.TitleText or f.title) then titulo:SetPoint("TOP", 0, -14) end
    titulo:SetText("Azeroth Original")

    local y = -34
    local function linha(obj, dx, altura)
        obj:SetPoint("TOPLEFT", f, "TOPLEFT", 16 + (dx or 0), y)
        y = y - (altura or 28)
    end

    local sub = texto(f, "GameFontDisableSmall",
        L.SUBTITULO)
    linha(sub, 4, 22)

    -- Geral
    f.cbLigado = caixa(f, L.ATIVAR, L.ATIVAR_DICA, function(v)
        db.enabled = v; ns.Reaplicar(); f:Atualizar()
    end)
    linha(f.cbLigado)

    local notaRetail = ns.RETAIL and ("\n\n|cffffcc00" .. L.NOTA_RETAIL .. "|r") or ""

    f.cbNpcs = caixa(f, L.NPCS, L.NPCS_DICA .. notaRetail,
        function(v) db.npcs = v; ns.Reaplicar(); f:Atualizar() end)
    linha(f.cbNpcs)

    f.cbItens = caixa(f, L.ITENS, L.ITENS_DICA .. notaRetail,
        function(v) db.itens = v; ns.Reaplicar(); f:Atualizar() end)
    linha(f.cbItens)

    f.cbMissoes = caixa(f, L.MISSOES, L.MISSOES_DICA,
        function(v) db.titulos = v; ns.Reaplicar(); f:Atualizar() end)
    linha(f.cbMissoes)

    f.cbHab = caixa(f, L.HABILIDADES, L.HABILIDADES_DICA,
        function(v) db.habilidades = v; if v and ns.AtivarHabilidades then ns.AtivarHabilidades() end; f:Atualizar() end)
    linha(f.cbHab, 0, 36)

    -- Áreas
    local cab = texto(f, "GameFontNormal", L.ONDE)
    linha(cab, 4, 22)
    f.cbAreas = {}
    for _, a in ipairs(ns.AREAS) do
        local cb = caixa(f, L["AREA_" .. a.chave], nil, function(v)
            db.areas[a.chave] = v; ns.Reaplicar(); f:Atualizar()
        end)
        cb.chave = a.chave
        linha(cb)
        table.insert(f.cbAreas, cb)
    end
    y = y - 4

    -- Teste
    local cabT = texto(f, "GameFontNormal", L.TESTAR)
    linha(cabT, 4, 22)
    local eb = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    eb:SetSize(LARGURA - 50, 22)
    eb:SetAutoFocus(false)
    eb:SetText(L.TESTE_EXEMPLO)
    linha(eb, 8, 26)
    local resultado = texto(f, "GameFontHighlightSmall")
    resultado:SetWidth(LARGURA - 44)
    resultado:SetTextColor(0.6, 1, 0.6)
    linha(resultado, 6, 34)
    local function testar() resultado:SetText(ns.Translate(eb:GetText() or "")) end
    eb:SetScript("OnTextChanged", testar)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    f.testar = testar

    -- Status
    local cabS = texto(f, "GameFontNormal", L.STATUS)
    linha(cabS, 4, 20)
    f.status = texto(f, "GameFontHighlightSmall")
    f.status:SetWidth(LARGURA - 44)
    linha(f.status, 6, 116)
    f.erros = texto(f, "GameFontRedSmall")
    f.erros:SetWidth(LARGURA - 44)
    f.erros:SetPoint("TOPLEFT", f.status, "BOTTOMLEFT", 0, -4)

    -- Rodapé
    local credito = texto(f, "GameFontDisableSmall",
        L.CREDITO)
    credito:SetPoint("BOTTOMLEFT", 18, 70)

    local aviso = texto(f, "GameFontDisableSmall",
        L.AVISO)
    aviso:SetWidth(LARGURA - 40)
    aviso:SetPoint("BOTTOMLEFT", 18, 42)

    local recarregar = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    recarregar:SetSize(150, 24)
    recarregar:SetPoint("BOTTOMLEFT", 16, 12)
    recarregar:SetText(L.RECARREGAR)
    recarregar:SetScript("OnClick", ReloadUI)

    local fechar = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    fechar:SetSize(100, 24)
    fechar:SetPoint("BOTTOMRIGHT", -16, 12)
    fechar:SetText(L.FECHAR)
    fechar:SetScript("OnClick", function() f:Hide() end)

    function f:Atualizar()
        self.cbLigado:SetChecked(db.enabled)
        self.cbNpcs:SetChecked(db.npcs)
        self.cbItens:SetChecked(db.itens)
        self.cbHab:SetChecked(db.habilidades)
        self.cbMissoes:SetChecked(db.titulos)
        for _, cb in ipairs(self.cbAreas) do
            cb:SetChecked(db.areas[cb.chave] ~= false)
            cb:SetEnabled(db.enabled and true or false)
            cb.rotulo:SetFontObject(db.enabled and "GameFontHighlight" or "GameFontDisable")
        end
        local st = ns.Status()
        local q
        if not st.questieCarregado then q = "|cff999999" .. L.NAO_INSTALADO .. "|r"
        elseif st.questieOk then q = "|cff33ff33" .. format(L.INTEGRADO, st.linhasQuestie) .. "|r"
        else q = "|cffffcc00" .. L.AGUARDANDO .. "|r" end
        local off = "|cff999999" .. L.DESLIGADO .. "|r"
        local hab = ns.HabStatus and ns.HabStatus() or { total = 0 }
        self.status:SetText(
            L.ADDON .. ": " .. (st.ligado and ("|cff33ff33" .. L.LIGADO .. "|r") or ("|cffff3333" .. L.DESLIGADO .. "|r")) ..
            "\n" .. L.LUGARES_N .. ": " .. st.lugares ..
            "\n" .. L.NPCS_N .. ": " .. (db.npcs and st.npcs or off) ..
            "\n" .. L.ITENS_N .. ": " .. (db.itens and st.itens or off) ..
            "\n" .. L.MISSOES_N .. ": " .. (db.titulos and st.missoes or off) ..
            "\n" .. L.HABILIDADES_N .. ": " .. (db.habilidades and (hab.pronto and hab.total or "...") or off) ..
            "\n" .. L.QUESTIE .. ": " .. q ..
            "\n" .. L.MODO_ABR .. ": " .. (st.global and ("|cff33ff33" .. format(L.ATIVO, st.globalTrocas) .. "|r") or ("|cffff3333" .. L.INATIVO .. "|r")) ..
            "   |cff999999v" .. (ns.VERSAO or "?") .. " · " .. ns.LOCALE .. "|r")
        if #st.erros > 0 then
            self.erros:SetText(L.ERROS .. "\n" .. table.concat(st.erros, "\n"))
        else
            self.erros:SetText("")
        end
        self.testar()
    end

    -- mantém o status vivo enquanto a janela está aberta
    local t = 0
    f:SetScript("OnUpdate", function(self, dt)
        t = t + dt
        if t > 1 then t = 0; self:Atualizar() end
    end)
    f:SetScript("OnShow", function(self) self:Atualizar() end)
    return f
end

function ns.AbrirJanela()
    janela = janela or construir()
    if janela:IsShown() then janela:Hide() else janela:Show() end
end

-- Entrada em Opções > AddOns, com um botão que abre a janela
local function registrarNasOpcoes()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local painel = CreateFrame("Frame")
    local t = texto(painel, "GameFontNormalLarge", "Azeroth Original")
    t:SetPoint("TOPLEFT", 16, -16)
    local d = texto(painel, "GameFontHighlight",
        L.PAINEL_DESC)
    d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
    local b = CreateFrame("Button", nil, painel, "UIPanelButtonTemplate")
    b:SetSize(160, 26)
    b:SetPoint("TOPLEFT", d, "BOTTOMLEFT", 0, -12)
    b:SetText(L.ABRIR)
    b:SetScript("OnClick", function()
        if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
        ns.AbrirJanela()
    end)
    local cat = Settings.RegisterCanvasLayoutCategory(painel, "Azeroth Original")
    Settings.RegisterAddOnCategory(cat)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function() pcall(registrarNasOpcoes) end)
