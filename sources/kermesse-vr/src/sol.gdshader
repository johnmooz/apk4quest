shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D image : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D matiere : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 teinte : source_color;
uniform vec4 loin : source_color;
uniform float rep = .5;
uniform float bosse = 1.;
uniform float rug = .95;
uniform float d0 = 60.;
uniform float d1 = 330.;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment() {
	float d = length(VERTEX);
	vec2 u = w.xz * rep;
	vec2 v = mat2(vec2(.819, .574), vec2(-.574, .819)) * w.xz * rep * .23;
	vec3 a = texture(image, u).rgb;
	vec3 b = texture(image, v + vec2(.37, .11)).rgb;
	float g = texture(image, w.xz * rep * .021).g;
	float k = clamp(d / 26., .18, .72);
	vec3 c = mix(a, b, k) * mix(1., .45 + 1.2 * g, .45);
	ALBEDO = mix(c * teinte.rgb, loin.rgb, smoothstep(d0, d1, d));
	NORMAL_MAP = texture(relief, u).rgb;
	NORMAL_MAP_DEPTH = bosse * clamp(1.3 - d / 16., 0., 1.);
	vec3 mt = texture(matiere, u).rgb;
	float pr = clamp(1.5 - d / 14., 0., 1.);
	ALBEDO *= mix(1., mt.r, pr * .55); AO = mix(1., mt.r, pr);
	ROUGHNESS = clamp(rug * mix(1., mt.g / .7, pr), .05, 1.); SPECULAR = .32 * clamp(1.2 - d / 60., 0., 1.);
}
