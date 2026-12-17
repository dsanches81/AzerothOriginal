# Changelog

## v1.6.0
- Nova opção: nomes de **missões** em inglês (desligada por padrão). "Um barco para a Angra do Butim" vira "Passage to Booty Bay", "PROCURA-SE: Barão Vardus" vira "WANTED: Baron Vardus". Vale para o registro de missões, o rastreador e o chat. Cerca de 4.100 missões por idioma, do Questie: todas no Forever; no Retail, só as antigas.
- Novo comando `/azo missoes on|off`.
- Dados de NPCs e itens do Questie atualizados.

## v1.5.3
- Lugares exclusivos do Forever (ex.: Sendas do Rio/Riverglades, Bastilha de Ermoforte/Farholde Keep) agora vêm das tabelas do próprio Forever, além das do Retail: cerca de 170 nomes a mais por idioma.
- Nomes de **facções e reputações** em inglês. Corrige trocas pela metade como "Irmandade do Horse" quando os nomes de NPCs estão ligados. "Aliança"/"Horda" (e "Alianza"/"Horda") continuam no idioma do jogo.

## v1.5.2
- Corrigido: "Ermos" (Badlands) e "Amparo" (Hearthglen) ficavam em português, porque estavam na lista de palavras comuns que nunca são trocadas.

## v1.5.1
- Interface do Retail atualizada para o 12.1.7 (120107): o addon não aparece mais como desatualizado.

## v1.5.0
- **Busca com nomes em inglês:** nas caixas de busca (grimório, talentos, bolsas, banco, leilão, profissões), um nome em inglês, inteiro ou um pedaço que só combine com um nome, é trocado pelo nome do jogo, para a busca encontrar. Vale também para links colados. Só com nomes de itens ou habilidades ligados.
- Corrigido: nomes com "zz" no meio eram descartados como criaturas de teste (Mebok Mizzyrix, Hazzali, Razzashi, Alzzin...). Cerca de 150 NPCs a mais por idioma no Forever. O módulo do Retail, os lugares e as habilidades também foram gerados de novo com a correção.

## v1.4.0
- Nova opção: nomes de **habilidades, talentos e especializações** em inglês (desligada por padrão). Vale para o livro de habilidades, talentos, treinadores e o título das tooltips de habilidade. Só troca quando o texto inteiro é o nome, nunca no meio de frases, e não mexe na barra de conjuração nem no log de combate.
- Um único arquivo de dados (só os nomes em inglês) serve para todos os idiomas: o nome traduzido vem do próprio jogo. No Forever, os talentos, patentes e habilidades exclusivas vêm dos dados do próprio Forever.
- Tooltips de habilidade não trocam mais só um pedaço do título (ex.: "Fé Inabalável" virava "Fé Dauntless" com NPCs ou itens ligados).
- Novo comando `/azo habilidades on|off`.

## v1.3.0
- **Espanhol** (esES e esMX): o addon agora detecta o idioma do jogo e carrega só os dados e as regras daquela língua. Janela e mensagens em português, espanhol ou inglês.
- Suporte ao **Retail** (Midnight 12.1.5), além do WoW: Forever, no mesmo pacote.
- Novo módulo **Azeroth Original - Retail Data**, carregado só no Retail e só quando NPCs ou itens estão ligados.
- Nomes originais em inglês nunca são trocados de novo (evita encadeamentos raros como "Loh'ro" → "Loro" → "Parrot").
- Categorias do rastreador do Questie ("Masmorras", "Eventos", "Mazmorras"...) não são mais trocadas por engano.

## v1.2.0
- Nova opção: nomes de **itens** em inglês (desligada por padrão), com mais de 16 mil itens do Forever.
- Nomes em CAIXA ALTA também são reconhecidos ("VILA D'OURO" → "GOLDSHIRE").
- Novo comando `/azo mapa` para diagnóstico do mapa.

## v1.1.1
- Correção: textos "lacrados" pelo jogo (secret values) geravam erros repetidos com o EllesmereUI.
- Mensagens do sistema no chat ("Você descobriu Monte Corvo", Defesa Local) agora são traduzidas.
- Nomes de NPC de uma palavra só agora são trocados em nameplates e tooltips.
- README com a seção de limitações.

## v1.1.0
- Janela de opções (`/azo`) com liga/desliga por área e teste de frases.
- Modo abrangente: troca nomes em textos de outros addons (EllesmereUI, minimapas, rastreadores).
- Integração com o Questie (zonas do rastreador) e nomes de **NPCs** opcionais.
- Mapas, minimapa, aviso de zona e tooltips.

## v1.0.0
- Primeira versão: nomes de lugares originais em missões e diálogos.
