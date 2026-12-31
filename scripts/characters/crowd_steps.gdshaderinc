// A hundred people without a skeleton: the pose of every bone in every frame is in a texture
// (tools/gente/hornea.gd), and each vertex goes to its own.

uniform sampler2D steps : filter_nearest, repeat_disable;
uniform float crowd_clock = 0.0;
// First row of the clip, frames, frames a second, frame at clock 0. The one before, for a third of a second.
instance uniform vec4 act : instance_index(9) = vec4(0.0, 1.0, 0.0, 0.0);
instance uniform vec4 was : instance_index(10) = vec4(0.0, 1.0, 0.0, 0.0);
instance uniform float since : instance_index(11) = -10.0;

mat4 bone_in(int bone, int row) {
	return transpose(mat4(texelFetch(steps, ivec2(bone * 3, row), 0), texelFetch(steps, ivec2(bone * 3 + 1, row), 0),
			texelFetch(steps, ivec2(bone * 3 + 2, row), 0), vec4(0.0, 0.0, 0.0, 1.0)));
}

mat4 pose_in(vec4 clip, uvec4 bones, vec4 weights) {
	float frame = mod(crowd_clock * clip.z + clip.w, clip.y);
	int a = int(frame);
	int b = a + 1 >= int(clip.y) ? 0 : a + 1;
	mat4 pose = mat4(0.0);
	float whole = 0.0;
	for (int i = 0; i < 4; i++) {
		if (weights[i] > 0.04) {
			int bone = int(bones[i]);
			pose += (bone_in(bone, int(clip.x) + a) * (1.0 - fract(frame)) + bone_in(bone, int(clip.x) + b) * fract(frame)) * weights[i];
			whole += weights[i];
		}
	}
	return pose / whole;
}

void take_step(inout vec3 at, inout vec3 normal, uvec4 bones, vec4 weights) {
	mat4 pose = pose_in(act, bones, weights);
	float turned = clamp((crowd_clock - since) * 3.0, 0.0, 1.0);
	if (turned < 1.0) {
		pose = pose_in(was, bones, weights) * (1.0 - turned) + pose * turned;
	}
	at = (pose * vec4(at, 1.0)).xyz;
	normal = normalize(mat3(pose) * normal);
}
