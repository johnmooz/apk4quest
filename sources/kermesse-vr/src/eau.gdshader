shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec4 teinte:source_color;uniform vec4 ciel:source_color;uniform sampler2D relief:hint_normal,filter_linear_mipmap,repeat_enable;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;VERTEX.y+=sin(w.x*.35+TIME*1.1)*.035+sin(w.z*.27+TIME*.8)*.03;}
void fragment(){
 vec2 t=vec2(TIME*.016,TIME*.026);
 vec2 n=texture(relief,w.xz*.11+t).xy*2.-1.;n+=texture(relief,w.zx*.27-t*1.9).xy*2.-1.;n+=(texture(relief,w.xz*.023+t*.3).xy*2.-1.)*1.4;
 float d=length(VERTEX);float loin=clamp(26./d,.10,1.);
 vec3 N=normalize(vec3(n.x*.42*loin,1.,n.y*.42*loin));NORMAL=normalize((VIEW_MATRIX*vec4(N,0.)).xyz);
 float f=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),5.);
 float cr=clamp((n.x+n.y)*.5,0.,1.);
 ALBEDO=mix(teinte.rgb*(.75+.5*cr),ciel.rgb*.42,f*.7);ROUGHNESS=.05;METALLIC=0.;SPECULAR=.85;
}
