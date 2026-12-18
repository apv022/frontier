shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "res://wind.gdshaderinc"
// Local rain around the player. World-anchored drop trajectories do not
// swim with the camera. Each streak becomes a tiny kick of spray at impact.
uniform sampler2D roof_map : filter_nearest,repeat_disable;
uniform vec2 patch_min;
uniform float storm;
uniform float wetness;
uniform float canopy;
uniform float warm;
uniform float clock;
varying vec4 ink;

void vertex(){
	vec4 seed=INSTANCE_CUSTOM;
	vec3 origin=MODEL_MATRIX[3].xyz;
	float t=clock;
	float windy=1.+1.2*storm;
	vec2 p=seed.xy*25.+WIND_DIR*windy*t*(1.73+seed.w*1.9);
	vec2 local=mod(p-origin.xz+12.5,25.)-12.5;
	vec2 here=origin.xz+local;
	vec2 cell=clamp((here-patch_min)/32.,vec2(0.),vec2(.999));
	float floor_y=textureLod(roof_map,cell,0.).r;
	float cycle=fract(seed.z+t*(.98+seed.w*.31+storm*.25));
	float level=origin.y+11.-cycle*17.;
	float speed=.52+.37*seed.w+.43*storm;
	float v=UV.y;
	float spread=UV.x-.5;
	float r=length(local);
	float fade=(1.-smoothstep(10.,12.5,r))*(1.-canopy*(1.-smoothstep(1.6,3.8,r)));
	float range_to=distance(CAMERA_POSITION_WORLD,vec3(here.x,level,here.y));
	fade*=smoothstep(1.25,3.25,range_to)*(1.-smoothstep(16.,23.,range_to));
	fade*=.33+.42*seed.z;
	vec3 side=INV_VIEW_MATRIX[0].xyz;
	float width=.023+.013*seed.z+.008*storm;
	float distance_to_floor=level-floor_y;
	vec3 color=mix(vec3(.48,.66,.88),vec3(.87,.95,1.),warm);
	if(distance_to_floor>0.){
		local-=WIND_DIR*v*speed*.19*windy;
		VERTEX=vec3(local.x,level-origin.y+v*speed,local.y)+side*spread*width;
		fade*=1.-.68*v;
	}else{
		float impact=clamp(-distance_to_floor*.48,0.,1.);
		float angle=seed.w*6.283185;
		vec2 direction=vec2(cos(angle),sin(angle));
		local+=direction*(impact*spread*.35);
		float height=.045+sin(impact*3.14159)*v*.125;
		VERTEX=vec3(local.x,floor_y-origin.y+height,local.y);
		fade*=1.-smoothstep(.16,.95,impact);
	}
	ink=vec4(color,fade*wetness);
}
void fragment(){ALBEDO=ink.rgb; ALPHA=ink.a;}
