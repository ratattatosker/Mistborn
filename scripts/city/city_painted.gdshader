shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://scripts/atmosphere/paint_space.gdshaderinc"

// The one material of the city, painted like the backgrounds of Arcane (director 2026-12-22):
// brush strokes, light and edges are painted ON each surface, not filtered over the screen.
//
//  * Colour comes from the vertex colour (sRGB). Alpha is the surface kind:
//      1.0 paint, and of coursed stone if it is large · 254 to 250 of 255: plaster, brick, rubble,
//      clean ashlar, boards · 0.66 usable metal · 0.33 warm glow (windows, lanterns)
//      0.16 dark glass · 0.30 and 0.10 the same behind lead · 0.27 stained glass (CityMeshBuilder).
//  * UV is the position on the face in metres from its centre (see CityMeshBuilder), so the
//    light on the edges, the window bars and the soot need no extra pass and no depth.
//  * It lights itself (unshaded): two painted tones of moon or sun, ambient, and the light of
//    EVERY street lamp from one map (LuthadelDistrict bakes it), for the price of one texture
//    read. No real light, cluster or shadow is evaluated for the city.
//  * Strokes live in assets/paint/brush.png; they melt with distance through its mipmaps.
//  * Stone, brick, boards, slate and cobbles are eight painted sheets (assets/paint/stones.webp, made by
//    tools/pintura/piedras.py): their colour is relative, the house gives the hue; their relief takes
//    the moon and the lamps, stone by stone.

global uniform vec3 paint_sun_dir;   // towards the moon or the sun
global uniform vec3 paint_sun;       // its light (linear)
global uniform vec3 paint_sky;       // ambient light from above
global uniform vec3 paint_ground;    // ambient light from below
global uniform vec3 paint_lamp;      // light of the street lamps
global uniform float paint_wet;      // wet streets, 0..1
global uniform float paint_sunline;  // height (m) from which a low sun reaches the walls
global uniform vec3 paint_wave;      // lamps lit so far: xz centre, radius
global uniform vec3 paint_room_from; // the room the camera is in: no sun nor moon inside
global uniform vec3 paint_room_to;
// R amount of light / 1.5 · GB offset to the lamp / 10 m · A height of the lamp / 64 m
global uniform sampler2D lamp_map : filter_linear, repeat_disable;

uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
// RGB colour / its mean / 2 · A height. And: RG normal · B lit edge of each stone
uniform sampler2DArray stones : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray stones_relief : filter_linear_mipmap, repeat_enable;
uniform float stone_contrast = 1.0;
uniform float stone_relief = 1.0;
uniform float stone_edge = 0.7;
uniform float brush_strength = 0.85;
uniform float hue_strength = 0.8;
uniform vec3 patch_warm : source_color = vec3(1.0, 0.95, 0.88);
uniform vec3 patch_cool : source_color = vec3(0.92, 0.96, 1.0);
uniform float edge_width = 0.035;     // metres of painted light on the edges
uniform float edge_strength = 0.5;
uniform float soot_strength = 0.55;
uniform float base_grime = 0.35;
uniform float street_bounce = 2.6;
uniform vec3 ash_color : source_color = vec3(0.50, 0.49, 0.50);
uniform float glow_energy = 2.4;
uniform vec4 metal_glint : source_color = vec4(0.72, 0.82, 0.95, 1.0);
uniform float metal_glint_strength = 0.55;
// The painted detail of streets, walls and tiles ends here (m); 0 = none (quality).
uniform float detail_end = 40.0;
uniform float timber = 0.0;          // 1: inside a noble house, boards instead of stone; no ash

// Metres that each sheet covers: ashlar, rubble, plaster, brick, boards, slate, cobbles, courses.
const float SHEET[8] = {3.2, 2.6, 4.6, 1.9, 2.2, 2.7, 2.3, 2.5};

const vec2 LAMP_CENTER = vec2(-358.0, -98.0);
const float LAMP_SPAN = 1704.0;
const float LAMP_REACH = 10.0;

uniform vec4 path[8];                 // where the player has just flown (street_touch.gd)
uniform bool path_open = false;
uniform vec4 swing[3];                // lanterns that swing: x, z of the lamp and how far it is now

uniform int shines = 0;               // metal that Steel or Iron feels (targetable.gd _shine_in_the_city)
uniform vec4 shine_at[10];            // its middle, how much
uniform vec4 shine_size[10];          // half its size, its turn

varying vec3 world_pos;
varying vec3 world_nrm;
varying vec4 face;

vec3 to_linear(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	face = vec4(UV, abs(UV));
	vec3 moved = vec3(0.0);
	if (COLOR.a > 0.87 && COLOR.a < 0.975) {
		// Cloth: it breathes with the wind and flies when you go by.
		float loose = clamp((COLOR.a - 0.88) / 0.08, 0.0, 1.0);
		moved = vec3(sin(TIME * 1.7 + world_pos.x * 0.7 + world_pos.y), sin(TIME * 2.3 + world_pos.x) * 0.3, cos(TIME * 1.4 + world_pos.z * 0.7 + world_pos.y)) * 0.06;
		if (path_open) {
			for (int i = 0; i < 8; i++) {
				vec3 away = world_pos - path[i].xyz;
				float gust = path[i].w * exp(-dot(away, away) / 20.0);
				moved += (normalize(away + vec3(0.001)) * 0.8 + vec3(sin(TIME * 15.0 + world_pos.y * 4.0), 0.4, cos(TIME * 13.0 + world_pos.x * 4.0)) * 0.3) * gust;
			}
		}
		moved = moved * loose * min(1.0, 0.75 / (length(moved) + 0.001));
	} else if (abs(COLOR.a - 0.72) < 0.03 || abs(COLOR.a - 0.40) < 0.03) {
		for (int i = 0; i < 3; i++) {
			moved.xz += swing[i].zw * step(distance(world_pos.xz, swing[i].xy), 1.3);
		}
	}
	VERTEX += moved;
	world_pos += moved;
	COLOR.rgb = to_linear(COLOR.rgb);
}

void fragment() {
	float kind = COLOR.a;
	vec3 base = COLOR.rgb;
	vec3 n = world_nrm;
	vec3 an = abs(n);
	float dist = length(VERTEX);
	float deck = step(0.7, an.y);    // streets and roofs; the rest are walls
	float level = step(0.97, an.y);
	float run = an.x > an.z ? world_pos.z : world_pos.x;
	// Every plane slides its sheet of strokes, so the 5 m pattern never lines up.
	float plane = dot(world_pos, n);
	vec2 sheet = mix(vec2(run, world_pos.y), world_pos.xz, deck) + 2.0 * vec2(sin(plane * 1.7), cos(plane * 2.3));
	vec4 b = texture(brush, sheet * 0.2, -0.7);
	// Far away the same strokes 6 times larger: they stay visible and the 5 m sheet never tiles.
	vec4 wide = texture(brush, sheet * 0.031 + 0.37);
	float tone = mix(b.r, wide.r, smoothstep(30.0, 110.0, dist)) - 0.5;

	// ---- light of the edges: distance to each side, thinner than a pixel = fainter.
	vec2 half_size = face.zw;
	vec2 inner = half_size - abs(face.xy) + step(half_size, vec2(0.0001)) * 100.0;
	vec2 fw = fwidth(face.xy) + 0.0005;
	vec2 width = min(vec2(edge_width), half_size * 0.22) * (0.5 + b.b);
	vec2 line = (1.0 - smoothstep(width, width + fw, inner)) * width / (width + fw);
	// Walls catch it on the top edge, never at the foot.
	float edge = max(line.x * 0.75, line.y * max(step(0.0, face.y), deck)) * (0.45 + b.b * 0.8);

	// ---- lamps
	vec4 lm = texture(lamp_map, (world_pos.xz - LAMP_CENTER) / LAMP_SPAN + 0.5);
	vec3 to_lamp = vec3((lm.gb * 2.0 - 1.0) * LAMP_REACH, lm.a * 64.0 - world_pos.y).xzy;
	vec3 within = step(paint_room_from, world_pos) * step(world_pos, paint_room_to);
	float indoors = within.x * within.y * within.z;  // under a roof the candles burn at any hour
	float awake = max(indoors, 1.0 - smoothstep(paint_wave.z - 14.0, paint_wave.z, distance(world_pos.xz, paint_wave.xy)));
	float reach = lm.r * 1.5 * exp(-to_lamp.y * to_lamp.y * 0.02) * awake;
	// A lantern that swings drags its light, longer than itself: it hangs high.
	for (int i = 0; i < 3; i++) {
		float mine = step(distance(world_pos.xz + to_lamp.xz, swing[i].xy), 2.5);
		reach *= 1.0 + mine * dot(normalize(-to_lamp.xz + vec2(0.001)), swing[i].zw) * 1.6;
		to_lamp.xz += swing[i].zw * mine * 6.0;
	}
	vec3 lamp_dir = normalize(to_lamp + vec3(0.0, 0.01, 0.0));

	float gloss = 0.0;
	vec3 emission = vec3(0.0);
	float near = clamp((detail_end - dist) / (detail_end * 0.6 + 0.01), 0.0, 1.0);

	// ---- what it is made of
	float sheet_of = -1.0;
	if (kind > 0.975 && timber < 0.5) {
		int made = int(kind * 255.0 + 0.5);
		float small = min(half_size.x, half_size.y);
		if (deck < 0.5) {
			sheet_of = made == 254 ? 2.0 : made == 253 ? 3.0 : made == 252 ? 1.0 : made == 251 ? 0.0 : made == 250 ? 4.0 : (small > 0.0 && small < 0.8 ? -1.0 : 7.0);
		} else if (level < 0.5) {
			sheet_of = small > 0.0 && small < 0.45 ? -1.0 : 5.0;
		} else if (world_pos.y < 0.6) {
			sheet_of = world_pos.y > 0.015 ? 7.0 : 6.0;
		}
	}
	vec4 skin = vec4(0.5, 0.5, 0.5, 0.5);
	vec3 relief = vec3(0.5, 0.5, 0.0);
	if (sheet_of > -0.5) {
		// Along the wall and up it, whichever way it looks: a stone keeps its size on every street.
		vec3 along = level > 0.5 ? vec3(1.0, 0.0, 0.0) : normalize(vec3(-n.z, 0.0, n.x));
		vec3 upward = level > 0.5 ? vec3(0.0, 0.0, -1.0) : cross(n, along) * sign(cross(n, along).y);
		vec2 at = vec2(dot(world_pos, along), -dot(world_pos, upward)) / SHEET[int(sheet_of)];
		at.x += hash(vec2(floor(plane), sheet_of));
		skin = texture(stones, vec3(at, sheet_of), -0.6);
		relief = texture(stones_relief, vec3(at, sheet_of), -0.6).rgb;
		vec2 tilt = (relief.rg * 2.0 - 1.0) * stone_relief;
		n = normalize(n + along * tilt.x + upward * tilt.y);
		tone *= 0.35;
	}

	if (kind > 0.85) {
		float big = wide.a;
		// Where the ash lies: patches with a brushed edge.
		float drift = big * 0.6 + b.a * 0.4 + tone * 0.10;
		float ash = 0.0;
		base *= mix(vec3(1.0), mix(color_in(patch_cool), color_in(patch_warm), clamp(0.5 + (b.g - 0.5) * 1.6 + (big - 0.5) * 1.8, 0.0, 1.0)), hue_strength);
		if (kind < 0.975) {
			// Cloth: long folds and a worn weave.
			float fold = sin((world_pos.x + world_pos.z) * 7.0 + b.g * 3.0 + sin(TIME * 1.1 + world_pos.y) * 0.6);
			base *= 0.86 + 0.20 * fold + (wide.r - 0.5) * 0.5;
		} else if (timber > 0.5) {
			// Boards along the longer side of each face, every one with its tone and its grain.
			vec2 q = half_size.x > half_size.y ? face.yx : face.xy;
			float board = q.x / 0.24;
			float id = hash(vec2(floor(board), floor(plane * 3.0)));
			vec2 grain_at = vec2(q.x * 1.3, q.y * 0.11) + id * 7.0;
			float grain = texture(brush, grain_at).r - 0.5;
			float gap = smoothstep(0.44, 0.5, abs(fract(board) - 0.5)) * step(0.3, min(half_size.x, half_size.y));
			base *= (0.84 + id * 0.30 + grain * 0.45) * (1.0 - gap * 0.55 * near);
		} else if (deck < 0.5) {
			// Soot under the ledges, damp at the foot of the walls. The nobles have theirs washed.
			float clean = step(abs(kind - 0.985), 0.002);
			float under = exp(-max(half_size.y - face.y, 0.0) * 0.45) * step(0.01, half_size.y);
			base *= 1.0 - under * smoothstep(0.30, 0.75, big + tone * 0.2) * soot_strength * (1.0 - clean * 0.7);
			base *= mix(vec3(1.0), vec3(0.58, 0.63, 0.72), (1.0 - smoothstep(0.0, 2.6, world_pos.y)) * base_grime * (2.0 - clean));
			ash = smoothstep(0.04, -0.04, world_pos.y - 0.06 - max(drift - 0.40, 0.0) * 2.6);
		} else if (level < 0.5) {
			// Slates; the ash slides off them and stays in patches.
			ash = smoothstep(0.52, 0.60, drift - face.y / max(half_size.y, 0.1) * 0.10 - skin.a * 0.05) * 0.8;
		} else if (world_pos.y < 0.6) {
			// Streets: wet cobbles, larger slabs on the pavements, puddles that mirror the lamps.
			// Ash gathers where the puddles do not; the damp of the night turns it to dark paste.
			float puddle = smoothstep(0.55, 0.66, big + tone * 0.10) * paint_wet;
			ash = smoothstep(0.50, 0.40, big + tone * 0.16) * mix(0.75, 0.22, paint_wet);
			base *= 1.0 - paint_wet * 0.25 - puddle * 0.55;
			gloss = paint_wet * mix(0.35, 1.0, puddle);
			n = normalize(mix(n, vec3(0.0, 1.0, 0.0), puddle * 0.85));
			skin = mix(skin, vec4(0.5), puddle * 0.6);
		} else {
			// Flat roofs: sheets of lead with raised seams.
			if (near > 0.0 && min(half_size.x, half_size.y) > 2.0) {
				vec2 sg = face.xy / vec2(1.1, 2.8);
				sg.y += 0.5 * mod(floor(sg.x), 2.0);
				vec2 sf = abs(fract(sg) - 0.5);
				vec2 sw = fwidth(sg) + vec2(0.04, 0.014);
				float seam = max(smoothstep(0.5 - sw.x, 0.5, sf.x), smoothstep(0.5 - sw.y, 0.5, sf.y));
				base *= mix(1.0, (0.85 + 0.30 * hash(floor(sg))) * (1.0 - seam * 0.5), near);
			}
			// Ash settled on decks, thicker on ledges and sills.
			ash = max(smoothstep(0.46, 0.56, drift), step(min(half_size.x, half_size.y), 0.5)) * 0.8;
		}
		vec3 worn = skin.rgb * 2.0;
		base *= mix(vec3(1.0), worn * worn, stone_contrast);
		base = mix(base, color_in(ash_color) * (0.45 + b.r * 0.6), ash);
		base *= 1.0 + tone * brush_strength;
	}

	// ---- painted light: a lit tone and a half-tone whose border follows the strokes.
	float facing = dot(n, paint_sun_dir) + tone * 0.22;
	float lit = smoothstep(0.0, 0.16, facing) * 0.55 + smoothstep(0.42, 0.58, facing) * 0.45;
	lit *= smoothstep(-1.2, 1.2, world_pos.y - paint_sunline + tone * 5.0);
	lit *= 1.0 - indoors;
	float near_lamp = dot(n, lamp_dir) + tone * 0.6;
	float pool = reach * (smoothstep(-0.1, 0.2, near_lamp) * 0.45 + smoothstep(0.35, 0.6, near_lamp) * 0.55);
	vec3 light = mix(paint_ground, paint_sky, n.y * 0.5 + 0.5) + paint_sun * lit + paint_lamp * pool;
	// Wet cobbles throw the sky back at the foot of the walls: the street never drowns in black.
	light += paint_sky * (0.4 + 0.6 * paint_wet) * (1.0 - deck) * exp(-max(world_pos.y, 0.0) * 0.24) * street_bounce;
	vec3 rim_light = light + paint_sky + paint_lamp * reach * 0.5;

	if (kind < 0.85) {
		if (kind > 0.5) {
			// Usable metal: cold sheen and bright edges, readable without Allomantic Sight.
			base = base * (1.25 + tone * 0.5) + vec3(0.02, 0.025, 0.035);
			gloss = 0.7;
			vec3 to_eye = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
			float fres = pow(1.0 - clamp(dot(n, to_eye), 0.0, 1.0), 3.0);
			// Flat pieces (grates) are always seen at a graze: less sheen, or they glare.
			emission = to_linear(metal_glint.rgb) * (fres * mix(0.6, 0.12, deck) + edge * 0.18) * metal_glint_strength;
			for (int i = 0; i < shines; i++) {
				vec3 off = world_pos - shine_at[i].xyz;
				float c = cos(shine_size[i].w);
				float s = sin(shine_size[i].w);
				off.xz = vec2(c * off.x - s * off.z, s * off.x + c * off.z);
				vec3 into = abs(off) / max(shine_size[i].xyz, vec3(0.01));
				float in_it = smoothstep(1.0, 0.85, max(into.x, max(into.y, into.z)));
				if (in_it > 0.0) {
					// The cold edge of allomantic_sight.gdshader.
					float cold = pow(1.0 - clamp(dot(n, to_eye), 0.0, 1.0), 1.7);
					emission += mix(vec3(0.16, 0.50, 1.0), vec3(0.72, 0.90, 1.0), cold) * (0.35 + 1.2 * cold) * shine_at[i].w * in_it;
				}
			}
		} else {
			// Glass: frame, bars and panes painted from the size of the window.
			vec2 st = face.xy / max(half_size, vec2(0.001));
			vec2 bars = vec2(abs(face.x), abs(fract(face.y / 0.62 + 0.5) - 0.5) * 0.62);
			float lead = 0.0;
			float stone = 0.0;
			if (kind < 0.13 || (kind > 0.25 && kind < 0.315)) {
				// Leaded: small lozenges in the houses; large and of many colours in the great windows.
				float great = 1.0 - step(0.285, kind) - step(kind, 0.13);
				st = clamp(face.xy / mix(vec2(0.55, 1.1), vec2(1.8, 6.0), great), vec2(-1.0), vec2(1.0));
				vec2 q = face.xy / mix(vec2(0.30, 0.44), vec2(0.65, 0.95), great);
				vec2 d = vec2(q.x + q.y, q.x - q.y);
				vec2 df = abs(fract(d) - 0.5);
				float id = hash(floor(d));
				float px = fwidth(d.x) + 0.001;
				float close = 0.25 / (0.25 + px);
				lead = smoothstep(0.43 - px, 0.43, max(df.x, df.y)) * close;
				base = mix(base, base * 0.75 + vec3(0.26, 0.20, 0.16), step(0.78, id) * close * great) * mix(1.0, mix(0.85, 0.55, great) + id * mix(0.3, 0.9, great), close);
			} else if (half_size.y > 2.5 && half_size.x < 1.9) {
				// Great windows of the keeps: lozenges of coloured glass under a pointed arch.
				vec2 q = face.xy / vec2(0.65, 0.95);
				vec2 d = vec2(q.x + q.y, q.x - q.y);
				vec2 df = abs(fract(d) - 0.5);
				float id = hash(floor(d));
				float px = fwidth(d.x) + 0.001;
				float close = 0.25 / (0.25 + px);
				lead = smoothstep(0.43 - px, 0.43, max(df.x, df.y)) * close;
				base = mix(base, base.brg, step(0.75, id) * close) * mix(1.0, 0.55 + id * 0.9, close);
				float arch = length(vec2(abs(face.x) + half_size.x, max(face.y - half_size.y + half_size.x * 1.74, 0.0)));
				stone = smoothstep(half_size.x * 2.0 - 0.08, half_size.x * 2.0, arch);
			} else if (half_size.y > 0.5 && half_size.x < 1.9) {
				vec2 bw = fwidth(face.xy) + 0.001;
				lead = max(1.0 - smoothstep(0.022, 0.022 + bw.x, bars.x) * 1.0, 1.0 - smoothstep(0.018, 0.018 + bw.y, bars.y));
				lead = max(lead, 1.0 - smoothstep(0.05, 0.05 + bw.x, min(inner.x, inner.y)));
				lead *= 0.05 / (0.05 + max(bw.x, bw.y));
			}
			float sheen = smoothstep(0.3, 0.05, abs(st.x * 0.5 + st.y * 0.4 + tone * 0.25 - 0.15));
			emission = paint_sky * (0.12 + sheen * 0.30) * (1.0 - lead) * (1.0 - stone);
			if (kind > 0.25) {
				// Lit: brighter low and in the middle, darker where the curtains hang.
				float inside = 1.15 - 0.35 * st.y - 0.45 * st.x * st.x + tone * 0.9;
				emission = mix(emission, base * glow_energy * max(inside, 0.25) * (1.0 - lead * 0.85) * (1.0 - stone), awake);
				base = vec3(mix(0.02, 0.45, stone));
			} else {
				base *= 0.6 + lead;
				gloss = 0.5;
			}
			edge = 0.0;
		}
	}

	vec3 color = base * light;
	// The painter's last stroke: the lit edge of each stone.
	color += (base * 0.8 + 0.03) * rim_light * relief.b * (0.5 + 0.5 * n.y + pool) * stone_edge;
	color = mix(color, (base * 0.8 + 0.05) * rim_light * 1.9, clamp(edge, 0.0, 1.0) * edge_strength);
	if (gloss > 0.0) {
		vec3 eye = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
		float mirror = pow(max(dot(n, normalize(lamp_dir + eye)), 0.0), 38.0) * reach * 1.4;
		float moon = pow(max(dot(n, normalize(paint_sun_dir + eye)), 0.0), 60.0);
		float graze = pow(1.0 - max(dot(n, eye), 0.0), 4.0);
		// Wet stone also mirrors the lit mist around the lamp, wide and soft.
		vec3 halo = paint_lamp * reach * graze * 0.6;
		color += (paint_lamp * mirror + paint_sun * moon + paint_sky * graze * 0.8 + halo) * gloss * (0.7 + tone);
	}
	ALBEDO = color_out(color + emission);
}
