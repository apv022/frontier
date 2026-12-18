shader_type spatial;
render_mode specular_disabled;
uniform vec4 pose; // gait phase, stride, head dip (negative when flying), idle phase
uniform vec2 pivot; // shoulder height, neck root
uniform vec3 tint:source_color=vec3(1.);
uniform float glow;
mat2 spin(float a){
	float s=sin(a),c=cos(a);
	return mat2(vec2(c,s),vec2(-s,c));
}
void vertex(){
	float j=UV2.x;
	float gait=pose.x;
	float walk=sin(gait)*pose.y;
	float size=clamp(pivot.x*1.7,.26,1.);
	if(abs(j)==1.){
		float sweep=pose.z<-.25?-1.14:j*walk*.66;
		mat2 rot=spin(sweep);
		vec2 joint=vec2(pivot.x,UV2.y);
		VERTEX.yz=rot*(VERTEX.yz-joint)+joint;
		NORMAL.yz=rot*NORMAL.yz;
		VERTEX.y+=max(0.,j*cos(gait))*.095*pose.y*size;
	}else if(j==2.){
		mat2 rot=spin(-max(0.,pose.z)*UV2.y+.043*sin(pose.w));
		VERTEX.yz=rot*(VERTEX.yz-pivot)+pivot;
		NORMAL.yz=rot*NORMAL.yz;
		VERTEX.x+=.035*sin(pose.w*.66)*size;
	}else if(j==3.){
		VERTEX.x+=sin(pose.w*1.74)*max(VERTEX.z-.28*size,0.)*.314;
	}else if(abs(j)==4.||abs(j)==9.){
		float side=sign(j);
		vec3 shoulder=vec3(side*.148*UV2.y,pivot.x+.049*UV2.y,-.18*UV2.y);
		VERTEX-=shoulder;
		if(abs(j)==9.&&pose.z>-.25){
			mat2 fold=spin(side*1.173);
			VERTEX.xz=fold*VERTEX.xz;
			NORMAL.xz=fold*NORMAL.xz;
			mat2 tilt=spin(-side*.63);
			VERTEX.xy=tilt*VERTEX.xy;
			NORMAL.xy=tilt*NORMAL.xy;
		}else{
			mat2 flap=spin(side*(.18+sin(gait-.38*abs(VERTEX.x))*max(.25,pose.y)*.84));
			VERTEX.xy=flap*VERTEX.xy;
			NORMAL.xy=flap*NORMAL.xy;
		}
		VERTEX+=shoulder;
	}else if(j==5.||j==6.||j==7.){
		float z=VERTEX.z;
		float wave=sin(gait*.76-z*4.5);
		float amp=j==6.?.27:(j==7.?.14:.21);
		float weight=j==6.?smoothstep(-.42,.84,z):(.7+.3*smoothstep(.0,.86,z));
		VERTEX.x+=wave*amp*(.18+pose.y)*weight;
		if(j==7.){
			float phase=gait*1.63-z*8.4+3.14*step(0.,VERTEX.x);
			float toe=smoothstep(.21,.47,abs(VERTEX.x));
			VERTEX.y+=toe*max(0.,cos(phase))*.127*pose.y;
			VERTEX.z+=toe*sin(phase)*.119*pose.y;
		}
	}else if(j==11.){
		float sway=sin(.85*gait-VERTEX.z*3.7);
		VERTEX.x+=sway*(.029+.29*pose.y)*smoothstep(.38,1.68,VERTEX.z);
	}else if(j==8.){
		vec2 base=vec2(pivot.x,.44);
		mat2 r=spin(.15*sin(pose.w*1.81)-.38*glow);
		VERTEX.yz=r*(VERTEX.yz-base)+base;
		NORMAL.yz=r*NORMAL.yz;
	}
	VERTEX.y+=(.027*abs(walk)+.008*sin(pose.w))*size;
}
void fragment(){
	vec3 fur=COLOR.rgb*tint;
	ALBEDO=fur;
	EMISSION=fur*.16+glow*vec3(1.,.38,.12);
}
void light(){
	float d=dot(NORMAL,LIGHT);
	DIFFUSE_LIGHT+=(.17+.49*smoothstep(-.15,.08,d)+.34*smoothstep(.48,.60,d))*LIGHT_COLOR*ATTENUATION/3.14159;
}
