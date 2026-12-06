#!/usr/bin/env python3
"""
Gera o módulo AzerothOriginal_Retail (DataRetail_<idioma>.lua): nomes do WoW
Retail no idioma escolhido -> inglês, tirados das tabelas do jogo no wago.tools.

  lugares  AreaTable, Map, UiMap          (zonas e subzonas)
  itens    ItemSparse  (coluna Display)   (todos os itens do jogo)
  npcs     Creature    (coluna Name)      (se a tabela existir com nomes)

O módulo é LoadOnDemand: o Azeroth Original só o carrega no Retail, e só quando
o jogador liga nomes de NPCs ou de itens. Assim o Forever e quem não usa essas
opções não gastam memória com ele.

Uso:
    python gerar_retail.py                     # ptBR, build mais recente do Retail
    python gerar_retail.py --locale esES       # espanhol (Espanha)
    python gerar_retail.py --locale esMX       # espanhol (América Latina)
    python gerar_retail.py --build 12.1.5.70961
    python gerar_retail.py --pasta csv         # CSVs baixados à mão: <Tabela>.<enUS|locale>.csv

Só usa a biblioteca padrão do Python.
"""
import argparse, collections, csv, io, os, re, sys, urllib.request

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import gerar_dados as gd  # reaproveita filtros de lugares (GENERICOS, LIXO, valido)

PASTA_MODULO = os.path.join(AQUI, "..", "AzerothOriginal_Retail")
URL = "https://wago.tools/db2/{tabela}/csv?locale={loc}{extra}"

# tabela -> coluna com o nome (None = descobrir sozinho)
LUGARES = {"AreaTable": "AreaName_lang", "Map": "MapName_lang", "UiMap": "Name_lang"}
ITENS = {"ItemSparse": "Display_lang"}
NPCS = {"Creature": "Name_lang"}

LIXO_EXTRA = ("(", "[", "<", "DND", "DNT", "Only GM", "UNUSED", "TEST", "Test ",
              "Trigger", "Bunny", "Invisible", "Deprecated", "OLD", "Monster -", "PH ", "[PH]")


def baixar(tabela, loc, extra, tentativas=3):
    url = URL.format(tabela=tabela, loc=loc, extra=extra)
    for n in range(1, tentativas + 1):
        print(f"  baixando {tabela} ({loc})" + (f", tentativa {n}" if n > 1 else "") + "...")
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "AzerothOriginal-gerador/1.0"})
            with urllib.request.urlopen(req, timeout=600) as r:
                esperado = r.headers.get("Content-Length")
                dados = r.read()
            if esperado and len(dados) < int(esperado):
                raise IOError(f"download incompleto ({len(dados)} de {esperado} bytes)")
            return dados.decode("utf-8-sig")
        except Exception as e:
            print(f"    falhou: {e}")
            if n == tentativas:
                raise


BRUTO = {}   # (tabela, loc) -> texto baixado, para diagnóstico


def carregar(tabela, loc, pasta, extra):
    if pasta:
        p = os.path.join(pasta, f"{tabela}.{loc}.csv")
        if not os.path.exists(p):
            return None
        with open(p, encoding="utf-8-sig") as f:
            texto = f.read()
    else:
        try:
            texto = baixar(tabela, loc, extra)
        except Exception as e:
            print(f"  aviso: não consegui baixar {tabela} ({loc}): {e}")
            return None
    BRUTO[(tabela, loc)] = texto
    return csv.DictReader(io.StringIO(texto))


def mapear(leitor, coluna):
    if leitor is None:
        return None
    cols = leitor.fieldnames or []
    cid = next((c for c in cols if c.lower() == "id"), cols[0] if cols else None)
    if coluna not in cols:
        alt = [c for c in cols if c.endswith("_lang")]
        if not alt:
            print(f"  aviso: tabela sem coluna de nome. Colunas: {cols[:12]}")
            return None
        coluna = next((c for c in alt if "Name" in c or "Display" in c), alt[0])
    return {l[cid]: (l.get(coluna) or "").strip() for l in leitor}


def cruzar(en, pt, valido_fn):
    votos = collections.defaultdict(collections.Counter)
    iguais = set()
    for k, nome_pt in pt.items():
        nome_en = en.get(k)
        if not nome_en or not nome_pt:
            continue
        if nome_pt == nome_en and " " in nome_pt and not any(x in nome_pt for x in LIXO_EXTRA):
            iguais.add(nome_pt)
        if valido_fn(nome_pt, nome_en):
            votos[nome_pt][nome_en] += 1
    final, iguais_ok = {}, iguais
    for nome_pt, c in votos.items():
        maior = max(c.values())
        final[nome_pt] = sorted(n for n, v in c.items() if v == maior)[0]
    return final, iguais_ok


def valido_entidade(pt, en):
    if not pt or not en or pt == en or len(pt) < 4 or not pt[0].isupper():
        return False
    if re.match(r"^[A-Z]{2,3}'[A-Z]", pt):      # AD'Arc, AD'Esc: criaturas internas de teste
        return False
    if any(x in pt or x in en for x in LIXO_EXTRA) or pt.startswith("zz") or en.startswith("zz"):
        return False
    return not any(ch.isdigit() for ch in pt + en)


ACEITAR_PARCIAL = False


def gerar(tabelas, pasta, extra, valido_fn, rotulo, loc):
    total_en, total_pt = {}, {}
    final, iguais = {}, set()
    for tabela, coluna in tabelas.items():
        en = mapear(carregar(tabela, "enUS", pasta, extra), coluna)
        pt = mapear(carregar(tabela, loc, pasta, extra), coluna)
        if not en or not pt:
            print(f"  {rotulo}: tabela {tabela} indisponível, pulando.")
            continue
        # proteção contra download cortado: o idioma tem que ter ~ as mesmas linhas do inglês
        if len(pt) < 0.95 * len(en) and ACEITAR_PARCIAL:
            print(f"  AVISO: {tabela} em {loc} tem só {len(pt)} linhas, contra {len(en)} em inglês. "
                  f"Usando o que veio (--aceitar-parcial).")
        elif len(pt) < 0.95 * len(en):
            pasta_diag = os.path.join(AQUI, "csv")
            os.makedirs(pasta_diag, exist_ok=True)
            for l in ("enUS", loc):
                texto = BRUTO.get((tabela, l))
                if texto is not None:
                    with open(os.path.join(pasta_diag, f"{tabela}.{l}.csv"), "w", encoding="utf-8", newline="") as f:
                        f.write(texto)
            linhas_brutas = BRUTO.get((tabela, loc), "").count("\n")
            sys.exit(f"ERRO: {tabela} em {loc} veio com {len(pt)} linhas lidas ({linhas_brutas} linhas no arquivo), "
                     f"contra {len(en)} em inglês. Nada foi gravado.\n"
                     f"Os arquivos baixados ficaram em tools/csv/ para diagnóstico.\n"
                     f"Se a fonte estiver mesmo incompleta, tente outro build (--build) ou use --aceitar-parcial.")
        mesmos = sum(1 for k in pt if k in en and pt[k] == en[k] and pt[k])
        if mesmos / max(1, len(pt)) > 0.9:
            print(f"  {rotulo}: {tabela} veio igual em enUS e {loc} (idioma não aplicado ou sem tradução), pulando.")
            continue
        f, i = cruzar(en, pt, valido_fn)
        for k, v in f.items():
            final.setdefault(k, v)
        iguais |= i
        print(f"  {rotulo}: {tabela} -> {len(f)} nomes")
    return final, iguais


def lua_str(s):
    return gd.lua_str(s)


def escrever(f, nome, mapa):
    f.write(f"    {nome} = {{\n")
    for k in sorted(mapa):
        f.write(f"        [{lua_str(k)}] = {lua_str(mapa[k])},\n")
    f.write("    },\n")


def escrever_lista(f, nome, lista):
    f.write(f"    {nome} = {{\n")
    for k in sorted(lista):
        f.write(f"        {lua_str(k)},\n")
    f.write("    },\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pasta", help="pasta com CSVs baixados à mão (<Tabela>.<enUS|ptBR>.csv)")
    ap.add_argument("--build", help="build do wago.tools (padrão: o mais recente)")
    ap.add_argument("--locale", default="ptBR", help="idioma: ptBR, esES, esMX (padrão ptBR)")
    ap.add_argument("--aceitar-parcial", action="store_true",
                    help="grava mesmo se uma tabela vier com bem menos linhas que o inglês (fonte incompleta)")
    ap.add_argument("--saida", help="arquivo de saída (padrão: AzerothOriginal_Retail/DataRetail_<locale>.lua)")
    args = ap.parse_args()
    loc = args.locale
    global ACEITAR_PARCIAL
    ACEITAR_PARCIAL = args.aceitar_parcial
    gd.definir_idioma(loc)
    extra = "&build=" + args.build if args.build else ""
    saida = args.saida or os.path.join(PASTA_MODULO, f"DataRetail_{loc}.lua")

    lugares, lugaresIguais = gerar(LUGARES, args.pasta, extra, gd.valido, "lugares", loc)
    itens, itensIguais = gerar(ITENS, args.pasta, extra, valido_entidade, "itens", loc)
    npcs, npcsIguais = gerar(NPCS, args.pasta, extra, valido_entidade, "npcs", loc)

    if not (lugares or itens or npcs):
        sys.exit("Nada foi gerado. Verifique a conexão ou os CSVs.")

    os.makedirs(os.path.dirname(os.path.abspath(saida)), exist_ok=True)
    with open(saida, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"-- ARQUIVO GERADO por tools/gerar_retail.py ({loc}, dados do jogo via wago.tools). Não edite.\n")
        f.write(f"if GetLocale() ~= {lua_str(loc)} then return end\n")
        f.write("AzerothOriginalRetailData = {\n")
        f.write(f"    build = {lua_str(args.build or 'mais recente')},\n")
        escrever(f, "lugares", lugares)
        escrever_lista(f, "lugaresIguais", lugaresIguais)
        escrever(f, "itens", itens)
        escrever_lista(f, "itensIguais", itensIguais)
        escrever(f, "npcs", npcs)
        escrever_lista(f, "npcsIguais", npcsIguais)
        f.write("}\n")

    tam = os.path.getsize(saida) / 1e6
    print(f"OK ({loc}): {len(lugares)} lugares, {len(itens)} itens, {len(npcs)} NPCs -> "
          f"{os.path.normpath(saida)} ({tam:.1f} MB)")
    if not npcs:
        print("Aviso: sem nomes de NPC do Retail (a tabela Creature não trouxe nomes). "
              "No Retail, o addon continua usando os NPCs clássicos do Forever.")


if __name__ == "__main__":
    main()
