#!/bin/bash
# Mounts the combat test as a project of its own, with only what it needs from the game:
#   prueba_combate/hacer.sh <empty folder> [zip]
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); game=$(dirname "$here"); out=$1
mkdir -p "$out"
cp "$here"/*.{gd,gdshader} "$out/"
cd "$game"
copy() { for f in "$@"; do mkdir -p "$out/$(dirname "$f")"; cp "$f" "$out/$f"; [ ! -f "$f.import" ] || cp "$f.import" "$out/$f.import"; done; }
copy assets/characters/{character.glb,combate.res,ual2_combat.res,accesorios.glb,accesorios.webp,CREDITOS.txt,UAL2_LICENSE.txt}
for l in guarnicion_0 guarnicion_1 guarnicion_2 nacido_de_la_bruma; do copy assets/characters/gente/$l.{glb,webp}; done
copy assets/paint/{brush,effects,strokes,no_lamps}.png assets/paint/CREDITOS.txt
copy assets/fonts/{IMFellEnglish-Regular.woff2,Inter-Medium.otf,IMFell-OFL.txt,Inter-OFL.txt}
for s in punch_hit punch_heavy punch_block heavy_hit impact cut parry parry_note whoosh guard_swing hurt warn_gold warn_red wheel_tick pen_dot guard_shout mist_wind combat_drums step_a step_b step_c glass_block blade_out tin_ring; do copy assets/audio/$s.wav; done
copy scripts/characters/{character_looks.gd,character_painted.gdshader,character_painted.gdshaderinc,outline.gdshader,outline.gdshaderinc,people_light.gdshaderinc,crowd_steps.gdshaderinc}
copy scripts/atmosphere/paint_space.gdshaderinc
copy scripts/fx/{ink_frame.gd,ink_figure.gdshader,ink_paper.gdshader,brush_fx.gd,brush_fx.gdshader}
copy scripts/player/{mist_cloak.gd,mist_cloak.gdshader,mist_cloak.gdshaderinc,mist_cloak_ink.gdshader,glass_daggers.gd,glass_blade.gdshader,blade_trail.gdshader}
# Two of the thirteen stones of the city, as plain textures.
python3 - "$game" "$out" <<'P'
import sys
from PIL import Image
game, out = sys.argv[1:]
for name, layer in (('muro', 0), ('piso', 9)):
    box = (0, layer * 1024, 1024, (layer + 1) * 1024)
    Image.open(game + '/assets/paint/stones.webp').crop(box).convert('RGB').save(f'{out}/assets/{name}.webp', quality=88)
    r, g, _ = Image.open(game + '/assets/paint/stones_relief.webp').crop(box).convert('RGB').split()
    Image.merge('RGB', (r, g, Image.new('L', r.size, 255))).save(f'{out}/assets/{name}_relieve.webp', quality=90)
P
{ cat <<'P'
config_version=5

[application]

config/name="Mistborn · Prueba de combate"
run/main_scene="res://prueba.tscn"
config/features=PackedStringArray("4.8", "Forward Plus")

[display]

window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/mode=3
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[physics]

common/physics_ticks_per_second=120

[rendering]

anti_aliasing/quality/msaa_3d=1
lights_and_shadows/directional_shadow/size=2048

P
sed -n '/^\[shader_globals\]/,$p' project.godot | awk 'NR>1 && /^\[/{exit} {print}'
} > "$out/project.godot"
cat > "$out/prueba.tscn" <<'P'
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://game.gd" id="1"]

[node name="Prueba" type="Node3D"]
script = ExtResource("1")
P
[ $# -lt 2 ] || (cd "$out" && rm -f "$2" && zip -qr "$2" . -x '.godot/*')
