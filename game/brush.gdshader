shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
varying vec3 wp;
float hash(vec2 a){
 vec3 p=fract(a.xyx*.1031);
 p+=dot(p,p.yzx+33.33);
 return fract((p.x+p.y)*p.z);
}
float wash(vec2 p){
 vec2 f=fract(p);f=f*f*(3.-2.*f);vec2 b=floor(p);
 return mix(mix(hash(b),hash(b+vec2(1.,0.)),f.x),mix(hash(b+vec2(0.,1.)),hash(b+1.),f.x),f.y);
}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=wp.xz+wp.y*.24;
 float wide=wash(p*.51);
 float bristle=wash(p*vec2(2.3,6.)+wide*3.);
 float mottled=wash(p*8.+bristle);
 float fade=1.-smoothstep(14.,72.,distance(wp,CAMERA_POSITION_WORLD));
 float shade=.85+wide*.26+(bristle*.19+mottled*.11-.14)*fade;
 ALBEDO=COLOR.rgb*shade+vec3(.032,.018,0.)*smoothstep(.53,.6,wide);
}
