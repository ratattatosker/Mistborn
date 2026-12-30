# plan.py : el montaje. (toma, primer fotograma, último) a 24 por segundo; imagen y sonido leen de aquí
FPS = 24
PLAN = [('s01', 0, 130), ('s02', 2, 98), ('s03', 2, 94), ('s04a', 0, 43), ('s04b', 2, 45), ('s05', 0, 186), ('s06', 0, 100), ('s07', 2, 92), ('s08a', 0, 70), ('s08b', 0, 75), ('s08c', 2, 138),
        ('s09', 0, 44), ('s10a', 7, 33), ('s10b', 2, 30), ('s10c', 0, 30), ('s11', 0, 79), ('s12', 0, 138)]
INICIO, _n = {}, 0
for _t, _a, _b in PLAN: INICIO[_t] = (_n-_a)/FPS; _n += _b-_a   # segundo del montaje en que la toma marcaría t=0
TOTAL = _n
