shader_type canvas_item;
// The plan of the city under the map's marks: a turning window over a sheet that is painted
// only once (minimap.gd). Red = ink, green = forbidden ground, blue = water.

uniform sampler2D plan : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D washes : filter_linear, repeat_enable;  // assets/paint/washes.png
uniform vec2 here;             // where you are on the sheet, in metres
uniform vec2 ahead = vec2(0.0, -1.0);  // the way the camera looks
uniform vec2 sheet = vec2(1.0);  // size of the sheet in metres
uniform float across = 160.0;  // metres from side to side of the map
uniform vec2 you = vec2(0.5, 0.62);  // where you stand on the map
uniform vec4 ink;
uniform vec4 under;
uniform vec4 forbidden;

void fragment() {
	vec2 p = (UV - you) * across;
	vec2 at = here + vec2(-ahead.y, ahead.x) * p.x - ahead * p.y;
	vec3 drawn = texture(plan, at / sheet).rgb;
	// The ink is not even: it dries in patches that stay with the streets.
	float dry = textureLod(washes, vec2(0.62, 0.12) + fract(at / 230.0) * vec2(0.26, 0.76), 0.0).a;
	float line = drawn.r * mix(0.62, 1.0, dry);
	vec4 c = mix(under, vec4(ink.rgb, ink.a), line);
	c = mix(c, vec4(ink.rgb * vec3(0.55, 0.62, 0.72), ink.a), drawn.b * 0.55);
	c = mix(c, forbidden, drawn.g);
	// The wash of ink it is painted on has no frame: it just runs out.
	float wash = texture(washes, (UV - 0.5) * vec2(0.5, 1.0) * 0.98 + vec2(0.25, 0.5)).a;
	COLOR = vec4(c.rgb, c.a * smoothstep(0.02, 0.75, wash));
}
