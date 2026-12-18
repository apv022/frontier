shader_type spatial;
render_mode specular_disabled;
uniform vec4 pigment : source_color;
varying vec3 local;
void vertex(){local=VERTEX;}
float grain(vec2 s){
 vec3 p=fract(vec3(s.xyx)*.1031);
 p+=dot(p,p.zxy+31.32);
 return fract((p.x+p.y)*p.z);
}
float brush(vec2 x){
 vec2 i=floor(x); vec2 f=fract(x); f=f*f*(3.-2.*f);
 return mix(mix(grain(i),grain(i+vec2(1,0)),f.x),mix(grain(i+vec2(0,1)),grain(i+1.),f.x),f.y);
}
void fragment(){
 vec2 uv=vec2(local.x+local.z*.77,local.y+local.z*.22);
 float b=brush(uv*vec2(8.,24.))*.15+brush(uv*2.)*.18;
 ALBEDO=pigment.rgb*(.79+b);
 if(pigment.r>.88 && pigment.g>.39 && pigment.b<.28) EMISSION=pigment.rgb*.22;
}
