"""Cara pintada sobre la forma real, ojos de verdad, pelo y barba a mechones."""
from prendas import *

SOMBRA = np.array([.80, .88, 1.12], F)


def uv_de(b):
    if not hasattr(b, 'uvv'): m = b.g == 'body'; b.uvv = np.zeros((len(b.v), 2)); b.uvv[b.f[m].ravel()] = b.vt[b.ft[m].ravel()]
    return b.uvv


def cabeza(P, T, piel=(.66, .47, .38), caras=1900, lados=.14, labio=(.50, .24, .21), ceja=(.12, .08, .06), iris=(.24, .20, .14), barba=0.0, rubor=.30, ojera=.35, edad=.3, ceja_g=1.0, desde=None, dens=2.6, maquillaje=0.0, hollin=0.0, ceja_a=0.0, hombro=None):
    b = P.b; a, z_, e = cab(P); yc = float(P.j['neck_01'][1]); f = b.f[b.g == 'body']; w = P.W[:, [IX['Head'], IX['neck_01']]].sum(1); q = P.v; c0_, e0_ = brazo(P, hombro) if hombro else (0, 0); corte_ = lambda p: np.maximum(np.maximum((yc - .03 if desde is None else desde) - p[:, 1], np.abs(p[:, 0]) - lados), (esp(p) - c0_) @ e0_ if hombro else -1); f = f[(corte_(q[f].reshape(-1, 3)).reshape(-1, 4) < .0).any(1)]
    u = np.unique(f); ix = np.full(len(q), -1); ix[u] = np.arange(len(u)); fl = ix[f]; v, W, uv = q[u].astype(np.float64), P.W[u].astype(np.float64), uv_de(b)[u]
    for _ in range(2): S, fl = catmull(fl, len(v)); v, W, uv = S @ v, S @ W, S @ uv
    t = np.concatenate([fl[:, [0, 1, 2]], fl[:, [0, 2, 3]]]); v = v.astype(F); D_ = Densa(v, t); m = lambda n: mascara(b, 'mpfb_%s.jpg' % n, uv); mk = np.stack([m('lips'), m('eyelids'), m('ears')], 1)
    A_ = vecinos(t, len(v)); 
    for _ in range(3): mk = .5 * mk + .5 * (A_ @ mk)
    arb = cKDTree(v); E_ = [P.lm['l-eye'], P.lm['r-eye']]; g = b.f[b.g == 'helper-l-eye']; re = float(np.median(np.linalg.norm(P.v[np.unique(g)] - E_[0], axis=1))); piel = np.asarray(piel, F); per = a(v); me = np.abs(per[:, 0]) < .004
    ym = float(np.average(per[:, 1], weights=mk[:, 0] ** 4 + 1e-9)); s = me & (per[:, 1] < 1.695) & (per[:, 1] > ym + .012) & (per[:, 2] > .05); punta = per[s][per[s][:, 2].argmax()]; s = me & (per[:, 1] < ym - .02) & (per[:, 1] > ym - .06) & (per[:, 2] > .03); men = per[s][per[s][:, 2].argmax()]

    def detalle(p, col, sup):
        c = col.copy(); i = arb.query(p, 3)[1]; k = mk[i].mean(1); n = D_.n[i].mean(1); ar = D_.k[i].mean(1); q = a(p); x, y, z = np.abs(q[:, 0]), q[:, 1], q[:, 2]; fr = rampa(-.01, .03, z); on = ruido(p, .014, 21); on2 = ruido(p, .05, 5)
        def pon(color, m_, fuerza=1.0): m_ = (np.clip(m_, 0, 1) * fuerza)[:, None]; c[:] = c * (1 - m_) + np.asarray(color, F) * m_
        def up0(p, q): return p[:, 1] - np.where(q[:, 0] > 0, E_[0][1], E_[1][1])
        def tine(color, m_): c[:] = c * (1 + (np.asarray(color, F) - 1) * np.clip(m_, 0, 1.5)[:, None])
        man = lambda cx, cy, rx, ry: np.exp(-((x - cx) / rx) ** 2 - ((y - cy) / ry) ** 2)
        # tres zonas de color, como en un retrato: frente dorada, centro rojo, abajo frío
        tine((1.04, 1.01, .88), rampa(1.725, 1.76, y) * fr); tine((1.13, .87, .83), (man(.043, 1.668, .022, .016) + .9 * man(0, punta[1], .015, .014) + .7 * k[:, 2]) * rubor * 2.4 * (fr + k[:, 2])); tine((.90, .98, 1.06), rampa(ym + .012, ym - .03, y) * fr * .8); tine((.72, .74, .82), rampa(ym - .045, ym - .085, y) * (.30 if maquillaje else .75))
        de = np.min([np.linalg.norm(p - E, axis=1) for E in E_], 0) - re; hu = np.exp(-(np.maximum(de, 0) / .0070) ** 2) * fr; tine((.74, .66, .72), hu * (ojera * .5 + .22) * rampa(-.004, .006, up0(p, q))); tine((.80, .70, .74), hu * ojera * .55 * rampa(.016, .022, x)); tine((.74, .62, .64), man(.031, 1.6830, .014, .0035) * ojera * .8)
        ar_ = np.abs(ar) > .18; tine((.50, .38, .38), np.clip(-ar - .10, 0, .6) * 2.2 * (edad + .35) * (1 - man(0, 1.694, .016, .013)) * (1 - .5 * np.exp(-(np.maximum(de, 0) / .012) ** 2))); pon(np.minimum(piel * 1.42 + .05, 1), np.clip(ar - .22, 0, .5) * 1.1 * (1 - k[:, 0]) * (n[:, 1] > -.2) * (1 - .9 * man(0, 1.704, .020, .009)), .5)
        if barba: bb = rampa(ym + .030, ym + .006, y + .55 * np.clip(.030 - x, 0, 1) * (y > ym + .012) + .20 * on2 * .02) * rampa(-.045, -.01, z) * rampa(1.555, 1.585, y); bb *= (1 - k[:, 0]) * (1 - rampa(.026, .014, x + .5 * np.maximum(punta[1] - .006 - y, 0)) * rampa(ym + .011, ym + .017, y)); c[:] = c * (1 - bb * barba * .50)[:, None] + np.asarray(ceja, F) * (bb * barba * .34 * (.85 + .35 * on))[:, None]
        # párpados, pestañas, cejas y boca
        ce = np.where(q[:, 0] > 0, E_[0][1], E_[1][1]); up = p[:, 1] - ce; pon((.040, .028, .030), rampa(.0030, .0012, de) * rampa(-.0005, .0020, up) * fr, .95); pon(piel * np.array([.62, .46, .46]), rampa(.0024, .0010, de) * rampa(.0005, -.0015, up) * fr, .55); pon((.10, .055, .060), rampa(.0045, .0020, de) * rampa(.001, .004, up) * fr, .35 + .5 * maquillaje)
        lx = np.clip((x - .010) / .046, 0, 1); al = 1.7165 + ceja_a * (1 - lx) + .0095 * np.sin(np.pi * np.clip(lx * .70 + .03, 0, 1)) - .003 * lx; gr = .0046 * ceja_g * (1 - .72 * lx) * (1 + .22 * on); pon(ceja, rampa(.0018, -.0010, np.abs(y - al) - gr) * rampa(.007, .012, x) * rampa(.058, .050, x) * fr, .90)
        bo = rampa(.25, .75, k[:, 0]); pon(labio, bo, .72 + .2 * maquillaje); tine((.52, .42, .44), bo * rampa(ym + .0010, ym - .0006, np.abs(y - ym) * -1 + ym) * 0); pon((.13, .045, .05), np.clip(-ar * 2.5, 0, 1) * bo * rampa(.0055, .0015, np.abs(y - ym)), .95); pon(np.asarray(labio) * 1.5 + .10, bo * rampa(.05, .30, ar) * (y < ym) * rampa(.012, .004, x), .45)
        pon((.11, .045, .04), rampa(.35, .75, -n[:, 1]) * np.exp(-((y - punta[1] + .0075) / .0045) ** 2) * man(.0075, y, .0055, 1) * rampa(punta[2] - .030, punta[2] - .018, z), .85)
        if hollin: h = rampa(.1, .9, on2 + .5 * on) * hollin * (1 - np.exp(-(np.maximum(de, 0) / .016) ** 2)); pon((.13, .12, .12), h * rampa(1.60, 1.70, y) * (1 - k[:, 0]), .45)
        return c
    T.pon('cabeza', v, t[:0], 0, piel, densa=D_, dens=dens); z = T.z[-1]; l, cc = recorta(q[u], np.concatenate([ix[f][:, [0, 1, 2]], ix[f][:, [0, 2, 3]]]), corte_(q[u])); l, cc = ligera(l, cc, caras); k = cKDTree(q[u]).query(l, 3); w_ = 1 / (k[0] + 1e-5); w_ /= w_.sum(1, keepdims=True)
    z.update(v=l, t=cc, w=np.einsum('ij,ijk->ik', w_, P.W[u][k[1]]).astype(F), detalle=detalle, pint=dict(grano=.20, gasto=.12, vivo=.55, brillo=.95, fondo=.62, giro=.35))
    # la luz del juego resbala por la cara como por un huevo; las sombras pequeñas van pintadas
    def huevo(vv, n): o = a(vv); h = (o - np.array([0, 1.695, -.012], F)) / np.array([.078, .118, .104], F) ** 2; h /= largo(h)[:, None]; r = (.45 * rampa(1.575, 1.625, o[:, 1]))[:, None]; m_ = n * (1 - r) + h * r; return (m_ / largo(m_)[:, None]).astype(F)
    z['normal'] = huevo; o_ = mk[:, 2] < .25; D_.craneo = Campo(v[o_], D_.n[o_], 6); D_.oreja = mk[:, 2]; T.ch.append((z['v'], z['t'], .003)); T.dice('cabeza         ', len(cc))
    f = b.f[np.isin(b.g, ('helper-l-eye', 'helper-r-eye'))]; f = f[(P.v[f].mean(1)[:, 2] > E_[0][2] + .002)]; v2, t2, _, _ = P.densa('x', 1, f); iris = np.asarray(iris, F); c0 = np.array(E_)
    def ojo(p, n):
        i = (p[:, 0] < 0).astype(int); d = nor(p - c0[i]); an = np.arccos(np.clip(d @ nor(np.array([0, -.02, 1.0])), -1, 1)); an = np.sqrt(np.maximum(an ** 2 - 2 * an * 0, 0)); r = np.tile(np.array([.72, .68, .63], F), (len(p), 1)); r *= (1 - .45 * rampa(.16, .50, d[:, 1]))[:, None]; r *= (1 - .30 * rampa(.45, .85, np.abs(d[:, 0])))[:, None]
        m_ = rampa(.52, .46, an)[:, None]; ir = iris * (2.0 - 1.1 * rampa(-.30, .30, d[:, 1]))[:, None] * (1 - .6 * rampa(.38, .50, an))[:, None]; r = r * (1 - m_) + ir * m_; m_ = rampa(.19, .15, an)[:, None]; r = r * (1 - m_) + .012 * m_
        m_ = rampa(.13, .08, np.arccos(np.clip(d @ nor(np.array([.24, .22, .95])), -1, 1)))[:, None]; return (r * (1 - m_) + .95 * m_).astype(F)
    ojo.densa = False; T.pon('ojos', v2, t2, 120, ojo, W='Head', dens=5.5, siempre=True, grano=.08, vivo=.1, gasto=0, brillo=.6, fondo=.85); T.z[-1]['normal'] = huevo; P.cara = dict(ym=ym, punta=punta, men=men); return D_


# ---------------------------------------------------------------- pelo
def nace(P, D_, region, paso=.013, semilla=1):
    """Raíces repartidas sobre la zona del cuero cabelludo donde `region(q)` > 0 (coordenadas de referencia)."""
    a, z, e = cab(P); g = np.random.default_rng(semilla); q = a(D_.v); i = np.nonzero((region(q) > 0) & (D_.oreja < .2))[0]; g.shuffle(i); ar = cKDTree(D_.v[i]); vivo = np.ones(len(i), bool); r = []
    for k in range(len(i)):
        if vivo[k]: r.append(i[k]); vivo[ar.query_ball_point(D_.v[i[k]], paso * e * g.uniform(.8, 1.25))] = False
    return np.array(r)


def peina(P, D_, raices, flujo, largo_, n=8, sep=(.002, .008), caida=.0, semilla=2, desorden=.25):
    """Curvas que salen de las raíces siguiendo `flujo(q)` pegadas al cráneo."""
    a, z, e = cab(P); C_ = D_.craneo; ar = cKDTree(C_.v); g = np.random.default_rng(semilla); x = D_.v[raices] + D_.n[raices] * sep[0]; L = (largo_(a(x)) if callable(largo_) else np.full(len(x), largo_)) * e * g.uniform(.75, 1.2, len(x)); G = [x]; N = [D_.n[raices]]; az = g.normal(size=(len(x), 3)) * desorden
    for k in range(n):
        i = ar.query(x, 6)[1]; m = nor(C_.n[i].mean(1)); f = nor(flujo(a(x)) + az + np.array([0, -caida * (k + 1) / n, 0])); f = nor(f - m * np.einsum('ij,ij->i', f, m)[:, None] * .92); x = x + f * (L / n)[:, None]; s = sep[0] + (sep[1] - sep[0]) * np.sin(np.pi * min(1, (k + 1) / n * .9)); d = C_(x.astype(F)); x = x + m * np.clip(s - d, 0, .02)[:, None]; G.append(x); N.append(m)
    return np.stack(G, 1).astype(F), np.stack(N, 1).astype(F)


def mechones(G, N, radio=.0075, grueso=.45, punta=.25, paso=.0032, base=None, zona=None):
    """Volumen de todos los mechones. Devuelve malla y, para pintar, árbol de guías con (mechón, avance)."""
    m, n, _ = G.shape; k = np.linspace(0, 1, n); R = (radio(G[:, 0]) if callable(radio) else np.full(m, radio))[:, None] * (np.minimum(1, .55 + 2.2 * k) * (1 - (1 - punta) * k ** 2.2))[None]; mg = float(R.max()) + .004; lo = G.reshape(-1, 3).min(0) - mg; hi = G.reshape(-1, 3).max(0) + mg
    if zona is not None: lo, hi = np.minimum(lo, zona[0]), np.maximum(hi, zona[1])
    sh = np.ceil((hi - lo) / paso).astype(int) + 2; ej = [lo[i] + paso * np.arange(sh[i]) for i in range(3)]; vol = np.full(sh, .02, F)
    if base is not None: gr = np.stack(np.meshgrid(*ej, indexing='ij'), -1).reshape(-1, 3).astype(F); vol = np.concatenate([base(gr[i:i + 200000]) for i in range(0, len(gr), 200000)]).reshape(sh).astype(F)
    for c, nn, r in zip(G, N, R):
        a = np.maximum(((c.min(0) - mg - lo) / paso).astype(int), 0); b = np.minimum(((c.max(0) + mg - lo) / paso).astype(int) + 2, sh); p = np.stack(np.meshgrid(*[ej[i][a[i]:b[i]] for i in range(3)], indexing='ij'), -1); s_ = p.shape[:3]; p = p.reshape(-1, 3); d = np.full(len(p), 1.0)
        for j in range(n - 1):
            ab = c[j + 1] - c[j]; L = np.linalg.norm(ab) + 1e-9; u = ab / L; t = np.clip((p - c[j]) @ u / L, 0, 1); o = p - c[j] - t[:, None] * ab; q = r[j] + (r[j + 1] - r[j]) * t; no = nor(nn[j] - u * (nn[j] @ u)); la = np.cross(u, no); on, ol, oa = o @ no, o @ la, o @ u
            d = np.minimum(d, (np.sqrt((on / (q * grueso)) ** 2 + (ol / q) ** 2 + (oa / q) ** 2) - 1) * q * grueso)
        w = vol[a[0]:b[0], a[1]:b[1], a[2]:b[2]]; w[...] = np.minimum(w, d.reshape(s_))
    et = label(vol < 0, connectivity=1); nb = np.bincount(et[et > 0]); vol[(et > 0) & (nb[et] < 60) & (et > 0)] = paso
    v, t, _, _ = marching_cubes(np.pad(vol, 1, constant_values=paso), 0.0, spacing=(paso,) * 3, gradient_direction='ascent'); v = (v + lo - paso).astype(F); t = hacia_fuera(v, t.astype(np.int64)); v = lisa_suave(v, t)
    return v, t, (cKDTree(G.reshape(-1, 3)), np.repeat(np.arange(m), n), np.tile(k, m))


def lisa_suave(v, t, n=2):
    A_ = vecinos(t, len(v))
    for _ in range(n): v = v + .5 * (A_ @ v - v); v = v - .52 * (A_ @ v - v)
    return v.astype(F)


def color_pelo(arb, base, claro=1.28, var=.28, canas=0.0, semilla=5):
    ar, id_, k = arb; g = np.random.default_rng(semilla); tono_ = g.normal(size=id_.max() + 1) * var; cana = g.random(id_.max() + 1) < canas; base = np.asarray(base, F)
    def f(p, n): i = ar.query(p)[1]; t = tono_[id_[i]]; av = k[i]; c = base * (1 + t)[:, None] * (.70 + .55 * np.sin(np.pi * np.clip(av * .9 + .08, 0, 1)))[:, None]; c = np.where(cana[id_[i]][:, None], np.array([.30, .285, .27], F), c); return np.clip(c * (1 + (claro - 1) * rampa(.55, .95, n[:, 1] * .7 + n[:, 2] * .35 + t * .3))[:, None], .004, 1).astype(F)
    return f


def linea_pelo(q, frente=1.775, patilla=1.690, nuca=1.625, entradas=.012):
    """Positivo donde hay pelo: frente, sien, patilla y nuca."""
    x, y, z = np.abs(q[:, 0]), q[:, 1], q[:, 2]; b = np.interp(z, [-.07, -.035, .000, .022, .050, .075], [nuca, nuca + .012, patilla - .012, patilla + .004, frente - .030, frente]); return y - b - entradas * np.exp(-((x - .045) / .014) ** 2) * (z > .03) - .03 * (z > .012) * (y < frente - .035) * (x > .06)


ESTILOS = dict(corto=dict(frente=1.775, patilla=1.690, nuca=1.628, entradas=.010), atras=dict(frente=1.788, patilla=1.688, nuca=1.628, entradas=.016), mono=dict(frente=1.782, patilla=1.686, nuca=1.638, entradas=.003), rapado=dict(frente=1.782, patilla=1.700, nuca=1.632, entradas=.020))


def pelo(P, T, D_, estilo, color, caras=1100, canas=0.0, semilla=1, visible=None, **k):
    """`visible`: función (q) > 0 donde el pelo asoma (gorras y cascos tapan el resto)."""
    a, z, e = cab(P); L = ESTILOS[estilo]; reg = lambda q: np.minimum(linea_pelo(q, **L), visible(q)) if visible else linea_pelo(q, **L); C_ = D_.craneo
    if estilo in ('corto', 'rapado'):
        c = .55 if estilo == 'rapado' else 1.0; r = nace(P, D_, reg, .0165 * (.5 + .5 * c), semilla); f = lambda q: nor(q - np.array([.006, 1.812, -.045])) + np.stack([0 * q[:, 0], -.25 * rampa(1.78, 1.70, q[:, 1]), .35 * rampa(1.74, 1.80, q[:, 1])], 1); la = lambda q: (.022 + .030 * rampa(1.72, 1.80, q[:, 1])) * c; G, N = peina(P, D_, r, f, la, desorden=.16, semilla=semilla, sep=(.002, .009 * c)); R, g, h = .0125 * (.4 + .6 * c), .42, .0035
    elif estilo == 'atras':
        r = nace(P, D_, reg, .0155, semilla); f = lambda q: np.stack([-q[:, 0] * 2.0 + .10 * np.sign(q[:, 0]) * rampa(1.76, 1.70, q[:, 1]), .35 * rampa(.03, .08, q[:, 2]) - .9 * rampa(-.03, -.09, q[:, 2]), np.full(len(q), -1.0)], 1); G, N = peina(P, D_, r, f, .085, desorden=.07, semilla=semilla, sep=(.003, .012)); R, g, h = .0115, .5, .0050
    elif visible:
        mo = np.array([0, 1.782, -.118]); r = nace(P, D_, reg, .0150, semilla); G, N = peina(P, D_, r, lambda q: nor(mo - q), .05, desorden=.05, semilla=semilla); R, g, h = .0110, .5, .0055
    else:
        mo = np.array([0, 1.782, -.118]); r = nace(P, D_, reg, .0150, semilla); G, N = peina(P, D_, r, lambda q: nor(mo - q), lambda q: np.linalg.norm(q - mo, axis=1) * 1.0, n=10, sep=(.003, .012), desorden=.05, semilla=semilla); R, g, h = .0110, .5, .0055
        u = np.linspace(0, 1, 11); esp_ = []  # el moño: tres vueltas de mechones gruesos
        for i in range(7): w = 2 * np.pi * (i / 7 + u * .55); ra = .036 * np.sin(np.pi * (.12 + .80 * u)); q = mo + np.stack([ra * np.cos(w), ra * np.sin(w) + .004, -.012 + .024 * np.cos(np.pi * (.12 + .80 * u))], 1); esp_.append(q)
        E2 = z(np.concatenate(esp_)).reshape(7, 11, 3); G = np.concatenate([G, E2]); N = np.concatenate([N, nor(E2 - z(mo[None] + [0, 0, -.010]))])
        R = np.concatenate([np.full(len(r), .0110), np.full(7, .0165)]); R_ = R; R = lambda x: R_
    base = lambda p: np.maximum(C_(p) - h * e, -reg(a(p)) * e); m = nace(P, D_, reg, .02); lo, hi = D_.v[m].min(0) - .02, D_.v[m].max(0) + .02; v, t, ar = mechones(G, N, R if callable(R) else R * e, g, base=base, zona=(lo, hi)); D2 = Densa(v, t); tg = np.gradient(G, axis=1).reshape(-1, 3); D2.d = nor(tg[ar[0].query(v)[1]]).astype(F); D2.an = np.ones(len(v), F)
    T.pon('pelo', v, t, caras, color_pelo(ar, color, canas=canas), W='Head', densa=D2, siempre=True, **{**dict(dens=1.5, grano=.46, giro=.08, gasto=.35, fondo=.45), **k}); return D2


def barba(P, T, D_, color, largo_=.040, caras=500, canas=0.0, alto=.012, semilla=4, **k):
    a, z, e = cab(P); ym = P.cara['ym']
    def reg(q): x, y, zz = np.abs(q[:, 0]), q[:, 1], q[:, 2]; tope = np.interp(x, [0, .022, .032, .058, .068, .080], [ym - .013, ym - .012, ym + alto - .010, ym + alto, ym + alto + .022, ym + .060]); big = (y > ym + .006) & (y < ym + .017) & (x < .034) & (zz > .06); return np.where(big, .01, np.minimum(np.minimum(tope - y, y - ym + .075), np.minimum(zz + .005, .078 - x)))
    r = nace(P, D_, reg, .0115, semilla); f = lambda q: np.stack([q[:, 0] * -3 * rampa(ym + .01, ym - .04, q[:, 1]) + q[:, 0] * 8 * (q[:, 1] > ym + .004), np.full(len(q), -1.0), .25 + 0 * q[:, 0]], 1); la = lambda q: largo_ * (.45 + .75 * rampa(ym + .03, ym - .04, q[:, 1]) * rampa(.07, .0, np.abs(q[:, 0]))) * np.where(q[:, 1] > ym + .004, .42, 1)
    G, N = peina(P, D_, r, f, la, n=6, sep=(.002, .007), desorden=.16, semilla=semilla); C_ = D_.craneo; v, t, ar = mechones(G, N, .0095 * e, .55, base=lambda p: np.maximum(C_(p) - .0035 * e, -reg(a(p)) * e)); D2 = Densa(v, t); D2.d = nor(np.gradient(G, axis=1).reshape(-1, 3)[ar[0].query(v)[1]]).astype(F); D2.an = np.ones(len(v), F)
    T.pon('barba', v, t, caras, color_pelo(ar, color, canas=canas), W='Head', densa=D2, siempre=True, **{**dict(dens=1.5, grano=.34, giro=.08, gasto=.3, fondo=.45), **k})
