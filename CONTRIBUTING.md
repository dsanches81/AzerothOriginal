# Como contribuir

Toda ajuda é bem-vinda, principalmente de quem joga e encontra casos reais.

## Reportar um problema

Abra uma *issue* com:
- **A frase original** (em português, como apareceu no jogo) e como ficou depois do addon.
- **Onde apareceu**: missão, diálogo de NPC, Talking Head ou chat.
- Se tiver, um print.

Dica: `/nomes teste <frase>` mostra no chat como o addon trata um texto.

## Tipos de correção

| Problema | Onde corrigir |
|---|---|
| Palavra comum sendo trocada (falso positivo) | Adicione em `ignorar` no `Config.lua` |
| Nome faltando ou com o original errado | Adicione em `ns.extra` no `Config.lua` |
| Lixo nos dados gerados (entradas internas/teste) | Filtros em `tools/gerar_dados.py` (`valido()`) |
| Janela do jogo que não é traduzida | `Core.lua` (lista `alvos`, `RASTREADORES` e `instalarHooks`) |
| Nome de NPC errado | Corrija no QuestieDB (fonte) ou adicione em `ns.extra` no `Config.lua` |

**Não edite os arquivos `Data_*.lua`, `DataQuestie_*.lua` e `DataRetail_*.lua` à mão**: eles são gerados por `tools/gerar_dados.py` e `tools/gerar_questie.py` e sobrescritos a cada atualização.

Ao contribuir, você concorda em licenciar sua contribuição sob a GPLv3, a licença do projeto.

## Pull requests

1. Faça um fork e crie um branch (`git checkout -b corrige-nome-x`).
2. Teste no jogo com `/reload` e confira se não aparecem erros (recomendo o addon BugSack).
3. Descreva no PR o que mudou e um exemplo de frase antes/depois.

## Para mantenedores: atualizando os dados (a cada patch grande)

```
cd tools
python gerar_dados.py --locale ptBR --build <build> --forever auto   # lugares do Retail + os exclusivos do Forever; repita com esES e esMX
python gerar_questie.py --locale ptBR    # zonas do Questie, NPCs e itens (Questie/QuestieDB); repita com esES e esMX
python gerar_retail.py --locale ptBR --build <build>   # Retail: itens, NPCs e lugares -> AzerothOriginal_Retail/DataRetail_<locale>.lua; repita com esES e esMX
python gerar_habilidades.py --build <build> --antigo auto   # habilidades e talentos (Retail + números antigos do Classic Era para o Forever) -> DataHabilidades.lua
```

Os nomes de NPCs e as zonas do rastreador vêm dos projetos [Questie](https://github.com/Questie/Questie) e [QuestieDB](https://github.com/Questie/QuestieDB), que mantêm o Forever em inglês e pt-BR.

Precisa só de Python 3 (biblioteca padrão).

**Retail: use sempre o build exato** (`--build 12.1.5.70961`, por exemplo; o número aparece no canto da tela de login). Sem ele, o wago.tools pode entregar alguma tabela de uma versão antiga: em dezembro de 2026, os itens em esES vinham só até o Cataclysm. O gerador recusa gravar quando uma tabela vem bem menor que a em inglês. Se o download falhar, baixe os CSVs à mão no [wago.tools](https://wago.tools) e use `python gerar_dados.py --pasta <pasta>` (instruções no topo do script).

Depois de gerar, faça commit dos arquivos `Data_*.lua`, `DataQuestie_*.lua` e `DataRetail_*.lua`: eles vão dentro do pacote publicado, e os jogadores não precisam rodar nada.

## Adicionando um idioma novo

Os geradores aceitam qualquer idioma do jogo com `--locale` (ex.: `deDE`, `frFR`). Para o addon usar o idioma: inclua-o em `IDIOMAS` no `Locale.lua`, crie as regras de língua (artigos, preposições, palavras ignoradas) em `REGRAS` no `Config.lua`, liste os arquivos de dados no `.toc` e, se quiser, traduza os textos da janela em `Locale.lua`.
