shader_type spatial;
// Halo des lumières : un rectangle toujours tourné vers l'œil, sans passe plein écran (le casque reste fluide)
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, ambient_light_disabled, skip_vertex_transform;
uniform float force = 1.;
uniform float ample = 1.;
varying float lon;
varying float ray;
varying vec3 teinte;
void vertex() {
	vec3 c = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	float e = length(mat3(MODELVIEW_MATRIX)[0]);
	vec3 s = mat3(MODELVIEW_MATRIX) * CUSTOM0.xyz;
	float R = CUSTOM0.w * e * ample;
	vec3 d = normalize(-c);
	vec3 a = s - d * dot(s, d);
	float l = length(a);
	a = l > 1e-4 ? a / l : normalize(cross(d, vec3(.31, .17, .93)));
	vec3 b = cross(a, d);
	vec3 p = c + s * sign(UV.y) * step(1e-4, l) + (a * UV.y + b * UV.x) * R;
	float dist = length(c);
	p += d * min(R * .35, dist * .3);
	VERTEX = p;
	NORMAL = d;
	lon = l; ray = R;
	teinte = COLOR.rgb * COLOR.rgb * force * smoothstep(R * .5, R * 2.5, dist);
	UV.y *= l + R; UV.x *= R;
}
void fragment() {
	float d = length(vec2(UV.x, max(abs(UV.y) - lon, 0.))) / ray;
	float h = max(1. - d, 0.);
	ALBEDO = teinte * (h * h * h * .55 + h * h * .12);
}
