shader_type spatial;
// Before transparent spell effects, world markers, and CanvasLayer controls.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
vec3 reconstruct(vec2 uv, mat4 inv_proj){
 float z=textureLod(depth,uv,0.).r;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 vec3 ndc=vec3(uv,z)*2.-1.;
 #else
 vec3 ndc=vec3(uv*2.-1.,z);
 #endif
 vec4 v=inv_proj*vec4(ndc,1.);
 return v.xyz/v.w;
}
float occlusion(vec3 p,vec2 uv,mat4 inv_proj,vec2 scale,vec2 pixel){
 vec3 normal=normalize(cross(dFdx(p),dFdy(p)));
 if(normal.z<0.) normal=-normal;
 float phase=fract(52.982*fract(dot(pixel,vec2(.06711056,.00583715))))*.81;
 vec2 dir=vec2(cos(phase),sin(phase));
 float sum=0.;
 for(int i=0;i<12;i++){
  float t=(float(i)+1.)/12.;
  vec2 offset=dir*scale*(.065+.92*t*t);
  vec3 delta=reconstruct(uv+offset,inv_proj)-p;
  float r2=dot(delta,delta);
  float facing=max(0.,dot(normal,delta)*inversesqrt(.0002+r2)-.135);
  sum+=facing*max(0.,1.-r2*.85);
  dir=mat2(vec2(-.737,.675),vec2(-.675,-.737))*dir;
 }
 float reject=smoothstep(.08,.65,abs(dFdx(p.z))+abs(dFdy(p.z)));
 return min(.405,.153*sum)*(1.-reject);
}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 col=textureLod(scene,uv,0.).rgb;
 vec3 p=reconstruct(uv,INV_PROJECTION_MATRIX);
 float ortho=PROJECTION_MATRIX[3][3];
 vec2 meters=.5*vec2(PROJECTION_MATRIX[0][0],abs(PROJECTION_MATRIX[1][1]))/mix(max(-p.z,1.),1.,ortho);
 float ao=occlusion(p,uv,INV_PROJECTION_MATRIX,meters,FRAGCOORD.xy);
 col*=1.-ao*vec3(1.,.95,.88);
 // Gentle highlight rolloff, cool shade and warm sunlight.
 float l=dot(col,vec3(.24,.66,.10));
 col=mix(vec3(l),col,.87);
 col*=mix(vec3(.94,1.01,1.09),vec3(1.06,1.014,.96),smoothstep(.16,.76,l));
 col=col*(1.18-.18*col);
 vec2 q=uv-.5;
 col*=1.-.49*pow(dot(q,q),1.38);
 ALBEDO=clamp(col,0.,1.);
 ALPHA=1.;
}
