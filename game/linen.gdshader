shader_type spatial;
uniform vec4 dye:source_color;
void fragment(){
 ALBEDO=dye.rgb;
 EMISSION=dye.rgb*.13;
}
void light(){
 float lambert=dot(NORMAL,LIGHT);
 float bands=.13+.53*smoothstep(-.16,.05,lambert)+.35*smoothstep(.54,.63,lambert);
 DIFFUSE_LIGHT+=bands*LIGHT_COLOR*ATTENUATION/3.14159;
 float rim=pow(1.-max(dot(NORMAL,VIEW),0.),3.);
 SPECULAR_LIGHT+=rim*vec3(.24,.13,.045)*smoothstep(-.24,.34,lambert)*ATTENUATION;
}
