shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

uniform vec3 left_ankle;
uniform vec3 right_ankle;
uniform float prone;
varying vec2 floor_point;

void vertex(){
 floor_point=VERTEX.xz*1.24;
}

// Keep a soft penumbra underneath a lifted boot. Its contact core vanishes
// first, so a planted foot stays visibly heavier than a swinging one.
float contact(vec3 foot){
 float lift=smoothstep(.09,.42,foot.y);
 vec2 delta=floor_point-foot.xz-vec2(0.,.046);
 vec2 q=delta/(vec2(.132,.235)+.13*lift);
 float core=1.-smoothstep(.03,1.,dot(q,q));
 float penumbra=1.-smoothstep(.0,.16+lift*.13,dot(delta,delta));
 return (.59*core+.27*penumbra)*(1.-.97*lift);
}

void fragment(){
 vec2 body=(floor_point-vec2(.0,.11*prone))/mix(vec2(.67,.54),vec2(.46,1.12),prone);
 float air=smoothstep(.18,1.,min(left_ankle.y,right_ankle.y));
 float base=(1.-smoothstep(.0,1.,dot(body,body)))*mix(.49,.76,prone)*(1.-.79*air);
 float pair=max(contact(left_ankle),contact(right_ankle));
 float edge=1.-smoothstep(.97,1.23,max(abs(floor_point.x),abs(floor_point.y)));
 ALBEDO=vec3(.044,.039,.055);
 ALPHA=(base+pair*(1.-base))*edge;
}
