shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, alpha_to_coverage;
uniform sampler2D image : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 teinte : source_color = vec4(1.);
uniform float souple = 0.;
uniform float vent = .5;
uniform float taille = 1024.;
varying vec3 ton;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float s = (1. - COLOR.a) + souple * clamp(VERTEX.y * 2.5, 0., 1.5);
	float o = sin(TIME * 1.3 + w.x * .7 + w.z * .5) + .5 * sin(TIME * 2.9 + w.x * 2.1 + w.y * 1.7);
	VERTEX.xz += vec2(o, sin(TIME * 1.1 + w.z * .9) * .6) * s * vent * .045;
	ton = COLOR.rgb * teinte.rgb;
}
void fragment() {
	vec4 t = texture(image, UV);
	vec2 d = fwidth(UV) * taille;
	float lod = max(0., log2(max(d.x, d.y)));
	float a = t.a * (1. + lod * .22);
	ALBEDO = t.rgb * ton;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	ROUGHNESS = .75; SPECULAR = .18;
	BACKLIGHT = t.rgb * ton * .45;
	ALPHA = clamp((a - .42) / max(fwidth(a), .02) + .5, 0., 1.);
	ALPHA_SCISSOR_THRESHOLD = .5;
}
