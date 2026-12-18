shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec4 cape_color:source_color;
uniform float speed=0.;
void vertex(){
 float t=UV.y;
 float a=sin(TIME*3.2-t*6.);
 VERTEX.z+=t*(.075*a+.22*speed);
 VERTEX.x+=t*(.08*sin(TIME*2.6-t*3.)+.08*speed);
 VERTEX.y+=t*(.04*a+.08*speed);
}
void fragment(){
 ALBEDO=COLOR.b>COLOR.r*1.6 ? cape_color.rgb*(.56+COLOR.g*.75) : COLOR.rgb;
 EMISSION=ALBEDO*.32;
}
