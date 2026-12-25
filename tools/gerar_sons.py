# Cria todos os sons por sintese (nenhum arquivo de terceiros).
import os, wave
import numpy as np
SR=44100; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','sfx',''); rg=np.random.default_rng(3)
t=lambda d:np.arange(int(d*SR))/SR
def env(n,a,k): x=np.arange(n)/SR; return np.minimum(1,x/max(a,1e-4))*np.exp(-x*k)
def noise(d,lo,hi):
    n=int(d*SR); F=np.fft.rfft(rg.standard_normal(n)); f=np.fft.rfftfreq(n,1/SR)
    F*=1/(1+(f/hi)**6)*(1-1/(1+(f/max(lo,1))**6)); y=np.fft.irfft(F,n); return y/np.abs(y).max()
def sweep(d,a,b,k=1): x=t(d); f=a*(b/a)**((x/d)**k); return np.sin(2*np.pi*np.cumsum(f)/SR)
def bell(f,d,k=5,parts=((1,1),(2.01,.5),(3.02,.25),(5.4,.12))): x=t(d); return sum(a*np.sin(2*np.pi*f*r*x)*np.exp(-x*k*(.6+.4*r)) for r,a in parts)
def mix(*p):
    n=max(int(o*SR)+len(y) for o,y,_ in p); r=np.zeros(n)
    for o,y,g in p: i=int(o*SR); r[i:i+len(y)]+=y*g
    return r
def rev(y,d=.7,w=.25):
    n=int(d*SR); ir=rg.standard_normal(n)*np.exp(-np.arange(n)/SR*7/d); L=len(y)+n; k=1<<int(np.ceil(np.log2(L)))
    r=np.fft.irfft(np.fft.rfft(y,k)*np.fft.rfft(ir,k),k)[:L]; r/=np.abs(r).max()+1e-9; o=np.zeros(L); o[:len(y)]=y; return o+r*w*np.abs(y).max()
def save(n,y,g=.85):
    y=np.tanh(y/np.abs(y).max()*1.2); y=y/np.abs(y).max()*g; m=min(300,len(y)//4); y[-m:]*=np.linspace(1,0,m)
    w=wave.open(O+n+'.wav','wb'); w.setparams((1,2,SR,0,'NONE','')); w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
E=lambda y,a,k:y*env(len(y),a,k)
save('hover',E(bell(1900,.06,30),.002,50),.25)
save('click',mix((0,E(noise(.05,900,5000),.001,90),.6),(0,bell(700,.12,28),.7)),.5)
save('draw',mix((0,E(noise(.16,1500,9000),.03,28),1),(.09,E(noise(.05,2500,9000),.001,90),.7)),.45)
save('pick',mix((0,E(noise(.1,1200,7000),.01,40),.8),(0,E(sweep(.12,300,620),.005,20),.5)),.45)
save('play',rev(mix((0,E(noise(.35,300,4000),.05,10),.8),(0,E(sweep(.35,180,700),.02,8),.5),(.12,bell(880,.5,7),.35)),.6,.2),.6)
save('whoosh',E(noise(.32,250,2600),.12,12),.6)
save('hit',mix((0,E(noise(.18,150,4500),.001,28),.9),(0,E(sweep(.25,190,55),.001,14),1.2)),.8)
save('hit_big',rev(mix((0,E(noise(.4,80,3500),.001,12),.9),(0,E(sweep(.6,150,34),.001,7),1.6),(.01,E(noise(.12,2500,9000),.001,40),.5)),.9,.3),.95)
save('slash',mix((0,E(noise(.22,2200,11000),.02,22),1),(.03,bell(2300,.3,14,((1,1),(1.47,.7),(2.3,.4))),.25)),.6)
save('block',rev(mix((0,bell(620,.5,9,((1,1),(1.5,.8),(2.67,.6),(4.1,.4))),1),(0,E(noise(.06,1500,8000),.001,60),.7)),.4,.2),.65)
save('shield',rev(mix((0,E(sweep(.4,260,900),.06,6),.5),(.1,bell(1046,.7,5),.5),(.18,bell(1568,.7,5),.4)),.7,.3),.55)
save('heal',rev(mix(*[(i*.07,bell(f,.7,5),.5) for i,f in enumerate((659,784,988,1318))]),.9,.3),.5)
save('charge',mix((0,bell(988,.35,10),.8),(0,E(sweep(.15,500,1500),.01,18),.3)),.42)
save('enter',rev(mix((0,E(noise(.5,200,5000),.22,8),.8),(.22,E(sweep(.5,140,42),.001,8),1.3),(.22,bell(523,.9,4),.4),(.24,bell(784,.9,4),.35)),1,.35),.9)
save('ko',rev(mix((0,E(sweep(1.1,220,28),.001,3.5),1.5),(0,E(noise(.8,60,2500),.001,6),1),(.03,bell(147,1.2,3),.6),*[(.05+i*.045,bell(1800+rg.integers(0,2500),.3,14),.2) for i in range(10)]),1.4,.4),.95)
save('error',mix((0,E(np.sign(sweep(.12,160,150)),.004,14),.6),(.1,E(np.sign(sweep(.14,130,118)),.004,14),.6)),.35)
save('turn',rev(mix((0,E(noise(.3,400,5000),.12,12),.4),(.1,bell(392,.9,4),.7),(.2,bell(587,1,4),.6)),.8,.3),.55)
save('gem',mix((0,bell(1568,.3,12),.7),(.03,bell(2349,.3,14),.4)),.35)
save('steal',mix((0,E(sweep(.25,900,300),.01,10),.5),(.1,E(noise(.14,1500,8000),.02,26),.8)),.5)
save('win',rev(mix(*[(o,bell(f,1.6,2.4),.6) for o,f in ((0,523),(.14,659),(.28,784),(.45,1046),(.45,784),(.45,1318))],(.45,E(sweep(.8,130,65),.001,4),.8)),1.6,.4),.85)
save('lose',rev(mix(*[(o,bell(f,1.8,2),.6) for o,f in ((0,440),(.25,349),(.5,294),(.8,220),(.8,110))]),1.6,.4),.75)
# musica: laco sem emenda, cauda dobrada sobre o inicio
def music(name,bpm,ch,bat,g):
    b=60/bpm; L=int(len(ch)*4*b*SR); tail=3*SR; r=np.zeros(L+tail)
    def add(o,y,v): i=int(o*SR); n=min(len(y),len(r)-i); r[i:i+n]+=y[:n]*v
    m=lambda n:440*2**((n-69)/12)
    for c,(root,ns) in enumerate(ch):
        o=c*4*b; d=4*b+1.2; x=t(d); en=np.minimum(1,x/.7)*np.minimum(1,(d-x)/1.2)
        for n in ns:
            for dt in(-.004,.003): 
                f=m(n)*(1+dt); add(o,sum(np.sin(2*np.pi*f*k*x+k)/k**2 for k in(1,2,3))*en,.10)
        add(o,np.sin(2*np.pi*m(root)*x)*en,.28)
        pat=[0,1,2,3,2,1,2,3] if bat else [0,2,1,3]
        for k,q in enumerate(pat): add(o+k*(4*b/len(pat)),bell(m(ns[q%len(ns)]+12),1.3,4),.075 if bat else .09)
        if bat:
            for k in range(4):
                add(o+k*b,E(sweep(.3,110,40),.001,12),.55 if k in(0,2) else .22)
                add(o+(k+.5)*b,E(noise(.05,5000,12000),.001,70),.07)
            add(o+b,E(noise(.18,700,4500),.001,24),.14); add(o+3*b,E(noise(.18,700,4500),.001,24),.14); add(o+3.5*b,E(sweep(.25,140,60),.001,14),.3)
    r[:tail]+=r[L:]; y=r[:L]; y=np.tanh(y/np.abs(y).max()*1.5); y=y/np.abs(y).max()*g
    w=wave.open(O+name+'.wav','wb'); w.setparams((1,2,SR,0,'NONE','')); w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
D=[(38,(62,65,69,72)),(34,(58,62,65,69)),(41,(60,65,69,72)),(36,(60,64,67,74)),(38,(62,65,69,76)),(43,(58,62,67,70)),(45,(57,61,64,69)),(45,(57,61,67,69))]
music('music_menu',70,D[:4]+D[4:],False,.6); music('music_battle',104,D,True,.7)
