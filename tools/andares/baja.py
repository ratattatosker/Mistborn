"""Lee un ZIP lejano por trozos: solo baja lo que se pide."""
import io, sys, urllib.request, zipfile, os
class Lejos(io.RawIOBase):
    def __init__(s, url, bloque=1 << 20):
        s.u, s.p, s.c, s.b = url, 0, {}, bloque; r = urllib.request.urlopen(urllib.request.Request(url, headers={'Range': 'bytes=0-0'}), timeout=60); s.n = int(r.headers['Content-Range'].split('/')[1])
    def seekable(s): return True
    def readable(s): return True
    def tell(s): return s.p
    def seek(s, o, w=0): s.p = o + (0 if w == 0 else s.p if w == 1 else s.n); return s.p
    def trozo(s, i):
        if i not in s.c:
            if len(s.c) > 40: s.c.pop(next(iter(s.c)))
            for k in range(4):
                try: s.c[i] = urllib.request.urlopen(urllib.request.Request(s.u, headers={'Range': 'bytes=%d-%d' % (i * s.b, min((i + 1) * s.b, s.n) - 1)}), timeout=90).read(); break
                except Exception as e: err = e
            else: raise err
        return s.c[i]
    def read(s, k=-1):
        k = s.n - s.p if k < 0 else min(k, s.n - s.p); r = b''
        while len(r) < k: i, o = divmod(s.p, s.b); t = s.trozo(i)[o:o + k - len(r)]; r += t; s.p += len(t)
        return r
    def readinto(s, b): d = s.read(len(b)); b[:len(d)] = d; return len(d)
if __name__ == '__main__':
    z = zipfile.ZipFile(io.BufferedReader(Lejos(sys.argv[1]), 1 << 16)); q = sys.argv[2:]
    for i in z.infolist():
        if not q: print(i.filename, i.file_size // 1000, i.compress_size // 1000)
        elif os.path.basename(i.filename) in q: open(os.path.join(os.environ['ANDARES'], 'bvh', os.path.basename(i.filename)), 'wb').write(z.read(i)); print('bajado', i.filename, i.file_size)
