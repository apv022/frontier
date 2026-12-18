shader_type spatial;
render_mode cull_disabled,specular_disabled,world_vertex_coords;
#include "res://wind.gdshaderinc"
uniform vec4 tint:source_color;
varying float shine;
void vertex(){
    float pulse=gust_at(VERTEX.xz,TIME);
    float flutter=sin(VERTEX.z*3.6+VERTEX.x*2.7+VERTEX.y*1.8-TIME*4.4);
    VERTEX.xz+=WIND_DIR*(pulse*.205+flutter*.047);
    VERTEX.y+=flutter*(.021+.037*pulse);
    shine=.97+.08*pulse+.03*flutter;
}
void fragment(){
    ALBEDO=tint.rgb*shine;
    EMISSION=.14*ALBEDO;
}
