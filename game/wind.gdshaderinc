// A common moving pressure front for every patch, regardless of its origin.
const vec2 WIND_DIR=vec2(.931,.365);
float gust_at(vec2 xz,float t){
    float along=dot(xz,WIND_DIR);
    float across=dot(xz,vec2(-WIND_DIR.y,WIND_DIR.x));
    float curl=sin(across*.42-t*.83);
    float front=sin(along*.53-t*2.32+curl*.80);
    float swell=sin(along*.19-t*.97+across*.13);
    return smoothstep(-.54,1.23,front+.48*swell);
}
