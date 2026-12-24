shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled;

// Screen-space ink lines: draws where depth or surface direction changes sharply

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform sampler2D normal_texture : hint_normal_roughness_texture, filter_nearest;
uniform vec4 line_color : source_color = vec4(0.09, 0.07, 0.08, 0.9);
uniform float thickness : hint_range(0.5, 4.0) = 1.5;
uniform float depth_sensitivity : hint_range(0.001, 0.5) = 0.04;
uniform float normal_sensitivity : hint_range(0.05, 1.0) = 0.4;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float view_depth(vec2 uv, mat4 inv_proj) {
	float raw = texture(depth_texture, uv).r;
	vec4 view = inv_proj * vec4(uv * 2.0 - 1.0, raw, 1.0);
	return -view.z / view.w;
}

vec3 view_normal(vec2 uv) {
	return texture(normal_texture, uv).xyz * 2.0 - 1.0;
}

void fragment() {
	vec2 px = thickness / VIEWPORT_SIZE;
	float d = view_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec3 n = view_normal(SCREEN_UV);

	float edge = 0.0;
	vec2 offs[4] = vec2[](vec2(px.x, 0.0), vec2(-px.x, 0.0), vec2(0.0, px.y), vec2(0.0, -px.y));
	for (int i = 0; i < 4; i++) {
		vec2 uv = SCREEN_UV + offs[i];
		if (abs(view_depth(uv, INV_PROJECTION_MATRIX) - d) > depth_sensitivity * d) {
			edge = 1.0;
		}
		if (1.0 - dot(n, view_normal(uv)) > normal_sensitivity) {
			edge = 1.0;
		}
	}

	ALBEDO = line_color.rgb;
	ALPHA = edge * line_color.a;
}