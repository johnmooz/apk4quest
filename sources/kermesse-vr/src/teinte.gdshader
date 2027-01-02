shader_type spatial;
// Étalonnage dans le casque : un voile qui multiplie les couleurs, sans copie d'image (l'affichage stéréo ne supporte pas la passe finale)
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, ambient_light_disabled;
uniform vec3 gain = vec3(1.);
void vertex() { POSITION = vec4(VERTEX.xy * 2., .5, 1.); }
void fragment() { ALBEDO = gain; }
