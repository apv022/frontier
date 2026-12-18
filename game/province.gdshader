shader_type spatial;
render_mode specular_disabled,cull_disabled;
#include "res://wind.gdshaderinc"
uniform float sway=0.;
varying vec3 pos;
varying float light;
void vertex(){
 pos=VERTEX;
 vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 light=.99;
 if(sway>0.){
  float pulse=gust_at(w.xz,TIME);
  VERTEX.xz+=sway*WIND_DIR*(pulse*.158+sin(w.x*2.+w.y-TIME*3.)*.027)*min(1.,VERTEX.y*.54);
  light=.95+pulse*.075;
 }
}
void fragment(){
 float wash=sin(dot(pos,vec3(11.,7.,8.))+sin(pos.y*12.))*.019+sin(pos.y*32.+pos.x*5.)*.014;
 ALBEDO=COLOR.rgb*(light+wash);
 if(COLOR.r>.87 && COLOR.g>.34 && COLOR.b<.16) EMISSION=COLOR.rgb*.32;
}
