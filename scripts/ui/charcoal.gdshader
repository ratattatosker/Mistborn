shader_type canvas_item;
// Nearly down (hurt_hud.gd): the dark comes in from the edges in strokes of charcoal, and beats with the heart.
uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform float amount = 0.0;
uniform float shape = 1.777;

float dice(float n) {
	return fract(sin(n * 91.7) * 43758.5453);
}

float strokes(vec2 p, float many, float lean) {
	float r = length(p);
	float k = (atan(p.y, p.x) / TAU + 0.5 + r * lean) * many;
	float c = mod(floor(k), many);
	float across = fract(k) - 0.5;
	float from = mix(1.15, 0.36, amount) + 0.42 * dice(c + many) * dice(c + 3.0);
	float hairs = texture(brush, vec2(r * 0.8 + dice(c), across * 0.8 + c * 0.41)).r - 0.5;
	float wide = mix(0.12, 0.50, dice(c + 11.0)) * smoothstep(from, from + 0.40, r);
	return smoothstep(0.05, -0.05, abs(across) - wide + hairs * 0.35) * smoothstep(from, from + 0.06, r + hairs * 0.10);
}

void fragment() {
	vec2 p = (UV - vec2(0.5, 0.54)) * vec2(shape, 1.0);
	float ink = max(strokes(p, 61.0, 0.035), strokes(p, 47.0, -0.045) * 0.85);
	COLOR = vec4(0.018, 0.018, 0.030, ink * 0.92);
}
