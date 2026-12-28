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
// Trace only river pixels. Reject surfaces behind the camera and fade to
// the sky already drawn by meadow when a reflection leaves the viewport.
vec3 stream_reflection(vec3 color,vec3 p,vec3 wp,mat4 view,mat4 proj,mat4 inv_proj){
 float bank=abs(wp.x-1.45*sin(.24*wp.z));
 if(abs(wp.y)>.009 || bank>2.27 || wp.z< -32. || wp.z>60.8 || abs(wp.z)<2.78) return color;
 vec2 drift=wp.xz*vec2(5.,9.)+vec2(TIME*.29,TIME*.93);
 float wind=sin(drift.x+sin(drift.y))*.031+sin(2.61*drift.y+.83*drift.x)*.017;
 vec3 normal=normalize(mat3(view)*vec3(wind,1.,.031*sin(drift.y*1.64+drift.x*.41)));
 vec3 dir=reflect(normalize(p),normal);
 float weight=(1.-smoothstep(1.35,2.27,bank))*(.21+.48*pow(1.-abs(dot(normal,normalize(p))),2.));
 float last=.08;
 for(int i=1;i<=22;i++){
  float t=.09+float(i*i)*.052;
  vec3 sample_pos=p+dir*t;
  if(sample_pos.z>-.1) break;
  vec4 clip=proj*vec4(sample_pos,1.);
  vec2 uv=clip.xy/clip.w*.5+.5;
  vec2 edge=min(uv,1.-uv);
  float fade=smoothstep(.005,.085,min(edge.x,edge.y));
  if(fade<=0.) break;
  float gap=reconstruct(uv,inv_proj).z-sample_pos.z;
  if(gap>=0.){
   if(gap>.51+.17*t) break;
   // Bisect the segment to recover thin contacts along the bank.
   for(int j=0;j<4;j++){
    float mid=(last+t)*.5;
    vec3 q=p+dir*mid;
    clip=proj*vec4(q,1.);
    uv=clip.xy/clip.w*.5+.5;
    if(reconstruct(uv,inv_proj).z>q.z) t=mid;
    else last=mid;
   }
   vec3 reflected=textureLod(scene,uv,0.).rgb*vec3(.84,.94,.99);
   color=mix(color,reflected,fade*weight);
   break;
  }
  last=t;
 }
 return color;
}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 col=textureLod(scene,uv,0.).rgb;
 vec3 p=reconstruct(uv,INV_PROJECTION_MATRIX);
 float ortho=PROJECTION_MATRIX[3][3];
 vec2 meters=.5*vec2(PROJECTION_MATRIX[0][0],abs(PROJECTION_MATRIX[1][1]))/mix(max(-p.z,1.),1.,ortho);
 float ao=occlusion(p,uv,INV_PROJECTION_MATRIX,meters,FRAGCOORD.xy);
 if(ortho<.5) col=stream_reflection(col,p,(INV_VIEW_MATRIX*vec4(p,1.)).xyz,VIEW_MATRIX,PROJECTION_MATRIX,INV_PROJECTION_MATRIX);
 col*=1.-ao*vec3(1.,.95,.88);
 // Airlight increases toward the sun and with distance through the valley.
 vec3 sight=normalize(mat3(INV_VIEW_MATRIX)*p);
 float haze=pow(max(dot(sight,normalize(vec3(-.74,.407,.537))),0.),6.);
 float depth_weight=smoothstep(3.,58.,length(p));
 col=mix(col,vec3(1.,.822,.60),haze*depth_weight*.235*(1.-ortho));
 // Gentle highlight rolloff, cool shade and warm sunlight.
 float l=dot(col,vec3(.24,.66,.10));
 col=mix(vec3(l),col,.81);
 col*=mix(vec3(.94,1.01,1.09),vec3(1.06,1.014,.96),smoothstep(.16,.76,l));
 col=col*(1.12-.12*col);
 col=mix(col,smoothstep(vec3(-.045),vec3(1.055),col),.28);
 vec2 q=uv-.5;
 col*=1.-.49*pow(dot(q,q),1.38);
 ALBEDO=clamp(col,0.,1.);
 ALPHA=1.;
}
