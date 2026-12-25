import glob,sys
from PIL import Image
S=sys.argv[1]; fs=sorted(glob.glob(S+'/*.png'))[int(sys.argv[2]):]
for k in range(0,len(fs),4):
    o=Image.new('RGB',(1800,800))
    for i,f in enumerate(fs[k:k+4]): o.paste(Image.open(f).convert('RGB').resize((450,800),Image.LANCZOS),(i*450,0))
    o.save(f'{S}_{k//4}.png')
