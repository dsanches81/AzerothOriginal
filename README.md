# Azeroth Original

**English** · [Português](#português) · [Español](#español)

An addon for **World of Warcraft — Retail and WoW: Forever** — for **Portuguese (ptBR)** and **Spanish (esES, esMX)** players: keep the game in your language, but see the **original English names** of places (and, optionally, NPCs and items) everywhere in the interface.

Made for veterans who played before the localization existed and still think of *Stormwind*, *Ironforge* and *Elwynn Forest*, not *Ventobravo / Ventormenta*, *Altaforja / Forjaz* or *Floresta / Bosque de Elwynn*.

> Leve esta carta ao ferreiro em Vila d'Ouro, na Floresta de Elwynn, e depois siga para Ventobravo.
>
> **becomes**
>
> Leve esta carta ao ferreiro em Goldshire, na Elwynn Forest, e depois siga para Stormwind.

### Where it works

- Quest text, objectives and rewards, NPC dialogue (gossip) and Talking Heads
- Maps: world map titles and hover labels, minimap, zone text, flight map
- Tooltips, NPC speech and system messages in chat ("You discovered Raven Hill")
- Questie tracker (Forever) and other addons' text (e.g. EllesmereUI) via the comprehensive mode
- **Optional:** NPC names and item names in English, handy for searching international sites like Wowhead
- **Optional:** spell, talent and specialization names in English, in the spellbook, talents, trainers and spell tooltips
- **Optional:** quest names in English (all quests on Forever; only classic quests on Retail)

Player chat is never changed. The addon detects your game language and loads only that language's data.

### Limitations

- **Names floating above NPCs' heads** are drawn by the game engine, and no API lets an addon change that text.
- **Voiced audio** (including voice addons like Spoken) keeps the translated names.
- **Names painted into the map artwork** are part of the image and cannot be changed.

### Usage

Type `/azo` to open the options window (also under Options → AddOns). Everything is included, no setup needed:

| | Forever | Retail |
|---|---|---|
| Place names | ~7,300 | ~7,300 |
| NPC names (optional) | ~8,000 | ~10,400 |
| Item names (optional) | ~17,000 | ~137,000 |

On Retail, NPC and item names come in the **Azeroth Original - Retail Data** module (included in the download), loaded only when you turn those options on.

### Support

Made by **Party de Dois**: [PayPal](https://paypal.me/partydedois) · [Twitch](https://www.twitch.tv/partydedois) · [TikTok](https://www.tiktok.com/@partydedois)

License: GPLv3. World of Warcraft is a trademark of Blizzard Entertainment; this project is not affiliated with Blizzard.

---

## Português

Addon para **World of Warcraft — Retail e WoW: Forever** — que mantém o jogo em **português (ptBR)**, mas mostra os **nomes originais em inglês** dos lugares (e, se você quiser, dos NPCs e itens).

Feito para quem joga desde antes da tradução e se acostumou com *Stormwind*, *Ironforge* e *Elwynn Forest*.

> Leve esta carta ao ferreiro em Vila d'Ouro, na Floresta de Elwynn, e depois siga para Ventobravo.
>
> **vira**
>
> Leve esta carta ao ferreiro em Goldshire, na Elwynn Forest, e depois siga para Stormwind.

### Onde ele atua

- Texto de missões: descrição, objetivos, progresso e recompensa (janela do NPC e diário de missões)
- Diálogos de NPC (gossip) e Talking Head
- Chat: falas de NPC e mensagens do sistema ("Você descobriu Raven Hill")
- Mapas: mapa-múndi, minimapa, aviso ao entrar numa zona e mapa de voo
- Tooltips: pinos do mapa, pontos de voo, pedra de regresso etc.
- Rastreador do **Questie** (Forever) e textos de outros addons, como o EllesmereUI (modo abrangente)
- **Nomes de NPCs** (opcional): "Magistrado Salomão" → "Magistrate Solomon"
- **Nomes de itens** (opcional): "Escamas Cristalizadas" → "Crystalized Scales". Útil para pesquisar em sites internacionais como o Wowhead
- **Nomes de habilidades e talentos** (opcional): "Bola de Fogo" → "Fireball", no livro de habilidades, talentos, treinadores e tooltips de habilidade
- **Nomes de missões** (opcional): "Um barco para a Angra do Butim" → "Passage to Booty Bay". Todas no Forever; no Retail, só as antigas

O chat de jogadores nunca é alterado.

### Limitações (o que nenhum addon consegue mudar)

- **Nomes flutuando sobre a cabeça dos NPCs e jogadores**: são desenhados pelo motor do jogo no mundo 3D, não pela interface. Não existe API que permita a um addon alterar esse texto. Alternativa: desligue os nomes do jogo e use nameplates de NPCs amigáveis de um addon (ex.: EllesmereUI); essas o Azeroth Original consegue trocar, fora de masmorras e raides.
- **Áudio dublado** (falas dos NPCs e de addons de voz como o Spoken): o áudio é gravado, então o NPC continua falando o nome traduzido.
- **Textos "lacrados" pelo jogo**: em algumas situações o motor entrega certos textos aos addons de forma protegida; esses são ignorados por segurança.
- **Nomes pintados na arte do mapa** (ex.: "BOCA DA MATA" no mapa de zona): fazem parte da imagem. Os nomes que são texto (títulos, rótulos ao passar o mouse, legendas e tooltips) são trocados normalmente.

### Instalação

Pelo app do CurseForge, ou baixando a versão mais recente e copiando as pastas `AzerothOriginal` e `AzerothOriginal_Retail` para `World of Warcraft\_retail_\Interface\AddOns\` (Retail) ou `World of Warcraft\_forever_\Interface\AddOns\` (Forever). Tudo já vem pronto: não é preciso instalar nem rodar mais nada.

| | Forever | Retail |
|---|---|---|
| Nomes de lugares | ~7.300 | ~7.300 |
| Nomes de NPCs (opcional) | ~8.500 | ~10.800 |
| Nomes de itens (opcional) | ~16.700 | ~137.000 |

### Opções e comandos

Digite `/azo` para abrir a janela de opções (também em **Opções → AddOns → Azeroth Original**): liga/desliga por área, nomes de NPCs e de itens, status e uma caixa para testar frases.

| Comando | O que faz |
|---|---|
| `/azo` | Abre a janela de opções |
| `/azo status` | Status no chat |
| `/azo on` / `/azo off` | Liga / desliga o addon |
| `/azo npcs on` / `/azo npcs off` | Liga / desliga os nomes de NPCs (desligado por padrão) |
| `/azo itens on` / `/azo itens off` | Liga / desliga os nomes de itens (desligado por padrão) |
| `/azo habilidades on` / `/azo habilidades off` | Liga / desliga os nomes de habilidades e talentos (desligado por padrão) |
| `/azo missoes on` / `/azo missoes off` | Liga / desliga os nomes de missões (desligado por padrão) |
| `/azo teste <texto>` | Mostra como um texto ficaria |
| `/azo mapa` | Com o mapa aberto, lista os textos do mapa (diagnóstico) |
| `/azo add` | Com o mouse sobre um texto que não foi trocado, passa a revisar aquele quadro (útil para outros addons) |

### Como funciona

Os nomes vêm das tabelas do próprio jogo (zonas, itens e criaturas, cruzando inglês e o seu idioma pelo ID) e dos projetos [Questie](https://github.com/Questie/Questie) e [QuestieDB](https://github.com/Questie/QuestieDB). O addon procura esses nomes no texto exibido, do mais longo para o mais curto, respeitando palavras, cores e links, e troca pelo original. Algumas regras de língua evitam resultados estranhos: "as Terras Agrestes" vira "as Hinterlands" (sem "The"), e palavras comuns que também são nome de lugar ("Inferno", "Refúgio") não são trocadas.

### Contribuindo

Achou um nome trocado errado, um nome faltando ou uma janela que não é traduzida? Veja o [CONTRIBUTING.md](CONTRIBUTING.md).

### Apoie o projeto

O Azeroth Original é feito pelo **Party de Dois**, um casal que joga e faz lives. Se o addon deixou suas jornadas mais com cara de 2005 e você quiser ajudar a mantê-lo atualizado a cada patch:

- 💙 **Doação via PayPal:** [paypal.me/partydedois](https://paypal.me/partydedois)
- 🎮 **Twitch:** [twitch.tv/partydedois](https://www.twitch.tv/partydedois)
- 📱 **TikTok:** [tiktok.com/@partydedois](https://www.tiktok.com/@partydedois)

Reportar bugs ou nomes errados nas *issues* ajuda tanto quanto!

### Licença

[GPLv3](LICENSE), a mesma licença do Questie e do QuestieDB. World of Warcraft e os nomes do jogo são marcas da Blizzard Entertainment. Este projeto não é afiliado à Blizzard.

---

## Español

Addon para **World of Warcraft — Retail y WoW: Forever** — que mantiene el juego en **español (esES y esMX)**, pero muestra los **nombres originales en inglés** de los lugares (y, si quieres, de los PNJ y objetos).

> Lleva esta carta al herrero de la Ciudad de Ventormenta, en el Bosque de Elwynn, y luego ve a Forjaz.
>
> **se convierte en**
>
> Lleva esta carta al herrero de la Stormwind City, en el Elwynn Forest, y luego ve a Ironforge.

- Funciona en misiones, diálogos, mapas, tooltips, chat (PNJ y mensajes del sistema), el rastreador de Questie y textos de otros addons (modo amplio).
- **Opcional:** nombres de PNJ y de objetos en inglés, útil para buscar en webs internacionales como Wowhead.
- Los nombres de España (esES) y de Latinoamérica (esMX) se tratan por separado, porque las traducciones son distintas.
- El chat de los jugadores nunca se modifica.
- Escribe `/azo` para abrir la ventana de opciones (en español).
- Limitaciones: los nombres sobre la cabeza de los PNJ los dibuja el motor del juego (no hay API para cambiarlos), el audio doblado mantiene los nombres traducidos y los nombres pintados en el arte del mapa forman parte de la imagen.

¿Encontraste un nombre mal cambiado? Abre una *issue* en GitHub con la frase original y cómo quedó (`/azo teste <frase>`).

Hecho por **Party de Dois**: [PayPal](https://paypal.me/partydedois) · [Twitch](https://www.twitch.tv/partydedois) · [TikTok](https://www.tiktok.com/@partydedois)
