shader_type spatial;

// Painterly toon shading for The Butterfly Garden

uniform vec4 base_color : source_color = vec4(0.55, 0.57, 0.62, 1.0);
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float bands : hint_range(1.0, 6.0, 1.0) = 3.0;
uniform float band_softness : hint_range(0.0, 0.5) = 0.08;
uniform sampler2D brush_noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float brush_scale = 2.0;
uniform float brush_strength : hint_range(0.0, 0.5) = 0.15;

void fragment() {
	ALBEDO = base_color.rgb * texture(albedo_texture, UV).rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}

void light() {
	float ndl = max(dot(NORMAL, LIGHT), 0.0);
	float lit = ndl * ATTENUATION;

	// Brushstroke wobble: roughens the edges between light bands
	float wobble = (texture(brush_noise, UV * brush_scale).r - 0.5) * brush_strength;
	lit = clamp(lit + wobble * step(0.001, lit), 0.0, 1.0);

	// Snap the lighting into a few painted bands
	float x = lit * bands;
	float band = (floor(x) + smoothstep(0.5 - band_softness, 0.5 + band_softness, fract(x))) / bands;

	DIFFUSE_LIGHT += band * LIGHT_COLOR / PI;
}