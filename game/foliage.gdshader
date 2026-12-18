shader_type spatial;
render_mode cull_disabled,unshaded;
#include "res://wind.gdshaderinc"
varying float shine;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float pulse=gust_at(p.xz,TIME);
    float flutter=sin(p.z*2.+p.x*3.1+p.y*2.6-TIME*4.4);
    VERTEX.xz+=WIND_DIR*(pulse*.22+flutter*.051);
    VERTEX.y+=flutter*(.03+.045*pulse);
    shine=.97+.08*pulse+.031*flutter;
}
void fragment(){ ALBEDO=COLOR.rgb*shine; }
