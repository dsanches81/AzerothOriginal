-- Ajustes manuais e regras de língua. Este arquivo NÃO é sobrescrito pelos geradores.
local _, ns = ...

----------------------------------------------------------------------
-- Correções e pares extras, por idioma do jogo:
--   ["nome no idioma do jogo"] = "nome original"
----------------------------------------------------------------------
local EXTRA = {
    ptBR = {
        ["Ventobravo"] = "Stormwind",   -- o gerador escolhe "Stormwind City"
    },
    esES = {
        ["Ventormenta"] = "Stormwind",
    },
    esMX = {
        ["Ventormenta"] = "Stormwind",
    },
}

----------------------------------------------------------------------
-- Regras de cada língua
--   artigos : artigos que podem iniciar um nome ("A Vila de Brisabela", "La Ciudad...")
--   preps   : palavras antes do nome que dispensam o "The" do inglês
--             ("as Terras Agrestes" -> "as Hinterlands", não "as The Hinterlands")
--   ignorar : palavras comuns que também são nome de subzona: nunca são trocadas
----------------------------------------------------------------------
local REGRAS = {
    pt = {
        artigos = { "O", "A", "Os", "As" },
        preps = "o a os as no na nos nas do da dos das ao aos pelo pela pelos pelas num numa à às",
        ignorar = {
            "Abrigo", "Alvorada", "Anoitecer", "Bazar", "Bastião", "Cascatas",
            "Catacumbas", "Cocheiras", "Coliseu", "Colmeia", "Confins", "Continente",
            "Desalento", "Despensa", "Elevador", "Estaleiro", "Estufa",
            "Eternidade", "Familiares", "Fogueira", "Fosso", "Furnas", "Fórum",
            "Guarnição", "Ilhas", "Imersões", "Incubadora", "Inferno", "Junção",
            "Labirinto", "Malogro", "Minas", "Mirante", "Mortífero", "Naufrágio",
            "Necrópole", "Nove", "Ossário", "Pedreira", "Penúria", "Perfídia",
            "Pestilência", "Precipício", "Prefeitura", "Promontório", "Protótipo",
            "Pórtico", "Quadra", "Refinaria", "Refúgio", "Reserva", "Retiro", "Serra",
            "Sucataria", "Subárea", "Testando", "Tocas", "Triunfo",
            "Loch",   -- subzona "The Loch"; sem isso "Loch Modan" vira "The Loch Modan"
            -- categorias do rastreador do Questie e palavras comuns da lista dele
            "Cenários", "Classe", "Eventos", "Instância", "Masmorras", "Profissões",
            "Torneio", "Oficina", "Docas", "Desembarque", "Algures",
            -- facções que aparecem o tempo todo no texto: ficam em português
            "Aliança", "Horda",
        },
    },
    es = {
        artigos = { "El", "La", "Los", "Las" },
        preps = "el la los las del al de en a por con un una unos unas hacia hasta desde sobre",
        ignorar = {
            "Abrigo", "Albergue", "Alborada", "Amparo", "Anochecer", "Bazar", "Bastión",
            "Cascadas", "Catacumbas", "Cocheras", "Coliseo", "Colmena", "Confines",
            "Continente", "Desaliento", "Despensa", "Elevador", "Yermos", "Astillero",
            "Invernadero", "Eternidad", "Familiares", "Hoguera", "Foso", "Hornos",
            "Foro", "Guarnición", "Islas", "Incubadora", "Infierno", "Unión",
            "Laberinto", "Minas", "Mirador", "Naufragio", "Necrópolis", "Nueve",
            "Osario", "Cantera", "Penuria", "Perfidia", "Pestilencia", "Precipicio",
            "Promontorio", "Prototipo", "Pórtico", "Refinería", "Refugio", "Reserva",
            "Retiro", "Sierra", "Chatarrería", "Subárea", "Triunfo", "Hogar",
            "Loch",
            -- categorias del rastreador de Questie y palabras comunes de su lista
            "Clase", "Eventos", "Mazmorras", "Calabozos", "Profesiones", "Torneo",
            "Subzona", "Estancia", "Desembarco", "Templanza", "Cantera", "Muelles",
            "Puerta", "Refinería", "Taller", "Camposanto", "Gestas", "Instancia",
            "Escenarios",
            -- facciones que aparecen todo el tiempo en el texto: se quedan en español
            "Alianza", "Horda",
        },
    },
}

----------------------------------------------------------------------
-- Aplica as regras do idioma do jogo
----------------------------------------------------------------------
local regras = REGRAS[ns.IDIOMA or ""] or { artigos = {}, preps = "", ignorar = {} }

ns.extra = EXTRA[ns.LOCALE] or {}

ns.ARTIGOS = {}
for _, a in ipairs(regras.artigos) do ns.ARTIGOS[a] = true end

ns.PREPS = {}
for w in regras.preps:gmatch("%S+") do ns.PREPS[w] = true end

ns.ignorar = {}
for _, n in ipairs(regras.ignorar) do ns.ignorar[n] = true end
