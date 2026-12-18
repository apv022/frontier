shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 p;
void vertex(){ p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
 vec2 q=p.xz;
 float w=sin(q.x*1.1+q.y*4.+TIME*1.1+sin(q.x*1.6+q.y*2.))+sin(q.y*8.+TIME*1.7)+sin(q.x*2.-q.y*5.+TIME);
 float shine=exp(-abs(normalize(p-CAMERA_POSITION_WORLD).x-.34)*9.);
 vec3 sea=mix(vec3(.13,.77,.73),vec3(.075,.44,.63),smoothstep(20.,85.,length(q)));
 if (!FRONT_FACING) sea=vec3(.12,.58,.66);
 ALBEDO=sea+(.09+.83*shine)*smoothstep(1.25,2.7,w)+vec3(.39,.26,.12)*shine;
}
