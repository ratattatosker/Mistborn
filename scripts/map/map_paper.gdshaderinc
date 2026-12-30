// What every piece of the big map shares: the paper and the ink, how the drawn city stands up when
// Steel burns on it, and which quarters have been drawn (city_model.gd fills it in).
const vec3 PAPER = vec3(0.900, 0.858, 0.775);
const vec3 INK = vec3(0.085, 0.078, 0.100);
const float LEAN = 0.45;  // on paper a wall is drawn towards the north, this much of its height
const int MOST = 16;

uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float px = 1.0;       // metres in a pixel, at the middle of the sheet
uniform float rise = 0.0;     // 0 drawn on the paper, 1 standing
uniform vec3 you;
uniform float wave = -400.0;  // how far from you the Steel has lit, in metres
uniform int quarters = 0;
uniform vec2 hearts[MOST];    // the middle of each quarter
uniform vec3 inked[MOST];     // the tower its ink runs from, and how far it has run
uniform int landmarks = 0;
uniform vec3 known[MOST];     // what anyone in Luthadel could draw: the palace, the keeps (x, z, radius)

float h1(vec2 p) { return fract(sin(dot(p, vec2(41.31, 289.17))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
// Compatibility keeps what it is given in a picture apart.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 lin(vec3 c) { return c; }
#else
vec3 lin(vec3 c) { c = max(c, vec3(0.0)); return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c)); }
#endif
/// A pen line `w` metres wide on each side of d = 0.
float pen(float d, float w) { return 1.0 - smoothstep(w - px * 0.5, w + px * 0.6, d); }
float steel_at(vec2 p) { return smoothstep(-55.0, 55.0, wave - distance(p, you.xz) + (vn(p / 26.0) - 0.5) * 46.0); }
vec3 lift(vec3 p) {
	float y = max(p.y, 0.0);
	p.z -= LEAN * y * (1.0 - rise);
	p.y = y * mix(0.03, 1.0, rise);
	return p;
}
/// How drawn the map is at `p`: 0 bare paper, 1 ink. The edge of a wash is never straight.
float drawn_at(vec2 p) {
	vec2 q = p + (vec2(vn(p / 21.0), vn(p / 21.0 + 40.0)) - 0.5) * 30.0;
	float nearest = 1e9;
	float ink = 0.0;
	for (int i = 0; i < quarters; i++) {
		float d = distance(q, hearts[i]);
		if (d < nearest) {
			nearest = d;
			ink = smoothstep(-25.0, 25.0, inked[i].z - distance(q, inked[i].xy));
		}
	}
	for (int i = 0; i < landmarks; i++) {
		ink = max(ink, step(distance(p, known[i].xy), known[i].z));
	}
	return ink;
}
