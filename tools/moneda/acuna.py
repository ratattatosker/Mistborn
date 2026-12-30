# Acuña monedas originales: dibuja el relieve de cada cara y lo guarda como altura + normal + color/rugosidad.
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter as gf
N=1280; H=1.06                       # la imagen abarca [-H, H]
yy,xx=np.mgrid[0:N,0:N]; X=(xx+.5)/N*2*H-H; Y=H-(yy+.5)/N*2*H
R=np.hypot(X,Y); A=np.arctan2(Y,X); px=2*H/N
rng=np.random.default_rng(8)
def pol(puntos,hueco=()):            # polígonos rellenos, con bordes suaves
    k=3; im=Image.new('L',(N*k,N*k)); d=ImageDraw.Draw(im); f=lambda p:((p[0]+H)/(2*H)*N*k,(H-p[1])/(2*H)*N*k)
    for p in puntos: d.polygon([f(q) for q in p],fill=255)
    for p in hueco: d.polygon([f(q) for q in p],fill=0)
    return np.asarray(im.resize((N,N),Image.BOX),float)/255>.5
def trazo(p,w):                      # línea con grosor (w puede variar)
    p=np.asarray(p,float); w=np.broadcast_to(w,len(p)); t=np.gradient(p,axis=0); t/=np.linalg.norm(t,axis=1)[:,None]+1e-9; n=np.c_[-t[:,1],t[:,0]]*np.asarray(w)[:,None]/2
    return np.r_[p+n,(p-n)[::-1]]
def bulto(m,alto,ancho,forma=.5):    # relieve redondeado hacia dentro de la mancha
    d=edt(m)*px; t=np.clip(d/ancho,0,1); return alto*np.where(m,(1-(1-t)**2)**forma,0)
def ruido(e,s): r=gf(np.random.default_rng(s).normal(size=(N,N)),e,mode='wrap'); return r/r.std()
def corte(h,a,b,w,hondo):            # tajo de cuchillo: surco en V con rebaba
    a,b=np.array(a),np.array(b); u=(b-a)/np.linalg.norm(b-a); L=np.linalg.norm(b-a)
    s=(X-a[0])*u[0]+(Y-a[1])*u[1]; d=np.abs(-(X-a[0])*u[1]+(Y-a[1])*u[0]+.006*np.sin(s*9)); f=np.clip(np.minimum(s,L-s)/.16,0,1)**.7
    return h-hondo*f*np.clip(1-d/(w*f+1e-6),0,1)+hondo*.38*f*np.exp(-((d-w*f*1.25)/(w*.45))**2)
def canto(forma,ancho=.075,alto=.05):  # borde levantado
    d=edt(forma)*px; return alto*np.clip(d/.018,0,1)**.5*np.clip((ancho-d)/.02,0,1)
def disco(muescas=8,r=1.0,bocado=.042):
    m=R<r*(1+.004*np.sin(A*3+1)+.003*np.sin(A*7))
    for k in range(muescas): m&=np.hypot(X-r*np.cos(k*np.pi/4+np.pi/8),Y-r*np.sin(k*np.pi/4+np.pi/8))>bocado
    return m
def agujas(n,r0,r1,ancho,fase=0,alterna=1.0):
    P=[]
    for k in range(n):
        a=fase+k*2*np.pi/n; L=r1 if k%2==0 else r0+(r1-r0)*alterna; u=np.array([np.cos(a),np.sin(a)]); v=np.array([-u[1],u[0]])
        P.append([u*r0+v*ancho/2,u*L,u*r0-v*ancho/2])
    return P
def ojo():
    f=disco()&(R>.132); h=canto(f)
    c=.47; r=np.hypot(.70,c); al=(np.hypot(X,Y+c)<r)&(np.hypot(X,Y-c)<r); fuera=(np.hypot(X,Y+c)<r+.05)&(np.hypot(X,Y-c)<r+.05)&(np.abs(X)<.80)
    h=np.maximum(h,bulto(fuera&~al,.05,.02)); h=np.maximum(h,np.where(al,.012,0))
    ray=pol(agujas(32,.30,.875,.066,np.pi/32*0,.80))&~(edt(~fuera)*px<.03)&~fuera; h=np.maximum(h,bulto(ray,.04,.018))
    iris=(R<.255)&al; h=np.maximum(h,np.where(iris,.022+.013*np.cos(A*40)*np.clip((R-.175)/.03,0,1),0)); h=np.maximum(h,bulto((R<.262)&(R>.236),.05,.012)); h=np.maximum(h,bulto((R<.182)&(R>.125),.056,.02))
    h=corte(h,(-.60,.62),(.66,-.50),.030,.085); h=corte(h,(-.42,.66),(.30,.03),.013,.035); h=corte(h,(.05,-.30),(.60,-.70),.012,.03)
    return f,h
def ciudad():
    f=disco()&(R>.132); h=canto(f); t=np.linspace(-1,1,60)
    rio=np.c_[-.36+.20*np.sin(t*2.6+.5)+.05*np.sin(t*6),t*.99]; mr=pol([trazo(rio,.135)]); orilla=pol([trazo(rio,.19)])
    muro=(R<.835)&(R>.79); tor=np.zeros_like(f)
    for k in range(16): tor|=np.hypot(X-.812*np.cos(k*np.pi/8+np.pi/8),Y-.812*np.sin(k*np.pi/8+np.pi/8))<(.052 if k%2==0 else .034)
    B=[]; r=.235; g=np.random.default_rng(3)
    while r<.75:
        an=g.uniform(.062,.088); a=g.uniform(0,.3)
        while a<2*np.pi+.0:
            da=g.uniform(.10,.24)/r*.8; a2=min(a+da,2*np.pi)
            if a2-a>.05/r: q=np.linspace(a,a2,6); B.append(np.r_[np.c_[np.cos(q),np.sin(q)]*r,(np.c_[np.cos(q),np.sin(q)]*(r+an))[::-1]])
            a=a2+.024/r
        r+=an+.026
    av=pol([trazo(np.c_[np.cos(k*np.pi/4+np.pi/8)*np.linspace(.15,.8,9),np.sin(k*np.pi/4+np.pi/8)*np.linspace(.15,.8,9)],.05) for k in range(8)])
    b=pol(B)&~av&~orilla; h=np.maximum(h,bulto(b,.034,.013)*(1+.25*np.sign(ruido(26,5)))); h=np.maximum(h,np.where((R<.8)&~orilla,.004,0))
    h=np.maximum(h,bulto(muro&~mr,.05,.012)); h=np.maximum(h,bulto(tor,.064,.02)); h=np.where(mr&(R<.90),-.012+.007*np.sin((Y+.35*X)*95+2*np.sin(X*20)),h)
    pu=pol([[(-.62,y0-.017),(-.05,y0+.013),(-.05,y0+.047),(-.62,y0+.017)] for y0 in (-.42,.12,.5)])&pol([trazo(rio,.21)]); h=np.maximum(h,bulto(pu,.046,.01)); h=np.maximum(h,bulto((R<.20)&(R>.125),.066,.022))
    return f,h
def acaba(f,h,uso,s,cobre,patina,sal):
    h=h+.0016*ruido(48,s)+.0004*ruido(9,s+1); tope=np.percentile(h[f],99.2); h=np.minimum(h,tope*(1-.10*uso)+.0009*ruido(14,s+2)*uso); h=gf(h,1.1)
    ray=np.zeros((N,N)); im=Image.new('L',(N,N)); d=ImageDraw.Draw(im); g=np.random.default_rng(s)
    for i in range(int(420*uso)): x,y=g.uniform(0,N,2); a=g.normal(.6,.9); L=g.exponential(70); d.line([x,y,x+L*np.cos(a),y+L*np.sin(a)],fill=int(g.uniform(40,190)),width=1)
    ray=gf(np.asarray(im,float)/255,.6); hn=h-.0011*ray
    gx=np.gradient(gf(hn,.8),axis=1)/px; gy=-np.gradient(gf(hn,.8),axis=0)/px; k=1.25; n=np.dstack([-gx*k,-gy*k,np.ones_like(gx)]); n/=np.linalg.norm(n,axis=2)[:,:,None]
    hon=np.clip((gf(h,16)-h)/.018,0,1); alto=np.clip((h-gf(h,22))/.022,0,1); oc=np.clip(1-hon*.75-np.clip((gf(h,5)-h)/.012,0,1)*.45,0,1)
    man=np.clip(.5+.32*ruido(30,s+5)+.18*ruido(8,s+6),0,1); c=np.asarray(cobre)*(.62+.62*alto)[:,:,None]*(.86+.22*man)[:,:,None]; q=np.clip(hon*1.15+.30*man*(1-alto)-.08,0,1)[:,:,None]; c=c*(1-q)+np.asarray(patina)*q
    ru=np.clip(.36+.34*q[:,:,0]-.13*alto+.10*(man-.5)+.10*ray,.16,.9)
    c=c*(.35+.65*oc)[:,:,None]; u=lambda a:np.clip(a*255+.5,0,255).astype(np.uint8)
    Image.fromarray(np.dstack([u(np.clip(c,0,1)**(1/2.2)),u(ru)]),'RGBA').save(sal+'_color.png'); Image.fromarray(u(n*.5+.5)).save(sal+'_normal.png'); np.where(f,h,-1).astype('<f4').tofile(sal+'_alto.f32'); Image.fromarray(u(f.astype(float))).save(sal+'_forma.png')
COBRE, PATINA = (.80, .30, .13), (.035, .045, .042)
for i, cara in enumerate((ojo, ciudad)): acaba(*cara(), .6, 31+i*7, COBRE, PATINA, f'ojo{i}'); print('ojo%d' % i)
