"""Las ocho hojas de piedra de la ciudad: assets/paint/stones.webp y stones_relief.webp.

    python3 piedras.py <carpeta de mapas> [--baja]      (numpy, opencv y Pillow; 20 s)

El sillar de los nobles se hace entero aqui. Las otras siete parten de superficies de Poly Haven (polyhaven.com, licencia CC0:
se pueden usar, cambiar y publicar sin condiciones) y se repintan: cada piedra acaba siendo una pincelada de un solo color, sin
detalle de foto. --baja descarga los mapas de 1K que falten en la carpeta. No se guardan en el repositorio.

stones:         RGB color dividido entre su media, por 0,5 (el tono lo pone cada casa) . A altura
stones_relief:  RG normal . B filo de luz de cada piedra
El orden de las hojas y los metros que cubre cada una estan en SHEET, en scripts/city/city_painted.gdshader.
"""
import glob, json, os, subprocess, sys

import cv2
import numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor as P
S = sys.argv[1].rstrip('/') + '/'
SALE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/paint/')
N = 1024
CAPAS=['sillar','castle_wall_varriation','rough_plaster_broken','factory_brick','weathered_planks','grey_roof_tiles_02','cobblestone_floor_08','white_sandstone_blocks_02']
SUAVE={'white_sandstone_blocks_02':.6,'rough_plaster_broken':.75,'cobblestone_floor_08':.85}
G=np.array([.299,.587,.114],np.float32)
def lee(n,s):
    f=glob.glob(S+n+'_'+s+'.*')[0]; im=cv2.imread(f,cv2.IMREAD_UNCHANGED).astype(np.float32)
    im/=65535. if im.max()>300 else 255.
    if im.ndim==3: im=im[:,:,2::-1]
    if im.shape[0]!=N: im=cv2.resize(im,(N,N),interpolation=cv2.INTER_AREA)
    return im
def fconv(a,Kf): return np.fft.irfft2(np.fft.rfft2(a,axes=(0,1))*Kf[...,None],s=(N,N),axes=(0,1)).astype(np.float32)
def nucleo(k): return np.fft.rfft2(np.fft.ifftshift(k/k.sum()))
yy,xx=np.mgrid[-N//2:N//2,-N//2:N//2].astype(np.float32); rr=np.hypot(xx,yy); th=np.arctan2(yy,xx)
def gauss(s): return nucleo(np.exp(-rr**2/(2*s*s)))
def borra(a,s): return fconv(a.reshape(N,N,-1),gauss(s)).reshape(a.shape)
def kuwahara(guia,q,r,p=8):
    # guia HxWx1 decide el sector; q (HxWxC) se promedia: cada trazo queda de un solo color
    num=0; den=0
    for k in range(8):
        w=np.exp(-rr**2/(2*(r*.55)**2))*(rr<=r)*np.clip(np.cos(np.angle(np.exp(1j*(th-k*np.pi/4)))),0,1)**2; f=nucleo(w+1e-12*(rr<2))
        m=fconv(guia,f); v=np.clip(fconv(guia*guia,f)-m*m,0,None).sum(2,keepdims=True); a=1/(1+(255*np.sqrt(v))**p*1e-4+1e-9); a=np.maximum(a,1e-12)
        num=num+a*fconv(q,f); den=den+a
    return (num/den).astype(np.float32)
def sillar():
    # la piedra de los nobles, hecha entera por codigo: hiladas de 40 cm, junta fina, canto biselado, sin una picadura
    az=np.random.default_rng(7); rel=np.ones((N,N,3),np.float32); h=np.zeros((N,N),np.float32); F=8; al=N//F
    y,x=np.mgrid[0:N,0:N].astype(np.float32)
    for f in range(F):
        k=[3,4,3,5][f%4]; c=np.sort((np.arange(k)+az.uniform(-.16,.16,k)+(f%2)*.5)/k*N)%N; c=np.sort(c)
        for i in range(k):
            a=c[i]; w=(c[(i+1)%k]-a)%N; u=(x-a)%N; v=y-f*al; m=(u<w)&(v>=0)&(v<al)
            bor=np.minimum(np.minimum(u,w-u),np.minimum(v,al-v)); tono=1+az.normal(0,.075); t=np.array([1+az.normal(0,.012),1,1+az.normal(0,.016)])
            luz=tono*(1.05-.10*v/al)
            rel[m]=(luz[...,None]*t)[m]; h[m]=np.clip((bor-1.5)/7,0,1)[m]
    trazo=borra(az.normal(0,1,(N,N)).astype(np.float32),5); ancho=np.fft.irfft2(np.fft.rfft2(trazo)*nucleo(np.exp(-xx**2/(2*34**2)-yy**2/(2*2.5**2))),s=(N,N)); ancho/=ancho.std()
    man=borra(az.normal(0,1,(N,N)).astype(np.float32),40); man/=man.std()
    rel*=(1+.028*ancho+.03*man)[...,None]; h=borra(h.astype(np.float32),1.6)
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*3.2; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*3.2; nn=np.sqrt(gx*gx+gy*gy+1); 
    rel*=(.42+.58*np.clip(h*1.6,0,1))[...,None]; filo=np.clip((h>.55)*(1-h)*2.4,0,1)*(gy>-.02)
    a=np.dstack([np.clip(rel*.5,0,1),h]); b=np.dstack([-gx/nn*.5+.5,gy/nn*.5+.5,borra(filo.astype(np.float32),1.2)])
    return (a*255+.5).astype(np.uint8),(np.clip(b,0,1)*255+.5).astype(np.uint8)
def capa(n):
    if n=='sillar': return sillar()
    d=lee(n,'d'); nr=lee(n,'n')*2-1; h=lee(n,'h'); h=h if h.ndim==2 else h[:,:,0]; ao=lee(n,'a'); ao=ao if ao.ndim==2 else ao[:,:,0]
    h=(h-h.min())/(np.ptp(h)+1e-6); m=d.reshape(-1,3).mean(0); d=d/np.clip(borra(d,170),.02,None)*m
    g=(d@G)[...,None]; pl=np.concatenate([d,nr,h[...,None],ao[...,None]],2); guia=np.concatenate([g,h[...,None]*.6],2)
    pl=kuwahara(guia,pl,9); pl=kuwahara((pl[...,:3]@G)[...,None],pl,5.4); d,nr,h2,ao=pl[...,:3],pl[...,3:6],pl[...,6],pl[...,7]
    lum=(d@G)[...,None]; ml=lum.mean(); d=lum+(d-lum)*.75; rel=d/ml
    rel=rel/ (rel.reshape(-1,3).mean(0)) # sin tono propio: lo pone el color de cada casa
    k=SUAVE.get(n,1.); rel=1+(rel-1)*1.15*k
    hueco=np.clip((borra(h2,14)-h2)*5,0,1); filo=np.clip((h2-borra(h2,7))*9,0,1)
    ao=np.clip((ao-np.percentile(ao,1))/(np.percentile(ao,90)-np.percentile(ao,1)+1e-6),0,1)
    rel*=(1-.55*k*hueco[...,None])*(1-.55*k*(1-ao[...,None]))
    rel/=rel.mean(); rel=np.where(rel>1.25,1.25+(rel-1.25)*.4,rel)
    f=np.clip(nr/np.maximum(np.linalg.norm(nr,axis=2,keepdims=True),1e-3),-1,1)
    a=np.dstack([np.clip(rel*.5,0,1),h]); b=np.dstack([f[...,0]*.5+.5,f[...,1]*.5+.5,filo])
    return (a*255+.5).astype(np.uint8),(b*255+.5).astype(np.uint8)
def baja():
    for n in CAPAS[1:]:
        mapas=json.loads(subprocess.check_output(['curl','-fsS','https://api.polyhaven.com/files/'+n]))
        for clave,s in {'Diffuse':'d','nor_gl':'n','Displacement':'h','AO':'a'}.items():
            url=mapas[clave]['1k']['jpg']['url']; f=f'{S}{n}_{s}.jpg'
            if not os.path.exists(f): subprocess.run(['curl','-fsS','-o',f,url],check=True)

if __name__=='__main__':
    if '--baja' in sys.argv: baja()
    with P(4) as p: q=list(p.map(capa,CAPAS))
    for i,s in enumerate(('stones','stones_relief')):
        Image.fromarray(np.vstack([x[i] for x in q])).save(SALE+s+'.webp',quality=88,exact=True,method=4)
