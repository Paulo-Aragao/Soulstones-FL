# Copia e redimensiona as artes de uma pasta local para o prototipo. So le os originais.
import os; AQUI=os.path.dirname(os.path.abspath(__file__))
from PIL import Image, ImageFilter
R='F:/_SOUL/'; O=os.path.join(AQUI,'..','assets',''); A=R+'2027/template/art/'
H={'aiyra':'01_aiyra-a-guardia','nara':'02_nara-a-tecela-de-almas','narakayi':'03_narakayi','mugen':'04_mugen','magnus':'05_magnus-draper','lucille':'06_lucille','bonsilf':'07_bonsilf','estevao':'08_estevao-o-paladino','lira':'09_lira-a-cleriga'}
for k,f in H.items():
    im=Image.open(R+'New Arts/heroes/'+f+'.png').convert('RGB'); w,h=im.size; nh=int(w*1.4); t=int((h-nh)*.25)
    im.crop((0,t,w,t+nh)).resize((640,896),Image.LANCZOS).save(O+f'heroes/{k}.png')
C={'flecha_comum':'Archer_Skill_Icon_01','flechas_duplas':'Archer_Skill_Icon_12','arsenal':'Archer_Skill_Icon_50',
'ataque_machado':'Undead_Skill_Icon_23','tormenta':'Warlock_Skill_Icon_10','ataque_violento':'Demon_Skill_Icon_1_38',
'golpe_sombrio':'Warlock_Skill_Icon_13','corvo':'Undead_Skill_Icon_22','sacrificio':'Demon_Skill_Icon_1_37',
'esfera':'Aeromancer_Skill_Icon_13','explosao':'Aeromancer_Skill_Icon_50','barreira':'Shield_Icon_22',
'corte_justo':'Paladin_Skill_Icon_35','prece_protecao':'Paladin_Skill_Icon_22','martelo':'Paladin_Skill_Icon_50',
'luz_fe':'Paladin_Skill_Icon_12','onda_luz':'Paladin_Skill_Icon_04','prece_fe':'Paladin_Skill_Icon_49',
'golpe_traicoeiro':'Pirate_Skill_Icon_1_43','tesouro':'Pirate_Skill_Icon_1_18','revolver':'Pirate_Loot_Icon_45',
'recompensa':'Magical_Artifact_Icon_25','bussola':'Pirate_Loot_Icon_50','bencao':'Druid_Skill_Icon_15'}
def sq(im,s=(400,300)):
    w,h=im.size; r=s[0]/s[1]
    if w/h>r: n=int(h*r); im=im.crop(((w-n)//2,0,(w-n)//2+n,h))
    else: n=int(w/r); im=im.crop((0,(h-n)//2,w,(h-n)//2+n))
    return im.resize(s,Image.LANCZOS)
for k,f in C.items(): sq(Image.open(A+f+'.png').convert('RGB')).save(O+f'cards/{k}.png')
for k,f in {'chicote':'06_chicote-feroz','muro':'03_muro-de-espinhos','espirito_felino':'09_espirito-felino','energia_espiritual':'10_energia-espiritual','sabedoria':'15_sabedoria-da-selva'}.items():
    sq(Image.open(R+f'New Arts/emerald/{f}.png').convert('RGB')).save(O+f'cards/{k}.png')
for k,f in {'bg1':'16_profecia-da-selva','bg2':'07_semente-com-espinhos','bg3':'12_grande-espirito'}.items():
    im=Image.open(R+f'New Arts/emerald/{f}.png').convert('RGB'); w,h=im.size; n=int(h*.5625)
    im.crop(((w-n)//2,0,(w-n)//2+n,h)).resize((1080,1920),Image.LANCZOS).filter(ImageFilter.GaussianBlur(3)).save(O+f'bg/{k}.png')
T=R+'2027/template/'
def put(src,dst,s): im=Image.open(src).convert('RGBA'); im.thumbnail(s,Image.LANCZOS); im.save(O+'ui/'+dst); print(dst,im.size)
put(T+'base.png','card_base.png',(560,800)); put(R+'Souls Craft/cardback.png','cardback.png',(400,560))
g=lambda n:next(T+'Mana Icons/'+x for x in os.listdir(T+'Mana Icons') if x.startswith(n))
put(g('gem'),'gem.png',(192,192)); put(g('frame'),'gem_frame.png',(192,192)); put(T+'gemicon.png','gemicon.png',(192,192))
for n in ('attack','action','support','instant','hero','weapon','curse'): put(T+f'Type Icons/{n}-icon.png',f't_{n}.png',(192,192))
put(R+'Souls Craft/logoFinal1.png','logo.png',(900,600)); put(R+'Souls Craft/only s.png','s.png',(360,600))
for k,f in {'safira':'albymar','diamante':'Arcadia','ametista':'frostbane','rubi':'rhedoria','topazio':'sand','esmeralda':'sylvanor'}.items(): put(R+f'icons/{f}.png',f'r_{k}.png',(300,300))
K=R+'2027/Assets externall/Kenny fatnasy ui/PNG/Double/'
for n in ('005','009','014'): put(K+f'Panel/panel-{n}.png',f'panel_{n}.png',(96,96)); put(K+f'Border/panel-border-{n}.png',f'border_{n}.png',(96,96))
b=Image.open(O+'ui/card_base.png'); a=b.split()[3]; w,h=b.size
print([ (y, a.getpixel((w//2,y))) for y in range(0,h,25)],[ (x,a.getpixel((x,h//4))) for x in range(0,w,25)])
