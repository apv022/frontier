shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
#include "res://wind.gdshaderinc"
uniform vec4 tint:source_color;
uniform bool snow=false;
varying vec4 ink;

void vertex(){
    vec4 seed=INSTANCE_CUSTOM;
    vec3 origin=MODEL_MATRIX[3].xyz;
    vec2 crosswind=vec2(-WIND_DIR.y,WIND_DIR.x);
    float phase=seed.z*6.283185;
    float t=TIME;
    vec2 speed=WIND_DIR*(1.93+seed.w*2.44);
    vec2 xz=mod(seed.xy*32.+speed*t-origin.xz+16.,32.)-16.;
    float gust=gust_at(xz+origin.xz,t);
    float span=length(xz);
    float fade=1.-smoothstep(11.,15.8,span);
    float u=UV.x;
    float v=UV.y;
    float wing=1.-abs(u*2.-1.);
    float curl=sin(phase+t*2.4);
    float y=seed.z*7.6+.82+.67*curl;
    if(seed.w>.96){
        // Wind strokes widen at the crest, then taper down to a point.
        xz+=WIND_DIR*(u-.5)*4.3+crosswind*(.45*sin(u*3.4+phase));
        y+=.29*sin(phase+u*4.4+t*1.5)+v*.034*wing;
        ink=vec4(1.,.97,.81,fade*gust*.57*wing);
    }else{
        float roll=phase+t*(3.+seed.z*2.1);
        float flutter=sin(roll);
        xz+=crosswind*(.57*curl+v*wing*.058*cos(roll));
        xz+=WIND_DIR*((u-.5)*.23+gust*.86);
        y+=v*wing*.067*flutter+(u-.5)*.118*curl;
        if(snow){
            y=mod(seed.z*10.-t*1.46,10.)-.5+v*wing*.043;
            fade*=smoothstep(-.48,.38,y)*(1.-smoothstep(8.4,9.5,y));
        }
        bool speck=seed.w<.38;
        if(speck){
            xz-=WIND_DIR*(u-.5)*.15;
            y+=v*wing*.044;
        }
        vec3 dye=speck?vec3(1.,.95,.72):mix(tint.rgb,vec3(1.,.96,.77),.33*seed.x);
        ink=vec4(dye*(.93+.15*flutter),fade*(.60+.38*gust));
    }
    VERTEX=vec3(xz.x,y,xz.y);
    ink.a*=smoothstep(1.6,4.4,distance(origin+VERTEX,CAMERA_POSITION_WORLD));
}
void fragment(){ ALBEDO=ink.rgb; ALPHA=ink.a; }
