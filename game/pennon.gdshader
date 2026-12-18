shader_type spatial;
render_mode diffuse_lambert,specular_disabled,cull_disabled;
#include "res://wind.gdshaderinc"
uniform vec4 pigment:source_color;
uniform int sigil=0;
varying float fold;

void vertex(){
    vec3 anchor=MODEL_MATRIX[3].xyz;
    float gust=gust_at(anchor.xz,TIME);
    vec2 dir=normalize(MODEL_MATRIX[0].xz);
    float along=dot(dir,WIND_DIR);
    float across=dot(vec2(-dir.y,dir.x),WIND_DIR);
    float t=UV.y;
    float ripple=sin(TIME*4.65+anchor.x*.35-t*6.4-UV.x*3.1*along);
    float fluting=sin(11.*UV.x+TIME*2.-t*3.);
    float force=t*(.19+gust*.69);
    // The leeward cloth billows around its pole instead of clipping through it.
    float slack=along<0.?(.08+.87*UV.x):1.;
    VERTEX.x+=along*force*(.49+.15*ripple)*t*slack;
    VERTEX.z+=t*(.19*ripple+.104*fluting)+force*(.84*across+.17*ripple);
    VERTEX.y+=force*t*(.18+.075*ripple);
    fold=1.+t*(.16*fluting+.11*ripple)+.07*gust;
}

float mark(vec2 p){
    vec2 a=abs(p);
    float d=10.;
    if(sigil==0){
        // Sun and four golden rays
        d=min(length(p)-.24,max(min(a.x,a.y)+.28*max(a.x,a.y)-.15,.3-length(p)));
    }else if(sigil==1){
        // Two curving currents
        d=max(a.x-.46,abs(abs(p.y-.085*sin(7.*p.x))-.145)-.06);
    }else if(sigil==2){
        // Orchard flower with a hollow center
        float r=length(p);
        d=max(.115-r,r-.323-.098*cos(5.*atan(p.y,p.x)));
    }else if(sigil==3){
        // Split snowy summits
        d=max(abs(p.y+.24-a.x*1.32)-.105,a.x-.414);
        d=min(d,abs(length(p-vec2(0.,.195)))-.085);
    }else{
        // Three tiers of pine
        for(int i=0;i<3;i++){
            float y=p.y+.43-float(i)*.218;
            d=min(d,max(a.x-y*(.82+.19*float(i)),y-.293));
        }
        d=min(d,max(a.x-.048,abs(p.y-.365)-.104));
    }
    return d;
}

void fragment(){
    NORMAL=VIEW_MATRIX[1].xyz;
    vec3 gold=vec3(1.,.70,.28);
    vec3 thread=vec3(1.,.945,.744);
    if(UV.x<0.) {
        ALBEDO=COLOR.rgb;
    }else{
        vec2 p=(UV-vec2(.5,.46))*vec2(1.64,2.26);
        float d=mark(p);
        float aa=clamp(fwidth(d)*.6,.005,.045);
        float rim=abs(dot(abs(p),vec2(1.,.86))-.68)-.023;
        float hem=min(UV.x,1.-UV.x);
        float seam=min(hem,min(UV.y,1.-UV.y));
        vec3 base=pigment.rgb;
        base=mix(base,gold,1.-smoothstep(.016,.026,seam));
        base=mix(base,gold,.85*(1.-smoothstep(.004,.012,abs(seam-.053))));
        base=mix(base,gold,1.-smoothstep(-aa,aa,rim));
        base=mix(base,thread,1.-smoothstep(-aa,aa,d));
        ALBEDO=base*fold;
    }
    EMISSION=.33*ALBEDO;
}
