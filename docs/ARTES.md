# Guia das artes: como colocar os desenhos no jogo

Serve para o autor, fazendo à mão, e para um agent que receba o pedido "atualize as artes seguindo o docs/ARTES.md".

## Heróis: use o editor
1. Dois cliques em `EDITAR_HEROIS.bat`. O editor abre no navegador. Deixe a janela preta aberta enquanto usa.
2. Escolha o herói na esquerda.
3. Em **Personagem**, clique em **Trocar imagem** ou solte o PNG em cima da carta.
4. Arraste para posicionar e use a roda do mouse para o zoom. Em **Cenário**, faça o mesmo com o fundo.
5. **Salvar**, e depois **Abrir o jogo**.

Cada herói tem posição e zoom próprios, e o cenário também. As prévias de baixo mostram a carta na frente, atrás, no lado do rival e na seleção.

| Botão ou opção | O que faz |
|---|---|
| Centralizar | Põe o desenho no meio, com o topo na altura padrão |
| Preencher a janela | Ajusta o cenário para cobrir a carta toda |
| Usar este zoom em todos | Copia o zoom do personagem para todos os heróis |
| Voltar ao salvo | Desfaz as mudanças daquele herói |
| Mostrar raios de carga | Mostra o que cobre o alto da carta quando o herói está atrás |
| Ver o que ficou fora | Mostra, apagado, o que a moldura cortou |
| Setas | Movem 1 ponto. Com Shift, 10. Clique antes na carta |
| Ctrl+Z e Ctrl+S | Desfazer e salvar |

- Abra o PNG de `assets/herois/` direto no Aseprite e salve por cima: o editor se atualiza sozinho, e o jogo também, ao reabrir a tela.
- Ao trocar uma imagem pelo editor, a anterior fica guardada em `arte_pixel/antigos/`.

## O desenho
| Item | Regra |
|---|---|
| Personagem | PNG em **1x**, corpo inteiro, fundo transparente, 104 a 114 pixels de altura. Não use o 8x |
| Cenário | PNG de **88 x 124 pixels**, com zoom 75: cobre a carta e fica com o pixel do mesmo tamanho que o do personagem. Outros tamanhos também funcionam |
| Zoom padrão | **75%**. Aparece do topo até o quadril |
| Lado | Todos olhando para o mesmo lado. O jogo espelha o personagem no lado do rival. O cenário não espelha |
| Bordas | Pixel cheio ou vazio, sem suavizar |

**Não desenhe** moldura, nome, vida, golpe nem gema. O jogo também põe um contorno escuro de 1 pixel em volta do personagem.

## O arquivo que o jogo lê
`assets/herois/herois.json`, uma linha por herói. O editor escreve, mas dá para mudar à mão:

```
"lucille": {"sprite": "lucille.png", "x": 7, "y": 0, "zoom": 75, "fundo": "lucille_fundo.png", "fundo_x": 0, "fundo_y": 0, "fundo_zoom": 100}
```

- `x` positivo vai para a direita e `y` positivo vai para baixo. A carta tem 468 x 642 pontos.
- Com `x` e `y` em 0, o arquivo do personagem fica no meio, com o topo na linha padrão. O cenário fica no centro da janela.
- Com zoom 100, cada pixel do desenho tem o tamanho de um pixel da moldura.
- Nomes: `<id>.png` e `<id>_fundo.png`, minúsculos e sem acento. Ids: lucille, aiyra, nara, magnus, estevao, lira, narakayi, mugen, bonsilf.

### Se der errado
| O que aparece | O que fazer |
|---|---|
| "a janela preta do editor foi fechada" | Abra o `EDITAR_HEROIS.bat` de novo, sem fechar a página, e salve |
| "não tem fundo transparente" | O personagem foi salvo com o fundo junto |
| "parece ampliado" | Use o arquivo 1x |
| `python` não é reconhecido | Instale o Python |
| Herói vazio no jogo | O nome do arquivo no JSON não existe na pasta. Troque a imagem pelo editor |

## Arte das cartas de uso (opcional)
Ainda não passam pelo editor:
- **64 x 64 pixels**, PNG, com o fundo já desenhado.
- Pasta `arte_pixel/cartas/`, com o id da carta: `muro.png`, `flecha_comum.png`. Os ids estão em `CARTAS`, no arquivo `scripts/data.gd`.
- Depois de salvar, dois cliques em `ATUALIZAR_ARTES.bat`, que precisa do Python com a biblioteca Pillow (`pip install pillow`). Ele avisa se o tamanho ou o nome estiver errado.
- A moldura cobre 1 pixel de cada lado e o nome cobre os 5 de baixo. O custo e o símbolo do tipo ficam por cima dos cantos do alto.

## Os 3 heróis novos
A tela de montar o time já tem as 12 posições: 6 colunas, uma por reino, com 2 heróis cada. Faltam um de **Rubi**, um de **Diamante** e um de **Safira**. Por enquanto aparece uma carta "EM BREVE", que não pode ser escolhida.

Só a arte não basta para o herói entrar. O autor precisa decidir:

| O que | Exemplo |
|---|---|
| Nome e reino | Lucille, Rubi |
| Golpe | 1, 2 ou 3 |
| Apoio (enquanto está atrás) | O golpe do herói da frente causa +1 |
| Entrada (ao ir para a frente) | Causa 1 de dano por carga |
| 3 cartas próprias | Nome, custo e efeito de cada uma |

Quando o herói entra em `scripts/data.gd`, a carta "EM BREVE" daquele reino some sozinha. Sem arte, ele aparece como um vulto, para dar para testar antes.

## Para agents
- Leia também o [AGENTS.md](../AGENTS.md), seções "Visual pixel art" e "Criar um herói".
- **Não redesenhe nem redimensione** a arte do autor. Para enquadrar, mude só o `herois.json`. Os originais ficam em `docs/Sprites/`: trabalhe com cópias.
- **Não mude posição nem zoom que o autor já ajustou.** Ao trocar um desenho, mantenha os números.
- Arquivos com outro nome: confirme com o autor quem é quem. Até aqui: `arqueiro` = lucille, `cavaleiro` = estevao, `driade` = aiyra, `guerreiro` = narakayi, `mago` = magnus, `pirata` = bonsilf.
- Não invente efeitos para os heróis novos. Quem decide é o autor.

Passos:
1. Copiar os PNG para `assets/herois/<id>.png` e `<id>_fundo.png`, e apontar no `herois.json`.
2. `$G --headless --path . --import`
3. `bash tools/rodar.sh C:/pasta_temporaria --menus` e um duelo com `--rapido --fase=0`. **Olhe as fotos:** rosto cortado, corpo flutuando, herói que some no cenário.
4. Mostrar as fotos ao autor e dizer o que ficou estranho.
5. Marcar a lista abaixo.

## Antes de publicar
`arte_pixel/`, `assets/pixel/` e os `*_provisorio.png` ficam fora do Git, porque ainda há arte de terceiros. Os seus desenhos, em `assets/herois/`, podem ir para o Git; até o próximo envio, **guarde uma cópia em outro lugar.** A versão web atual foi publicada com artes provisórias, por decisão do autor. Falta trocar o que não está marcado:

- [ ] 9 heróis de hoje (prontos: Lucille, Estêvão, Aiyra, Narakayí, Magnus e Bonsilf; faltam Nara, Lira e Mugen)
- [ ] 3 heróis novos
- [ ] Ícones das 29 cartas de uso
- [ ] Cenários dos heróis (hoje são CC0, podem ficar se você gostar)
- [x] Cenários dos menus e do duelo (CC0)
- [x] Molduras, botões, gemas e símbolos (feitos por código)

Com a lista completa, tirar `assets/pixel/` do `.gitignore`, para uma cópia nova do repositório funcionar.
