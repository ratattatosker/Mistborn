shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

// The light of a watch post (sky_watch.gd): a tall, thin blade that ends on the sea of mist,
// painted with the city's brush. The brighter, the more of it your eye goes through: seen on its
// edge it is a line of light, seen from its side a veil. `flare`: the lamp itself, that dazzles
// when it looks at you.

uniform sampler2D brush : filter_linear_mipmap, repeat_enable;
uniform float half_width = 0.075;
uniform float reach = 120.0;
uniform float sea_level = 7.0;
uniform float sure = 0.0;
uniform float power = 1.0;
uniform float haze = 1.0;  // less of it with your eye inside
uniform vec3 calm : source_color = vec3(1.0, 0.90, 0.70);
uniform vec3 alert : source_color = vec3(1.0, 0.52, 0.16);
instance uniform float flare = 0.0;

varying vec3 at;
varying vec3 across;
varying float facing;

void vertex() {
	across = normalize(MODEL_MATRIX[0].xyz);
	if (flare > 0.5) {
		vec3 lamp = MODEL_MATRIX[3].xyz;
		facing = max(dot(normalize(CAMERA_POSITION_WORLD - lamp), -normalize(MODEL_MATRIX[2].xyz)), 0.0);
		float size = 0.35 + 1.4 * pow(facing, 24.0) + 0.012 * distance(CAMERA_POSITION_WORLD, lamp);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	}
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 light = mix(calm, alert, sure);
	if (flare > 0.5) {
		float d = length(UV - 0.5) * 2.0 + (texture(brush, UV * 0.6).r - 0.5) * 0.3;
		float a = clamp(1.0 - d, 0.0, 1.0);
		ALBEDO = light * (a * a * a * (0.7 + 2.5 * pow(facing, 24.0)) + pow(a, 8.0) * 2.0) * power;
	} else {
		vec3 look = at - CAMERA_POSITION_WORLD;
		float away = length(look);
		float along = UV.x;
		float through = min(along * reach * half_width * 2.0 / max(abs(dot(look / away, across)), 0.04), 45.0);
		float a = 1.0 - exp(-through * 0.028);
		a *= (1.0 - along) * (1.0 - along) * 1.3 + 0.10 * (1.0 - along);
		a *= smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.72, UV.y);
		// It lies on the mist: brightest where it cuts its surface, nothing under it.
		float over = at.y - sea_level;
		a *= smoothstep(-1.5, 1.5, over) * (1.0 + 1.6 * exp(-over * over * 0.18));
		vec2 sheet = vec2(along * reach, at.y) * 0.035 + vec2(-TIME * 0.02, 0.0);
		a *= 0.55 + 0.9 * texture(brush, sheet).r;
		a *= smoothstep(0.5, 7.0, away) * exp(-away * 0.0035);
		ALBEDO = light * a * power * haze;
	}
}
