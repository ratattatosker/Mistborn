shader_type spatial;
// Mistcloak: every vertex sits on a sheet spanned by the simulated guide chains of
// mist_cloak.gd. UV = (guide, node) on that sheet; UV2 = (strip seed or -1 on the yoke,
// height over the sheet); VERTEX = (-1..1 across the strip, half its width in m).
render_mode cull_disabled, world_vertex_coords, unshaded, shadows_disabled;
#include "res://scripts/player/mist_cloak.gdshaderinc"
