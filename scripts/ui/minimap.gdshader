shader_type canvas_item;
// Paints the small map out of what the model of the city gives (map_relief.gdshader): light strokes on
// a stain of dark ink; while Steel or Iron burn, blue, and the metal alight. The stain has no frame: it
// just runs out, and the towers whose foot is in it rise over its edge.

uniform sampler2D city : filter_linear;
uniform float steel = 0.0;
uniform vec4 forbidden : source_color;

void fragment() {
	vec3 t = texture(city, UV).rgb;
	vec3 night = mix(vec3(0.030, 0.034, 0.050), vec3(0.95, 0.92, 0.86), t.r);
	night = mix(night, forbidden.rgb, t.g);
	vec3 lit = mix(vec3(0.012, 0.030, 0.065), vec3(0.075, 0.21, 0.38), smoothstep(0.05, 0.55, t.r));
	lit = mix(lit, vec3(0.36, 0.74, 1.0), smoothstep(0.50, 1.0, t.r));
	lit += vec3(0.42, 0.72, 0.90) * t.g;
	COLOR = vec4(mix(night, lit, steel), t.b * mix(0.90, 0.97, smoothstep(0.1, 0.5, t.r)));
}
