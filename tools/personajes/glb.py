"""Lee character.glb (malla, pesos y esqueleto) y escribe GLB nuevos sobre ese mismo esqueleto."""
import json, struct
import numpy as np

TIPOS = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
COMP = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def octetos(w):
    """Pesos en bytes que suman 255 exactos."""
    b = np.floor(w * 255).astype(int); b[:, 0] += 255 - b.sum(1); return b.astype(np.uint8)


class Cuerpo:
    """El personaje de referencia: vértices, pesos por hueso y posición de cada hueso en reposo."""

    def __init__(self, ruta):
        crudo = open(ruta, 'rb').read()
        n = struct.unpack('<I', crudo[12:16])[0]
        self.json = json.loads(crudo[20:20 + n])
        self.bin = crudo[20 + n + 8:]
        nodo = next(i for i, k in enumerate(self.json['nodes']) if 'mesh' in k and 'skin' in k)
        piel = self.json['skins'][self.json['nodes'][nodo]['skin']]
        self.huesos = [self.json['nodes'][j]['name'] for j in piel['joints']]
        self.inversas = self.lee(piel['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1)
        reposo = np.linalg.inv(self.inversas)
        self.pos = {h: reposo[i][:3, 3].astype(np.float32) for i, h in enumerate(self.huesos)}
        v, f, j, w, base = [], [], [], [], 0
        for p in self.json['meshes'][self.json['nodes'][nodo]['mesh']]['primitives']:
            a = p['attributes']
            v.append(self.lee(a['POSITION'])); j.append(self.lee(a['JOINTS_0'])); w.append(self.lee(a['WEIGHTS_0']))
            f.append(self.lee(p['indices']).reshape(-1, 3).astype(np.int64) + base)
            base += len(v[-1])
        self.v, self.f = np.concatenate(v), np.concatenate(f)
        w = np.concatenate(w).astype(np.float32)
        self.pesos = np.zeros((len(self.v), len(self.huesos)), np.float32)
        np.add.at(self.pesos, (np.arange(len(self.v))[:, None], np.concatenate(j)), w / w.sum(1, keepdims=True))

    def lee(self, i):
        a = self.json['accessors'][i]; b = self.json['bufferViews'][a['bufferView']]
        t = np.dtype(TIPOS[a['componentType']]); c = COMP[a['type']]
        ini = b.get('byteOffset', 0) + a.get('byteOffset', 0); paso = b.get('byteStride', t.itemsize * c)
        d = np.frombuffer(self.bin, np.uint8, count=paso * (a['count'] - 1) + t.itemsize * c, offset=ini)
        filas = np.lib.stride_tricks.as_strided(d, (a['count'], t.itemsize * c), (paso, 1))
        return np.frombuffer(filas.tobytes(), t).reshape(a['count'], c).copy()

    def escribe(self, ruta, mallas, sueltas=()):
        """Un GLB con varias mallas {nombre: dict(v, n, uv, color, pesos, t)} sobre el esqueleto original, sin animaciones
        ni materiales. Las `sueltas` (accesorios) van sin esqueleto, colocadas como en la pose de reposo."""
        g = {'asset': {'version': '2.0', 'generator': 'tools/personajes'}, 'accessors': [], 'bufferViews': [], 'buffers': []}
        datos = bytearray()

        def mete(d, tipo, meta=34962, **mas):
            while len(datos) % 4: datos.append(0)
            g['bufferViews'].append({'buffer': 0, 'byteOffset': len(datos), 'byteLength': d.nbytes, **({'target': meta} if meta else {})})
            datos.extend(d.tobytes())
            comp = next(k for k, t in TIPOS.items() if np.dtype(t) == d.dtype)
            g['accessors'].append({'bufferView': len(g['bufferViews']) - 1, 'componentType': comp, 'type': tipo,
                                   'count': d.size // COMP[tipo], **mas})
            return len(g['accessors']) - 1
        g['nodes'] = json.loads(json.dumps(self.json['nodes'])); g['meshes'] = []
        base = next(i for i, k in enumerate(g['nodes']) if 'mesh' in k); padre = next((k for k in g['nodes'] if base in k.get('children', [])), None)
        for nombre, m in mallas.items():
            orden = np.argsort(-m['pesos'], 1)[:, :4]
            w = np.take_along_axis(m['pesos'], orden, 1); w /= w.sum(1, keepdims=True); v = m['v'].astype(np.float32)
            attr = {'POSITION': mete(v, 'VEC3', min=v.min(0).tolist(), max=v.max(0).tolist()), 'NORMAL': mete(m['n'].astype(np.float32), 'VEC3'),
                    'TEXCOORD_0': mete((np.clip(m['uv'], 0, 1) * 65535).round().astype(np.uint16), 'VEC2', normalized=True),
                    'COLOR_0': mete((np.clip(m['color'], 0, 1) * 255).round().astype(np.uint8), 'VEC4', normalized=True),
                    'JOINTS_0': mete(orden.astype(np.uint8), 'VEC4'), 'WEIGHTS_0': mete(octetos(w), 'VEC4', normalized=True)}
            g['meshes'].append({'name': nombre, 'primitives': [{'attributes': attr, 'indices': mete(m['t'].astype(np.uint16).reshape(-1), 'SCALAR', 34963)}]})
            k = len(g['meshes']) - 1; nodo = {**g['nodes'][base], 'mesh': k, 'name': nombre}
            if nombre in sueltas: g['nodes'].append({'mesh': k, 'name': nombre}); g.setdefault('raiz', []).append(len(g['nodes']) - 1)
            elif k == 0: g['nodes'][base] = nodo
            else:
                g['nodes'].append(nodo); (padre['children'] if padre else g.setdefault('raiz', [])).append(len(g['nodes']) - 1)
        inv = mete(self.inversas.transpose(0, 2, 1).astype(np.float32).reshape(-1, 16), 'MAT4', None)
        g['skins'] = [{**self.json['skins'][0], 'inverseBindMatrices': inv}]
        g['scenes'], g['scene'] = json.loads(json.dumps(self.json['scenes'])), self.json.get('scene', 0)
        g['scenes'][g['scene']]['nodes'] += g.pop('raiz', [])
        g['buffers'] = [{'byteLength': len(datos)}]
        texto = json.dumps(g, separators=(',', ':')).encode(); texto += b' ' * (-len(texto) % 4)
        datos.extend(b'\0' * (-len(datos) % 4))
        with open(ruta, 'wb') as s:
            s.write(struct.pack('<III', 0x46546C67, 2, 28 + len(texto) + len(datos)))
            s.write(struct.pack('<II', len(texto), 0x4E4F534A) + texto + struct.pack('<II', len(datos), 0x004E4942) + bytes(datos))
