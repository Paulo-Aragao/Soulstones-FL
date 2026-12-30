# Soulstones
## Game Design Document

**Situação:** protótipo jogável, em Godot 4.8. **Documento de:** 30/12/2026.
**Jogar:** https://paulo-aragao.github.io/Soulstones-FL/

Este documento descreve o jogo **como ele está hoje**. Ideias ainda não feitas ficam só na seção 14.
Os números oficiais estão em `scripts/data.gd`. Se este texto e o código discordarem, vale o código, e o texto deve ser corrigido.

---

## 1. Visão geral

**Em uma frase:** um herói luta na frente, dois juntam força atrás, e a graça é escolher a hora de trocar.

| | |
|---|---|
| Gênero | Jogo de cartas tático, duelo 1 contra 1 em turnos |
| Jogadores | 1, contra o computador, ou 2, cada um no seu navegador (DUELO COM AMIGO: sala com código de 5 letras, ligação direta, mesmas regras, time do rival só aparece na luta) |
| Plataformas | Windows e navegador |
| Tela | Vertical (1080 x 1920), pensada para celular. O duelo também tem versão horizontal (1920 x 1080), para computador, em teste. Ver seção 9 |
| Duração | Cerca de 7 rodadas por duelo |
| Conteúdo | 12 heróis (2 por reino), 38 cartas, 3 rivais |
| Inspirações | Pokémon TCG Pocket (herói em destaque e banco) e Genshin Impact TCG (trocar quem está ativo) |

### Pilares
1. **A troca é a estrela.** Esperar dá força, mas esperar demais custa um herói. As outras regras existem para tornar essa escolha interessante.
2. **Tudo à vista.** Efeitos, cargas e dano previsto aparecem na tela. O jogador pensa no que fazer, não no que o texto quer dizer.
3. **Poucas regras, muitas combinações.** O time de 3 define os poderes e também o baralho.
4. **Cada ação tem peso.** Som, tremor, luz e pausa crescem junto com o impacto.

### O que o jogo não é
- Não tem fase de defesa nem resposta no turno do outro. Quem protege são os heróis e o escudo.
- Não tem informação escondida além da mão e do baralho.
- Não tem montagem de baralho carta por carta.

---

## 2. Como uma partida funciona

### Objetivo
Derrubar **os 3** heróis inimigos. Quem derruba o último vence o duelo. Derrubar 2 não basta.

### Preparação
1. Cada lado escolhe 3 heróis. O primeiro começa na frente, os outros dois ficam atrás.
2. O baralho tem **20 cartas**: 2 cópias das 3 cartas de cada herói, mais 1 Recompensa e 1 Bússola de Calico.
3. Quem começa é sorteado. Quem começa compra 4 cartas, o outro compra 5.
4. Todo herói tem **16 de vida**.

### O turno
**Começo (automático)**
1. O escudo que sobrou do seu lado some.
2. Você recebe **3 gemas**, mais as guardadas.
3. O veneno age nos seus heróis.
4. Cada herói seu que está atrás ganha **1 carga**, até 3.
5. Você compra 1 carta.

**Ações (na ordem que quiser)**
- Jogar cartas, pagando o custo em gemas.
- **Trocar** o herói da frente: 1 gema, uma vez por turno.

**Fim (botão ATACAR)**
1. O herói da frente dá o **golpe** no herói da frente inimiga.
2. Agem os efeitos de fim de turno.
3. Gemas que sobraram somem.

### Regra de quem começa
No primeiro turno da partida, quem começa recebe só 2 gemas e não dá o golpe.

### Fúria
A partir da **rodada 5**, o golpe da frente cresce 1 por rodada, para os dois lados: +1 na rodada 5, +2 na 6, e assim por diante. Serve para o duelo ganhar tensão e não se arrastar.

---

## 3. Recursos

| Recurso | Como ganha | Limite | Para que serve |
|---|---|---|---|
| **Gema** | 3 por turno | Some no fim do turno | Pagar cartas e a troca |
| **Carga** | 1 por turno atrás, e por algumas cartas | 3 por herói | Fortalecer a Entrada |
| **Carta** | 1 por turno, e por efeitos | 8 na mão | Atacar, curar, proteger, comprar |
| **Vida** | Começa em 16 | 16 | Em zero, o herói cai |

- Com a mão cheia, a compra não acontece: a carta continua no baralho.
- Quando o baralho acaba, o descarte é embaralhado e vira o novo baralho.

---

## 4. A troca e a Entrada

É o centro do jogo.

- Cada herói tem um **Apoio**, que vale enquanto ele está vivo e atrás, e uma **Entrada**, que acontece quando ele vai para a frente.
- A Entrada gasta **todas** as cargas do herói. Quanto mais cargas, mais forte.
- Quem sai da frente vai para trás e volta a juntar carga.

**Quando o herói da frente cai**, o dono escolhe quem entra. Essa entrada é grátis, não conta como a troca do turno e **também dispara a Entrada**, com as cargas que ele tiver.

### Por que a escolha é interessante
| Trocar agora | Esperar |
|---|---|
| Salva um herói ferido | A Entrada fica mais forte |
| Muda quem dá o golpe | Mantém o Apoio de quem está atrás |
| Custa 1 gema, ou seja, uma carta barata a menos | O herói da frente continua apanhando |

---

## 5. Efeitos

| Efeito | Regra exata |
|---|---|
| **Dano** | Acerta a frente inimiga. O escudo segura primeiro. |
| **Dano atrás** | Acerta quem tem menos vida no banco. O escudo não protege o banco. |
| **Escudo** | Protege só quem está na frente. Fica até o começo do seu próximo turno e some se a frente cair. Se você trocar, ele passa para quem entrou. |
| **Ignora escudo** | O dano passa direto, sem gastar o escudo. |
| **Cura** | Nunca passa de 16. Cartas de cura curam a frente. |
| **Carga (carta)** | +1 para cada herói seu que está atrás. |
| **Você perde vida** | Sai do seu herói da frente. Nunca derruba: ele fica com pelo menos 1. |
| **Veneno** | No começo do turno do dono, o herói perde vida igual ao veneno que tem, e depois todo o veneno some. Escudo não protege. Continua no herói mesmo se ele for para trás. |
| **Espinho** | Devolve dano a quem deu o golpe. O escudo do atacante pode segurar. |
| **Roubar carta** | Carta ao acaso da mão inimiga vai para a sua. |
| **Descartar** | Carta ao acaso da mão inimiga vai para o descarte dela. |

**Exemplo de veneno:** com 2 de veneno, o herói perde 2 no próximo turno dele, e o veneno acaba.

### Casos especiais
- Dano que sobra depois de derrubar um herói se perde.
- Se o golpe derruba a frente inimiga, veneno de Mugen e espinho de Aiyra não agem naquele golpe.
- Efeitos de golpe e espinho funcionam mesmo se o escudo segurar todo o dano.
- Gema ganha fora do seu turno, ou depois do golpe, fica para o turno seguinte.
- O espinho e o veneno podem derrubar um herói no turno do próprio dono.

---

## 6. Heróis

`n` é o número de cargas na hora de entrar.

| Herói | Reino | Golpe | Apoio (atrás) | Entrada | Papel |
|---|---|---|---|---|---|
| **Lucille** | Rubi | 2 | O golpe da frente causa +1 | `n` de dano | Pressão constante |
| **Aiyra** | Esmeralda | 2 | Quem dá o golpe na sua frente leva 1 | Cura 2 + 2`n`, só nela | Resistência |
| **Nara** | Esmeralda | 2 | Quando você troca, 1 de dano no mais fraco de trás | `n` de dano no mais fraco de trás | Caçar o banco |
| **Magnus** | Diamante | 2 | A 3ª carta do turno compra 1 | Compra `n`, até 2, e ganha 1 gema | Turnos longos |
| **Estêvão** | Topázio | 1 | Uma vez por turno, leva 1 de dano no lugar da frente | 2`n` de escudo | Proteção |
| **Lira** | Topázio | 2 | No fim do turno, cura 1 do mais ferido | Cura `n`, até 2, nela e em quem saiu | Sustentação |
| **Narakayí** | Ametista | 2 | Quando um inimigo cai, ganha 1 gema e compra 1 | 1 + `n` de dano; se derrubar, compra 2 | Finalizar |
| **Mugen** | Ametista | 1 | O golpe da frente põe 1 de veneno | `n` de veneno, até 2 | Dano que ignora escudo |
| **Bonsilf** | Safira | 3 | Se sobrar gema, guarda 1 | Descarta 1 carta do inimigo; com 3 cargas, rouba 1 em vez disso | Recursos |
| **Gael** | Rubi | 2 | Enquanto sua frente tiver 8 de vida ou menos, o golpe dela causa +2 | `n` de dano; com 1 carga ou mais, 1 de escudo | Vanguarda ofensivo |
| **Novak** | Diamante | 3 | Uma vez por turno, quando você perde vida por uma carta sua, compra 1 | 1 + `n` de dano, ignora escudo; você perde 1 de vida | Risco e recompensa |
| **Admora** | Safira | 2 | A primeira carta de dano que você joga no turno causa +1 | `n` de dano, ignora escudo | Combate ágil |

**Detalhes**
- Nara: o Apoio só vale na troca paga, não quando um herói cai. Ele também vale quando é ela que sai da frente. Sem ninguém no banco inimigo, a Entrada acerta a frente.
- Estêvão: não protege quando está com 1 de vida.
- Magnus: a gema paga a própria troca, se ela foi paga.
- Gael: a vida da frente é conferida na hora do golpe.
- Novak: a perda de vida da Entrada nunca o derruba, ele fica com pelo menos 1. O Apoio vale também com cartas de outros heróis que tiram vida (Narakayí, Mugen e Gael). Se a frente está com 1 de vida e não perde nada, ele não compra.
- Admora: o +1 vale só para o primeiro dano causado por carta no turno. Em Lâmina Ágil, só o primeiro dos dois golpes. Não vale no golpe do fim do turno.

---

## 7. Cartas

| Carta | Herói | Reino | Custo | Efeito |
|---|---|---|---|---|
| Flecha Comum | Lucille | Rubi | 1 | 2 de dano |
| Flechas Duplas | Lucille | Rubi | 2 | 2 de dano, 2 vezes |
| Arsenal Oculto | Lucille | Rubi | 1 | Compra 2 |
| Chicote Feroz | Aiyra | Esmeralda | 1 | 2 de dano |
| Muro de Espinhos | Aiyra | Esmeralda | 2 | 2 de dano; escudo 3 |
| Bênção da Floresta | Aiyra | Esmeralda | 1 | Cura 3 |
| Espírito Felino | Nara | Esmeralda | 2 | 3 de dano; 2 no mais fraco de trás |
| Energia Espiritual | Nara | Esmeralda | 1 | 1 de dano; cura 2 |
| Sabedoria da Selva | Nara | Esmeralda | 1 | Compra 1; +1 carga em quem está atrás |
| Esfera de Energia | Magnus | Diamante | 1 | 1 de dano; compra 1 |
| Explosão Galáctica | Magnus | Diamante | 3 | 7 de dano |
| Barreira Arcana | Magnus | Diamante | 1 | Escudo 3 |
| Corte Justo | Estêvão | Topázio | 2 | 4 de dano |
| Prece de Proteção | Estêvão | Topázio | 1 | Cura 1; escudo 2 |
| Martelo Divino | Estêvão | Topázio | 3 | 5 de dano; escudo 2 |
| Luz da Fé | Lira | Topázio | 1 | Cura 3 |
| Onda de Luz | Lira | Topázio | 2 | 3 de dano; cura 2 |
| Prece de Fé | Lira | Topázio | 1 | 1 de dano; +1 carga em quem está atrás |
| Ataque de Machado | Narakayí | Ametista | 1 | 3 de dano; você perde 1 de vida |
| Tormenta das Trevas | Narakayí | Ametista | 2 | 2 de dano na frente e 1 em cada um atrás |
| Ataque Violento | Narakayí | Ametista | 3 | 8 de dano; você perde 2 de vida |
| Golpe Sombrio | Mugen | Ametista | 2 | 3 de dano; cura 2 |
| Corvo das Trevas | Mugen | Ametista | 1 | 1 de dano; inimigo perde 1 carta |
| Sacrifício Negro | Mugen | Ametista | 0 | Compra 2; você perde 2 de vida |
| Golpe Traiçoeiro | Bonsilf | Safira | 1 | 2 de dano, ignora escudo |
| Tesouro do Mar | Bonsilf | Safira | 0 | +1 gema |
| Revólver de Dieu | Bonsilf | Safira | 2 | 4 de dano |
| Avanço da Guarda | Gael | Rubi | 1 | 3 de dano; você perde 1 de vida |
| Golpe de Alabarda | Gael | Rubi | 2 | 3 de dano; escudo 2 |
| Última Linha | Gael | Rubi | 3 | 5 de dano; +1 carga em quem está atrás |
| Corvo Mensageiro | Novak | Diamante | 1 | 1 de dano no mais fraco de trás; compra 1 |
| Estudo Proibido | Novak | Diamante | 0 | +1 carga em quem está atrás; você perde 1 de vida |
| Pulso Corrompido | Novak | Diamante | 2 | 4 de dano, ignora escudo; você perde 1 de vida |
| Lâmina Ágil | Admora | Safira | 1 | 1 de dano, 2 vezes |
| Golpe de Cutelo | Admora | Safira | 2 | 3 de dano, ignora escudo |
| Abordagem | Admora | Safira | 3 | 6 de dano; inimigo perde 1 carta |
| Recompensa | todos | Neutro | 1 | Compra 2 |
| Bússola de Calico | todos | Neutro | 1 | Compra 1; +1 carga em quem está atrás |

Corvo Mensageiro sem ninguém no banco inimigo não causa dano, só compra.

As neutras entram uma vez em todo baralho. Cada uma das outras entra duas vezes, junto com o seu herói.

### Régua usada para criar cartas
Referência tirada das cartas atuais, não uma regra fixa:

| Custo | Dano puro | Uso comum |
|---|---|---|
| 0 | - | Troca um recurso por outro |
| 1 | 2 (3 se você perder 1 de vida) | Ou cura 3, escudo 3, compra 2 |
| 2 | 4 | Ou 3 de dano mais um efeito pequeno |
| 3 | 7 (8 se você perder 2 de vida) | Ou 5 de dano mais escudo 2 |

---

## 8. Progresso e rivais

São três duelos em sequência. Vencer os três dá o título de campeão.

| Ordem | Rival | Time | Como joga |
|---|---|---|---|
| 1 | Patrulha do Bosque | Aiyra, Lucille, Nara | Erra de propósito: 30% das jogadas são ao acaso |
| 2 | Ordem do Sol | Estêvão, Lira, Magnus | Joga bem o próprio turno |
| 3 | Corte da Noite | Narakayí, Mugen, Bonsilf | Joga bem e evita deixar a frente em perigo |

- Perder permite revanche contra o mesmo rival, com o mesmo time ou outro.
- Desistir ou voltar ao menu recomeça do primeiro rival.
- O jogo guarda o último time, as aulas já vistas e as opções. **Não** guarda em qual rival você parou.

---

## 9. Telas

1. **Título:** Jogar, Coleção, Como jogar, Opções, Sair (Sair não aparece no navegador).
2. **Monte seu time:** 3 vagas grandes em cima (frente no centro), os heróis no meio, em 6 colunas (uma por reino, 2 heróis cada), e os detalhes embaixo, com as 3 cartas do herói.
   - Tocar em um herói põe na primeira vaga livre, começando pela frente. Tocar de novo tira.
   - O botão Aleatório sorteia os 3. O último time usado já vem montado.
3. **Tutorial:** não tem tela própria. As aulas acontecem dentro do duelo (ver "Tutorial em jogo", abaixo).
4. **Duelo.**
5. **Resultado:** próximo duelo ou revanche, mudar o time, menu.

**Coleção** (pelo menu): as 38 cartas, em uma fila por herói, com as neutras no fim. Tem filtro por reino. Tocar em uma carta ou herói mostra em tamanho grande, com o texto. É só consulta: todas as cartas já estão liberadas.

Durante o duelo, a pausa tem opções, lista de símbolos e desistir.

### Tutorial em jogo
Não há mais texto antes da primeira partida. Cada mecânica ganha uma **aula** no momento em que aparece pela primeira vez, dentro do duelo.
- Uma aula por vez, em um cartão com título, texto que aparece letra por letra e os ícones do assunto. A tela escurece e deixa claro só o que a aula fala (o herói, as gemas, a mão, o botão ATACAR).
- Aulas de ação (jogar carta, trocar, escolher quem entra) esperam você fazer. As outras têm o botão ENTENDI.
- A primeira partida segue a ordem do jogo: objetivo, herói da frente, gemas, cartas, o golpe, cargas, a troca, Apoio e Entrada. Depois, cada mecânica (um herói caiu, um herói a menos, escudo, cura, veneno, roubar e descartar, fúria) aparece na primeira vez que acontece, em qualquer duelo.
- PULAR TUTORIAL, no cartão, desliga todas as aulas.
- COMO JOGAR, no menu, reúne os 16 assuntos com VISTO ou NOVO, para reler quando quiser. REFAZER O TUTORIAL devolve todas as aulas para a próxima partida.

### Dois formatos de tela
O jogo é pensado para dois formatos: **em pé** (9:16), no celular, e **deitado** (16:9), no computador. **O duelo existe nos dois; o deitado ainda está em teste, à espera de aprovação.** Os menus só existem em pé. O formato segue a janela: mais larga que alta, o duelo fica deitado. No navegador do computador, é sempre deitado. O jogador pode fixar o formato em "Tela do duelo" (Auto, Paisagem ou Retrato), nas Opções ou na pausa.

Toda feature nova deve ser desenhada para os dois desde a ideia:
- **O jogo é o mesmo.** Regras, cartas, números e informações não mudam. Só mudam o lugar e o tamanho das coisas.
- **Cada formato tem o seu desenho.** O deitado aproveita a largura, em vez de mostrar a tela em pé no meio de duas faixas vazias.
- **Nada some.** O que aparece em um formato também aparece no outro, no máximo a um toque de distância.
- **Dedo e mouse fazem tudo.** Passar o mouse por cima pode adiantar uma informação, mas nunca ser o único jeito de ver.
- **A troca continua a estrela.** Nos dois, dá para ver ao mesmo tempo quem está na frente, quem está atrás e as cargas.

Ao propor uma feature, responda:

| Pergunta | Em pé | Deitado |
|---|---|---|
| Onde fica na tela? | | |
| O que ela cobre enquanto aparece? | | |
| Como se usa com o dedo? E com o mouse? | | |
| O texto continua legível? | | |

### Organização do duelo
Formato em pé:

| Área | O que tem |
|---|---|
| Topo | Pausa, nome do rival, gemas e mão do inimigo |
| Metade de cima | Time inimigo: frente no centro, banco dos lados |
| Metade de baixo | Seu time, espelhado |
| Abaixo do time | Suas gemas e o botão ATACAR |
| Base | Sua mão em leque |

Formato deitado:

| Área | O que tem |
|---|---|
| Lado esquerdo | Seu time: banco na ponta, frente perto do centro |
| Lado direito | Time inimigo, espelhado, com os heróis virados para os seus |
| Centro | Carta jogada e avisos |
| Topo | Pausa, mão, gemas e nome do rival |
| Base | Suas gemas, sua mão em leque e o botão ATACAR |

### Controles
| Ação | Gesto |
|---|---|
| Jogar carta | Arrastar para cima, ou tocar duas vezes |
| Trocar | Arrastar um herói de trás até a frente |
| Ver um herói | Tocar nele |
| Terminar o turno | Botão ATACAR |
| Tela cheia no computador | F11 |

---

## 10. Clareza das informações

- **Bandeira azul:** Apoio, o que ele dá agora.
- **Seta amarela:** Entrada, já com o valor das cargas atuais.
- **Raio amarelo:** carga. **Hexágono azul:** gema. As formas são diferentes de propósito.
- **Prévia de dano:** a barra do inimigo pisca e mostra quanto ele vai perder antes de confirmar.
- **Etiqueta da troca:** ao arrastar um herói, aparecem o custo e o resultado.
- **Janela do herói:** vida, golpe, cargas e os dois efeitos em texto. Já teve uma tabela de ícones com o valor para cada carga, retirada porque poluía.
- **Golpe verde:** está maior que o normal do herói.
- **Botão ATACAR pulsando:** não há mais nada que você possa pagar.
- **Bordas vermelhas:** seu herói da frente tem 4 de vida ou menos.
- **Cartas:** ícone e número grandes; o texto só aparece na carta ampliada.

---

## 11. Sensação de jogo

| Momento | Resposta |
|---|---|
| Passar por uma carta | Ela cresce, as vizinhas abrem espaço, som curto |
| Escolher herói | Ele voa da lista até a vaga e chega com batida, luz e faíscas na cor do reino; na lista fica cinza com o selo NO TIME |
| Time completo | Os três brilham, a tela ondula e o botão LUTAR pulsa |
| Time aleatório | Um brilho corre pelos heróis antes de cada sorteado |
| Jogar carta | Voa ao centro, brilha na cor do reino e se desfaz; cartas seguidas mostram COMBO |
| Golpe | Recuo, avanço, batida, corte de luz, tremor e uma pausa curta no tempo |
| Dano | Número, tremor e partículas crescem com o valor |
| Entrada | Salto à frente, uma nota por carga, onda na tela |
| Queda | Câmera lenta, a carta se desfaz em pixels e some |
| Escudo | Um escudo grande surge no meio da carta e vai para cima da vida; o contorno azul sobe em volta |
| Vitória | Confete e faixa |

Tremor pode ser desligado, e há um modo de animações rápidas. Som e música têm volumes separados. "Tela do duelo" fixa paisagem ou retrato.

---

## 12. Mundo, arte e som

### Reinos no jogo
| Pedra | Reino | Ideia | Cor |
|---|---|---|---|
| Rubi | Rhedoria | Povo trabalhador e resistente | Vermelho |
| Esmeralda | Sylvanor | Vida em harmonia com a floresta | Verde |
| Diamante | Crystalion Arcadia | Magia e ciência avançadas | Azul-claro |
| Topázio | Sandaurelis | Fé, templários e clero | Dourado |
| Safira | Abylmar | Navegação, comércio e pirataria | Azul |
| Ametista | Frostbane | Magia mística e profana | Roxo |

### Heróis na história
O fio que liga as histórias é o roubo da **Joia da Alma**, que empurra os reinos para a guerra. O jogo ainda não conta nada disso.

- **Lucille:** caçadora de 17 anos que sustenta a família com o arco.
- **Aiyra:** nascida de uma flor sagrada, protege a floresta e teme os templários de Topázio.
- **Magnus:** mago nobre do Conselho Diamante, orgulhoso e ambicioso.
- **Narakayí:** feiticeiro que voltou do exílio e hoje governa Ametista.
- **Estêvão:** paladino de 19 anos, criado pela igreja, que descobre um plano sujo dentro dela.
- **Bonsilf:** capitã pirata de 28 anos que finge ajudar na guerra para roubar a Joia. O arquivo de história escreve "Bonnsif": **definir a grafia oficial.**
- **Gael:** jovem de 19 anos da Guarda Real de Rhedoria, filho de agricultores. Foi um dos únicos sobreviventes da emboscada à caravana que levava a Joia da Alma para Diamante, e luta com sua alabarda para recuperá-la antes que a guerra destrua seu povo.
- **Novak Flamvell:** aprendiz rebelde de 18 anos, filho do líder da ordem de magos de Crystalion Arcadia. Oprimido pela pressão do pai e pela genialidade de seu mestre, roubou pesquisas da academia e recorreu à Magia Negra e à invocação de corvos, corrompendo o próprio braço em busca de poder.
- **Admora:** pirata de 16 anos de Abylmar, conhecida como "Mestre do Cutelo" e mão direita de Bonsilf. Fugiu de casa, foi escravizada por outra tripulação e salva por Bonsilf. Luta com espada curta e cutelo para provar seu valor e conquistar a Joia ao lado da capitã.
- **Nara, Lira e Mugen:** não aparecem no arquivo de história do projeto. **A escrever.**

### Arte
**Pixel art** em tudo: heróis, cartas, cenários, botões, ícones e efeitos. Molduras douradas com a pedra e a cor do reino. Títulos na fonte Jersey 15.
- **Heróis:** pose parada, mostrando rosto e tronco. Só a carta flutua. As pernas ficam atrás do nome, da vida e do golpe.
- **Cartas de uso:** a arte vai até a borda dourada, sem moldura interna.
- **Vida e golpe** aparecem na carta do herói no duelo, na Coleção e na escolha do time.
- **Escudo:** ícone com o número acima da vida e contorno azul em volta da carta.
- **Os 12 personagens são autorais.** **Ainda provisórios:** os cenários dos heróis e as artes das 9 cartas de Gael, Novak e Admora.
- **Enquadramento:** zoom de 75% para desenhos de cerca de 110 pixels de altura e de 62% para os de 134, para todos ficarem do mesmo tamanho, do topo até o quadril, para as armas aparecerem. Cada herói tem posição e zoom próprios, no personagem e no cenário, ajustados em um editor que mostra a carta na hora. Passo a passo no [guia das artes](ARTES.md).

### Som
Uma música de fundo, escolhida pelo autor, toca sem parar no menu e no duelo (`assets/sfx/bgm.ogg`). Os efeitos vêm de um pacote da Asset Store (Ultimate SFX Bundle). Foram escolhidos por nome e medidas, sem audição, e são **provisórios**. Veneno, fúria e descarte ainda não têm som próprio.

---

## 13. Equilíbrio

### Metas
| Medida | Meta | Hoje |
|---|---|---|
| Vitórias de cada herói | 45% a 55% | 39% a 63% |
| Quem começa vence | 48% a 52% | cerca de 51% |
| Duração | 5 a 7 rodadas | 6 rodadas (mediana) |
| Trocas por partida, somando os dois lados | 3 ou mais | cerca de 3 |
| Partidas travadas | 0 | 0 |

As metas são uma proposta para guiar os ajustes. Pode mudá-las.

### Vitórias por herói
Times ao acaso entre os 12 heróis, já com o ajuste de Nara, Gael e Lira. A IA do jogo é a de nível 1, em 100 mil partidas (margem menor que 1 ponto). A IA forte foi feita só para testes e prevê a resposta do rival: 5 mil partidas, margem de uns 2 pontos.

| | Admora | Gael | Magnus | Narakayí | Lucille | Bonsilf | Estêvão | Lira | Novak | Aiyra | Nara | Mugen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| IA do jogo | 63% | 59% | 56% | 56% | 50% | 49% | 48% | 46% | 45% | 44% | 44% | 39% |
| IA forte | 57% | 56% | 54% | 54% | 45% | 45% | 46% | 53% | 46% | 54% | 53% | 36% |

Com a IA forte, o ajuste levou Nara de 60% para 53%, Gael de 61% para 56%, Lira de 58% para 53%, e a dupla Nara + Magnus de 69% para 62%.

### O que esses números não dizem
O computador não é uma pessoa. Antes da mudança de efeitos, Nara vencia 52% nas simulações, mas era sentida como forte demais por quem jogava. **Quando os dois discordam, vale a sensação de quem joga.**

### Pontos de atenção
1. **Admora** (57% a 63%) é agora a mais forte.
2. **Nara + Magnus** ainda vence cerca de 60%. Se continuar incomodando, a opção já simulada é enfraquecer Espírito Felino e Energia Espiritual em vez do golpe de Nara.
3. **Nara** depende de quem joga: 44% com a IA do jogo, 53% com a IA forte.
4. **Mugen** (36% a 39%) está bem abaixo da meta.

---

## 14. Próximos passos

### Situação de cada parte (30/12/2026)
| Situação | O que é |
|---|---|
| **Definido** | Regras, 12 heróis, 38 cartas, 3 rivais, tutorial em jogo, visual em pixel art, sala com código para o duelo com amigo |
| **No jogo, em teste** | Poses de ataque, dor e vitória; duelo deitado; artes das 9 cartas de Gael, Novak e Admora; efeitos sonoros |
| **Em teste, fora do jogo** | Novos caminhos de pixel art para heróis, poses e skins. As paletas novas dos 6 reinos estão aprovadas para gerar artes, mas as cores do jogo ainda são as antigas |
| **Em espera** | Mudanças de regra, equilíbrio e progressão. O autor volta a isso depois |

### Perguntas em aberto
- O veneno é fácil de entender e divertido?
- Aiyra ainda vale um lugar no time?
- A troca dá vontade de usar, ou parece obrigação?
- As aulas em jogo ensinam sem cansar, ou alguém pula sem ler?
- Três rivais bastam para medir se o jogo prende?

### Pendências conhecidas
- Aprovar o duelo deitado (16:9) e, depois, criar os menus deitados.
- Jogar em celular de verdade: toque, tamanho do texto e fluidez.
- Ouvir os sons no jogo e trocar os que não combinam. Conferir se a licença do pacote permite os arquivos em repositório público.
- Aprovar ou trocar as artes das 9 cartas novas e os cenários dos heróis.
- Pôr no jogo o crédito da CraftPix.net, exigido por algumas artes das cartas.
- Decidir se Admora e Mugen precisam de ajuste. Ver seção 13.
- Gael, Novak e Admora ainda não aparecem em nenhum time rival.
- Ajustar posição e zoom de cada herói no editor.
- A lista de símbolos ainda mostra "Causa dano e cura", que nenhum efeito usa mais.
- Guardar em qual rival o jogador parou.

### Ideias para depois (nada disto está decidido)
- Bônus por juntar heróis do mesmo reino.
- Caminho com recompensas entre os duelos.

---

## 15. Histórico do design

| Etapa | O que mudou |
|---|---|
| Debate inicial | Três designers propuseram 6 ideias. Ficou a base: 1 na frente, 2 atrás juntando carga, troca com Entrada. |
| Primeira versão | Vida de 12 para 16, porque as partidas acabavam cedo. Entrou a Fúria. |
| Clareza | Cargas viraram raios. Entraram faixas de Apoio e Entrada, etiqueta da troca e símbolos. |
| Votação | Sete heróis ganharam efeitos novos. Lucille e Bonsilf ficaram como estavam. |
| Ajuste | Golpes de 6 heróis mudaram, a cura de Aiyra subiu e o veneno de Mugen ganhou limite de 2. |
| Versão web | Publicada no GitHub Pages. |
| Veneno | Antes, perdia 1 por veneno e depois 1 veneno some. Agora perde vida igual ao veneno e todo o veneno some. |
| Menus e ritmo | Fúria da rodada 9 para a 5. Nova tela de montar o time, com sorteio. Coleção de cartas. Saíram o nome "Linha de Frente" e a tabela de cargas. |
| Tutorial em jogo | As 5 páginas de texto viraram aulas dentro do duelo, uma por mecânica, com destaque na tela. A consulta ficou em Como jogar. |
| Vitória | Para vencer é preciso derrubar os 3 heróis do rival, não só 2. As caveiras passaram de 2 para 3. |
| Nerf da Bonsilf | A Entrada deixou de roubar. Agora descarta 1 carta do inimigo; com 3 cargas, rouba 1 em vez disso. |
| Pixel art | O visual inteiro virou pixel art, com logo novo. As ilustrações antigas saíram. |
| Cartas mais limpas | Saiu a moldura interna das cartas e a contagem de caveiras: a carta destruída já mostra a queda. O escudo ganhou ícone próprio. |
| 12 heróis | A escolha do time passou a ter 2 posições por reino, com 3 marcadas "EM BREVE". |
| Primeiros personagens autorais | Entraram 6 dos 9. O zoom baixou de 100% para 75%, porque os heróis estavam perto demais, e cada um passou a ter ajuste próprio em um editor. |
| Versão web em pixel art | Publicada com os 6 autorais e o resto provisório. |
| Gael, Novak e Admora | Cada reino passou a ter 2 heróis: 12 heróis e 38 cartas. Todos os personagens agora são autorais. |
| Rivais sem espelho e música | O desenho do herói aparece igual nos dois lados. Entrou a música de fundo escolhida pelo autor. |
| Ajuste de Admora e Novak | Admora: golpe de 3 para 2. Novak: golpe de 2 para 3, e a Entrada tira 1 de vida em vez de 2. Escolha do autor, depois da simulação. |
| Duelo deitado | O duelo ganhou a versão 16:9 para computador, com os times lado a lado e os rivais virados para o jogador. Publicado na web. |
| Ajuste de Nara, Gael e Lira | Jogadores reclamaram de Nara com Magnus. Nara: golpe de 3 para 2. Gael: a Entrada dá no máximo 1 de escudo. Lira: a Entrada cura no máximo 2. Escolha do autor, depois de simular todas as combinações. |

### Ideias recusadas
| Ideia | Por que não |
|---|---|
| Caveiras contando as quedas | Informação repetida |
| Troca grátis | Trocar todo turno seria sempre o melhor, sem pensar |
| Banco escondido | Viraria sorte em vez de estratégia |
| Carta que ataca e também defende | Quem protege agora são os heróis |
| Entrada de Nara com dano fixo | Era boa até sem carga, e tirava o sentido de esperar |
| Aiyra curando o time todo | Deixava o time difícil demais de derrubar |

O registro técnico das decisões está em `AGENTS.md`.
