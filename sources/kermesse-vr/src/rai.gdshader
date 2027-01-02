shader_type spatial;
// Rayon de lumière dans l'air : bord très doux, fumée qui dérive, s'efface près de l'œil
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, ambient_light_disabled, skip_vertex_transform;
uniform float force = 1.;
varying vec3 teinte;
varying float gr;
varying float pres;
void vertex() {
	mat3 m = mat3(MODELVIEW_MATRIX);
	vec3 a = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	vec3 s = m * CUSTOM0.xyz;
	vec3 c = a + s * UV.y;
	float R = CUSTOM0.w * length(m[0]);
	vec3 b = normalize(cross(s, -c));
	VERTEX = c + b * UV.x * R;
	NORMAL = normalize(-c);
	teinte = COLOR.rgb * force;
	gr = COLOR.a * 40.;
	float face = abs(dot(normalize(s), normalize(-c)));
	pres = smoothstep(.6, 3.2, length(c)) * (1. - smoothstep(.75, .97, face));
}
void fragment() {
	float x = 1. - UV.x * UV.x;
	float bout = smoothstep(0., .10, UV.y) * (1. - smoothstep(.35, 1., UV.y));
	float f = .72 + .18 * sin(UV.x * 7. + gr + TIME * .31) + .14 * sin(UV.x * 13. - gr * 2. - TIME * .23 + UV.y * 3.);
	ALBEDO = teinte * x * x * bout * f * pres;
}
