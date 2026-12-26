# Gemas e icones do visual pixel art, desenhados em grade. Usado por tools/pixel.py.
# X = cor principal com luz e sombra automaticas; 1 2 3 = claro, medio, escuro; as outras letras estao em FIXAS.
import math, re
from PIL import Image, ImageDraw, ImageFilter
from molduras import PRETO, OURO, COR, D, mix, rampa
FIXAS={'w':(255,255,255),'g':(206,218,232),'h':(134,150,176),'k':PRETO,'b':(134,88,52),'o':OURO[1],'O':OURO[0],'v':(78,196,104)}
IC={k:tuple(int(c[i:i+2],16) for i in (0,2,4)) for k,c in re.findall(r'"(\w+)": Color\("(\w{6})"\)',D[D.index('const IC_COR'):D.index('const SIMBOLOS')])}
CREME=(240,226,190)

def pinta(txt,cor):       # desenho em texto -> imagem do tamanho do texto
    L=[l for l in txt.split()]; w=max(map(len,L)); L=[l.ljust(w,'.') for l in L]; h=len(L); R=rampa(cor); im=Image.new('RGBA',(w,h))
    ch=lambda x,y:0<=x<w and 0<=y<h and L[y][x]!='.'
    for y in range(h):
        for x in range(w):
            q=L[y][x]
            if q=='.': continue
            if q=='X': c=R[0] if not ch(x,y-1) or not ch(x-1,y) else R[2] if not ch(x,y+1) or not ch(x+1,y) else R[1]
            elif q in '123': c=R[int(q)-1]
            else: c=FIXAS[q]
            im.putpixel((x,y),c+(255,))
    return im
def contorno(im):
    a=im.split()[3]; o=Image.new('RGBA',im.size,PRETO+(0,)); o.paste(PRETO+(255,),(0,0),a.filter(ImageFilter.MaxFilter(3))); o.alpha_composite(im); return o
def monta(n,*camadas):    # camadas (imagem, x, y); x None = centro. Cada uma ganha contorno
    o=Image.new('RGBA',(n,n))
    for im,x,y in camadas:
        q=Image.new('RGBA',(n,n)); q.alpha_composite(im,((n-im.width)//2 if x is None else x,(n-im.height)//2 if y is None else y)); o.alpha_composite(contorno(q))
    return o
def troca(txt,pts,c):     # muda pontos (x,y) de um desenho
    L=[list(l) for l in txt.split()]
    for x,y in pts:
        if L[y][x]!='.': L[y][x]=c
    return ' '.join(map(''.join,L))

ESPADA='..........www .........wgwh ........wgwh. .......wgwh.. ......wgwh... .....wgwh.... .1..wgwh..... .21wgwh...... ..21wh....... ...21........ ..b.21....... .b...32...... O.....3......'
CORACAO='..XXX...XXX.. .XXXXX.XXXXX. XXwwXXXXXXXXX XXwXXXXXXXXXX XXXXXXXXXXXXX XXXXXXXXXXXXX .XXXXXXXXXXX. ..XXXXXXXXX.. ...XXXXXXX... ....XXXXX.... .....XXX..... ......X......'
ESCUDO='XXXXXXXXXXXX XwwwX23333XX XwXXX23333XX XwXXX23333XX XXXXX23333XX XXXXX23333XX XXXXX23333XX XXXXX23333XX .XXXX2333XX. .XXXX2333XX. ..XXX233XX.. ...XX23XX... ....X2XX.... .....XX.....'
CARTA='.XXXXXX. XXXXXXXX XXXXXXXX XXXXXXXX XXXXXXXX XXXXXXXX XXXXXXXX XXXXXXXX XXXXXXXX .XXXXXX.'
CARTINHA='XXXXX XXXXX XXXXX XXXXX XXXXX XXXXX'
SETA='......X...... .....XXX..... ....XXXXX.... ...XXXXXXX... ..XXXXXXXXX.. .XXXXXXXXXXX. ....XXXXX.... ....XXXXX.... ....XXXXX.... ....XXXXX.... ....XXXXX.... ....XXXXX....'
SETINHA='...X... ..XXX.. .XXXXX. XXXXXXX ..XXX.. ..XXX.. ..XXX..'
MAIS=[(x,y) for x,y in ((6,3),(6,4),(4,5),(5,5),(6,5),(7,5),(8,5),(6,6),(6,7))]
RAIO='......XXXX ....XXXXX. ...XXXXX.. ..XXXXX... .XXXXXXXXX XXXXXXXXX. ....XXXX.. ...XXXX... ...XXX.... ..XXX..... ..XX...... .XX....... .X........'
def icones():
    c=lambda t,k:pinta(t,IC[k]); f=lambda k,txt:monta(16,(c(txt,k),None,None)); esp=c(ESPADA,'golpe')
    return {'dano':f('dano',ESPADA),'golpe':monta(16,(esp.transpose(0),None,None),(esp,None,None)),
    'cura':f('cura',troca(CORACAO.replace('w','X'),MAIS,'w')),
    'perde':f('perde',troca(CORACAO,[(6,2),(7,2),(5,3),(6,3),(6,4),(7,4),(7,5),(8,5),(6,6),(7,6),(5,7),(6,7),(6,8),(7,8),(6,9)],'k')),
    'dreno':f('dreno','.........wwwww ..........wwww .........wwwww ........www.gg .XXX.XXXgg...g XXwXXXXXXg.... XwXXXXXXX..... XXXXXXXXX..... .XXXXXXX...... ..XXXXX....... ...XXX........ ....X.........'),
    'escudo':f('escudo',ESCUDO),
    'fura':f('fura',troca(ESCUDO,[(7,0),(6,1),(7,1),(5,2),(6,2),(4,3),(5,3),(5,4),(6,4),(6,5),(7,5),(7,6),(6,7),(7,7),(5,8),(6,8),(5,9),(5,10),(4,11),(5,11)],'k')),
    'carga':f('carga',RAIO),
    'gema':f('gema','.....1..... ...11111... .111w11111. 2111w111113 22211111333 22222133333 22222233333 22222233333 22222233333 .222223333. ...22233... .....2.....'),
    'compra':monta(16,(pinta(CARTA,mix(CREME,(110,90,120),.45)),1,1),(pinta(troca(CARTA,[(3,2),(4,2),(3,3),(4,3),(1,4),(2,4),(3,4),(4,4),(5,4),(6,4),(1,5),(2,5),(3,5),(4,5),(5,5),(6,5),(3,6),(4,6),(3,7),(4,7)],'v'),CREME),6,5)),
    'rouba':monta(16,(c(CARTA,'rouba'),4,1),(pinta(SETINHA,(255,255,255)).transpose(1),None,8)),
    'descarta':monta(16,(c(troca('.XXXXXXXX. '+'XXXXXXXXXX '*10+'.XXXXXXXX.',[(2,3),(3,4),(4,5),(5,6),(6,7),(7,8),(3,3),(4,4),(5,5),(6,6),(7,7),(7,3),(6,4),(5,5),(4,6),(3,7),(2,8),(6,3),(5,4),(4,5),(3,6),(2,7),(3,8),(6,8)],'w'),'descarta'),None,None)),
    'tras':monta(16,(pinta(CARTINHA,CREME),1,1),(pinta(CARTINHA,CREME),10,1),(c('.....X..... ....XXX.... ...XXXXX... ..XXXXXXX.. .XXXXXXXXX. ....XXX.... ....XXX.... ....XXX.... ....XXX....','tras'),2,6)),
    'espinho':f('espinho','......X...... ......X...... ..X..XXX..X.. ...XXXXXXX... ...XXXXXXX... ..XXXkkkXXX.. XXXXXkkkXXXXX ..XXXkkkXXX.. ...XXXXXXX... ...XXXXXXX... ..X..XXX..X.. ......X...... ......X......'),
    'veneno':f('veneno','.....X..... .....X..... ....XXX.... ...XXXXX... ...XXXXX... ..XwXXXXX.. .XwXXXXXXX. XXXXXXXXXXX XXkkXXXkkXX XXkkXXXkkXX XXXXXXXXXXX .XXXkkkXXX. ..XXXXXXX..'),
    'apoia':f('apoia','O.......... bXXXXXXXXXX bXXXXXXXXX. bXXXXXXXX.. bXXXXXXXX.. bXXXXXXXXX. bXXXXXXXXXX b.......... b.......... b.......... b.......... b.......... b..........'),
    'entra':f('entra',SETA),'vira':f('vira','XX....... XXXX..... XXXXXX... XXXXXXXX. XXXXXXXXX XXXXXXXX. XXXXXX... XXXX..... XX.......')}

# ---------- gemas ----------
def hexa(cx,cy,r): return [(cx+r*math.sin(math.radians(a))*1.0,cy-r*math.cos(math.radians(a))) for a in range(0,360,60)]
def gema(n,cor=None):     # sem cor = cinza, para o jogo tingir
    b=Image.new('L',(n,n)); ImageDraw.Draw(b).polygon(hexa((n-1)/2,(n-1)/2,(n-1)/2),fill=255); t=Image.new('L',(n,n)); ImageDraw.Draw(t).polygon(hexa((n-1)/2,(n-1)/2,(n-1)/2*.60),fill=255)
    o=Image.new('RGBA',(n,n)); m=(n-1)/2
    for y in range(n):
        for x in range(n):
            if not b.getpixel((x,y)): continue
            f=int((math.degrees(math.atan2(x-m,m-y))%360)//60); v=(200,130,95,120,190,250)[f]          # seis facetas, luz do alto e da esquerda
            if t.getpixel((x,y)): v=225 if x+y<n-3 else 175
            c=(v,v,v) if cor is None else mix(cor,(255,255,255),(v-190)/110) if v>190 else mix((24,12,24),cor,v/190)
            o.putpixel((x,y),c+(255,))
    for x,y in ((-3,-2),(-2,-3),(-2,-2)): o.putpixel((round(m)+x,round(m)+y),(255,255,255,255))
    return o
def aro(n,neutro=False):  # anel de ouro em volta da gema, com garras nas pontas
    o=Image.new('RGBA',(n,n)); d=ImageDraw.Draw(o); m=(n-1)/2; pal=[(255,)*3,(215,)*3,(150,)*3] if neutro else OURO
    d.polygon(hexa(m,m,m),fill=PRETO+(255,)); d.polygon(hexa(m,m,m-1),fill=pal[1]+(255,))
    p=o.load()
    for y in range(n):
        for x in range(n):
            if p[x,y][:3]==pal[1] : p[x,y]=(pal[0] if x+y<n*.8 else pal[2] if x+y>n*1.2 else pal[1])+(255,)
    d.polygon(hexa(m,m,m-3),fill=PRETO+(255,)); d.polygon(hexa(m,m,m-4),fill=(0,0,0,0))
    return o
def defesa():             # escudo com borda de ouro, par do coracao; o numero fica por cima
    n=28; m=Image.new('L',(n,n)); d=ImageDraw.Draw(m); o=Image.new('RGBA',(n,n))
    d.polygon([(2,4),(9,3),(13,1),(14,1),(18,3),(25,4),(25,14),(22,20),(14,26),(13,26),(5,20),(2,14)],fill=255)
    M=[m]
    for k in range(5): M.append(M[-1].filter(ImageFilter.MinFilter(3)))
    R=rampa((52,140,232))
    for y in range(n):
        for x in range(n):
            k=sum(1 for q in M if q.getpixel((x,y)))
            if not k: continue
            s=x+y
            c=PRETO if k in (1,3) else (OURO[0] if s<20 else OURO[1] if s<32 else OURO[2]) if k==2 else (R[0] if k==4 and s<24 else R[1] if x<14 else R[2])
            o.putpixel((x,y),c+(255,))
    for x,y in ((7,8),(8,8),(7,9)): o.putpixel((x,y),(255,255,255,255))
    return o
def vida():               # coracao com borda de ouro; o numero fica por cima
    n=26; o=Image.new('RGBA',(n,n)); m=Image.new('L',(n,n)); p=m.load()
    for y in range(n):
        for x in range(n):
            a=(x-12.5)/10.8; b=(13.4-y)/10.2; p[x,y]=255 if (a*a+b*b-1)**3-a*a*b**3<=0 else 0
    e=lambda k:m if k==0 else e(k-1).filter(ImageFilter.MinFilter(3))
    M=[e(k) for k in range(5)]; R=rampa((226,34,58))
    for y in range(n):
        for x in range(n):
            if not p[x,y]: continue
            k=sum(1 for q in M[1:4] if q.getpixel((x,y))); s=x+y
            c=PRETO if k in (0,2) else (OURO[0] if s<20 else OURO[1] if s<30 else OURO[2]) if k==1 else (R[0] if not M[4].getpixel((x,y)) and s<22 else R[2] if s>30 else R[1])
            o.putpixel((x,y),c+(255,))
    for x,y in ((7,7),(8,7),(7,8)): o.putpixel((x,y),(255,255,255,255))
    return o
def golpe():              # espadas cruzadas atras de uma gema laranja
    n=30; o=Image.new('RGBA',(n,n)); d=ImageDraw.Draw(o)
    for s in (0,1):
        q=Image.new('RGBA',(n,n)); e=ImageDraw.Draw(q)
        for i in range(24): 
            for k,c in ((-1,'w'),(0,'g'),(1,'h')): e.point((3+i+k+1,26-i+k),fill=FIXAS['b' if i<4 else c]) if i>=4 or k==0 else None
        e.line((4,18,11,25),fill=OURO[1]); e.line((4,19,10,25),fill=OURO[2]); e.rectangle((2,26,3,27),fill=OURO[0])
        q=contorno(q); o.alpha_composite(q.transpose(0) if s==0 else q)
    a=aro(24); g=gema(18,(240,140,40)); b=Image.new('RGBA',(24,24)); b.alpha_composite(g,(3,3)); b.alpha_composite(a); o.alpha_composite(b,(3,3)); return o
def tipo(txt,cor):        # losango de ouro com o simbolo do tipo da carta
    n=25; o=Image.new('RGBA',(n,n)); d=ImageDraw.Draw(o); m=n//2; L=lambda r:[(m-r,m),(m,m-r),(m+r,m),(m,m+r)]
    d.rectangle((3,3,n-4,n-4),fill=PRETO); d.rectangle((4,4,n-5,n-5),fill=OURO[2]); d.line((4,4,n-5,4),fill=OURO[1]); d.line((4,4,4,n-5),fill=OURO[1])
    d.polygon(L(12),fill=PRETO); d.polygon(L(11),fill=OURO[1]); d.line((m-11,m,m,m-11),fill=OURO[0]); d.line((m,m+11,m+11,m),fill=OURO[2]); d.polygon(L(9),fill=PRETO)
    d.rectangle((6,6,n-7,n-7),fill=PRETO); d.rectangle((7,7,n-8,n-8),fill=mix(cor,(20,12,30),.3)); d.polygon(L(8),fill=mix(cor,(20,12,30),.3))
    s=pinta(txt,(236,232,240)); o.alpha_composite(monta(n,(s,None,None))); return o
EMBLEMA={'rubi':'......XXX ....XXXXX ..XXXXXXX ..XXXXXX. ..XXXXX.. ...XXXX.. ..XXX.... .XX...... XX.......',
'esmeralda':'..XXXXX.. .XXXXXXX. XXXXXXXXX XXXXXXXXX .XXXXXXX. ....X.... ....X.... ...XXX... ..XXXXX..',
'diamante':'..XXXXX.. .XXXXXXX. XXXXXXXXX XXXXXXXXX .XXXXXXX. ..XXXXX.. ...XXX... ....X....',
'topazio':'....X.... .X..X..X. ..XXXXX.. ..XXXXX.. XXXXXXXXX ..XXXXX.. ..XXXXX.. .X..X..X. ....X....',
'safira':'...XXXX.. .XXXXXXX. .XXX..XXX XXX....XX XXX.....X XXXX..... XXXXXX..X XXXXXXXXX XXXXXXXXX',
'ametista':'...XXX... .XXX..... XXX....X. XXX...XXX XXX....X. XXXX....X .XXXXXXX. ..XXXXX..'}
def bandeira(r):
    n=22; R=rampa(COR[r]); q=Image.new('RGBA',(n,n)); d=ImageDraw.Draw(q)
    d.polygon([(4,3),(17,3),(17,16),(11,20),(10,20),(4,16)],fill=R[1]); d.line((4,3,4,16),fill=R[0]); d.line((17,3,17,16),fill=R[2]); d.line((4,4,17,4),fill=R[2])
    d.line((2,2,19,2),fill=OURO[0]); d.line((2,3,19,3),fill=OURO[2]); d.rectangle((1,1,2,4),fill=OURO[1]); d.rectangle((19,1,20,4),fill=OURO[1])
    q=contorno(q); s=pinta(EMBLEMA[r],(250,246,235)); q.alpha_composite(monta(n,(s,6,6))); return q
def tudo():
    F={'i_'+k:v for k,v in icones().items()}
    F.update({'r_'+r:bandeira(r) for r in EMBLEMA})
    F.update({'gem':gema(21),'gem_frame':aro(25),'vida':vida(),'defesa':defesa(),'golpe':golpe(),
    't_attack':tipo('..XXkXXkXX.. ..XXkXXkXXkX XkXXkXXkXXkX XkXXkXXkXXkX XkkkkkkkkkkX XXXXXXkXXXXX XXXXXXXXXXXX .XXXXXXXXXX. ..XXXXXXXX..',(206,52,56)),
    't_support':tipo('.....XX..... XXXXXXXXXXXX XXXXXXXXXXXX XXXXXXXXXXXX XXXXXXXXXXXX .XXXXXXXXXX. .XXXXXXXXXX. ..XXXXXXXX.. ...XXXXXX... ....XXXX....',(46,150,88)),
    't_action':tipo('.XXXXXXXXX. XkXXXXXXXXX XXkkkkkkX.. ..XXXXXXX.. ..XkkkkXX.. ..XXXXXXX.. ..XkkkkkX.. ..XXXXXXXX. ..XXXXXXXXX ...XXXXXXX.',(58,104,196))})
    return F
