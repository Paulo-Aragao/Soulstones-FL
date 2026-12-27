# Desenha os icones de efeito (silhueta branca com contorno escuro; a cor vem do jogo).
import math
from PIL import Image, ImageDraw, ImageFilter
import os; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','assets','ui',''); N=512
def novo(): m=Image.new('L',(N,N),0); return m,ImageDraw.Draw(m)
def salva(n,m):
    b=m.filter(ImageFilter.MaxFilter(35)).filter(ImageFilter.GaussianBlur(3))
    im=Image.new('RGBA',(N,N),(10,10,24,0)); im.putalpha(b)
    f=Image.new('RGBA',(N,N),(255,255,255,0)); f.putalpha(m); im=Image.alpha_composite(im,f)
    im.resize((128,128),Image.LANCZOS).save(O+f'i_{n}.png')
def espada(d,cx=256,cy=256,s=1.0,a=45):
    r=math.radians(a); P=lambda x,y:(cx+s*(x*math.cos(r)-y*math.sin(r)),cy+s*(x*math.sin(r)+y*math.cos(r)))
    d.polygon([P(*p) for p in((-32,90),(-32,-150),(0,-205),(32,-150),(32,90))],fill=255)
    d.polygon([P(*p) for p in((-95,90),(95,90),(95,128),(-95,128))],fill=255)
    d.polygon([P(*p) for p in((-20,128),(20,128),(20,200),(-20,200))],fill=255)
def coracao(d,cx=256,cy=256,s=1.0,c=255):
    d.polygon([(cx+s*11*16*math.sin(t)**3,cy-s*11*(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))) for t in[i*math.pi/60 for i in range(120)]],fill=c)
def escudo(d,cx=256,cy=256,s=1.0,c=255):
    d.polygon([(cx+s*x,cy+s*y) for x,y in((0,-195),(160,-140),(160,10),(110,120),(0,200),(-110,120),(-160,10),(-160,-140))],fill=c)
def raio(d,cx=256,cy=256,s=1.0): d.polygon([(cx+s*x,cy+s*y) for x,y in((45,-210),(-125,35),(-15,35),(-55,210),(130,-55),(15,-55))],fill=255)
def carta(d,x,y,w=190,h=270,c=255): d.rounded_rectangle((x,y,x+w,y+h),24,fill=c)
def mais(d,cx,cy,r,e,c): d.rectangle((cx-r,cy-e,cx+r,cy+e),fill=c); d.rectangle((cx-e,cy-r,cx+e,cy+r),fill=c)
def seta(d,x,y,s,dy): d.polygon([(x-s,y),(x+s,y),(x,y+dy)],fill=255)
m,d=novo(); espada(d); salva('dano',m)
m,d=novo(); espada(d,256,256,1.0,45); espada(d,256,256,1.0,-45); salva('golpe',m)
m,d=novo(); coracao(d); mais(d,256,245,75,24,0); salva('cura',m)
m,d=novo(); escudo(d); salva('escudo',m)
m,d=novo(); escudo(d); d.line([(290,40),(215,190),(300,250),(225,470)],fill=0,width=44); salva('fura',m)
m,d=novo(); raio(d); salva('carga',m)
m,d=novo(); carta(d,90,70); carta(d,196,146,226,306,0); carta(d,214,164); mais(d,309,299,58,20,0); salva('compra',m)
m,d=novo(); carta(d,161,60); d.rectangle((225,280,287,370),fill=0); seta(d,256,370,90,95); d.rectangle((226,300,286,372),fill=255); salva('rouba',m)
m,d=novo(); carta(d,161,120); d.line([(205,185),(307,330)],fill=0,width=40); d.line([(307,185),(205,330)],fill=0,width=40); salva('descarta',m)
m,d=novo(); d.polygon([(256+195*math.sin(k*math.pi/3),256-195*math.cos(k*math.pi/3)) for k in range(6)],fill=255); d.line([(256,61),(256,256),(425,353)],fill=0,width=20); d.line([(256,256),(87,353)],fill=0,width=20); salva('gema',m)
m,d=novo(); coracao(d); d.line([(270,90),(205,220),(300,280),(245,440)],fill=0,width=40); salva('perde',m)
m,d=novo(); coracao(d,190,300,.8); d.polygon([(470,60),(300,130),(395,225)],fill=255); d.line([(400,125),(290,235)],fill=255,width=52); salva('dreno',m)
m,d=novo(); [d.rounded_rectangle(b,24,fill=255) for b in((30,40,190,265),(322,40,482,265))]; d.polygon([(256,190),(385,335),(300,335),(300,475),(212,475),(212,335),(127,335)],fill=255); salva('tras',m)
m,d=novo(); d.polygon([(256,60),(430,270),(330,270),(330,450),(182,450),(182,270),(82,270)],fill=255); salva('entra',m)
m,d=novo(); d.rectangle((120,60,160,460),fill=255); d.polygon([(160,70),(420,110),(350,190),(420,270),(160,300)],fill=255); salva('apoia',m)
m,d=novo(); d.polygon([(140,90),(400,256),(140,422)],fill=255); salva('vira',m)
m,d=novo(); d.ellipse((126,200,386,460),fill=255); d.polygon([(256,40),(375,280),(137,280)],fill=255); d.ellipse((175,290,235,350),fill=0); d.ellipse((277,290,337,350),fill=0); d.rectangle((226,385,286,410),fill=0); salva('veneno',m)
m,d=novo(); d.polygon([(256+(215 if k%2==0 else 95)*math.sin(k*math.pi/8),256-(215 if k%2==0 else 95)*math.cos(k*math.pi/8)) for k in range(16)],fill=255); d.ellipse((206,206,306,306),fill=0); salva('espinho',m)
L=['veneno','espinho','dano','golpe','cura','escudo','fura','carga','compra','rouba','descarta','gema','perde','dreno','tras','entra','apoia','vira']
o=Image.new('RGB',(9*130,390),(50,60,80))
for i,n in enumerate(L): im=Image.open(O+f'i_{n}.png'); o.paste(im,(i%9*130,i//9*130),im)
o.save('icones_previa.png')
