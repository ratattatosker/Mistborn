shader_type spatial;
// The mistcloak in a painted frame (ink_frame.gd).
render_mode cull_disabled, world_vertex_coords, unshaded, shadows_disabled, depth_draw_never, fog_disabled;
uniform vec3 dark = vec3(0.007, 0.009, 0.022);
uniform vec3 pale = vec3(0.72, 0.78, 0.86);
#define DRAWN
#include "res://scripts/player/mist_cloak.gdshaderinc"
