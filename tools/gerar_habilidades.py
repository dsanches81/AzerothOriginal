#!/usr/bin/env python3
"""
Gera DataHabilidades.lua: ID da habilidade -> nome original em inglês.

Só precisa do inglês. O nome traduzido vem do próprio jogo (C_Spell.GetSpellName
no idioma do cliente), então um único arquivo serve para ptBR, esES e esMX, no
Retail e no Forever.

Fontes (wago.tools, enUS):
  SpellName           nome de cada habilidade
  SkillLineAbility    quais habilidades pertencem a classes, raças, armas etc.
                      (receitas de profissão ficam de fora)
  SpecializationSpells  habilidades de cada especialização (Afago da Morte...)
  ChrSpecialization   maestrias (Maestria: Escudo de Sangue)
  TraitDefinition     talentos do Retail
  Talent              talentos antigos (Forever)
  PvpTalent           talentos de JxJ do Retail
  ChrSpecialization   nomes das especializações (Fúria -> Fury)
  ChrClasses          nomes das classes (Cavaleiro da Morte -> Death Knight)
  TraitSubTree        árvores heroicas do Retail
  SkillLine           perícias e profissões (Forjar Runas -> Runeforging)

Para o Forever, que usa os números do jogo original (patentes, talentos
antigos) que o Retail apagou, use --antigo com um build do Classic Era (ou do
próprio Forever, se o wago.tools tiver). "--antigo auto" procura sozinho o build
mais recente do Classic Era e mostra os produtos encontrados. Essas habilidades
ficam numa tabela à parte, com prioridade menor que as do Retail.

Uso:
    python gerar_habilidades.py --build 12.1.5.70961 --antigo auto
    python gerar_habilidades.py --build 12.1.5.70961 --antigo 1.15.8.12345
    python gerar_habilidades.py --pasta csv     # CSVs baixados à mão: <Tabela>.enUS.csv

Só usa a biblioteca padrão do Python.
"""
import argparse, csv, io, json, os, re, sys, urllib.request

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import gerar_retail as gr

SAIDA = os.path.join(AQUI, "..", "DataHabilidades.lua")
IDIOMAS = ("ptBR", "esES", "esMX")
# tabelas de títulos: a primeira coluna é o nome em inglês; as outras são
# formas extras no idioma (masculino/feminino)
ROTULOS = {
    "ChrSpecialization": ("Name_lang", "FemaleName_lang"),
    "ChrClasses": ("Name_lang", "Name_male_lang", "Name_female_lang"),
    "TraitSubTree": ("Name_lang",),
    "SkillLine": ("DisplayName_lang",),   # Forjar Runas, profissões, armas
}
FONTES = ("SkillLineAbility", "SpecializationSpells", "ChrSpecialization", "TraitDefinition", "Talent", "PvpTalent")
COL_SPELL = re.compile(r"^(Spell|SpellID|MasterySpellID.*|SupercedesSpell|OverridesSpellID|VisibleSpellID|SpellRank.*|SpellRankID.*)$")
LIXO = gr.LIXO_EXTRA + ("Effect", "Visual", "Dummy", "Aura ", "Passive ", "Cosmetic", "QA ", "GM ")


def ler(tabela, pasta, extra):
    leitor = gr.carregar(tabela, "enUS", pasta, extra)
    if leitor is None:
        print(f"  {tabela}: indisponível, pulando.")
        return None, []
    linhas = list(leitor)
    return linhas, leitor.fieldnames or []


def valido(nome):
    if not nome or len(nome) < 3 or not nome[0].isupper():
        return False
    if any(ch.isdigit() for ch in nome):
        return False
    return not (any(x in nome for x in LIXO) or nome.startswith("zz"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pasta", help="pasta com CSVs baixados à mão (<Tabela>.enUS.csv)")
    ap.add_argument("--build", help="build do wago.tools (recomendado: o do Retail atual)")
    ap.add_argument("--antigo", help="build do Classic Era/Forever para os números antigos, ou 'auto'")
    ap.add_argument("--saida", default=SAIDA)
    args = ap.parse_args()
    extra = "&build=" + args.build if args.build else ""

    ids = coletar_ids(args.pasta, extra)
    if not ids:
        sys.exit("Nenhuma habilidade encontrada. Verifique a conexão ou os CSVs.")
    nomes = nomes_de(ids, args.pasta, extra)

    antigas = {}
    if args.antigo:
        b = achar_classic() if args.antigo == "auto" else args.antigo
        if b:
            print(f"  números antigos do build {b}:")
            ex = "&build=" + b
            ids_a = coletar_ids(None, ex)
            antigas = {i: n for i, n in nomes_de(ids_a, None, ex).items() if i not in nomes}

    gravar(args, nomes, antigas, extra)


def coletar_ids(pasta, extra):
    ids = set()
    for tabela in FONTES:
        linhas, cols = ler(tabela, pasta, extra)
        if not linhas:
            continue
        alvo = [c for c in cols if COL_SPELL.match(c)]
        receita = "TradeSkillCategoryID" in cols
        antes = len(ids)
        for l in linhas:
            if receita and (l.get("TradeSkillCategoryID") or "0") not in ("", "0"):
                continue          # receita de profissão
            for c in alvo:
                v = (l.get(c) or "").strip()
                if v.isdigit() and v != "0":
                    ids.add(int(v))
        print(f"  {tabela}: colunas {alvo} -> {len(ids) - antes} habilidades novas")
    return ids


def nomes_de(ids, pasta, extra):
    linhas, cols = ler("SpellName", pasta, extra)
    if not linhas:
        sys.exit("SpellName indisponível.")
    col_nome = "Name_lang" if "Name_lang" in cols else next(c for c in cols if c.endswith("_lang"))
    col_id = next((c for c in cols if c.lower() == "id"), cols[0])
    nomes = {}
    for l in linhas:
        try:
            i = int(l[col_id])
        except (TypeError, ValueError):
            continue
        n = (l.get(col_nome) or "").strip()
        if i in ids and valido(n):
            nomes[i] = n
    return nomes


def achar_classic():
    """Lista os builds do wago.tools e devolve o mais recente do Classic Era."""
    try:
        req = urllib.request.Request("https://wago.tools/api/builds",
                                     headers={"User-Agent": "AzerothOriginal-gerador/1.0"})
        with urllib.request.urlopen(req, timeout=60) as r:
            dados = json.loads(r.read().decode("utf-8"))
    except Exception as e:
        print(f"  aviso: não consegui listar os builds ({e}). Passe o build com --antigo 1.15.x.xxxxx")
        return None
    achados = {}

    def andar(o, produto=None):
        if isinstance(o, dict):
            p = o.get("product") or produto
            v = o.get("version")
            if isinstance(v, str) and re.match(r"^\d+\.\d+\.\d+\.\d+$", v) and p:
                achados.setdefault(p, []).append(v)
            for k, x in o.items():
                andar(x, k if str(k).startswith("wow") else p)
        elif isinstance(o, list):
            for x in o:
                andar(x, produto)
    andar(dados)

    def chave(v):
        return tuple(int(x) for x in v.split("."))
    print("  produtos no wago.tools:")
    for p in sorted(achados):
        print(f"    {p}: {max(achados[p], key=chave)}")
    for p in sorted(achados):
        if "forever" in p.lower() or p == "wowf":
            print(f"  -> usando o Forever ({p})")
            return max(achados[p], key=chave)
    era = achados.get("wow_classic_era")
    if era:
        print("  -> usando o Classic Era (wow_classic_era)")
        return max(era, key=chave)
    print("  aviso: Classic Era não encontrado. Passe o build com --antigo 1.15.x.xxxxx")
    return None


def gravar(args, nomes, antigas, extra):

    def tabela_de(tabela, loc):
        """ID -> lista de nomes (todas as colunas de nome) de uma tabela."""
        leitor = gr.carregar(tabela, loc, args.pasta, extra)
        if leitor is None:
            return {}
        cols = leitor.fieldnames or []
        col_id = next((c for c in cols if c.lower() == "id"), cols[0])
        cn = [c for c in ROTULOS[tabela] if c in cols]
        out = {}
        for l in leitor:
            if (l.get(col_id) or "").isdigit():
                out[int(l[col_id])] = [(l.get(c) or "").strip() for c in cn]
        return out

    specs = {i: v[0] for i, v in tabela_de("ChrSpecialization", "enUS").items()
             if v and valido(v[0]) and v[0] != "Initial"}
    # títulos (especializações, classes, árvores heroicas): nome local -> inglês,
    # direto, porque esses textos não são habilidades e no Forever não há
    # função para pegar o nome pelo ID
    rotulos = {loc: {} for loc in IDIOMAS}
    for tabela in ROTULOS:
        en = {i: v[0] for i, v in tabela_de(tabela, "enUS").items() if v and valido(v[0]) and v[0] != "Initial"}
        for loc in IDIOMAS:
            for i, nomes_loc in tabela_de(tabela, loc).items():
                if i not in en:
                    continue
                for n in nomes_loc:
                    if n and n != en[i]:
                        rotulos[loc].setdefault(n, en[i])

    with open(args.saida, "w", encoding="utf-8", newline="\n") as f:
        f.write("-- ARQUIVO GERADO por tools/gerar_habilidades.py (dados do jogo via wago.tools). Não edite.\n")
        f.write("-- ID da habilidade -> nome em inglês. O nome traduzido vem do próprio jogo.\n")
        f.write("local _, ns = ...\n")
        f.write(f"ns.habilidadesBuild = {gr.lua_str(args.build or 'mais recente')}\n")
        f.write("ns.habilidades = {\n")
        for i in sorted(nomes):
            f.write(f"[{i}]={gr.lua_str(nomes[i])},\n")
        f.write("}\n-- números antigos (Forever): prioridade menor\nns.habilidadesAntigas = {\n")
        for i in sorted(antigas):
            f.write(f"[{i}]={gr.lua_str(antigas[i])},\n")
        f.write("}\nns.especializacoes = {\n")
        for i in sorted(specs):
            f.write(f"[{i}]={gr.lua_str(specs[i])},\n")
        f.write("}\nns.rotulosLocais = {\n")
        for loc in IDIOMAS:
            f.write(f"    {loc} = {{\n")
            for n in sorted(rotulos[loc]):
                f.write(f"        [{gr.lua_str(n)}] = {gr.lua_str(rotulos[loc][n])},\n")
            f.write("    },\n")
        f.write("}\n")
    tam = os.path.getsize(args.saida) / 1e6
    print(f"OK: {len(nomes)} habilidades + {len(antigas)} antigas, {len(specs)} especializações, {len(rotulos['ptBR'])} títulos (ptBR) -> "
          f"{os.path.normpath(args.saida)} ({tam:.1f} MB)")


if __name__ == "__main__":
    main()
