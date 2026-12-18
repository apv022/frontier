shader_type sky;
uniform float daylight=1.;
uniform float solar_angle=.524;
uniform float overcast=0.;
float hash(vec2 p) {
 vec3 v=fract(vec3(p.xyx)*.1031);
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float noise2(vec2 p){
 vec2 a=floor(p),b=fract(p);
 b=b*b*(3.-2.*b);
 return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+1.),b.x),b.y);
}
float cloud(vec2 p){
 float n=0.;
 float w=.55;
 for(int i=0;i<4;i++){
 n+=w*noise2(p);
 p=mat2(vec2(1.71,1.2),vec2(-1.2,1.71))*p;
 w*=.49;
 }
 return n;
}
void sky(){
 vec3 d=EYEDIR;
 float h=max(d.y,.0);
 float sun=distance(d,normalize(vec3(.43*cos(solar_angle),.12+.54*abs(sin(solar_angle)),-1.)));
 vec3 base=mix(vec3(1.,.82,.62),vec3(.245,.68,.87),smoothstep(.02,.53,h));
 base=mix(base,vec3(.055,.32,.68),smoothstep(.38,1.,h));
 vec2 p=d.xz/(h+.08)*2.1+vec2(12.3,40.1)-TIME*vec2(.019,.007);
 float n=cloud(p);
 float bright=cloud(p+vec2(.035,-.09));
 vec3 c=mix(vec3(.76,.78,.86),vec3(1.,.96,.82),smoothstep(-.05,.055,n-bright+.02));
 base=mix(base,c,smoothstep(.49,.54,n)*smoothstep(.025,.15,h));
 base+=vec3(.45,.245,.088)*exp(-sun*4.3)+vec3(.31,.24,.13)*exp(-sun*13.);
 float disk=1.-smoothstep(.037,.041,sun);
 vec3 dusk=mix(vec3(.94,.42,.27),vec3(.24,.18,.38),smoothstep(.02,.48,h));
 base=mix(base,dusk,.66*(1.-smoothstep(.0,.33,abs(sin(solar_angle)))));
 vec2 cell=d.xz/(.25+h)*226.;
 float stars=smoothstep(.993,1.,hash(floor(cell)))*(1.-smoothstep(.01,.21,length(fract(cell)-.5)))*smoothstep(.06,.4,h);
 vec3 night=mix(vec3(.29,.38,.54),vec3(.045,.093,.21),smoothstep(.0,.6,h));
 night+=vec3(.69,.79,1.)*(stars+exp(-sun*14.)*.39+disk);
 night=mix(night,vec3(.18,.24,.36),smoothstep(.49,.57,n)*smoothstep(.025,.15,h)*.77);
 base=mix(night,mix(base,vec3(1.5,1.5,1.35),disk),daylight);
 vec3 storm=mix(vec3(.16,.21,.31),vec3(.65,.73,.77),.27*n+.51*daylight-.21*h);
 COLOR=mix(base,storm,overcast);
}
