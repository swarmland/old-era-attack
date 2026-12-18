shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
uniform float gait;
uniform float pivot;
varying vec2 ground;
void vertex(){
 ground=VERTEX.xz*vec2(4.6,6.1);
}
// The pads clear the floor on alternate diagonals, following wyrm.gdshader.
float pad(vec2 center){
 float diagonal=sign(center.x*center.y);
 float lift=max(0.,sin(gait)*diagonal)*abs(pivot);
 center.y+=cos(gait)*pivot*sign(center.y)*.29;
 vec2 p=(ground-center)/vec2(.83,1.06);
 return (1.-smoothstep(.13,1.19,dot(p,p)))*(.89-.67*lift);
}
void fragment(){
 vec2 d=(ground-vec2(.03,-.31))/vec2(2.52,3.61);
 float a=.74*(1.-smoothstep(.08,1.,dot(d,d)));
 a=max(a,pad(vec2(-2.086,3.58)));
 a=max(a,pad(vec2(2.234,1.88)));
 a=max(a,pad(vec2(-2.77,-1.45)));
 a=max(a,pad(vec2(2.77,-2.33)));
 vec2 tail=(ground-vec2(1.45,-4.04))/vec2(1.47,1.84);
 a=max(a,.51*(1.-smoothstep(.0,1.,dot(tail,tail))));
 ALBEDO=vec3(.046,.03,.026);
 ALPHA=a;
}
