shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled, world_vertex_coords;
#include "map_paper.gdshaderinc"

// The city's own walls and roofs on the big map (director 2026-12-24): ink on paper, seen from above;
// where Steel has lit them, blue glass standing in the mist. UV says how far a face's edges are, in
// metres; COLOR is the paint of the real house, and its alpha what it is made of (CityMeshBuilder).

uniform float shade = 0.0;  // 1 = the shadow it casts on the paper
varying vec3 at;
varying vec3 nn;
varying vec2 face;
varying vec2 half_face;

void vertex() {
	at = VERTEX;
	nn = NORMAL;
	face = UV;
	half_face = abs(UV);
	float y = max(VERTEX.y, 0.0);
	if (shade > 0.5) {
		VERTEX.xz += vec2(0.42, 0.24) * min(y, 60.0) * (1.0 - rise);
		VERTEX.y = 0.25;
	} else {
		VERTEX = lift(VERTEX);
		VERTEX.y += (NORMAL.y > 0.9 && y < 0.8) ? 0.0 : 0.3 * (1.0 - rise);
	}
}

void fragment() {
	float lit_up = steel_at(at.xz);
	if (drawn_at(at.xz) < 0.5) {
		discard;
	}
	vec4 b = texture(brush, at.xz * 0.011 + at.y * 0.013);
	vec4 b2 = texture(brush, at.xz * 0.05 + at.y * 0.07);
	float who = h1(floor(COLOR.rgb * 255.0 + 0.5).rg + floor(COLOR.b * 255.0 + 0.5));
	float up = nn.y;
	vec2 e = half_face - abs(face);
	float d = min(e.x, e.y);
	bool ground = up > 0.9 && at.y < 0.8;
	bool metal = COLOR.a > 0.5 && COLOR.a < 0.8;
	bool glow = COLOR.a > 0.2 && COLOR.a < 0.5;
	bool palace = distance(at.xz, known[0].xy) < known[0].z;
	float small = min(half_face.x, half_face.y);
	if (ground && half_face.x < 0.001 && shade < 0.5) {
		discard;  // the paper paints the streets
	}
	// ------------------------------------------------------------------ ink
	vec3 A = PAPER;
	float line = 0.0;
	float cover = 1.0;
	float size = 2.0 * small / px;  // how wide the face is, in pixels
	float near = smoothstep(9.0, 22.0, size);
	if (shade > 0.5) {
		if (at.y < 0.8 || lit_up > 0.5) {
			discard;
		}
		float g = abs(fract((at.x - at.z * 0.6) / (px * 5.0)) - 0.5);
		A = PAPER * vec3(0.60, 0.575, 0.60);
		line = 0.30 * (1.0 - smoothstep(0.08, 0.30, g)) * smoothstep(0.8, 0.45, px);
		cover = 0.80;
	} else {
		float lit = dot(nn, normalize(vec3(-0.62, 0.72, -0.42)));
		float dw = d + (vn(at.xz * 0.35 + at.y) - 0.5) * px * 1.8;
		float lum = dot(COLOR.rgb, vec3(0.3, 0.5, 0.2)) + 0.03;
		vec3 tint = pow(COLOR.rgb / lum, vec3(0.62));
		if (ground) {
			A = PAPER * vec3(0.945, 0.935, 0.925) * (1.0 + 0.10 * (b.r - 0.5));
			A *= 1.0 - 0.07 * exp(-max(d, 0.0) / 2.5);
			line = pen(dw, 0.34 * px) * 0.42 * smoothstep(8.0, 30.0, size);
		} else if (up > 0.15) {
			float dark = smoothstep(0.86, 0.10, lit);
			A = PAPER * mix(vec3(1.09, 1.07, 1.04) * mix(vec3(1.0), tint, 0.52), vec3(0.50, 0.485, 0.50) * tint, dark);
			A *= 0.90 + 0.20 * who;
			A *= 1.0 - 0.16 * exp(-max(d, 0.0) / (px * 2.5)) * near;
			// Slates: strokes down the slope, longer in the shade.
			float apart = max(1.15, px * 3.4);
			float r = h1(vec2(floor(face.x / apart), who * 97.0));
			float g = abs(fract(face.x / apart) - 0.5) * apart;
			float reach = step((half_face.y - face.y) / (2.0 * half_face.y + 0.001), mix(0.25, 1.0, r) * mix(0.42, 1.05, dark));
			line = pen(g, 0.28 * px) * reach * mix(0.34, 0.72, dark) * step(up, 0.98) * step(0.1, half_face.y) * near;
			line = max(line, pen(dw, mix(0.42, 0.85, dark) * px) * mix(0.55, 1.0, near) * smoothstep(2.0, 6.0, size));
		} else {
			float dark = smoothstep(0.45, -0.25, lit);
			A = PAPER * mix(vec3(0.86, 0.83, 0.80), vec3(0.42, 0.395, 0.41) * mix(vec3(1.0), tint, 0.6), dark) * (0.90 + 0.20 * who);
			float apart = max(0.9, px * 3.0);
			float g = abs(fract(face.x / apart) - 0.5) * apart;
			line = pen(g, 0.24 * px) * 0.45 * dark * near;
			line = max(line, pen(dw, 0.5 * px) * smoothstep(2.0, 8.0, size));
			if (glow) {
				A = mix(COLOR.rgb, A, 0.10);
				line *= 0.25;
			}
		}
		if (metal && !ground) {
			A = mix(vec3(0.16, 0.24, 0.42), A, 0.25);
			line *= 0.5;
		}
		if (palace && !ground) {
			// Kredik Shaw: black, with an edge of light on every spire.
			bool flat_side = half_face.x > 1.0;
			float side = dot(nn, normalize(vec3(-0.75, 0.25, 0.35)));
			float dark = flat_side ? (up > 0.5 ? 0.0 : 0.72) : smoothstep(0.95, 0.35, side);
			A = mix(PAPER * 0.98, vec3(0.115, 0.105, 0.130), smoothstep(0.0, 0.55, dark)) * (0.95 + 0.1 * b.r);
			float g = abs(fract((at.x + at.y * 0.02) / (px * 3.6)) - 0.5) * px * 3.6;
			line = pen(g, 0.30 * px) * 0.55 * step(0.3, dark);
			if (flat_side) {
				line = max(line, pen(d, 0.5 * px));
			}
		}
	}
	float dry = mix(0.62, 1.0, smoothstep(0.25, 0.6, b2.r));
	A = mix(A * (0.985 + 0.08 * (b.r - 0.5)), INK, clamp(line * dry, 0.0, 1.0));
	A = mix(PAPER, A, cover);
	// ------------------------------------------------------------------ Steel
	float far = distance(at, CAMERA_POSITION_WORLD);
	float m = (fwidth(at.x) + fwidth(at.y) + fwidth(at.z)) * 0.75;
	float w = max(0.09, 0.75 * m);
	float edge = 1.0 - smoothstep(w * 0.35, w * 1.35, d + (b2.r - 0.5) * w * 0.8);
	float fine = smoothstep(2.5, 9.0, 2.0 * small / max(m, 0.0001));
	float halo = exp(-max(d, 0.0) / 0.8);
	float lit = dot(nn, normalize(vec3(-0.55, 0.62, 0.30))) * 0.5 + 0.5;
	float high = smoothstep(1.0, 24.0, at.y);
	vec3 C = mix(vec3(0.028, 0.060, 0.120), vec3(0.110, 0.270, 0.460), high * lit * lit * 1.25) * (0.78 + 0.62 * (b.r - 0.3));
	float close = exp(-max(far - 150.0, 0.0) / 420.0);
	C += vec3(0.34, 0.68, 0.96) * (edge * 0.80 * fine + halo * 0.15) * (0.18 + 0.82 * high) * mix(0.55, 1.05, b.r) * mix(0.35, 1.0, close);
	if (glow) {
		C = mix(C, COLOR.rgb * vec3(0.95, 0.80, 0.70), 0.55);
	}
	if (metal && !ground) {
		C = vec3(0.62, 0.88, 1.0) * mix(0.75, 1.0, b.r);
	}
	if (ground) {
		C = vec3(0.030, 0.062, 0.115) * (0.8 + 0.6 * (b.r - 0.4)) + vec3(0.10, 0.22, 0.34) * edge * 0.35 * fine;
	}
	vec3 mist = mix(vec3(0.085, 0.150, 0.235), vec3(0.120, 0.190, 0.275), smoothstep(200.0, 1100.0, far));
	C = mix(C, mist * (0.72 + 0.75 * (b.r - 0.3)), exp(-max(at.y, 0.0) / 5.0) * 0.72 * (metal ? 0.3 : 1.0));
	C = mix(C, mist, (1.0 - exp(-max(far - 200.0, 0.0) / 700.0)) * (metal ? 0.6 : 0.92));
	if (palace && !ground) {
		// Its spires are steel from foot to tip: the brightest thing there is.
		float side = dot(nn, normalize(vec3(-0.70, 0.30, 0.45))) * 0.5 + 0.5;
		C = mix(vec3(0.050, 0.125, 0.220), vec3(0.60, 0.86, 1.0), side * side * 0.85) * mix(0.8, 1.05, b.r);
		C = mix(mist, C, mix(0.30, 0.95, smoothstep(4.0, 60.0, at.y)));
	}
	float front = 4.0 * lit_up * (1.0 - lit_up);
	vec3 col = mix(A, C, smoothstep(0.35, 0.65, lit_up));
	col = mix(col, vec3(0.55, 0.85, 1.0), front * front * 0.30);
	ALBEDO = lin(col);
}
