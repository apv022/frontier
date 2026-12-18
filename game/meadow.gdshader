shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "res://wind.gdshaderinc"
varying float sheen;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float pulse=gust_at(p.xz,TIME);
    float ripple=sin(dot(p.xz,vec2(2.2,1.6))-TIME*6.7);
    float tip=UV.y;
    float bend=tip*(.44+.56*tip);
    float lean=.032+.31*pulse+.066*ripple;
    VERTEX.xz+=bend*(WIND_DIR*lean+vec2(-.022,.052)*ripple);
    VERTEX.y-=bend*lean*lean*.64;
    // The upper faces catch a strip of pale light as blades flatten.
    sheen=tip*(pulse*.29+ripple*.042);
    NORMAL=vec3(0.,1.,0.);
}
void fragment(){
    ALBEDO=COLOR.rgb*(.95+sheen)+vec3(.16,.14,.06)*sheen;
    EMISSION=ALBEDO*.25;
}
