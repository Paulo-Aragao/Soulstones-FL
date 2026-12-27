# Molduras e cenarios do visual pixel art. Usado por tools/pixel.py.
# Moldura dourada: carta de 74x102 (pixel de 4) e heroi de 78x107 (pixel de 6).
import os, re
from PIL import Image, ImageDraw, ImageFilter
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..',''); E=A+'arte_pixel/'
D=open(A+'scripts/data.gd',encoding='utf-8').read()
COR={k:tuple(int(c[i:i+2],16) for i in (0,2,4)) for k,c in re.findall(r'"(\w+)": \{"nome": "[^"]+", "cor": Color\("(\w{6})"\)',D)}
HEROIS=re.findall(r'"(\w+)": \{"nome": "[^"]+", "reino": "\w+", "golpe"',D)      # na ordem do data.gd
REINO=dict(re.findall(r'"(\w+)": \{"nome": "[^"]+", "reino": "(\w+)"',D))     # herois e cartas
PRETO=(26,17,24)
def mix(a,b,k): return tuple(round(x+(y-x)*k) for x,y in zip(a[:3],b[:3]))
def rampa(c): return [mix(c,(255,255,255),.45),mix(c,(20,12,30),.08),mix(c,(20,12,30),.38),mix(c,(20,12,30),.62)]
OURO=[(255,238,130),(226,170,44),(160,100,28),(94,54,30)]

def cruz(q):
    o=q.copy(); a,b=q.load(),o.load()
    for y in range(1,q.height-1):
        for x in range(1,q.width-1):
            if not(a[x-1,y] and a[x+1,y] and a[x,y-1] and a[x,y+1]): b[x,y]=0
    return o
def niveis(m):      # distancia ate a borda: 1 = pixel mais externo
    w,h=m.size; q=Image.new('L',(w+2,h+2)); q.paste(m,(1,1)); lv={}
    for n in range(1,7):
        r=q.filter(ImageFilter.MinFilter(3)) if n%2 else cruz(q)
        a,b=q.load(),r.load()
        for y in range(h+2):
            for x in range(w+2):
                if a[x,y] and not b[x,y]: lv[(x-1,y-1)]=n
        q=r
    return lv
def forma(w,h,mx,my,ponta):     # silhueta; mx,my = folga em volta; ponta = altura do bico de cima
    m=Image.new('L',(w,h)); d=ImageDraw.Draw(m); x0,y0,x1,y1=mx,my,w-1-mx,h-1-my; c=w//2; j=w-1-c; k=6 if ponta>2 else 3
    esq=[(x0,y0+k+3),(x0+2,y0+k),(x0+6,y0+k-2),(c-15,y0+k//3),(c-8,y0-ponta//3),(c-1,y0-ponta)]     # ombro curvo que sobe ate o bico
    base=[(c-2,y1+ponta//2),(c-8,y1),(x0+6,y1),(x0+2,y1-2),(x0,y1-6)]
    e=lambda p:(w-1-p[0],p[1])
    d.polygon(esq+[e(p) for p in esq[::-1]]+[e(p) for p in base[::-1]]+base,fill=255)
    return m
def aro(im,m,larg):   # borda: preto, ouro (larg pixels), preto; devolve a mascara de dentro
    lv=niveis(m); p=im.load(); w,h=im.size; dentro=Image.new('L',(w,h)); q=dentro.load(); mm=m.load()
    for y in range(h):
        for x in range(w):
            if not mm[x,y]: continue
            n=lv.get((x,y),9)
            if n in (1,larg+2): c=PRETO
            elif n<larg+2:
                claro=x*h+y*w<w*h; t=(n-2)/(larg-1)          # luz de cima e da esquerda
                c=OURO[(0 if t<.5 else 1) if claro else (1 if t<.5 else 2)]
                if larg>2 and n==larg+1: c=OURO[2 if claro else 3]
                if (x*2+y)%37<3 and n==2: c=OURO[0]
                if (x+y*2)%41<3 and n>2: c=OURO[2]
            else: q[x,y]=255; continue
            p[x,y]=c+(255,)
    return dentro
def gema(d,x,y,cr,r=3,ouro=False):
    R=rampa(cr); L=lambda k:[(x-k,y),(x,y-k),(x+k,y),(x,y+k)]
    if ouro: d.polygon(L(r+3),fill=PRETO); d.polygon(L(r+2),fill=OURO[1]); d.line([(x-r-2,y),(x,y-r-2)],fill=OURO[0]); d.line([(x+1,y+r+1),(x+r+1,y+1)],fill=OURO[2])
    d.polygon(L(r+1),fill=PRETO); d.polygon(L(r),fill=R[1]); d.polygon([(x-r+1,y),(x,y-r+1),(x,y)],fill=R[0]); d.line([(x+1,y+r-1),(x+r-1,y+1)],fill=R[2])
    if r>2: d.point((x-1,y-1),fill=(255,255,255))
# canto de folhagem dourada: 1 claro, 2 medio, 3 escuro, # contorno
CANTO=("2112211#..","1332#331#.","13#11#23#.","22#2321#..","2#233##...","13#1#.....","132#......","#31#......",".##.......")
def presilha(d,x,y,cr):   # fivela na lateral, com pedrinha do reino
    d.rectangle((x-3,y-5,x+3,y+5),fill=PRETO); d.rectangle((x-2,y-4,x+2,y+4),fill=OURO[1]); d.line((x-2,y-4,x-2,y+4),fill=OURO[0]); d.line((x-2,y-4,x+2,y-4),fill=OURO[0]); d.line((x+2,y-3,x+2,y+4),fill=OURO[2])
    R=rampa(cr); d.rectangle((x-1,y-2,x+1,y+2),fill=PRETO); d.line((x,y-1,x,y+1),fill=R[1]); d.point((x,y-1),fill=R[0])
def faixa(im,cr,y0,y1,xa,xb):  # fita do nome, com filete dourado e pontas dobradas para tras
    d=ImageDraw.Draw(im); R=rampa(mix(cr,(70,40,60),.35))
    for s,x in ((-1,xa),(1,xb)): d.polygon([(x-s*5,y0+3),(x,y0+3),(x-s*2,(y0+y1)//2+2),(x,y1+3),(x-s*5,y1+3)],fill=R[3],outline=PRETO)
    i,j=xa+3,xb-3; d.rectangle((i,y0,j,y1),fill=PRETO); d.rectangle((i+1,y0+1,j-1,y1-1),fill=R[2])
    d.line((i+1,y0+1,j-1,y0+1),fill=OURO[1]); d.line((i+4,y0+1,j-14,y0+1),fill=OURO[0]); d.line((i+1,y1-1,j-1,y1-1),fill=OURO[2])
    d.line((i+1,y0+2,j-1,y0+2),fill=R[1]); d.line((i+1,y1-2,j-1,y1-2),fill=R[3])

def carta(r):
    cr=COR[r]; W,H=74,102; im=Image.new('RGBA',(W,H)); m=forma(W,H,2,2,2); q=aro(im,m,2).load()
    for y in range(H):
        for x in range(W):
            if not q[x,y] or y<64: continue      # acima do nome fica vazado: a arte aparece por baixo
            c=mix(cr,(30,18,42),.70); a=(x+y)%12; b=(x-y)%12      # couro com losangos
            if a<2 or b<2: c=mix(c,(0,0,0),.30)
            elif a==2 or b==10: c=mix(c,cr,.22)
            if y>76: c=mix(c,(20,12,28),.42 if 9<x<64 and 78<y<95 else .1)   # miolo mais escuro, para numero e texto
            im.putpixel((x,y),c+(255,))
    d=ImageDraw.Draw(im)
    for ex,x0 in ((1,6),(-1,W-7)):                                 # so os cantos de baixo, menores
        for j,ln in enumerate(CANTO[:6]):
            for i,k in enumerate(ln[:7]):
                if k!='.': im.putpixel((x0+ex*i,H-7-j),(PRETO if k=='#' else OURO[int(k)-1])+(255,))
    faixa(im,cr,64,76,1,W-2)
    gema(d,W//2,H-4,cr,2)
    return im
def arte_carta(ic):     # icone 16x16 ampliado 4 vezes, recortado pela moldura externa; a base fica atras do nome
    W,H=74,102; im=Image.new('RGBA',(W,H)); de=aro(im,forma(W,H,2,2,2),2); o=Image.new('RGBA',(W,H))
    q=Image.new('RGBA',(W,H)); q.paste(ic.resize((64,64),0).convert('RGBA'),(5,5)); r=Image.new('L',(W,H)); r.paste(de.crop((0,0,W,67)),(0,0))
    o.paste(q,(0,0),r); return o

# ---------- paineis e botoes: 24x24 com cantos de 8, esticados no meio ----------
# Tres camadas: fundo (recebe a cor do painel), cor (recebe a cor da borda) e ouro (cor fixa).
def painel(botao,fino):
    N=24; m=Image.new('L',(N,N),255); mp=m.load()
    for y,k in enumerate((4,2,1,1) if not fino else (3,1,1)):
        for x in range(k):
            for p in ((x,y),(N-1-x,y),(x,N-1-y),(N-1-x,N-1-y)): mp[p]=0
    lv=niveis(m); f,c,o=[Image.new('RGBA',(N,N)) for _ in range(3)]; F,C,G=f.load(),c.load(),o.load(); larg=1 if fino else 2
    for y in range(N):
        for x in range(N):
            if not mp[x,y]: continue
            n=lv.get((x,y),9); claro=x+y<N-1
            if n in (1,larg+2): G[x,y]=PRETO+(255,)
            elif n<larg+2: G[x,y]=OURO[(0 if n==2 else 1) if claro else (1 if n==2 else 2)]+(255,)
            else:
                v=225
                if botao: v=255 if y<N//2 else 205          # luz em cima, sombra embaixo
                F[x,y]=(v,v,v,255)
                if n==larg+3: k=(255 if claro else 150) if botao else (190 if claro else 110); C[x,y]=(k,k,k,255 if botao else 200)
    if not fino:        # pedra em cada canto (painel) ou rebite (botao)
        r=1 if botao else 2
        for cx in (4,N-5):
            for cy in (4,N-5):
                for dy in range(-r-1,r+2):
                    for dx in range(-r-1,r+2):
                        q=abs(dx)+abs(dy); p=(cx+dx,cy+dy)
                        if q==r+1: G[p]=PRETO+(255,); C[p]=(0,0,0,0)
                        elif q<=r:
                            if botao: G[p]=OURO[0 if dx+dy<=0 else 1]+(255,); C[p]=(0,0,0,0)
                            else: v=255 if dx+dy<0 else 200 if dx+dy==0 else 120; C[p]=(v,v,v,255); G[p]=(0,0,0,0)
    return {'fundo':f,'cor':c,'ouro':o}

def verso():     # costas da carta: couro escuro, medalhao dourado e o S do jogo
    W,H=74,102; cr=(92,70,128); im=Image.new('RGBA',(W,H)); m=forma(W,H,2,2,2); q=aro(im,m,2).load(); d=ImageDraw.Draw(im); cx,cy=W//2,H//2
    for y in range(H):
        for x in range(W):
            if not q[x,y]: continue
            c=mix(cr,(20,14,30),.68); a=(x+y)%12; b=(x-y)%12
            if a<2 or b<2: c=mix(c,(0,0,0),.35)
            elif a==2 or b==10: c=mix(c,cr,.25)
            if a==7 and b==7: c=OURO[2]
            im.putpixel((x,y),c+(255,))
    for r,c in ((35,PRETO),(34,OURO[1]),(33,OURO[2]),(32,PRETO),(31,(26,19,40))):     # medalhao em losango arredondado
        P=[(cx-.5+sx*u*r*.86,cy-.5+sy*v*r*1.16) for sx,sy,uv in ((1,-1,((0,1),(.35,.86),(.8,.42),(1,0))),(1,1,((1,0),(.8,.42),(.35,.86),(0,1))),(-1,1,((0,1),(.35,.86),(.8,.42),(1,0))),(-1,-1,((1,0),(.8,.42),(.35,.86),(0,1)))) for u,v in uv]
        d.polygon(P,fill=c)
    S=Image.open(A+'assets/ui/s.png').convert('RGBA'); S=S.resize((31,52),Image.BOX); al=S.split()[3].point(lambda v:255*(v>110))
    S=S.convert('RGB').quantize(20).convert('RGB').convert('RGBA'); S.putalpha(al)
    sm=Image.new('L',(W,H)); sm.paste(al,(cx-16,cy-26)); im.paste(PRETO+(255,),(0,0),sm.filter(ImageFilter.MaxFilter(3))); im.alpha_composite(S,(cx-16,cy-26))
    for ex,x0 in ((1,6),(-1,W-7)):
        for ey,y0 in ((1,6),(-1,H-7)):
            for j,ln in enumerate(CANTO):
                for i,k in enumerate(ln):
                    if k!='.': im.putpixel((x0+ex*i,y0+ey*j),(PRETO if k=='#' else OURO[int(k)-1])+(255,))
    for y in (4,H-5): gema(d,cx,y,(150,96,230),2)
    return im

# ---------- cenarios ----------
def ab(n): return Image.open(E+'cenarios/'+n).convert('RGBA')
def pilha(nomes,w,h,x=0,y=0,topo=0):   # empilha camadas; topo = linhas criadas repetindo a primeira
    o=Image.new('RGBA',(w,h))
    for n in nomes:
        dx=x
        if isinstance(n,tuple): n,dx=n
        c=ab(n); q=Image.new('RGBA',(w,h))
        for j in range(h):
            sy=min(max(j+y-topo,0),c.height-1)
            ln=c.crop((0,sy,c.width,sy+1))
            for k in range(-(dx%c.width),w,c.width): q.paste(ln,(k,j))
        o.alpha_composite(q)
    return o.convert('RGB')
def amplia(n,k,x,y,w,h): i=ab(n); i=i.resize((i.width*k,i.height*k),0); return i.crop((x,y,x+w,y+h)).convert('RGB')
HW,HH=66,93
CEN={'lucille':lambda:pilha(['outono_1.png',('outono_2.png',70),'outono_luz.png'],HW,HH,60,6),
'aiyra':lambda:pilha(['alta_1.png','alta_2.png'],HW,HH,60,50),'nara':lambda:pilha(['ilusao_1.png',('ilusao_2.png',95)],HW,HH,30,70),
'magnus':lambda:pilha(['nuvens.png'],HW,HH,10,20),'estevao':lambda:amplia('aurora.png',2,30,0,HW,HH),'lira':lambda:amplia('deserto.png',3,30,0,HW,HH),
'narakayi':lambda:pilha(['dusk_1.png',('dusk_2.png',50),('dusk_3.png',20),('dusk_5.png',10)],HW,HH,100,20),
'mugen':lambda:ab('castelo.gif').crop((40,8,40+HW,8+HH)).convert('RGB'),'bonsilf':lambda:ab('praia.png').crop((120,25,120+HW,25+HH)).convert('RGB'),
'gael':lambda:pilha(['outono_1.png',('outono_2.png',10),('outono_3.png',30)],HW,HH,0,20),'novak':lambda:pilha(['dusk_1.png',('dusk_2.png',150),('dusk_3.png',90)],HW,HH,0,20),
'admora':lambda:pilha(['praia.png'],HW,HH,60,58)}
def fundos():   # 9:16, atras do duelo e dos menus; os _l sao 16:9, para o duelo deitado
    F={'bg1':pilha(['outono_1.png',('outono_2.png',60),('outono_3.png',62)],144,256,30,0,96),
            'bg2':pilha(['ilusao_1.png',('ilusao_2.png',10)],153,272),
            'bg3':pilha(['dusk_1.png',('dusk_2.png',70),('dusk_3.png',20),'dusk_4.png',('dusk_5.png',30)],144,256,90,0,96),
            'bg1_l':pilha(['outono_1.png',('outono_2.png',60),('outono_3.png',62)],256,144,30,16),
            'bg2_l':pilha(['ilusao_1.png',('ilusao_2.png',10)],272,153,0,100),
            'bg3_l':pilha(['dusk_1.png',('dusk_2.png',70),('dusk_3.png',20),'dusk_4.png',('dusk_5.png',30)],256,144,90,16)}
    return {k:i.point(lambda v:int(v*.74)) for k,i in F.items()}     # mais escuro, para os textos aparecerem

def vulto(k,spr):       # sombra de um heroi que ainda nao tem arte
    o=Image.new('RGBA',spr.size); o.paste(mix(COR[REINO.get(k,k)],(14,10,24),.80)+(255,),(0,0),spr.split()[3]); return o
def janela():       # parte da carta onde aparecem o cenario e o personagem
    W,H=78,107; im=Image.new('RGBA',(W,H)); m=aro(im,forma(W,H,6,7,5),3); o=Image.new('RGBA',(W,H)); o.paste((255,255,255,255),(0,0),m); return o
def moldura(re):    # tudo o que fica por cima: base escura para vida e golpe, ouro, presilhas, gema e faixa do nome
    cr=COR[re]; W,H=78,107; X,Y=6,7; im=Image.new('RGBA',(W,H)); de=aro(im,forma(W,H,X,Y,5),3).load(); p=im.load()
    for y in range(Y+66,H):
        for x in range(W):
            if de[x,y]: p[x,y]=(22,15,28,round(255*(.82 if y>Y+76 else .4)))
    d=ImageDraw.Draw(im)
    for x in (X+2,W-3-X): presilha(d,x,Y+42,cr)
    gema(d,W//2,Y+1,cr,3,True)
    faixa(im,cr,Y+67,Y+78,2,W-3)
    return im
def cenario(k):     # cenario provisorio, 66x93, recuado para o heroi saltar
    cr=COR[REINO[k]]; t=(HW,HH); f=CEN[k]().convert('RGBA') if k in CEN else Image.new('RGBA',t,mix(cr,(20,14,30),.6)+(255,))
    return Image.blend(f,Image.new('RGBA',t,mix(cr,(20,14,40),.55)+(255,)),.34)
def vaga(re,spr):   # carta "em breve": vulto 66x93 na cor do reino
    cr=COR[re]; o=Image.new('RGBA',(78,107),mix(mix(cr,(20,14,30),.6),mix(cr,(20,14,40),.55),.34)+(255,)); v=vulto(re,spr)
    s=Image.new('RGBA',o.size); s.paste(v,(6,7)); o.paste(Image.new('RGBA',o.size,(16,10,24,255)),(0,0),s.split()[3].filter(ImageFilter.MaxFilter(3))); o.alpha_composite(s)
    r=Image.new('RGBA',o.size); r.paste(o,(0,0),janela().split()[3]); r.alpha_composite(moldura(re)); return r
