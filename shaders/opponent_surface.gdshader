shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.08, 0.06, 0.10, 1.0);
uniform vec4 accent_color : source_color = vec4(0.32, 0.18, 0.36, 1.0);
uniform float metallic : hint_range(0.0, 1.0) = 0.15;
uniform float roughness : hint_range(0.05, 1.0) = 0.55;
uniform float detail_strength : hint_range(0.0, 0.18) = 0.07;
uniform float grain_scale : hint_range(0.25, 4.0) = 1.0;
uniform float edge_tint : hint_range(0.0, 0.45) = 0.12;
uniform float rim_strength : hint_range(0.0, 0.3) = 0.08;
uniform float emission_strength : hint_range(0.0, 0.2) = 0.0;

void fragment() {
	vec2 scaled_uv = UV * grain_scale;
	float weave = sin(scaled_uv.x * 18.0 + sin(scaled_uv.y * 3.0)) * sin(scaled_uv.y * 31.0);
	vec2 cell = floor(scaled_uv * vec2(73.0, 109.0));
	float fleck = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	float grain = weave * 0.65 + (fleck - 0.5) * 0.35;
	vec3 textured_color = base_color.rgb * (1.0 + grain * detail_strength);
	float edge = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);

	ALBEDO = mix(textured_color, accent_color.rgb, clamp(edge * edge_tint, 0.0, 0.28));
	METALLIC = metallic;
	ROUGHNESS = clamp(roughness + grain * 0.025, 0.05, 0.98);
	SPECULAR = 0.5;
	EMISSION = accent_color.rgb * (emission_strength + edge * rim_strength);
}
