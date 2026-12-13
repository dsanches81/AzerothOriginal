#!/usr/bin/env python3
"""
Gera o Data_<idioma>.lua do addon Azeroth Original cruzando os nomes de lugares
do jogo em inglês (enUS) e no idioma escolhido (tabelas AreaTable, Map e UiMap),
pelo mesmo ID.

Uso:
    python gerar_dados.py                      # português (ptBR), baixa do wago.tools
    python gerar_dados.py --locale esES        # espanhol da Espanha
    python gerar_dados.py --locale esMX        # espanhol da América Latina
    python gerar_dados.py --pasta csv          # usa CSVs já baixados à mão

No modo --pasta, salve os arquivos com estes nomes (exemplo para ptBR):
    AreaTable.enUS.csv  AreaTable.ptBR.csv
    Map.enUS.csv        Map.ptBR.csv
    UiMap.enUS.csv      UiMap.ptBR.csv
(no wago.tools: abra a tabela, escolha o idioma e clique em "Download CSV")

Só usa a biblioteca padrão do Python.
"""
import argparse, collections, csv, io, os, sys, urllib.request

TABELAS = ["AreaTable", "Map", "UiMap", "Faction"]   # Faction: reputações ("Irmandade do Cavalo")
EXTRA = ""  # ex.: "&build=1.60.1.12345" para puxar de um build específico
URL = "https://wago.tools/db2/{tabela}/csv?locale={loc}{extra}"
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
IDIOMA_DO_LOCALE = {"ptBR": "pt", "esES": "es", "esMX": "es"}

# Palavras/frases comuns demais para trocar sozinhas (geram falso positivo).
# Edite à vontade; para ajustes finos use também Config.lua no jogo.
GENERICOS_PT = {
    # facções com nome de palavra comum
    "Clássico", "Criação", "Guilda", "Outrora",
    "Lar", "Casa", "Porto", "Ponte", "Torre", "Mina", "Vale", "Lago", "Forte",
    "Caverna", "Floresta", "Templo", "Ruínas", "Cemitério", "Estábulo",
    "Estábulos", "Taverna", "Estalagem", "Ferraria", "Banco", "Arena", "Prisão",
    "Ninho", "Jardim", "Fazenda", "Mercado", "Praça", "Cripta", "Covil",
    "Acampamento", "Posto", "Cais", "Doca", "Docas", "Farol", "Moinho",
    "Serraria", "Biblioteca", "Catedral", "Capela", "Igreja", "Quartel",
    "Muralha", "Portão", "Fortaleza", "Cidadela", "Abismo", "Ilha", "Costa",
    "Praia", "Colina", "Colinas", "Montanha", "Planalto", "Pântano", "Deserto",
    "Bosque", "Clareira", "Gruta", "Túnel", "Túneis", "Esgoto", "Esgotos",
    "Celeiro", "Oficina", "Laboratório", "Santuário", "Altar", "Trono",
    "Câmara", "Salão", "Pátio", "Jardins", "Ruína", "Base", "Oásis",
    "Mosteiro", "Estrada", "Passagem", "Caminho", "Encruzilhada", "Vila",
    "Aldeia", "Cidade", "Rio", "Mar", "Oceano", "Cachoeira", "Fonte",
    "Poço", "Tumba", "Túmulo", "Mausoléu", "Ossuário", "Torreão",
    "Casa de Leilões", "Banco Real", "Taverna", "Arena", "Ateliê",
}
GENERICOS_ES = {
    # facciones con nombre de palabra común
    "Clásicas", "Fabricación", "Hermandad", "Embalse", "Panal", "Errantes",
    "Hogar", "Casa", "Puerto", "Puente", "Torre", "Mina", "Valle", "Lago", "Fuerte",
    "Cueva", "Caverna", "Bosque", "Templo", "Ruinas", "Cementerio", "Establo",
    "Establos", "Taberna", "Posada", "Herrería", "Banco", "Arena", "Prisión",
    "Nido", "Jardín", "Granja", "Mercado", "Plaza", "Cripta", "Guarida",
    "Campamento", "Puesto", "Muelle", "Muelles", "Faro", "Molino", "Aserradero",
    "Biblioteca", "Catedral", "Capilla", "Iglesia", "Cuartel", "Muralla",
    "Puerta", "Fortaleza", "Ciudadela", "Abismo", "Isla", "Costa", "Playa",
    "Colina", "Colinas", "Montaña", "Meseta", "Pantano", "Desierto", "Claro",
    "Gruta", "Túnel", "Túneles", "Alcantarilla", "Alcantarillas", "Granero",
    "Taller", "Laboratorio", "Santuario", "Altar", "Trono", "Cámara", "Salón",
    "Patio", "Jardines", "Ruina", "Base", "Oasis", "Monasterio", "Camino",
    "Encrucijada", "Pueblo", "Aldea", "Ciudad", "Río", "Mar", "Océano",
    "Cascada", "Fuente", "Pozo", "Tumba", "Mausoleo", "Osario", "Torreón",
    "Casa de subastas", "Banco Real", "Albergue",
}
GENERICOS_POR_IDIOMA = {"pt": GENERICOS_PT, "es": GENERICOS_ES}
GENERICOS = GENERICOS_PT


def definir_idioma(locale):
    """Escolhe a lista de palavras genéricas do idioma (usada por valido())."""
    global GENERICOS
    GENERICOS = GENERICOS_POR_IDIOMA.get(IDIOMA_DO_LOCALE.get(locale, ""), set())
LIXO = ("UNUSED", "DNT", "[", "TEST", "Test ", "Dev ", "(old)", "OLD ")


def ler_csv(texto):
    return list(csv.DictReader(io.StringIO(texto)))


def baixar(tabela, loc):
    url = URL.format(tabela=tabela, loc=loc, extra=EXTRA)
    req = urllib.request.Request(url, headers={"User-Agent": "AzerothOriginal-gerador/1.0"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read().decode("utf-8-sig")


def carregar(tabela, loc, pasta):
    if pasta:
        with open(os.path.join(pasta, f"{tabela}.{loc}.csv"), encoding="utf-8-sig") as f:
            return ler_csv(f.read())
    print(f"  baixando {tabela} ({loc})...")
    return ler_csv(baixar(tabela, loc))


def coluna_nome(linhas):
    cols = list(linhas[0].keys())
    for c in cols:
        if c.endswith("_lang") and "Name" in c:
            return c
    for c in cols:
        if c.endswith("_lang"):
            return c
    raise SystemExit(f"Não achei coluna de nome (_lang). Colunas: {cols}")


def coluna_id(linhas):
    for c in linhas[0].keys():
        if c.lower() == "id":
            return c
    return list(linhas[0].keys())[0]


def so_reputacoes(tabela, linhas):
    """Faction também guarda grupos internos de criaturas ("Azul", "Demônio",
    "Gigante"): fica só com as facções que têm reputação (ReputationIndex >= 0)."""
    if tabela != "Faction" or not linhas or "ReputationIndex" not in linhas[0]:
        return linhas
    def rep(l):
        try:
            return int(l.get("ReputationIndex") or -1) >= 0
        except ValueError:
            return False
    return [l for l in linhas if rep(l)]


def mapear(linhas):
    cid, cnome = coluna_id(linhas), coluna_nome(linhas)
    return {l[cid]: (l[cnome] or "").strip() for l in linhas}


def valido(pt, en):
    if not pt or not en or pt == en:
        return False
    if len(pt) < 4 or not pt[0].isupper():
        return False
    if any(x in en for x in LIXO) or any(x in pt for x in LIXO) or en.startswith("zz") or pt.startswith("zz"):
        return False
    if pt in GENERICOS:
        return False
    if any(ch.isdigit() for ch in pt + en):            # Guilnéas3, Testing02...
        return False
    if any(x in en for x in ("EnvArt", "Phase", "Testing", "Sub zone")):
        return False
    if " " not in pt and any(ch.isupper() for ch in pt[1:]) and "'" not in pt and "-" not in pt:
        return False                                    # VelhaAltaforja, AreadefuntaDe...
    if pt.isupper():                                    # AVIN, MEGAMINA
        return False
    return True


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pasta", help="pasta com os CSVs baixados à mão")
    ap.add_argument("--locale", default="ptBR", help="idioma do jogo: ptBR, esES, esMX (padrão ptBR)")
    ap.add_argument("--saida", help="arquivo de saída (padrão: Data_<locale>.lua na raiz do addon)")
    ap.add_argument("--build", help="build do wago.tools (padrão: o mais recente do Retail)")
    ap.add_argument("--forever", help="junta também as tabelas do Forever: build (1.60.x.xxxxx) ou 'auto' "
                                      "(áreas exclusivas do Forever, como as de Riverglades)")
    args = ap.parse_args()
    loc = args.locale
    definir_idioma(loc)
    saida = args.saida or os.path.join(RAIZ, f"Data_{loc}.lua")
    global EXTRA
    builds = [args.build]
    if args.forever:
        bf = args.forever
        if bf == "auto":
            import gerar_habilidades
            bf = gerar_habilidades.achar_classic()
        if bf:
            builds.append(bf)

    votos = collections.defaultdict(collections.Counter)
    nomes_iguais = set()   # nomes idênticos nos dois idiomas ("Loch Modan"): protegidos contra trocas parciais
    for ib, b in enumerate(builds):
      # empate entre Retail e Forever: vence o Retail (primeiro build), como antes
      peso = 1.0 if ib == 0 else 0.999
      EXTRA = "&build=" + b if b else ""
      print(f"  build: {b or 'mais recente'}")
      for t in TABELAS:
          try:
              en = mapear(so_reputacoes(t, carregar(t, "enUS", args.pasta)))
              pt = mapear(so_reputacoes(t, carregar(t, loc, args.pasta)))
          except Exception as e:
              print(f"  aviso: pulei {t}: {e}")
              continue
          iguais = sum(1 for k in pt if k in en and pt[k] == en[k])
          if pt and iguais / len(pt) > 0.9:
              sys.exit(f"{t}: {loc} e enUS vieram quase idênticos; o idioma não foi aplicado no download.")
          for k, nome_pt in pt.items():
              nome_en = en.get(k)
              if nome_pt and nome_pt == nome_en and len(nome_pt) >= 4 and " " in nome_pt \
                      and not any(ch.isdigit() for ch in nome_pt) and not any(x in nome_pt for x in LIXO):
                  nomes_iguais.add(nome_pt)
              if valido(nome_pt, nome_en):
                  # facção perde empate para lugar ("Guilnéas": Gilneas City, não a facção Gilneas)
                  votos[nome_pt][nome_en] += peso * (0.5 if t == "Faction" else 1.0)

    final, conflitos = {}, []
    for nome_pt, c in votos.items():
        (melhor, n1), *resto = c.most_common()
        if resto and resto[0][1] == n1:
            conflitos.append((nome_pt, dict(c)))
            continue
        final[nome_pt] = melhor

    if not final:
        sys.exit("Nenhum nome gerado. Verifique os downloads/CSVs.")

    with open(saida, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"-- ARQUIVO GERADO por tools/gerar_dados.py ({loc}). Não edite; use Config.lua.\n")
        f.write(f"local _, ns = ...\nif GetLocale() ~= {lua_str(loc)} then return end\nns.data = {{\n")
        for k in sorted(final):
            f.write(f"    [{lua_str(k)}] = {lua_str(final[k])},\n")
        f.write("}\n")
        f.write("ns.iguais = {\n")
        for k in sorted(nomes_iguais):
            f.write(f"    {lua_str(k)},\n")
        f.write("}\n")

    print(f"OK ({loc}): {len(final)} nomes gravados em {os.path.normpath(saida)}")
    if conflitos:
        print(f"{len(conflitos)} nomes ambíguos ignorados (mesmo nome traduzido, originais diferentes), ex.:")
        for nome, c in conflitos[:10]:
            print(f"   {nome}: {c}")


if __name__ == "__main__":
    main()
