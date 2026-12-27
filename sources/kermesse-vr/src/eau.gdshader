shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec4 teinte:source_color;uniform vec4 ciel:source_color;uniform sampler2D relief:hint_normal,filter_linear_mipmap,repeat_enable;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;VERTEX.y+=sin(w.x*.35+TIME*1.1)*.035+sin(w.z*.27+TIME*.8)*.03;}
void fragment(){
 vec3 n=texture(relief,w.xz*.07+vec2(TIME*.012,TIME*.02)).xyz*2.-1.;n+=texture(relief,w.xz*.19-vec2(TIME*.03,TIME*.011)).xyz*2.-1.;
 float loin=clamp(20./length(VERTEX),.08,1.);vec3 N=normalize(vec3(n.x*.8*loin,2.,n.y*.8*loin));NORMAL=normalize((VIEW_MATRIX*vec4(N,0.)).xyz);
 float f=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.);ALBEDO=mix(teinte.rgb,ciel.rgb*.55,f*.55);ROUGHNESS=.22;METALLIC=0.;SPECULAR=.35;
}
