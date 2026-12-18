shader_type spatial;
render_mode specular_disabled,world_vertex_coords;
#include "res://wind.gdshaderinc"
varying float shine;
void vertex(){
    float pulse=gust_at(VERTEX.xz,TIME);
    float flutter=sin(VERTEX.y*2.+VERTEX.x*1.86-TIME*4.3);
    VERTEX.xz+=WIND_DIR*(pulse*.182+flutter*.033);
    VERTEX.y+=pulse*.045*flutter;
    shine=.98+pulse*.066;
}
void fragment(){ ALBEDO=COLOR.rgb*shine; }
