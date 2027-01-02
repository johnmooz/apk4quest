shader_type spatial;
// Poussières et pollens qui flottent dans la lumière : tout bouge dans le processeur graphique
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, ambient_light_disabled, skip_vertex_transform;
uniform float force = 1.;
uniform float haut = 3.;
varying vec3 teinte;
void vertex() {
	float g = COLOR.a * 60.;
	vec3 q = VERTEX + vec3(sin(TIME * .21 + g), 0., cos(TIME * .17 + g * 1.7)) * .5;
	q.y = mod(VERTEX.y + TIME * .035 * (sin(g * 3.1) + .2), haut);
	vec3 c = (MODELVIEW_MATRIX * vec4(q, 1.)).xyz;
	vec3 d = normalize(-c); vec3 x = normalize(cross(vec3(0., 1., 0.), d)); vec3 y = cross(d, x);
	float l = length(c);
	VERTEX = c + (x * UV.x + y * UV.y) * max(CUSTOM0.w, l * .0016);
	NORMAL = d;
	teinte = COLOR.rgb * force * smoothstep(.35, 1.2, l) * (1. - smoothstep(6., 11., l)) * (.55 + .45 * sin(TIME * .9 + g * 5.));
}
void fragment() { float h = max(1. - length(UV), 0.); ALBEDO = teinte * h * h; }
