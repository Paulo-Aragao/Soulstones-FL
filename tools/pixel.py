# Gera assets/pixel/ para o visual pixel art. Uso: python tools/pixel.py   e depois: Godot --headless --path . --import
# Entrada (fora do Git): arte_pixel/folha_cartas.webp e, se houver, arte_pixel/herois_wiki/Hero-Idle-Talin.png etc.
import os, math, sys, json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import molduras as M, icones as I
from PIL import Image, ImageDraw
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..',''); E=A+'arte_pixel/'; O=A+'assets/pixel/'; PH=A+"assets/herois/"
for d in ('cards','heroes','bg','ui'): os.makedirs(O+d,exist_ok=True)

# ---------- cartas: (linha, coluna) na folha, contando de zero ----------
CARTAS={'flecha_comum':(2,10),'flechas_duplas':(4,5),'arsenal':(0,12),'chicote':(11,2),'muro':(11,3),'bencao':(11,4),
'espirito_felino':(11,9),'energia_espiritual':(11,8),'sabedoria':(11,1),'esfera':(12,0),'explosao':(14,8),'barreira':(12,7),
'corte_justo':(10,10),'prece_protecao':(8,11),'martelo':(10,9),'luz_fe':(10,0),'onda_luz':(7,5),'prece_fe':(10,5),
'ataque_machado':(2,12),'tormenta':(1,11),'ataque_violento':(1,9),'golpe_sombrio':(1,1),'corvo':(0,9),'sacrificio':(0,3),
'golpe_traicoeiro':(14,2),'tesouro':(13,9),'revolver':(12,9),'recompensa':(9,3),'bussola':(7,3)}
PASSO=1004/256; X0,Y0=26,40   # cada icone tem 16x16 pixels de verdade; a imagem esta ampliada 3,92 vezes
def icone(im,l,c):
    o=Image.new('RGB',(16,16))
    for j in range(16):
        for i in range(16):
            x=int(X0+(c*16+i+.5)*PASSO); y=int(Y0+(l*16+j+.5)*PASSO)
            v=[im.getpixel((x+a,y+b)) for a in (-1,0,1) for b in (-1,0,1)]
            o.putpixel((i,j),tuple(sorted(p[k] for p in v)[4] for k in range(3)))
    return o
folha=Image.open(E+'folha_cartas.webp').convert('RGB')
def confere(p,tam,vazado=False):     # abre uma arte do autor e explica o problema, se houver
    im=Image.open(p).convert('RGBA'); n=os.path.relpath(p,A).replace(os.sep,'/')
    if vazado and im.size!=tam and max(im.size)>MAIOR: sys.exit(f'ERRO: {n} tem {im.width} x {im.height} pixels. Parece ampliado: use o arquivo 1x. Nada mais foi atualizado.')
    if not vazado and im.size!=tam: sys.exit(f'ERRO: {n} tem {im.width} x {im.height} pixels. Precisa ter {tam[0]} x {tam[1]}. Nada mais foi atualizado.')
    if vazado and im.getchannel('A').getextrema()[0]==255: print(f'AVISO: {n} nao tem fundo transparente. O cenario nao vai aparecer.')
    if len(set(im.getchannel('A').get_flattened_data())-{0,255})>0: print(f'AVISO: {n} tem pixels meio transparentes. Podem parecer borrados.')
    return im
def nomes(pasta,certos):              # avisa sobre arquivo com nome que o jogo nao conhece
    d=E+pasta; os.makedirs(d,exist_ok=True)
    for f in sorted(os.listdir(d)):
        if f not in certos: print(f'AVISO: arte_pixel/{pasta}/{f} nao foi usado. O nome nao bate com nenhum esperado.')
nomes('cartas',[f'{k}.png' for k in M.REINO if k not in M.HEROIS])
for k in [x for x in M.REINO if x not in M.HEROIS]:
    p=E+f'cartas/{k}.png'
    if os.path.exists(p): im=confere(p,(64,64)); print(k,'<- arte do autor')
    elif k in CARTAS: im=icone(folha,*CARTAS[k])
    else: print(f'AVISO: a carta {k} ainda nao tem arte.'); im=Image.new('RGB',(16,16),(40,34,54))
    M.arte_carta(im).save(O+f'cards/{k}.png')

# ---------- fundos e pecas ----------
for b,im in M.fundos().items(): im.save(O+f'bg/{b}.png')
for n,im in I.tudo().items(): k=max(4,round(192/im.width)); im.resize((im.width*k,im.height*k),0).save(O+f'ui/{n}.png')

# ---------- herois provisorios desenhados por codigo ----------
W,H=100,84
def hexc(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
P={ # pele, cabelo, roupa, detalhe, calca, brilho e arma
'lucille':dict(pele='f0b890',cab='d83020',roupa='b04428',det='f0e4d0',calca='4c3830',luz='ff7a4a',arma='arco',corte='curto'),
'aiyra':dict(pele='f0c098',cab='4c9c34',roupa='3c7c2c',det='8cd048',calca='f0c098',luz='7dff9e',arma='lanca',corte='medio',galhada=1,saia=1,orelha=1),
'nara':dict(pele='f0c098',cab='f0c048',roupa='ece8dc',det='2c5c8c',calca='6c7440',luz='5dff9f',arma='orbe',corte='longo',orelha=1),
'magnus':dict(pele='e0ac84',cab='3c3a40',roupa='e4e4e8',det='2c4c98',calca='34323c',luz='8fe9ff',arma='cajado',corte='curto',casaco=1,barba=1),
'estevao':dict(pele='f0c098',cab='e8b840',roupa='b8c0cc',det='c83030',calca='6c7484',luz='ffd257',arma='espada',corte='curto',casaco=2,escudo=1),
'lira':dict(pele='f4cca8',cab='c8984c',roupa='f0ece0',det='d8a838',calca='d8d0bc',luz='ffe88a',arma='lanterna',corte='longo',saia=2,veu=1),
'narakayi':dict(pele='d8a078',cab='5c3428',roupa='5c2c50',det='d8ccd4',calca='302c3c',luz='c07bff',arma='foice',corte='longo',barba=1,pelo=1),
'mugen':dict(pele='f0d0bc',cab='d8d8e4',roupa='58284c',det='a83048',calca='40203c',luz='b46bff',arma='adaga',corte='longo',saia=2,pelo=1),
'bonsilf':dict(pele='b87850',cab='2c54b8',roupa='383038',det='ece0c8',calca='344460',luz='4a90ff',arma='sabre',corte='longo',chapeu=1)}
def boneco(k,pose):
    p={a:(hexc(b) if isinstance(b,str) and len(b)==6 and a in('pele','cab','roupa','det','calca','luz') else b) for a,b in P[k].items()}
    im=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(im); R=lambda x,y,w,h,c:d.rectangle((x,y,x+w-1,y+h-1),fill=c)
    bota,aco,pau,ouro=hexc('5c3c28'),hexc('dce4f0'),hexc('7c5030'),hexc('e8b840')
    atq,vit=pose=='attack',pose=='victory'
    x=44+(4 if atq else 0); y=46+(2 if atq else (-2 if vit else 0))      # topo do tronco
    ch=81-(3 if vit else 0)                                             # chao: na vitoria ele pula
    # cabelo ou veu por tras
    if p['corte']=='longo':
        s=4 if atq else 0
        c=hexc('f4f0ff') if p.get('veu') else p['cab']; d.polygon([(x-6,y-12),(x+5,y-12),(x+6,y+8),(x-7-s,y+12-s//2),(x-9-s,y+6)],fill=c)
    if p.get('casaco'):
        s=5 if atq else (2 if vit else 0); c=p['roupa'] if p['casaco']==1 else p['det']
        d.polygon([(x-5,y+4),(x+5,y+4),(x+7,ch-5),(x-9-s,ch-5)],fill=c)
    # pernas
    abre=5 if atq else (3 if vit else 1)
    for s in (-1,1):
        px=x+(-4-abre if s<0 else 1+abre); mx=x+(-4 if s<0 else 1)
        d.polygon([(mx,y+12),(mx+3,y+12),(px+3,ch-4),(px,ch-4)],fill=p['calca']); R(px,ch-4,5,4,p['pele'] if k=='aiyra' else bota)
    # tronco
    R(x-5,y,11,13,p['roupa'])
    if k in('lucille','magnus','narakayi','mugen'): R(x-1,y,3,12,p['det'] if k!='magnus' else p['calca'])
    if k=='magnus': R(x-2,y,1,13,p['det']); R(x+2,y,1,13,p['det'])
    if k=='estevao': R(x-1,y+3,3,3,ouro); R(x-5,y+11,11,3,p['det'])
    if k=='lira': R(x-1,y,3,13,p['det'])
    if k=='nara': d.polygon([(x-2,y),(x+3,y),(x,y+5)],fill=p['det'])
    if k=='bonsilf': R(x-1,y,3,7,p['det'])
    if not p.get('saia') and k!='estevao': R(x-5,y+11,11,2,hexc('6c4424'))
    if p.get('saia')==1: d.polygon([(x-5,y+10),(x+5,y+10),(x+9,y+19),(x+4,y+17),(x,y+20),(x-4,y+17),(x-9,y+19)],fill=p['det'])
    if p.get('saia')==2: d.polygon([(x-5,y+10),(x+5,y+10),(x+9+abre//2,ch-4),(x-9-abre//2,ch-4)],fill=p['roupa']); d.polygon([(x-1,y+10),(x+2,y+10),(x+4,ch-4),(x-2,ch-4)],fill=p['det'])
    if p.get('pelo'): R(x-7,y-1,15,3,hexc('e8e0e8'))
    # cabeca
    cy=y-8; d.ellipse((x-7,cy-7,x+7,cy+7),fill=p['pele'])
    if p.get('orelha'): d.polygon([(x-7,cy),(x-12,cy-4),(x-6,cy+3)],fill=p['pele']); d.polygon([(x+7,cy),(x+12,cy-4),(x+6,cy+3)],fill=p['pele'])
    d.pieslice((x-8,cy-9,x+8,cy+7),180,360,fill=p['cab']); R(x-8,cy-1,3,5 if p['corte']=='curto' else 9,p['cab']); R(x+6,cy-1,2,4 if p['corte']=='curto' else 8,p['cab'])
    for a in (-4,0,4): d.polygon([(x+a-3,cy-2),(x+a+3,cy-2),(x+a+1,cy+1)],fill=p['cab'])
    if k in('lucille','estevao'): d.polygon([(x-7,cy-5),(x-10,cy-9),(x-3,cy-8),(x-2,cy-12),(x+3,cy-8),(x+8,cy-10),(x+7,cy-4)],fill=p['cab'])
    if p.get('barba'): d.pieslice((x-5,cy-1,x+5,cy+8),20,160,fill=p['cab'])
    if p.get('galhada'):
        for s in (-1,1): d.line([(x+s*4,cy-7),(x+s*7,cy-13),(x+s*11,cy-15)],fill=pau); d.line([(x+s*6,cy-11),(x+s*4,cy-15)],fill=pau)
    if p.get('veu'): d.arc((x-9,cy-10,x+9,cy+8),180,360,fill=hexc('f4f0ff'),width=2); R(x-7,cy-7,3,3,ouro)
    if p.get('chapeu'): d.polygon([(x-13,cy-5),(x-7,cy-13),(x,cy-10),(x+7,cy-13),(x+13,cy-5),(x,cy-3)],fill=hexc('6c4428')); d.line([(x-12,cy-5),(x,cy-3),(x+12,cy-5)],fill=ouro)
    # braco da frente: ombro ate a mao; a arma segue o angulo
    ox,oy=x+6,y+2; mx,my,ang={'idle':(x+11,y+9,-90),'attack':(x+15,y+4,-8),'victory':(x+10,y-9,-75)}[pose]
    if p['arma']=='foice': ang={'idle':-90,'attack':-25,'victory':-60}[pose]
    m=math.radians(ang); L=lambda t,u=0:(mx+t*math.cos(m)-u*math.sin(m), my+t*math.sin(m)+u*math.cos(m))
    ar=p['arma']
    if ar in('lanca','cajado','foice'):
        d.line([L(-14 if not vit else -8),L(18)],fill=pau if ar!='cajado' else aco,width=2)
        if ar=='lanca': d.polygon([L(17,-3),L(25),L(17,3)],fill=p['luz'])
        if ar=='cajado': c=L(21); d.ellipse((c[0]-5,c[1]-5,c[0]+5,c[1]+5),outline=ouro,width=2); R(int(c[0])-1,int(c[1])-2,3,5,p['luz'])
        if ar=='foice': d.polygon([L(18,-2),L(22,5),L(17,14),L(7,17),L(13,10),L(14,3)],fill=p['luz'])
    elif ar in('espada','sabre','adaga'):
        n={'espada':19,'sabre':17,'adaga':11}[ar]; c=p['luz'] if ar=='adaga' else aco
        d.line([L(2),L(n)],fill=c,width=3)
        if ar!='espada': d.line([L(n-4),L(n+2,-3)],fill=c,width=2)
        d.line([L(2,-4),L(2,4)],fill=ouro,width=2)
    elif ar=='arco':
        g=0 if pose!='victory' else 90; r=12
        cx,cy2=mx-6,my
        if pose=='victory': d.arc((mx-r,my-5,mx+r,my+9),180,360,fill=pau,width=2); d.line([(mx-r,my+2),(mx+r,my+2)],fill=aco)
        else:
            d.arc((cx-3,cy2-r,cx+7,cy2+r),-90,90,fill=pau,width=2)
            d.line([(cx+2,cy2-r),(cx+2-(8 if atq else 0),cy2),(cx+2,cy2+r)],fill=aco)
            if atq: d.line([(cx-6,cy2),(cx+14,cy2)],fill=ouro); d.polygon([(cx+13,cy2-3),(cx+19,cy2),(cx+13,cy2+3)],fill=p['luz'])
    elif ar=='orbe':
        r=6 if atq else 4; c=(mx+(8 if atq else 0),my-(7 if vit else (0 if atq else 5))); d.ellipse((c[0]-r,c[1]-r,c[0]+r,c[1]+r),fill=p['luz']); d.ellipse((c[0]-2,c[1]-3,c[0]+1,c[1]),fill=(255,255,255,255))
        if atq: d.arc((c[0]-10,c[1]-10,c[0]+10,c[1]+10),200,340,fill=p['luz'],width=2)
    elif ar=='lanterna':
        a=1 if not vit else -1; c=(mx+(5 if atq else 0),my+4*a-(3 if vit else 0)); R(int(c[0])-3,int(c[1]),7,8,ouro); R(int(c[0])-1,int(c[1])+2,3,4,p['luz'])
        if atq:
            for t in (-24,0,24): q=math.radians(t); d.line([(c[0]+6*math.cos(q),c[1]+4+6*math.sin(q)),(c[0]+15*math.cos(q),c[1]+4+15*math.sin(q))],fill=p['luz'],width=2)
    manga=p['det'] if k=='bonsilf' else (p['pele'] if k=='aiyra' else p['roupa'])
    d.line([(ox,oy),(mx,my)],fill=manga,width=4); R(mx-1,my-1,4,4,p['pele'])
    # braco de tras
    tx,ty={'idle':(x-9,y+9),'attack':(x-11,y+5),'victory':(x-10,y-5)}[pose]
    d.line([(x-5,y+2),(tx,ty)],fill=manga,width=4); R(tx-2,ty-1,4,4,p['pele'])
    if p.get('escudo'):
        sx,sy=tx-1,ty-1; d.polygon([(sx-6,sy-7),(sx+6,sy-7),(sx+6,sy+3),(sx,sy+9),(sx-6,sy+3)],fill=aco); d.line([(sx-6,sy-7),(sx+6,sy-7),(sx+6,sy+3),(sx,sy+9),(sx-6,sy+3),(sx-6,sy-7)],fill=ouro); R(sx-1,sy-3,3,4,ouro)
    # volume: luz em cima e na esquerda, sombra embaixo e na direita de cada cor
    f=im.copy(); g=lambda a,b: f.getpixel((a,b)) if 0<=a<W and 0<=b<H else (0,0,0,0)
    for b in range(H):
        for a in range(W):
            c=g(a,b)
            if c[3]==0: continue
            if g(a+1,b)!=c or g(a,b+1)!=c: q=.72
            elif g(a-1,b)!=c or g(a,b-1)!=c: q=1.16
            else: q=1
            im.putpixel((a,b),tuple(min(255,int(v*q)) for v in c[:3])+(255,))
    # rosto depois do volume, para nao borrar
    esc=hexc('241820')
    if vit: d.line([(x-1,cy+3),(x,cy+2),(x+1,cy+3)],fill=esc); d.line([(x+4,cy+3),(x+5,cy+2),(x+6,cy+3)],fill=esc); R(x+2,cy+5,2,1,hexc('a03838'))
    else:
        for e in (0,4): R(x+e,cy+1,2,4,esc); R(x+e,cy+1,1,1,(255,255,255,255))
    # contorno escuro
    f=im.copy()
    for b in range(H):
        for a in range(W):
            if g(a,b)[3]==0 and any(g(a+i,b+j)[3] for i,j in((1,0),(-1,0),(0,1),(0,-1))): im.putpixel((a,b),(28,18,34,255))
    return im

# ---------- sprites da wiki, se a pessoa salvou os arquivos ----------
WIKI={'lucille':'Rebecca','aiyra':'Lua','nara':'Erwen','magnus':'Spark','estevao':'Rose','lira':'Arua_Raven','narakayi':'Kai','mugen':'Trixie','bonsilf':'Talin'}
# recorte: quantos pixels do sprite cabem na carta (menor = mais perto), folga em cima e o x do rosto em cada sprite
QUADRO=(66,93); TOPO=9
ROSTO={'Rebecca':39,'Lua':33,'Erwen':32,'Spark':35,'Rose':38,'Arua_Raven':52,'Kai':34,'Trixie':57,'Talin':43}
def acha(nome):
    alvo=[f'{x}-idle-{nome}'.lower() for x in ('hero','hero_skin')]
    for f in os.listdir(E+'herois_wiki') if os.path.isdir(E+'herois_wiki') else []:
        if os.path.splitext(f)[0].lower().replace(' ','_') in alvo: return E+'herois_wiki/'+f
def busto(im,x):   # cabeca centrada no alto; o que passa das bordas some, e as pernas ficam atras do nome
    y=im.getbbox()[1]; q=Image.new('RGBA',QUADRO); q.paste(im,(QUADRO[0]//2-x,TOPO-y)); return q
if __name__=='__main__':
    # herois: o jogo monta a carta com assets/herois/herois.json (ArteHeroi). Aqui so entra o provisorio de quem nao tem nada
    os.makedirs(PH,exist_ok=True); J=PH+'herois.json'; conf=json.load(open(J,encoding='utf-8')) if os.path.exists(J) else {}
    for k in M.HEROIS:
        c=conf.setdefault(k,{}); a=acha(WIKI[k]) if k in WIKI else None
        if not (c.get('sprite') and os.path.exists(PH+c['sprite'])):
            im=Image.open(a).convert('RGBA') if a else M.vulto(k,boneco('lucille','idle')); x=ROSTO[WIKI[k]] if a else 44
            im.save(PH+f'{k}_provisorio.png'); c.update(sprite=f'{k}_provisorio.png',x=round((im.width/2-x)*6),y=(TOPO-8-im.getbbox()[1])*6,zoom=100); print(k,'<- provisorio')
        if not (c.get('fundo') and os.path.exists(PH+c['fundo'])):
            M.cenario(k).save(PH+f'{k}_fundo.png'); c.update(fundo=f'{k}_fundo.png',fundo_x=0,fundo_y=0,fundo_zoom=100)
    open(J,'w',encoding='utf-8',newline='\n').write('{\n'+',\n'.join(f'\t"{k}": '+json.dumps(v,ensure_ascii=False) for k,v in conf.items())+'\n}\n')
    M.janela().save(O+'heroes/janela.png')
    for r in M.COR:
        if r!='neutro': M.moldura(r).save(O+f'heroes/moldura_{r}.png')
    for r,b in zip([r for r in M.COR if r!='neutro'],('estevao','nara','magnus','lira','lucille','mugen')): M.vaga(r,busto(boneco(b,'idle'),44)).save(O+f'heroes/vaga_{r}.png')      # vaga "em breve" da escolha
    for r in M.COR: M.carta(r).save(O+f'ui/carta_{r}.png')
    v=M.verso(); v.resize((v.width*4,v.height*4),0).save(O+'ui/cardback.png')
    for tipo in ('painel','botao'):
        for k in (3,4):        # tamanho do pixel; 3 = versao fina, para faixas e botoes baixos
            for n,im in M.painel(tipo=='botao',k==3).items(): im.resize((24*k,24*k),0).save(O+f'ui/{tipo}_{n}_{k}.png')
