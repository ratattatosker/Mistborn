"""Junta las prendas de una persona, quita lo tapado, reparte la textura, pinta y escribe el GLB con sus huesos."""
import json, struct, time
from cuerpo import *; from tela import *; from taller import *
import pintura, taller
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from glb import octetos, TIPOS, COMP


class Densa:
    """Lo que ve el pintor en una malla densa: normal, curvatura y hacia dónde corre el pliegue."""
    def __init__(s, v, t, esc=.012):
        s.esc = esc; s.v, s.t, s.n = v, t, normales(v, t); s.a = cKDTree(np.concatenate([v, s.n * .014], 1)); d, i = cKDTree(v).query(v, 18, workers=2)
        a, b = pintura.tangentes(s.n); r = v[i] - v[:, None]; m = np.einsum('ijk,ik->ij', s.n[i], s.n)[..., None] > .1; r = r * m; q = (s.n[i] - s.n[:, None]) * m
        R = np.stack([np.einsum('ijk,ik->ij', r, a), np.einsum('ijk,ik->ij', r, b)], -1); Q = np.stack([np.einsum('ijk,ik->ij', q, a), np.einsum('ijk,ik->ij', q, b)], -1)
        S = np.einsum('ijk,ijl->ikl', Q, R) @ np.linalg.inv(np.einsum('ijk,ijl->ikl', R, R) + np.eye(2) * 1e-7); w, e = np.linalg.eigh((S + S.transpose(0, 2, 1)) / 2); w = np.clip(w * esc, -2, 2)
        k = np.abs(w).argmin(1); e = e[np.arange(len(v)), :, k]; s.d = (a * e[:, :1] + b * e[:, 1:]).astype(F); s.k = w.mean(1).astype(F); s.an = np.ptp(w, 1).astype(F)
    def mira(s, p, m): i = s.a.query(np.concatenate([p, m * .014], 1), workers=2)[1]; s.i = i; s.sigue, s.marca = s.d[i], s.an[i]; return s.v[i], s.n[i], s.k[i]


class Traje:
    def __init__(s, P): s.P, s.z = P, []; tv, tt, _, _ = P.densa('helper-tights', 0); s.ch = [(tv, tt, .004)]; s.rel = time.time()
    def dice(s, *a): print('%6.1f' % (time.time() - s.rel), *a, flush=True)

    def pon(s, nombre, v, t, caras, color, W=None, liso=0, forro=None, dens=1.0, tinte=0.0, acero=0.0, suelta=None, choca=False, siempre=False, suaviza=4, detalle=None, densa=None, **pint):
        """`forro`: metros de revés que se ven desde el borde (None = pieza maciza). `suelta`: función (v) -> 0..1, cuánto la mueve el viento."""
        if forro is not None: v = pule_borde(v, t)
        D_ = densa or Densa(*lisa(v, t, liso), .0055 if liso else .012)
        l, c = ligera(v, t, caras) if caras else (v, t)
        if W is None: w = s.P.pesos(l, c, suaviza)
        elif callable(W): w = W(l)
        elif W not in IX: z = s.pieza(W); d, i = cKDTree(z['v']).query(l, 4); d = 1 / (d * d + 1e-5); w = np.einsum('ij,ijk->ik', d / d.sum(1, keepdims=True), z['w'][i]).astype(F)  # se mueve como la prenda de debajo
        else: w = np.zeros((len(l), len(H)), F); w[:, IX[W]] = 1
        s.z.append(dict(n=nombre, D=D_, v=l, t=c, w=w, color=color, forro=forro, dens=dens, tinte=tinte, acero=acero, suelta=suelta, siempre=siempre, detalle=detalle, pint=pint))
        if choca: s.ch.append((*ligera(v, t, 3500), .003))
        s.dice('%-14s densa %d, ligera %d' % (nombre, len(D_.v), len(c))); return s.campo(nombre)

    def hunde(s, nombre, fuera, zona=None, prof=.012):
        """Mete bajo una pieza rígida lo que la tela asoma. `fuera`: distancia a la cara exterior; `zona` < 0 donde la pieza tapa."""
        z = next(z for z in s.z if z['n'] == nombre); tr = cKDTree(z['D'].v)
        def baja(v):
            v = v.copy()
            for _ in range(3): d = fuera(v) + prof; k = np.maximum(d, 0) * (1 if zona is None else rampa(.012, -.016, zona(v))); v = (v - gradiente(fuera, v) * k[:, None]).astype(F)
            return v
        z['v'] = baja(z['v']); z['D'] = Densa(baja(z['D'].v), z['D'].t, z['D'].esc)
        if zona is not None: s.corta(nombre, lambda v: np.maximum(zona(v), fuera(v) - .02), .030)

    def corta(s, nombre, tapa, margen=.026):
        """Quita de la malla ligera lo que otra prenda tapa del todo: donde `tapa(v)` < -margen."""
        z = s.pieza(nombre); z['v'], z['t'], z['w'] = recorta(z['v'], z['t'], -(tapa(z['v']) + margen), (z['w'],))

    def pieza(s, nombre): return next(z for z in s.z if z['n'] == nombre)

    def apila(s, hueco=.0045, lim=.055):  # la piel bajo la ropa también se mete
        """Ordena las capas de fuera adentro: lo de abajo se mete donde lo tapa una tela, y una tela sale donde debajo hay acero."""
        tela_ = [z for z in s.z if z['forro'] is not None or z['n'] in ('pantalon',)]
        def corre(z, v, t, dv):
            A_ = vecinos(t, len(v)); m = largo(dv); u = dv.copy()
            for _ in range(5): u = .5 * u + .5 * (A_ @ u)
            return np.where((m > largo(u))[:, None], dv, u).astype(F)
        for k in range(len(s.z) - 1, 0, -1):
            a = s.z[k]
            if a['forro'] is None or a['n'] == 'pantalon': continue
            for b in s.z[:k]:
                if b['forro'] is None and b['acero'] > .5 and b['n'] not in ('casco', 'hebilla'):  # acero debajo: sale la tela
                    bv, bn = b['D'].v, b['D'].n; ex = s.P.f((bv + bn * .008).astype(F)) > s.P.f(bv) + .003; bv, bn = bv[ex], bn[ex]; ar = cKDTree(bv)  # solo la cara de fuera
                    for _ in range(4):
                        v = a['D'].v; i = ar.query(v)[1]; r = v - bv[i]; n = bn[i]; sd = np.einsum('ij,ij->i', r, n); la = largo(r - n * sd[:, None]); f = np.clip(hueco * 1.6 - sd, 0, .04) * (la < .012) * (sd > -lim); dv = corre(a, v, a['D'].t, n * f[:, None]); s.mueve(a, dv)
                elif any(b is x for x in tela_):
                    bo = al_borde(a['D'].v, a['D'].t); ar = cKDTree(a['D'].v)
                    for _ in range(3):
                        v = b['D'].v; i = ar.query(v)[1]; r = v - a['D'].v[i]; n = a['D'].n[i]; sd = np.einsum('ij,ij->i', r, n); la = largo(r - n * sd[:, None]); f = np.clip(sd + hueco + .010 * rampa(.010, .045, bo[i]), 0, lim) * (sd < lim) * rampa(.002, .014, bo[i]) * (la < .012) * (np.einsum('ij,ij->i', b['D'].n, n) > .15); s.mueve(b, corre(b, v, b['D'].t, -n * f[:, None]))
        # lo mismo con las mallas del juego, y fuera lo que queda debajo del todo
        for k in range(len(s.z) - 1, 0, -1):
            a = s.z[k]
            if a['forro'] is None or a['n'] == 'pantalon' or not len(a['t']): continue
            g = BVHTree.FromPolygons(a['v'].tolist(), a['t'].tolist()); bo = al_borde(a['v'], a['t']); ar = cKDTree(a['v']); nl = normales(a['v'], a['t'])
            for b in s.z[:k]:
                if not any(b is x for x in tela_) and b['n'] not in ('manos', 'cabeza', 'brazos'): continue
                nb = normales(b['v'], b['t']); tapa = np.zeros(len(b['v']), bool); v = b['v'].copy()
                for i, p in enumerate(b['v']):
                    q, n, c, d = g.find_nearest(Vector(p.tolist()), lim)
                    if q is None: continue
                    n = np.array(n); q = np.array(q); sd = float((p - q) @ n); w = a['t'][c]; e = 1 / (np.linalg.norm(a['v'][w] - q, axis=1) + 1e-4); bq = float((bo[w] * e).sum() / e.sum())
                    if abs(sd) < d * .85 or nb[i] @ n < .1: continue
                    hu = hueco * .8 + .008 * min(max(bq - .010, 0) / .035, 1)
                    if sd > -hu: v[i] = p - n * (sd + hu) * float(rampa(.0, .012, np.array([bq]))[0]); sd = -hu
                    tapa[i] = sd < 0 and bq > (.055 if b['n'] == 'pantalon' else .030)
                b['v'] = v; b['tapa'] = b.get('tapa', np.zeros(len(v), bool)) | tapa
        for z in s.z:
            if 'tapa' in z: z['t'] = z['t'][~z['tapa'][z['t']].all(1)]
        s.dice('capas en orden')

    def mueve(s, z, dv):
        i = cKDTree(z['D'].v).query(z['v'])[1]; z['v'] = (z['v'] + dv[i]).astype(F); z['D'].v = (z['D'].v + dv).astype(F); z['movida'] = True

    def campo(s, *nombres):
        c = [Campo(z['D'].v, z['D'].n) for z in s.z if z['n'] in nombres]; return lambda p: np.min([f(p) for f in c], 0)

    def cerca(s, *nombres, lim=.034):
        """Como `campo`, pero solo manda cerca: una prenda abierta no tiene dentro ni fuera de lejos."""
        g = s.campo(*nombres); return lambda p: (lambda d: np.where(np.abs(d) > lim, lim, d))(g(p))

    def cose(s):
        """Fuera caras que nadie puede ver; después, una textura para todo."""
        s.apila()
        for z in s.z:
            if z.pop('movida', 0): d, an = z['D'].d, z['D'].an; z['D'] = Densa(z['D'].v, z['D'].t, z['D'].esc)
        g = [BVHTree.FromPolygons(z['v'].tolist(), z['t'].tolist()) for z in s.z if len(z['t'])]; k = np.arange(26) + .5; ph = np.arccos(1 - 2 * k / 26); th = np.pi * (1 + 5 ** .5) * k; rayos = np.stack([np.cos(th) * np.sin(ph), np.cos(ph), np.sin(th) * np.sin(ph)], 1)
        for z in s.z:
            n = normales(z['v'], z['t']); ve = np.zeros(len(z['v']), bool)
            for i, (p, q) in enumerate(zip(z['v'], n)):
                o = Vector((p + q * .006).tolist())
                for r in rayos[rayos @ q > .12]:
                    if not any(x.ray_cast(o, Vector(r.tolist()), .35)[0] is not None for x in g): ve[i] = True; break
            m = np.ones(len(z['t']), bool) if z['siempre'] else ve[z['t']].any(1); c = z['v'][z['t']]; nc = nor(np.cross(c[:, 1] - c[:, 0], c[:, 2] - c[:, 0]))
            for i in np.nonzero(~m)[0]:
                o = Vector((c[i].mean(0) + nc[i] * .012).tolist()); m[i] = any(all(x.ray_cast(o, Vector(r.tolist()), .35)[0] is None for x in g) for r in rayos[rayos @ nc[i] > .12])
            z['t'] = z['t'][m]
        s.z = [z for z in s.z if len(z['t'])]; s.dice('visibles', sum(len(z['t']) for z in s.z)); lado = pintura.LADO
        uv = recuerda(huella('reparte', lado, [(z['v'], z['t']) for z in s.z], [z['dens'] for z in s.z]), lambda: pintura.reparte([(z['v'], z['t']) for z in s.z], [z['dens'] for z in s.z])); s.dice('textura repartida'); aire = cKDTree(np.concatenate([z['D'].v for z in s.z])); tapa = lambda q: aire.query(q, workers=2)[0]
        img, hecho = np.zeros((lado, lado, 3), F), np.zeros((lado, lado), bool)
        for i, (z, (o, t, c)) in enumerate(zip(s.z, uv)):
            y, x, p, m = pintura.texeles(z['v'][o], t, c); v = z['v'][o]; ar = .5 * largo(np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]])).sum() / max(len(p), 1); base = z['color'](z['D']) if getattr(z['color'], 'densa', False) else z['color']
            img[y, x] = pintura.pinta(z['D'], p, m, ar, base, tapa, 7 + i, detalle=z['detalle'], **z['pint']); hecho[y, x] = True; z.update(o=o, tu=t, uv=c)
        s.img, s.hecho = img, hecho; s.dice('pintado'); return s

    def malla(s):
        r = {c: [] for c in ('v', 'n', 'uv', 'color', 'pesos', 't')}; b = 0
        def mete(v, n, uv, w, col, t):
            nonlocal b
            for c, x in zip(('v', 'n', 'uv', 'pesos', 'color'), (v, n, uv, w, col)): r[c].append(x)
            r['t'].append(t + b); b += len(v)
        for z in s.z:
            o, t = z['o'], z['tu']; v = z['v'][o]; nl = normales(z['v'], z['t']); A_ = vecinos(z['t'], len(nl)); nl = nl + .7 * (A_ @ nl); nl = (nl / np.maximum(largo(nl), 1e-6)[:, None]).astype(F)
            if 'normal' in z: nl = z['normal'](z['v'], nl)
            su = np.zeros(len(v), F) if z['suelta'] is None else z['suelta'](v); col = np.stack([np.full(len(v), z['tinte']), np.full(len(v), z['acero']), su, np.ones(len(v))], 1).astype(F); mete(v, nl[o], z['uv'], z['w'][o], col, t)
            if z['forro'] is not None:
                e = np.unique(orilla(z['t'])); d = cKDTree(z['v'][e]).query(v)[0]; c = t[(d[t] < z['forro']).any(1)][:, ::-1]; k = rampa(0, .02, d)[:, None]
                if len(c): u = np.unique(c); ix = np.full(len(v), -1); ix[u] = np.arange(len(u)); co = col.copy(); co[:, 3] = .42 - .2 * rampa(0, .10, d); mete((v - nl[o] * .0045 * k)[u].astype(F), -nl[o][u], z['uv'][u], z['w'][o][u], co[u], ix[c])
        return {c: np.concatenate(x) for c, x in r.items()}

    def escribe(s, ruta, nombre):
        """GLB de una sola persona: huesos con su sitio propio y mallas atadas en la pose de vestir."""
        m = s.malla(); g = {'asset': {'version': '2.0', 'generator': 'taller'}, 'accessors': [], 'bufferViews': [], 'buffers': []}; dat = bytearray()
        def mete(d, tipo, meta=34962, **mas):
            while len(dat) % 4: dat.append(0)
            g['bufferViews'].append({'buffer': 0, 'byteOffset': len(dat), 'byteLength': d.nbytes, **({'target': meta} if meta else {})}); dat.extend(d.tobytes())
            g['accessors'].append({'bufferView': len(g['bufferViews']) - 1, 'componentType': next(k for k, t in TIPOS.items() if np.dtype(t) == d.dtype), 'type': tipo, 'count': d.size // COMP[tipo], **mas}); return len(g['accessors']) - 1
        nod = json.loads(json.dumps(JUEGO.json['nodes'])); base = next(i for i, k in enumerate(nod) if 'mesh' in k and 'skin' in k); G = {h: R0[h][:, :3] for h in H}
        for k in nod:
            h = k.get('name')
            if h in IX and PADRE.get(h) in IX: p = PADRE[h]; k['translation'] = (G[p].T @ (s.P.reposo[h] - s.P.reposo[p]).astype(float)).tolist()
        o = np.argsort(-m['pesos'], 1)[:, :4]; w = np.take_along_axis(m['pesos'], o, 1); w /= w.sum(1, keepdims=True); v = m['v'].astype(F); inv = []
        for h in H: M = np.eye(4); M[:3, :3] = s.P.giro[h]; M[:3, 3] = s.P.j[h]; inv.append(np.linalg.inv(M))
        at = {'POSITION': mete(v, 'VEC3', min=v.min(0).tolist(), max=v.max(0).tolist()), 'NORMAL': mete(m['n'].astype(F), 'VEC3'), 'TEXCOORD_0': mete((np.clip(m['uv'], 0, 1) * 65535).round().astype(np.uint16), 'VEC2', normalized=True),
              'COLOR_0': mete((np.clip(m['color'], 0, 1) * 255).round().astype(np.uint8), 'VEC4', normalized=True), 'JOINTS_0': mete(o.astype(np.uint8), 'VEC4'), 'WEIGHTS_0': mete(octetos(w), 'VEC4', normalized=True)}
        g['meshes'] = [{'name': nombre, 'primitives': [{'attributes': at, 'indices': mete(m['t'].astype(np.uint16).reshape(-1), 'SCALAR', 34963)}]}]
        k0 = nod[base]; nod[base] = {**k0, 'mesh': 0, 'name': nombre}; g['nodes'] = nod
        for k in g['nodes']:
            if 'mesh' in k and k is not g['nodes'][base]: k.pop('mesh'); k.pop('skin', None)
        g['skins'] = [{**JUEGO.json['skins'][0], 'inverseBindMatrices': mete(np.array(inv).transpose(0, 2, 1).astype(F).reshape(-1, 16), 'MAT4', None)}]; g['scenes'], g['scene'] = JUEGO.json['scenes'], JUEGO.json.get('scene', 0); g['buffers'] = [{'byteLength': len(dat)}]
        x = json.dumps(g, separators=(',', ':')).encode(); x += b' ' * (-len(x) % 4); dat.extend(b'\0' * (-len(dat) % 4))
        with open(ruta + '.glb', 'wb') as f_: f_.write(struct.pack('<III', 0x46546C67, 2, 28 + len(x) + len(dat)) + struct.pack('<II', len(x), 0x4E4F534A) + x + struct.pack('<II', len(dat), 0x004E4942) + bytes(dat))
        pintura.guarda(ruta + '.webp', s.img, s.hecho); s.m = m; s.dice(nombre, 'triángulos', len(m['t']), 'vértices', len(v)); return s
