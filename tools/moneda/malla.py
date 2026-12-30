# Malla de la moneda (polar, con su agujero y sus muescas) y sus dos texturas en un atlas: cara | cruz.
import numpy as np, sys
from PIL import Image
from scipy.ndimage import map_coordinates
R=.022; GRUESO=.0030; H=1.06; HON=.62; r0=.132
def lee(i): a=np.fromfile(f'ojo{i}_alto.f32','<f4'); n=int(len(a)**.5); return a.reshape(n,n)
def en(a,x,y): n=len(a); return map_coordinates(a,[(H-y)/(2*H)*n-.5,(x+H)/(2*H)*n-.5],order=1,mode='nearest')
def malla(na,nr,sal):
    A=[lee(0),lee(1)]; t=np.linspace(0,2*np.pi,na+1); f=(A[0]>-.5).astype(float); rr=np.linspace(1.03,.9,260)
    fue=np.array([rr[np.argmax(en(f,rr*np.cos(a),rr*np.sin(a))>.5)] for a in t])-.002; fue[-1]=fue[0]
    A=[np.where(a>-.5,a,0) for a in A]; P=[];N=[];T=[];U=[];I=[]
    s=np.linspace(0,1,nr); base=0
    for c in (0,1):
        sg=1 if c==0 else -1; r=r0+(fue[:,None]-r0)*s[None,:]; x=r*np.cos(t)[:,None]; y=r*np.sin(t)[:,None]; xi=x*sg; h=en(A[c],xi.ravel(),y.ravel()).reshape(x.shape)*HON
        z=sg*(GRUESO/2/R*.72+h); P.append(np.stack([x,z,-y],-1).reshape(-1,3)*R); N.append(np.tile([0,sg,0],(x.size,1))); T.append(np.tile([sg,0,0,1],(x.size,1)))
        U.append(np.stack([((xi+H)/(2*H)+c)*.5,(H-y)/(2*H)],-1).reshape(-1,2)); i=np.arange(na)[:,None]*nr+np.arange(nr-1)[None,:]; q=[i,i+nr,i+1,i+1,i+nr,i+nr+1]
        if sg>0: q=[q[0],q[2],q[1],q[3],q[5],q[4]]
        I.append(np.stack(q,-1).reshape(-1)+base); base+=x.size
    hs=[P[c].reshape(na+1,nr,3) for c in (0,1)]
    for borde,sg in ((nr-1,1),(0,-1)):      # canto exterior y pared del agujero
        a,b=hs[0][:,borde],hs[1][:,borde]; m=5; w=np.linspace(0,1,m)[None,:,None]; q=a[:,None]*(1-w)+b[:,None]*w
        dr=np.stack([np.cos(t),0*t,-np.sin(t)],-1)*sg; bom=np.sin(np.linspace(0,np.pi,m))[None,:,None]*.00022*(1 if sg>0 else 0); q=q+dr[:,None]*bom
        nn=dr[:,None]+np.array([0,1,0])*np.cos(np.linspace(0,np.pi,m))[None,:,None]*.55; nn/=np.linalg.norm(nn,axis=-1)[...,None]
        P.append(q.reshape(-1,3)); N.append(nn.reshape(-1,3)); T.append(np.repeat(np.stack([np.sin(t),0*t,np.cos(t),1+0*t],-1),m,0)); rad=.955 if sg>0 else .16
        U.append(np.repeat(np.stack([((rad*np.cos(t)+H)/(2*H))*.5,(H-rad*np.sin(t))/(2*H)],-1),m,0)); i=np.arange(na)[:,None]*m+np.arange(m-1)[None,:]; v=[i,i+m,i+1,i+1,i+m,i+m+1]
        if sg>0: v=[v[0],v[2],v[1],v[3],v[5],v[4]]
        I.append(np.stack(v,-1).reshape(-1)+base); base+=q.shape[0]*m
    P,N,T,U=[np.concatenate(v).astype('<f4') for v in (P,N,T,U)]; I=np.concatenate(I).astype('<i4')
    with open(sal,'wb') as o: np.array([len(P),len(I)],'<i4').tofile(o); [v.tofile(o) for v in (P,N,T,U,I)]
    print(sal,len(P),'vértices',len(I)//3,'triángulos')
def atlas(lado,sal,ext='png'):
    for k in ('color','normal'):
        im=[Image.open(f'ojo{i}_{k}.png').resize((lado,lado),Image.LANCZOS) for i in (0,1)]; o=Image.new(im[0].mode,(lado*2,lado)); o.paste(im[0],(0,0)); o.paste(im[1],(lado,0)); o.save(f'{sal}_{k}.{ext}')
if __name__=='__main__':
    malla(48,7,'juego.bin'); atlas(256,'juego')      # en el juego
    if 'alta' in sys.argv: malla(1080,240,'alta.bin'); atlas(1280,'alta')   # para el tráiler: 38 MB
