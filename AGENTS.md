# AGENTS.md: guia para agents

Leia antes de mexer no projeto. As regras e intenções do jogo estão em [docs/GDD.md](docs/GDD.md). **Pedido para colocar ou trocar arte: siga [docs/ARTES.md](docs/ARTES.md).**

## Resumo
Jogo de cartas 1x1 contra o computador ou contra um amigo (só na web), em **Godot 4.8 / GDScript**, tela em pé 1080x1920 e, só no duelo por enquanto, deitada 1920x1080 (ver [Duas telas](#duas-telas-em-pé-e-deitada)). Um herói na frente, dois atrás juntando carga, e trocar na hora certa é o centro do jogo.

- **Autor:** uma pessoa, sozinha, que escreve em português do Brasil. Fale simples, sem jargão, com exemplos.
- **Idioma:** textos do jogo em português com acento. Código e comentários em português **sem** acento.
- **Tudo é montado por código.** A única cena é `main.tscn`, um nó com `scripts/main.gd`. Não procure cenas de carta ou herói.

## Mapa
| Arquivo | Papel | Pode depender de |
|---|---|---|
| `scripts/data.gd` (`Data`) | Todos os números e textos de heróis, cartas, rivais e ícones | nada |
| `scripts/rules.gd` (`Rules`) | Regras puras. Sem nada visual | `Data` |
| `scripts/ai.gd` (`AI`) | Escolhe jogadas simulando cópias das regras | `Rules`, `Data` |
| `scripts/mesa.gd` (`Mesa`) | Formato da tela em uso e posições do duelo, uma tabela para cada formato | nada |
| `scripts/battle.gd` (`Battle`) | Tela do duelo: entrada do jogador e animação dos eventos | todos |
| `scripts/hero_view.gd` (`HeroView`) | Desenho de um herói, 400x560, centro na origem | `UI`, `Data` |
| `scripts/arte_heroi.gd` (`ArteHeroi`) | Monta a imagem da carta do herói a partir de `assets/herois/herois.json` | `UI`, `Data` |
| `scripts/pose_heroi.gd` (`PoseHeroi`) | Teste: anima o herói na carta (ataque, dor, vitória), um quadro por ação | `HeroView`, `ArteHeroi`, `Sfx` |
| `scripts/card_view.gd` (`CardView`) | Desenho de uma carta, 280x392 | `UI`, `Data` |
| `scripts/fx.gd` (`FX`) | Partículas, números, orbes, tremor, pausa no tempo | `UI`, `Sfx` |
| `scripts/ui.gd` (`UI`) | Peças: `label`, `caixa`, `painel`, `botao`, `linha` (ícones), `sprite`, `glow` | `Sfx`, `Data` |
| `scripts/telas.gd` (`Telas`) | Opções e símbolos | `UI`, `Sfx`, `Data` |
| `scripts/guia.gd` (`Guia`) | Tutorial em jogo: aulas, destaque na tela e gatilhos. Textos em `LICOES`, usados também em Como jogar | `UI`, `Sfx`, `Battle` (recebe os eventos) |
| `scripts/como_jogar.gd` (`ComoJogar`) | Tela Como jogar: consulta das aulas | `UI`, `Guia` |
| `scripts/escolha.gd` (`Escolha`) | Tela de montar o time: vagas, lista, sorteio, detalhes | `HeroView`, `CardView`, `FX`, `UI` |
| `scripts/colecao.gd` (`Colecao`) | Lista de todas as cartas, com rolagem própria, filtro e ampliação | `HeroView`, `CardView`, `UI` |
| `scripts/pvp.gd` (`Pvp`) | Duelo com amigo: times, semente, jogadas e conferência. Sem nada visual | `Rules`, `Data`, `Canal` |
| `scripts/canal.gd` (`Canal`) | Fio entre os dois jogos. Esta versão, em memória, serve aos testes | nada |
| `scripts/canal_web.gd` (`CanalWeb`) e `scripts/rede.js` | Conexão WebRTC entre navegadores e a janela de convite, em HTML | `Canal`, `UI` |
| `scripts/main.gd` | Troca de telas, progresso e save | todos |
| `scripts/sfx.gd` (`Sfx`, autoload) | Sons, música e opções | nada |
| `shaders/` | `hero_px` (clarão, queima, contornos, escudo), `efeito_px` (explosão e corte), `fundo`, `post` (tela inteira), `guia` (escurece a tela e abre buracos nos alvos da aula) | |

**Regra de ouro: `data`, `rules` e `ai` nunca conhecem a tela.** É isso que permite testar sem janela e simular centenas de partidas.

## Duas telas: em pé e deitada
O jogo tem dois formatos, e **toda mudança visual vale para os dois**:

| Formato | Base | Onde |
|---|---|---|
| **Em pé** (portrait, 9:16) | 1080x1920 | Celular |
| **Deitada** (landscape, 16:9) | 1920x1080 | Computador |

**Situação:** o **duelo** (com pausa, símbolos, aulas e resultado) existe nos dois formatos. O deitado está em teste e **o autor ainda não aprovou**. Título, time, Coleção e Como jogar só existem em pé: em janela larga, ficam no meio com faixas pretas. Não crie menu novo que só funcione em pé.

### Como funciona
- `Mesa.deitada` diz o formato em uso. `Mesa.v("chave")` devolve a posição do duelo nesse formato. Posição nova entra em `EM_PE` **e** em `DEITADA`.
- `main.gd` escolhe pelo tamanho da janela (mais larga que alta = deitada) e confere a cada quadro. Se a janela muda no meio de uma jogada, espera a animação acabar e chama `Battle.girar()`, que refaz o painel e leva heróis e cartas ao lugar novo. Nó novo no painel precisa ser recriado ali.
- **O jogador pode fixar o formato** em Opções ou na pausa: "Tela do duelo" (`Sfx.tela`: 0 automático, 1 paisagem, 2 retrato). Vale antes de qualquer regra automática (`main._formato_de`). Só muda o duelo; os menus seguem em pé.
- **No automático, na web em computador, o duelo é sempre deitado**, mesmo com a janela alta (`main._navegador_de_pc()`). Celular e tablet seguem o jeito de segurar. Pedido do autor.
- Deitada, a arte do rival é espelhada (`HeroView.espelhar`), para os times se olharem. Em pé, não.
- `Mesa.rumo(lado)` é a direção do ataque: para cima em pé, para o lado deitada.
- Os cenários largos (`bg1_l`, `bg2_l`, `bg3_l`) saem de `tools/molduras.py`, com as mesmas imagens, e ficam fora do Git como o resto de `assets/pixel/`.
- Quando os menus ganharem a versão deitada, tire a condição `t is Battle` de `main._formato_de()`.

### Antes de criar uma feature
Responda para os dois formatos. Se faltar resposta em um deles, a ideia ainda não está pronta:
1. **Onde fica?** Diga o lugar em pé e o lugar deitada. Encolher a tela em pé para caber na deitada não vale.
2. **Cabe?** Deitada há 1080 de altura, e não 1920. Janela alta precisa de outra arrumação, como duas colunas.
3. **O que cobre?** Aviso, aula e janela não podem esconder o herói ou a carta de que falam.
4. **Como se usa?** Funciona com dedo e com mouse. Passar o mouse por cima só pode ser um atalho: a mesma informação precisa aparecer com toque.
5. **Dá para ler e tocar?** Confira texto e botões no tamanho real de um celular, não só na janela do computador.

### Regras de código
- Regras, números, textos e IA são **iguais** nos dois formatos. Nada de `if` de formato em `data`, `rules` ou `ai`.
- Uma tela só, com duas arrumações. Não duplique `Battle`, `Escolha` ou `Colecao`.
- Não espalhe posição nova no meio da lógica. Junte as posições no alto do arquivo, com nome, para cada formato ter a sua.
- Efeito e animação partem da posição do herói, da carta ou do alvo, e não de "para cima" ou "540, 960". O rival pode não estar em cima.
- Fundo, véu e shader cobrem a tela inteira nos dois formatos, sem supor 1080x1920.
- Texto do jogo não cita um lado da tela ("os de cima", "arraste para cima") se isso só for verdade em um formato.
- Aula nova: confira o destaque de `Guia._alvos()` e o lugar do cartão nos dois.

### Pronto só quando
Há fotos dos dois formatos, conferidas. Se um deles não foi feito ou testado, diga isso ao autor com clareza e anote em "Dívidas conhecidas".

## Como uma jogada acontece
```
toque -> Battle._agir({"a": "play", "i": 0})
      -> Rules.act()          muda o estado todo na hora e grava eventos em `ev`
      -> Battle.tocar(take()) toca os eventos um a um, com await
      -> Battle._seguir()     devolve a vez ao jogador ou chama a IA
```
O estado das regras já está no **fim** da ação enquanto a tela ainda anima o começo. Por isso:
- Durante a animação, use os dados do **evento** (`e.hp`, `e.v`), não `r.s`.
- Quem está na frente **na tela** é `r_f[lado]`. Nas regras é `r.s[lado].f`.
- `ocupado` bloqueia o jogador enquanto anima.

### Estado (`Rules.s[lado]`, 0 = jogador, 1 = rival)
| Campo | Conteúdo |
|---|---|
| `h` | 3 heróis: `[id, vida, carga, veneno]` |
| `f` | índice de quem está na frente |
| `deck`, `hand`, `disc` | cartas `[uid, id]` |
| `gems`, `kept` | gemas agora, e guardadas para o próximo turno |
| `sh` | escudo do lado |
| `swapped`, `jura`, `n` | já trocou, Estêvão já protegeu, cartas jogadas no turno |
| `novak`, `admora` | Apoio de Novak e de Admora já usado no turno |

Fora de `s`: `turn` (cada turno de um lado conta 1), `active`, `pending` (lado que precisa escolher quem entra, ou -1), `winner` (ou -1).

### Ações
`play {i}` (índice na mão), `swap {i}`, `choose {i}` (após uma queda), `end`. Use sempre `actions()` para saber o que é permitido: `act()` não confere.

### Fila de passos
O começo e o fim do turno são passos em `fila` (`veneno`, `comeca` / `golpe`, `lira`, `passa`), executados por `_run()`. Se alguém cai, `pending` pausa a fila, e `choose` continua de onde parou. **Efeito novo de começo ou fim de turno deve entrar como passo**, senão se perde quando há uma queda no meio.

### Eventos
`turn draw charge gems play played strike dmg heal poison shield passive enter entered ko pending win furia steal discard full reshuffle`

`dmg.k` diz a origem: `carta golpe magia veneno espinho juramento si`. Veneno e `si` ignoram escudo e Estêvão.

## Duelo com amigo (peer-to-peer)
Só existe na versão web. Não há servidor do jogo: os navegadores se ligam direto por WebRTC.

```
CRIAR SALA -> código de 5 letras (ou link com #SALAxxxxx) -> amigo digita -> conectado
```
- **O código usa um ponto de encontro de terceiros:** três serviços MQTT públicos e gratuitos (`PONTOS`, em `rede.js`), todos ao mesmo tempo. Basta um funcionar. Eles só levam o convite e a resposta; depois de conectar, são desligados. São serviços de teste, sem garantia: se pararem, troque os endereços ali.
- O recado vai criptografado com uma chave tirada do código, e o endereço de encontro também sai dele. Só entra um amigo por sala.
- **Modo manual, de reserva:** sem ponto de encontro, a tela oferece LIGAR SEM CÓDIGO, em que o convite (`#SSC...`) e a resposta (`SSR...`) vão por qualquer chat.
- **Os dois jogos rodam as mesmas regras com a mesma semente.** Só as jogadas viajam. `Rules.setup()` monta a mesma mesa nos dois, e quem não é o anfitrião chama `espelhar()`: em cada aparelho, o lado 0 é o dono do aparelho.
- **Nada de `randi()` nem de `if` por lado em `rules.gd`.** Todo sorteio de regra usa `rng`. Um sorteio a mais em um dos jogos separa as mesas.
- Cada jogada leva `Rules.resumo()`, uma marca do estado. Se não bater, ou se a jogada não for permitida (`Rules.vale()`), o duelo para com aviso.
- **Mexeu em `rules.gd` ou nas mensagens? Aumente `Pvp.VERSAO`.** Números e textos de `data.gd` já entram na conferência de versão.
- A luta é o mesmo `Battle`, com `pvp` preenchido. `esperando` = parado até o rival jogar. Sem aulas, para o outro não ficar esperando.
- Tudo o que chega é conferido antes do uso, em `Pvp._recebe()` e em `decodifica()`. Mantenha assim.
- STUN público (Google e Cloudflare) só diz a cada navegador o próprio endereço. As jogadas não passam por ele. Convite e resposta contêm o endereço de internet de quem os criou.
- **Não simplifique a repetição em `responde()`** (`rede.js`), que serve ao modo manual: sem ela, o convidado desiste 15 s depois de criar a resposta e a conexão falha entre redes diferentes. O número do endereço precisa mudar a cada volta, ou o navegador ignora. Medido no Chrome com um roteador simulado.
- **Limites aceitos:** algumas redes (certos 4G, empresas) bloqueiam a ligação direta, e só um servidor de repasse (TURN) resolveria. A mão do rival está na memória do aparelho: quem souber mexer no navegador consegue ver. Não há limite de tempo por turno nem reconexão.

## Receitas

### Mudar um número
Só em `data.gd`. **Atenção:** os valores da Entrada existem em dois lugares: a lista `en` em `data.gd` (o que a tela mostra) e a conta em `Rules.enter()` (o que acontece). Mude os dois e também o texto. `testes.gd` confere quase todos: compara a lista com o efeito real de cada herói, de 0 a 3 cargas.

### Criar uma carta
1. Entrada em `Data.CARTAS`, com efeitos que já existem.
2. Ícone 16x16: linha e coluna da folha em `CARTAS`, em `tools/pixel.py`.
3. Colocar o id em `cartas` de um herói.

Para um efeito novo: tratar em `Rules.play()`, `Data.texto()` e `Data.icones()`, com ícone em `tools/icones.py`, cor em `IC_COR` e linha em `SIMBOLOS`.

### Criar um herói
1. `Data.HEROIS` e `Data.ORDEM`. Campos `ap` (ícones do Apoio), `en` (`[ícone, [valores de 0 a 4 cargas], sufixo, extras]`; extra é `[ícone, texto]` ou `[ícone, [valor por carga]]`), `apoio`, `entrada`, `cartas`.
2. Apoio: usar `atras(lado, "id")` no ponto certo de `rules.gd` e emitir `passive`.
3. Entrada: caso em `Rules.enter()`.
4. Rode `python tools/pixel.py`: cria um vulto na cor do reino e a linha em `herois.json`. A arte entra depois pelo editor (ver [docs/ARTES.md](docs/ARTES.md)). Mantenha a ordem `nome`, `reino`, `golpe` na entrada: `molduras.py` lê o `data.gd` por texto.
5. Testes em `tools/testes.gd` e uma simulação.
6. A tela de escolha tem 12 posições: 6 colunas, uma por reino, 2 heróis cada (`POR_REINO`). A posição sai do reino, e a vaga sem herói mostra "EM BREVE" (`_reinos()`). As 12 estão ocupadas. Um terceiro herói no mesmo reino não cabe sem redesenhar. A Coleção se ajusta sozinha.

### Criar um evento
Emitir com `e({"t": ...})` nas regras e tratar em `Battle._ev()`. Evento sem tratamento é ignorado em silêncio.

### Criar uma mecânica nova, com aula
1. Evento em `Rules` (ver acima), ou um que já existe.
2. Em `Guia.evento()`, guardar em `marcas` o que aconteceu. Quando o herói importa, guardar `Vector2i(lado, índice)`.
3. Em `Guia.LICOES`, a aula: `id`, `titulo`, `texto`, `icones`. Se pede uma ação, `feito` com as ações (`play`, `swap`, `end`, `choose`).
4. Em `Guia._pronta()`, a condição (em geral `marcas.has("id")`), e em `Guia._alvos()` o que destacar.

Sem isso a mecânica funciona, mas ninguém é avisado. Aula vista fica em `jogo.cfg`, chave `guia`.

### Visual pixel art
- É o **único visual**, decisão do autor. O antigo (ilustrações, Cinzel, painéis lisos) foi removido e só existe no histórico do Git.
- `python tools/pixel.py` gera `assets/pixel/` a partir de `arte_pixel/`. Depois, `--import`. As duas pastas ficam **fora do Git**: há artes de terceiros sem licença conferida. **Sem `assets/pixel/` o jogo não abre direito**, então uma cópia nova do repositório não roda nem exporta. A versão web leva `assets/pixel/` e os cenários provisórios, porque o autor pediu para publicar como estava. Lembre isso a ele antes de cada publicação, até a lista de [docs/ARTES.md](docs/ARTES.md) fechar.
- `UI.arte("cards/muro")` lê de `assets/pixel/`. Os ícones das cartas têm 16x16; a escolha de cada um está em `CARTAS`, em `pixel.py`.
- Do autor, dentro do Git: `assets/ui/logo.png` (menu) e `assets/ui/s.png` (ícone do programa e verso das cartas).
- Os 12 heróis são autorais. Provisórios: todos os cenários. Sprite, cenário, posição e zoom de cada um ficam em `assets/herois/herois.json`, editado por `EDITAR_HEROIS.bat` (`tools/editor_herois.py` e `tools/editor/index.html`). **Não mude valores que o autor ajustou.** Passo a passo: [docs/ARTES.md](docs/ARTES.md).
- **Efeito 3D da carta de herói** (estilo `salta` em todas as telas, escolha do autor: o herói passa por cima da moldura até a faixa do nome, e a ponta das armas pode encostar na carta vizinha): `ArteHeroi.camadas()` entrega cenário, personagem e moldura separados, e `hero_px.gdshader` (`tri`) põe cada um em uma profundidade e gira a carta. Os estilos estão em `HeroView.ESTILOS`, o usado em `estilo_padrao` (`"reto"` desliga). Mouse, dedo, arrasto e golpe inclinam, com mola. Nome, vida e ícones ficam em `placa`, que acompanha. Com a carta reta, as camadas caem no mesmo lugar da imagem montada, que segue servindo de silhueta para escudo e contornos. Comparar: `LAB_3D.bat`; custo: `$G --path . -s tools/lab_3d.gd -- --medir`.
- A conta que monta a carta existe duas vezes, no jogo (`ArteHeroi._compor`) e no editor (`compor`). Mudou uma, mude a outra.
- Rodando pelo Godot, `ArteHeroi` lê os PNG direto da pasta e percebe mudanças. No jogo exportado, usa os importados. Montar uma carta leva uns 15 ms no computador; por isso `adianta()` monta todas aos poucos durante o menu.
- `pixel.py` só cria provisório para herói sem arte: não mexe no que já existe. Para as cartas de uso, `arte_pixel/cartas/<id>.png` e `ATUALIZAR_ARTES.bat`.
- O editor só atende `127.0.0.1`, confere `Host` e um cabeçalho próprio, e só grava os nomes esperados. Mantenha assim.
- Cartas sem moldura interna: a arte vai até a borda dourada (`arte_carta()`), com o nome por cima da base. Tamanho útil: 64x64.
- Sem caveiras no duelo, decisão do autor: o herói destruído já mostra a queda.
- Escudo: contorno azul e reflexo em `hero_px.gdshader` (`escudo`), mais o ícone `defesa` com o número, acima do coração.
- Molduras e cenários: `tools/molduras.py`. Cartas: 74x102 com pixel de 4. Heróis: 78x107 com pixel de 6; saem só a janela e a moldura de cada reino, e o jogo junta o resto. O pixel do herói pode ser menor que o da moldura, por causa do zoom.
- Painéis e botões: `UI.painel` usa três camadas de 24x24 (`painel_*` e `botao_*`): fundo e detalhe recebem a cor pedida, o ouro é fixo. Abaixo de 80 de altura entra a versão fina (`_3`). O verso da carta sai de `verso()`.
- Efeitos: `scripts/fx_px.gd` e `shaders/efeito_px.gdshader`. `UI.glow()` devolve o brilho granulado. Em `fundo.gdshader`, as luzes seguem uma grade e o cenário não balança.
- Letra: `UI.titulo()` devolve Jersey 15 (OFL), em títulos, botões e nomes; `UI.label` aumenta 30%, porque ela é pequena. Textos corridos e números seguem na letra lisa, mais legível.
- Gemas e ícones: `tools/icones.py`, desenhados em texto, letra por pixel. Já saem coloridos com as cores de `IC_COR`. Só `gem` é cinza, para o jogo tingir.
- As pernas ficam atrás do nome e da vida.
- Cenários são CC0, com créditos em `arte_pixel/cenarios/CREDITOS.md`. A folha de cartas e os sprites da wiki não têm licença conferida.
- Decisão do autor: **sprite parado**. Em repouso, basta a carta flutuar. A primeira animação por poses foi descartada; a versão atual, só nas ações, está em teste (item abaixo).
- **Em teste, a pedido do autor (27/12/2026):** `PoseHeroi` traz um quadro por ação (`assets/herois/poses/`) e o movimento vem do código. Em repouso, o sprite continua parado. `PoseHeroi.ligado = false` desliga tudo. Ver sem jogar: `LAB_POSES.bat`. Se o autor não aprovar, apague o script, a pasta, o laboratório, as chamadas `pose.` em `battle.gd` e `hero_view.gd` e os uniforms `m_*` do shader.
- Os provisórios vêm de `arte_pixel/herois_wiki/` (tabela `WIKI`). Sem o arquivo, entra um boneco desenhado por código.

## Testar
Nos comandos, `$G` é `/c/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe`, no Git Bash, dentro da pasta do projeto.

| O quê | Comando | Tempo |
|---|---|---|
| Regras e poucas partidas | `$G --headless --path . -s tools/testes.gd -- 4` | segundos |
| Duelo com amigo na web, jogando sozinho | exporte e troque `"args":[]` por `"args":["--","--robo-amigo","--vida=3"]` em uma cópia do `index.html`; abra em duas janelas | 1 min |
| Equilíbrio, 8 processos | `bash tools/sim.sh 90` (720 partidas) | cerca de 1 min |
| HP de herói caído | `$G --headless --path . -s tools/teste_queda.gd` | segundos |
| Luta completa com mouse simulado e fotos | `bash tools/rodar.sh C:/pasta --rapido --fase=0` | 1 a 2 min |
| Menus: coleção, time, sorteio | `bash tools/rodar.sh C:/pasta --menus` | 40 s |
| Fúria em outra rodada | `bash tools/sim.sh 90 16 8` (vida, turno = (rodada - 1) x 2) | cerca de 1 min |
| Cliques ao acaso | `bash tools/rodar.sh C:/pasta --macaco` | 1 min |
| Os mesmos testes deitados | acrescente `--deitada` | igual |
| Aula do tutorial com a pausa aberta | `bash tools/rodar.sh C:/pasta --aula-pausa` (apague antes a lista `guia` do `jogo.cfg`) | 30 s |
| Mudar o formato no meio da luta | acrescente `--gira` à luta ou ao `--macaco` | igual |

- **Imagem nova ou clone novo:** rode antes `$G --headless --path . --import`.
- **Guarde o save antes dos testes com janela** e devolva depois. Eles gravam em `%APPDATA%\Godot\app_userdata\Soulstones - Linha de Frente\jogo.cfg`, o mesmo arquivo de quem joga. O jogo se chama só "Soulstones", mas a pasta manteve o nome antigo de propósito (`custom_user_dir_name` no `project.godot`), para ninguém perder o progresso.
- Olhe as fotos. Vários erros deste projeto só apareceram nelas.
- Com 3 ou mais janelas de teste ao mesmo tempo, o `--menus` às vezes perde um toque e falha na Coleção. Repita sozinho antes de procurar erro.
- `rodar.sh` apaga os `.png` da pasta indicada. Use uma pasta temporária.
- Mudou efeito ou número? Rode a simulação e compare com a tabela da seção 13 do GDD. A margem é de uns 3 pontos, então não corrija diferença de 1 ou 2.
- Mensagens `leaked`, `RID` e `Unreferenced static string` no fechamento do Godot são ruído conhecido.
- O cartão da aula cobre parte da mesa e só some com ENTENDI ou com a ação pedida. O robô (`robo.gd`) clica em ENTENDI. Se a luta travar, olhe primeiro se há aula aberta.

## Versão web
```
$G --headless --path . --export-release "Web" build/web/index.html
```
- Precisa de `modelo_web/web_nothreads_release.zip`, que fica fora do Git. É o arquivo de mesmo nome dentro do pacote oficial de modelos de exportação do Godot 4.8.
- **Sem threads** de propósito: o GitHub Pages não envia os cabeçalhos que a versão com threads exige.
- `include_filter` precisa de `assets/herois/herois.json`, de `assets/herois/poses/poses.json` e de `scripts/rede.js` (sem ele, o duelo com amigo não abre). Sem o primeiro, os heróis saem vazios só na web; sem o segundo, as poses saem fora do lugar.
- O jogo pronto vai para o ramo `gh-pages`, que contém só os arquivos de `build/web` e um `.nojekyll`. Enviar para lá **publica na hora**.
- Na web o desenho usa o modo Compatibility, que mistura cores de outro jeito. `post` tem um trecho `#if CURRENT_RENDERER == RENDERER_COMPATIBILITY` que corrige isso. Confira os dois modos ao mexer em cor. Para ver o modo da web no computador: `$G --rendering-method gl_compatibility --path .`
- Não meça velocidade em um painel de navegador escondido: ele limita os quadros e o resultado engana.

## Armadilhas de GDScript já encontradas
- Lambda copia a variável local quando é criada. Para usar algo que só existirá depois, guarde em uma lista: `var b := []` e `b[0]`.
- `:=` falha com valor vindo de `Dictionary` ou `Array` sem tipo. Escreva o tipo: `var h: Array = ...`.
- `create_tween()` só funciona com o nó já na árvore. `main.ir(n)` é aguardado antes de montar os filhos por isso.
- `HeroView` se monta em `_init`; `CardView`, em `_ready`.
- Script rodado com `-s` não enxerga `Sfx` ao compilar. Carregue a tela com `load()` depois de um quadro, como em `teste_queda.gd`.
- Pausa de impacto mexe em `Engine.time_scale`. Relógio que não pode parar usa `create_timer(t, true, false, true)`.
- Herói com `morto = true` não pode voltar a aparecer. Função que muda a cor de todos os heróis precisa conferir isso.

## Decisões e motivos
| Decisão | Motivo |
|---|---|
| Regras separadas da tela, com eventos | Testar sem janela, e a IA usa as mesmas regras do jogo |
| Prévia de dano joga em uma cópia das regras | Nunca discorda do resultado real |
| IA simula só o próprio turno, em cópias com os baralhos embaralhados | Rápida, e não usa a ordem real das cartas |
| Dificuldade pela qualidade da jogada, não por vida ou gemas extras | O rival segue as mesmas regras que o jogador |
| Tudo montado por código | Protótipo rápido, fácil de mudar por texto. Se o projeto crescer, vale passar telas para cenas |
| Vida 16 | Com 12, as partidas acabavam cedo demais |
| Fúria na rodada 5 (`FURIA_TURNO = 8`) | Pedido do autor: 9 era tarde demais. Na simulação, encurtou só as partidas longas. Rodada 4 também foi medida: encurta as médias também |
| Sem tabela de cargas na janela do herói | O autor achou poluído. O valor atual da Entrada segue na faixa amarela |
| `HeroView.so_arte()` nos menus | Coleção e escolha mostram vida e golpe; cargas e faixas só atrapalham. O título mostra só a arte |
| Rolagem da Coleção feita à mão | O `ScrollContainer` não rola arrastando com o mouse |
| Trocar custa 1 gema, uma vez por turno | De graça, trocar sempre seria a melhor jogada |
| Seleção em colunas por reino, 2 heróis cada | Pedido do autor: 12 heróis, todos prontos |
| Zoom de 75% e JSON por herói, com editor web | O 100% ficou perto demais. O autor quer ajustar cada um sozinho |
| Zoom de 75% também em gael, novak, admora, nara, lira e mugen | Foram redesenhados com cerca de 110 pixels de altura, no estilo dos 6 primeiros. Os desenhos antigos (134 pixels, zoom perto de 62%) e o `herois.json` deles ficam em `arte_pixel/antigos/antes_do_redesenho/`, fora do Git. Em `docs/Sprites/`, esses 6 ainda são os antigos |
| Admora com golpe 2; Novak com golpe 3 e Entrada que tira 1 de vida | Escolha do autor: com os números iniciais (3, 2 e 2), venciam 70% e 25%. Hoje, 59% e 39% |
| Raio para carga, hexágono para gema | Quando eram parecidos, confundiam |
| Entradas quase sempre dependem da carga | Valor fixo alto tirava o sentido de esperar |
| Veneno da Entrada de Mugen limitado a 2 | Sem limite, Mugen chegou a 62% de vitórias |
| Golpes de Aiyra, Lira e Narakayí 2; Mugen e Estêvão 1 | Ajuste por simulação depois da votação dos efeitos |
| Golpe de Nara 2 (era 3); Entrada de Gael com no máximo 1 de escudo; Entrada de Lira cura no máximo 2 | Jogadores reclamaram de Nara com Magnus. Ajustar só Nara deixava Gael e Lira no topo. Escolha do autor, depois de simular as combinações |
| Lucille sem mudança; Bonsilf com nerf na Entrada (descarta 1, com 3 cargas rouba 1) | Votação do autor; nerf pedido depois por ele |
| Efeitos sonoros do pacote Ultimate SFX Bundle (Asset Store) | Pedido do autor, no lugar dos criados por código. Escolhidos sem audição, provisórios. Licença para repositório público ainda não conferida |
| Uma música só, `bgm.ogg`, no menu e no duelo | Escolha do autor. `Sfx.musica` só toca `.ogg` em Vorbis: Opus não abre no Godot. As antigas `music_menu` e `music_battle` foram removidas (estão no histórico do Git) |
| Rival espelhado só no duelo deitado; em pé, igual nos dois lados | Pedidos do autor. Deitado, os times ficam frente a frente |
| Tutorial em jogo, uma aula por mecânica | Texto antes do duelo era lido e esquecido. A aula chega quando a mecânica aparece, com o alvo destacado |

**Efeitos de herói são decididos pelo autor.** Proponha opções e espere a escolha. Ajuste de número para equilibrar pode ser feito, desde que avisado.

## Testes e organização
O que está em cada situação (definido, em teste, em espera) fica na seção 14 do GDD.

- **`main` só recebe o que o autor aprovou.** Teste que muda o jogo vai em um ramo `teste/<assunto>`. Aprovado, entra na `main`; recusado, o ramo é apagado com o OK do autor e o motivo vai para "Ideias recusadas" do GDD.
- **Teste de arte não mexe em `assets/`** até o autor aprovar. Ele fica em pasta própria, fora do Git, com um guia: receita, situação e licença do modelo usado.
- **Arte em teste agora: só pixel art.** O autor ainda vai experimentar outros caminhos, então não escolha um nem apague os outros.
- **Regras, equilíbrio e progressão estão em espera**, a pedido do autor (30/12/2026). Não proponha nem mude números sem ele voltar ao assunto.
- Antes de editar, rode `git status`. Mudança que você não fez é de outro agent ou do autor: não inclua no seu commit nem desfaça, pergunte.
- No commit, adicione os arquivos pelo nome. Nada de `git add -A`.
- Chaves de serviços ficam fora da pasta do projeto, nunca em `assets/`.
- **Não mova as pastas dos laboratórios:** os scripts delas usam caminhos fixos.

## Cuidados
- **O repositório é público.** Não coloque nome de pessoa, e-mail, caminho de usuário nem documento interno.
- Commit e envio só quando o autor pedir. Confira o autor do commit: aqui se usa o e-mail anônimo do GitHub.
- Artes das 9 cartas de Gael, Novak e Admora: provisórias, escolhidas por agent entre opções com licença anotada. O autor ainda não aprovou.
- Artes das outras 29 cartas, escolhidas pelo autor: 24 do Fantasy RPG Icons Pack (CraftPix, compra confirmada pelo autor), 2 da CraftPix com licença OGA-BY 3.0 (exige crédito) e 3 geradas no ComfyUI (FLUX.2 klein, Apache 2.0). Lista em `arte_pixel/CREDITOS_CARTAS.md`, fora do Git. Não adicione outras sem saber a licença.
- `tools/legado/preparar_assets.py` só funciona no computador do autor: lê as artes originais fora deste repositório e nunca deve alterá-las.
- `gerar_icones.py`, `gerar_sons.py` e `preparar_assets.py` **sobrescrevem** arquivos em `assets/`. `gerar_sons.py` apaga os sons atuais: não rode. `gerar_icones.py` e `preparar_assets.py` são do visual antigo e estão em `tools/legado/`: não rode, trazem de volta as artes e o logo velhos.

## Dívidas conhecidas
- O ícone `dreno` e sua linha em `SIMBOLOS` não são mais usados por nenhum efeito.
- As listas `en` têm um quinto valor (4 cargas) que sobrou de um efeito antigo. O máximo hoje é 3.
- O comentário de `set_entrada` ainda fala do bônus antigo de Nara.
- `battle.gd` está grande, com mais de 800 linhas. Separar mão, painel e eventos é o primeiro corte sugerido.
- Duelo com amigo: testado só em Chrome, no mesmo computador. Faltam duas casas diferentes, celular de verdade, Safari e Firefox.
- O rival atual não é salvo, só o time e as opções.
- Celular de verdade nunca foi testado.
- Os menus não têm versão deitada. As posições deles estão escritas direto em `escolha.gd`, `colecao.gd`, `como_jogar.gd` e `main.gd`.
- Na web, o duelo foi aberto e conferido em navegador de computador e em celular simulado. Falta um celular de verdade.
- Telas mais compridas que 9:16 ou 16:9 mostram faixas pretas.
- As aulas em jogo foram vistas só pelo robô de teste (`rodar.sh`, que clica em ENTENDI). Falta alguém que nunca jogou.

## Ao terminar uma mudança
1. Testes de regra passando.
2. Simulação, se mexeu em efeito ou número.
3. Fotos conferidas **em pé e deitada**, se mexeu na tela (os menus, só em pé por enquanto).
4. `docs/GDD.md` atualizado, se mudou regra, número ou conteúdo.
5. Este arquivo atualizado, se mudou arquitetura ou decisão.
