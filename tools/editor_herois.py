# Editor das cartas de heroi. Abre no navegador e grava em assets/herois/.
# So atende este computador (127.0.0.1). Usa apenas o que ja vem com o Python.
import base64, json, os, re, shutil, struct, subprocess, sys, time, urllib.request, webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
A=os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
P=os.path.join(A,'assets','herois'); J=os.path.join(P,'herois.json'); VELHOS=os.path.join(A,'arte_pixel','antigos')
GODOT=os.environ.get('GODOT',r'C:\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe')
PORTA=int(os.environ.get('PORTA_EDITOR','8790'))
NOME=re.compile(r'^[a-z0-9_]+\.png$')
LIMITES={'x':(-2000,2000),'y':(-2000,2000),'zoom':(1,800),'fundo_x':(-4000,4000),'fundo_y':(-4000,4000),'fundo_zoom':(1,800)}

def herois():
    d=open(os.path.join(A,'scripts','data.gd'),encoding='utf-8').read()
    cor=dict(re.findall(r'"(\w+)": \{"nome": "[^"]+", "cor": Color\("(\w{6})"\)',d)); nome=dict(re.findall(r'"(\w+)": \{"nome": "([^"]+)", "cor"',d))
    return [{'id':i,'nome':n,'reino':r,'reino_nome':nome[r],'cor':'#'+cor[r],'golpe':int(g)} for i,n,r,g in re.findall(r'"(\w+)": \{"nome": "([^"]+)", "reino": "(\w+)", "golpe": (\d+)',d)]
def le():
    return json.load(open(J,encoding='utf-8')) if os.path.exists(J) else {}
def marcas():
    return {f:os.stat(os.path.join(P,f)).st_mtime_ns//1000000 for f in sorted(os.listdir(P)) if f.endswith(('.png','.json'))}
def grava(caminho,dados):        # escreve ao lado e troca no fim: uma queda no meio nao estraga o arquivo
    with open(caminho+'.tmp','wb') as f: f.write(dados)
    os.replace(caminho+'.tmp',caminho)
def salva(pedido):
    ids={h['id'] for h in herois()}; conf=le(); novos={}
    for n,b in pedido.get('arquivos',{}).items():
        if n not in {i+s for i in ids for s in ('.png','_fundo.png')}: raise ValueError(f'Nome de arquivo inesperado: {n}')
        d=base64.b64decode(b,validate=True)
        if d[:8]!=b'\x89PNG\r\n\x1a\n' or len(d)<33: raise ValueError(f'{n} não é um PNG.')
        w,h=struct.unpack('>II',d[16:24])
        if not (0<w<=4096 and 0<h<=4096): raise ValueError(f'{n} tem {w} x {h} pixels. O máximo é 4096.')
        novos[n]=d
    for i,c in pedido['conf'].items():
        if i not in ids: raise ValueError(f'Herói desconhecido: {i}')
        o={}
        for k in ('sprite','x','y','zoom','fundo','fundo_x','fundo_y','fundo_zoom'):
            v=c[k]
            if k in LIMITES:
                a,b=LIMITES[k]
                if isinstance(v,bool) or not isinstance(v,(int,float)) or not a<=v<=b: raise ValueError(f'{i}: valor fora do limite em {k}.')
                v=round(v)
            elif v!='' and (not isinstance(v,str) or not NOME.match(v) or not (v in novos or os.path.exists(os.path.join(P,v)))): raise ValueError(f'{i}: não achei o arquivo {v}.')
            o[k]=v
        conf[i]=o
    for n,d in novos.items():        # a versao anterior do desenho fica guardada
        c=os.path.join(P,n)
        if os.path.exists(c) and open(c,'rb').read()!=d:
            os.makedirs(VELHOS,exist_ok=True); shutil.copy2(c,os.path.join(VELHOS,f'{n[:-4]}_{time.strftime("%Y%m%d_%H%M%S")}.png'))
        grava(c,d)
    grava(J,('{\n'+',\n'.join(f'\t"{k}": '+json.dumps(v,ensure_ascii=False) for k,v in conf.items())+'\n}\n').encode())

class Pedido(BaseHTTPRequestHandler):
    def log_message(self,*a): pass
    def manda(self,corpo,tipo='application/json; charset=utf-8',cod=200):
        if not isinstance(corpo,bytes): corpo=json.dumps(corpo,ensure_ascii=False).encode()
        self.send_response(cod); self.send_header('Content-Type',tipo); self.send_header('Content-Length',str(len(corpo))); self.send_header('Cache-Control','no-store'); self.end_headers(); self.wfile.write(corpo)
    def daqui(self):             # outro site aberto no navegador nao pode usar o editor
        return self.headers.get('Host') in (f'127.0.0.1:{PORTA}',f'localhost:{PORTA}')
    def do_GET(self):
        if not self.daqui(): return self.manda({'erro':'recusado'},cod=403)
        c=self.path.split('?')[0]; f=None; tipo='image/png'
        if c=='/': f=os.path.join(A,'tools','editor','index.html'); tipo='text/html; charset=utf-8'
        elif c=='/dados': return self.manda({'editor':'soulstones','herois':herois(),'conf':le(),'marcas':marcas()})
        elif c=='/marcas': return self.manda(marcas())
        elif c=='/fonte': f=os.path.join(A,'assets','fonts','Jersey15.ttf'); tipo='font/ttf'
        elif m:=re.match(r'^/(arte|peca|ui)/([a-z0-9_]+\.png)$',c): f=os.path.join({'arte':P,'peca':os.path.join(A,'assets','pixel','heroes'),'ui':os.path.join(A,'assets','pixel','ui')}[m[1]],m[2])
        if not f or not os.path.isfile(f): return self.manda({'erro':'não encontrado'},cod=404)
        self.manda(open(f,'rb').read(),tipo)
    def do_POST(self):
        if not self.daqui() or self.headers.get('X-Editor')!='1': return self.manda({'erro':'recusado'},cod=403)
        n=int(self.headers.get('Content-Length',0))
        if n>80_000_000: return self.manda({'erro':'Arquivos grandes demais.'},cod=413)
        corpo=self.rfile.read(n)
        try:
            if self.path=='/salvar': salva(json.loads(corpo)); return self.manda({'marcas':marcas(),'conf':le()})
            if self.path=='/jogar':
                if not os.path.exists(GODOT): raise ValueError('Não achei o Godot. Abra o JOGAR.bat.')
                subprocess.Popen([GODOT,'--path',A],creationflags=getattr(subprocess,'DETACHED_PROCESS',0)); return self.manda({'ok':1})
            self.manda({'erro':'não encontrado'},cod=404)
        except (ValueError,KeyError,TypeError,AttributeError,OSError) as e: self.manda({'erro':str(e) or 'Pedido inválido.'},cod=400)
class Servidor(ThreadingHTTPServer):
    allow_reuse_address=False; daemon_threads=True

if __name__=='__main__':
    url=f'http://127.0.0.1:{PORTA}/'; abre='--sem-abrir' not in sys.argv
    try: s=Servidor(('127.0.0.1',PORTA),Pedido)
    except OSError:
        try: ok=json.load(urllib.request.urlopen(url+'dados',timeout=2)).get('editor')=='soulstones'
        except Exception: ok=False
        if not ok: sys.exit(f'A porta {PORTA} está em uso por outro programa.')
        print('O editor já estava aberto. Abrindo no navegador.')
        if abre: webbrowser.open(url)
        sys.exit(0)
    print(f'Editor aberto em {url}\nDeixe esta janela aberta enquanto edita. Para encerrar, feche-a.',flush=True)
    if abre: webbrowser.open(url)
    try: s.serve_forever()
    except KeyboardInterrupt: pass
