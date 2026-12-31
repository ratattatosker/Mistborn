"""The draught horse of the carriages: mesh, painted coat and the walk and the trot, baked.

Source: «Rigged Horse» (opengameart.org/content/rigged-horse, CC0), a rig on the horse of Lyndon
Daniels' «Realtime Rancher's 3D Model Pack» (CC0). It comes without animations: the gaits are made
here, with the hooves planted while they carry weight.

  python -I tools/gente/caballo.py riggedHorse.blend <folder>    (Python with bpy)
  godot --headless --path . -s tools/gente/caballo.gd -- <folder>
"""
import json
import sys

import bpy
import numpy as np

SOURCE, OUT = sys.argv[-2:]
SCALE = 0.205          # 1.66 m at the withers
TRIS = 2600
FPS = 24
GAITS = {              # seconds, metres a stride, share of it on the ground, when each hoof lands
    "paso": (1.10, 1.72, 0.62, dict(hl=0.0, fl=0.25, hr=0.5, fr=0.75), 0.13, 0.025),
    "trote": (0.74, 2.60, 0.46, dict(hl=0.0, fr=0.0, hr=0.5, fl=0.5), 0.17, 0.05),
    "quieto": (4.0, 0.0, 1.0, dict(hl=0.0, fl=0.0, hr=0.0, fr=0.0), 0.0, 0.0),
}
LEGS = dict(fl=["Bone_L", "Bone_L.001", "Bone_L.002"], fr=["Bone_R", "Bone_R.001", "Bone_R.002"],
            hr=["Bone_L.003", "Bone_L.004", "Bone_L.005"], hl=["Bone_R.003", "Bone_R.004", "Bone_R.005"])

bpy.ops.wm.open_mainfile(filepath=SOURCE, load_ui=False, use_scripts=False)
rig = bpy.data.objects["Armature"]
names = [b.name for b in rig.data.bones]
head = {b.name: np.array(rig.matrix_world @ b.head_local) for b in rig.data.bones}
tail = {b.name: np.array(rig.matrix_world @ b.tail_local) for b in rig.data.bones}
parent = {b.name: b.parent.name if b.parent else None for b in rig.data.bones}

# ---- one light mesh: body, mane, tail and eyes
body = bpy.data.objects["Plane"]
for m in list(body.modifiers):
    body.modifiers.remove(m)


def reduce(o, tris):
    bpy.context.view_layer.objects.active = o
    m = o.modifiers.new("d", "DECIMATE")
    now = sum(len(p.vertices) - 2 for p in o.data.polygons)
    m.ratio = min(1.0, tris / now)
    return o.evaluated_get(bpy.context.evaluated_depsgraph_get())


points, normals, uvs, shade, bones, weights, tris = [], [], [], [], [], [], []


def add(o, tris_wanted, dark, bone=None):
    e = reduce(o, tris_wanted)
    mesh = e.to_mesh()
    mesh.calc_loop_triangles()
    world = np.array(o.matrix_world)
    turn = np.linalg.inv(world[:3, :3]).T
    uv = mesh.uv_layers.active
    group = {g.index: g.name for g in o.vertex_groups}
    seen = {}
    for t in mesh.loop_triangles:
        face = []
        for loop, v in zip(t.loops, t.vertices):
            key = (v, tuple(round(x, 4) for x in uv.data[loop].uv) if uv and not dark else 0)
            if key not in seen:
                seen[key] = len(points)
                vert = mesh.vertices[v]
                points.append(world[:3, :3] @ np.array(vert.co) + world[:3, 3])
                n = turn @ np.array(vert.normal)
                normals.append(n / np.linalg.norm(n))
                uvs.append((uv.data[loop].uv[0], 1.0 - uv.data[loop].uv[1]) if key[1] else None)
                shade.append(dark or 1.0)
                if bone:
                    w = [(names.index(bone(points[-1])), 1.0)]
                else:
                    w = sorted(((names.index(group[g.group]), g.weight) for g in vert.groups if group[g.group] in names), key=lambda x: -x[1])[:4]
                s = sum(x[1] for x in w)
                w = [(i, x / s) for i, x in w] if s else [(0, 1.0)]
                w = w + [(0, 0.0)] * (4 - len(w))
                bones.append([x[0] for x in w])
                weights.append([x[1] for x in w])
            face.append(seen[key])
        tris.append(face)


def of_the_hair(p):
    return ("Bone.004" if p[2] < 1.0 else "Bone.003") if p[1] > 2.0 else ("Bone.002" if p[1] < -6.3 else "Bone.001")


add(body, TRIS, None)
add(bpy.data.objects["BezierCurve"], 360, 0.13, of_the_hair)
add(bpy.data.objects["BezierCurve.005"], 260, 0.13, of_the_hair)
for eye in ("Sphere", "Sphere.002"):
    add(bpy.data.objects[eye], 40, 0.05, lambda p: "Bone.002")

P, N = np.array(points), np.array(normals)
ground = P[:, 2].min()
print("MALLA", len(P), "vertices", len(tris), "triangulos", "suelo", round(float(ground), 2))


# ---- the gaits: hooves on a path, legs solved in their plane, spine and neck that follow
def rot(a):
    c, s = np.cos(a), np.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def angle(v):
    return np.arctan2(v[2], v[1])


def soft(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def pose(t, gait):
    """Matrix (3x4, in the measures of the source) of every bone at t, 0..1 of a stride."""
    seconds, stride, planted, lands, lift, bob = GAITS[gait]
    trot = gait == "trote"
    beat = 2 * np.pi * t
    sway = np.array([0, 0, bob / SCALE * np.cos(2 * beat + (0.6 if trot else 0.0))])
    out = {}

    def put(name, turn, at):
        m = np.eye(4)
        m[:3, :3] = turn
        m[:3, 3] = at - turn @ head[name]
        out[name] = m

    breath = 0.006 * np.sin(beat) if not stride else 0.0
    tilt = (0.018 if trot else 0.022) * np.sin(2 * beat) * (stride > 0) + breath
    put("Bone", rot(tilt), head["Bone"] + sway)

    def follow(name, more):
        p = parent[name]
        base = out[p] if p else out["Bone"]
        put(name, base[:3, :3] @ rot(more), (base @ np.append(head[name], 1))[:3])

    nod = (0.075 if gait == "paso" else 0.03) * np.sin(2 * beat + 0.9) if stride else 0.05 * np.sin(beat)
    follow("Bone.001", nod + (0.10 if trot else 0.0))
    follow("Bone.002", -nod * 0.8 + (0.0 if stride else 0.05 * np.sin(beat + 1.0)))
    follow("Bone.001_L", 0.25 * max(0.0, np.sin(beat * (1 if stride else 3))) ** 8)
    follow("Bone.001_R", 0.0)
    follow("Bone.003", (-0.25 if trot else -0.06) + 0.05 * np.sin(2 * beat))
    follow("Bone.004", 0.12 * np.sin(2 * beat - 0.9) if stride else 0.10 * np.sin(beat * 2))

    for leg, (a, b, c) in LEGS.items():
        fore = leg[0] == "f"
        phase = (t - lands[leg]) % 1.0
        half = stride * planted / 2 / SCALE
        home = tail[c].copy()
        home[1] += 0.25 if not fore else -0.25   # the source stands with them gathered under him
        # The angle of the cannon to the vertical: + leans the hoof forward (-Y).
        if not stride:
            hoof, lean = home, 0.0
        elif phase < planted:
            u = phase / planted
            hoof = home + [0, -half + 2 * half * u, 0]
            lean = (0.30 - 0.72 * u) if fore else (0.10 - 0.62 * u)
        else:
            u = (phase - planted) / (1 - planted)
            hoof = home + [0, half - 2 * half * soft(u), lift / SCALE * np.sin(np.pi * u ** 0.8) * (1.0 if fore else 0.8)]
            fold = np.sin(np.pi * min(u * 1.15, 1.0)) ** 1.2
            lean = (-0.42 + 0.72 * u - (1.15 if fore else 0.75) * fold) if fore else (-0.52 + 0.62 * u - 0.75 * fold)
        rest = angle(head[c] - tail[c])          # up the cannon, at rest
        l1, l2, l3 = (np.linalg.norm((tail[x] - head[x])[1:]) for x in (a, b, c))
        root = (out["Bone"] @ np.append(head[a], 1))[:3]
        if fore:
            # The shoulder blade swings a little with the leg; the elbow is where it ends.
            blade = 0.16 * (hoof[1] - home[1]) / max(half, 1e-9) if stride else 0.0
            put(a, out["Bone"][:3, :3] @ rot(blade), root)
            elbow = (out[a] @ np.append(tail[a], 1))[:3]
            # Elbow to hoof with two bones; the knee goes forward.
            put_two(out, put, b, c, elbow, hoof, -1.0)
        else:
            knee = hoof + l3 * np.array([0, np.cos(rest + lean * 0.8), np.sin(rest + lean * 0.8)])
            put_two(out, put, a, b, root, knee, -1.0)
            hock = (out[b] @ np.append(tail[b], 1))[:3]
            put(c, rot(angle(hoof - hock) - angle(tail[c] - head[c])), hock)
    return [out[n] for n in names]


def put_two(out, put, a, b, root, goal, bend):
    l1 = np.linalg.norm((tail[a] - head[a])[1:])
    l2 = np.linalg.norm((tail[b] - head[b])[1:])
    to = (goal - root)[1:]
    d = np.clip(np.linalg.norm(to), abs(l1 - l2) + 1e-3, (l1 + l2) * 0.9995)
    corner = np.arccos(np.clip((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1))
    first = np.arctan2(to[1], to[0]) + bend * corner
    put(a, rot(first - angle(tail[a] - head[a])), root)
    mid = (out[a] @ np.append(tail[a], 1))[:3]
    put(b, rot(angle(goal - mid) - angle(tail[b] - head[b])), mid)


# To the game: metres, Y up, looking to +Z.
G = np.array([[SCALE, 0, 0, 0], [0, 0, SCALE, -SCALE * ground], [0, -SCALE, 0, 0], [0, 0, 0, 1.0]])
G_BACK = np.linalg.inv(G)
rows, clips = [], {}
for gait, (seconds, stride, *_rest) in GAITS.items():
    n = round(seconds * FPS)
    clips[gait] = [len(rows), n, seconds, stride / seconds]
    low = []
    for f in range(n):
        ms = [G @ m @ G_BACK for m in pose(f / n, gait)]
        rows.append([[round(float(x), 5) for x in m[:3].ravel()] for m in ms])
        at = np.einsum("vi,vijk,vk->vj", np.array(weights), np.array(ms)[np.array(bones)][..., :3, :], np.c_[P, np.ones(len(P))] @ G.T)
        low.append(at[:, 1].min())
    print("PASO", gait, n, "imagenes; casco mas bajo", round(min(low), 3), round(max(low), 3))

coat = bpy.data.images["HorseMain4k00.png"]
coat.scale(512, 512)
coat.filepath_raw = OUT + "/pelo.png"
coat.file_format = "PNG"
coat.save()
points = (np.c_[P, np.ones(len(P))] @ G.T)[:, :3]
turned = N @ np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]]).T
plain = next(u for u in uvs if u)
json.dump(dict(points=points.round(4).ravel().tolist(), normals=turned.round(3).ravel().tolist(),
               uvs=[round(x, 4) for u in uvs for x in (u or plain)], shade=shade, bones=np.array(bones).ravel().tolist(),
               weights=np.array(weights).round(3).ravel().tolist(), tris=[i for t in tris for i in (t[0], t[2], t[1])], rows=rows, clips=clips),
          open(OUT + "/caballo.json", "w"))
