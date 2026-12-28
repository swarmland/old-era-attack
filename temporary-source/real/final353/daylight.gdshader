shader_type spatial;
// Before transparent spell effects, world markers, and CanvasLayer controls.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
#include "res://range.gdshaderinc"
#include "res://swell.gdshaderinc"
#include "res://water_light.gdshaderinc"
uniform bool terrain_rays=true;
uniform sampler2D clouds : repeat_enable,filter_linear_mipmap;
uniform vec4 glow;
uniform vec3 glow_color;
uniform int samples=12;
uniform vec3 to_sun;
uniform int ray_steps=26;
uniform vec2 springs[20];
// Trace the same world-space displacement field as the visible peaks.
// The ray can continue past the edge of the frame or behind the camera.
vec3 mountains(vec3 base,vec3 origin,vec3 ray,vec3 eye,float fresnel){
 if(!terrain_rays || ray.y<.005 || ray.y>.91) return base;
 // Limit the expensive ray march to the actual den, including approach from sea.
 vec2 delta=vec2(0.,-57.)-origin.xz;
 float along=max(0.,dot(delta,ray.xz)/max(.01,dot(ray.xz,ray.xz)));
 if(length(delta-ray.xz*along)>25.) return base;
 // Skip empty water and approach directly to the bounding cylinder.
 float half_span=25./max(.01,length(ray.xz));
 float start=max(.12,along-half_span);
 float last=start;
 float stride=min(1.6,(along+half_span-start)/38.);
 if(origin.y+ray.y*last>30.) return base;
 for(int i=1;i<=38;i++){
  float t=start+float(i)*stride;
  vec3 at=origin+t*ray;
  if(at.y>30.) break;
  if(range_sample(at.xz).r*30.-.16>at.y){
   for(int j=0;j<5;j++){
    float mid=(last+t)*.5;
    vec3 q=origin+ray*mid;
    if(range_sample(q.xz).r*30.-.16>q.y) t=mid;
    else last=mid;
   }
   at=origin+ray*t;
   return mix(base,alpine(at,range_sample(at.xz),vec3(1.),.51,eye)*vec3(.82,.93,.96),fresnel);
  }
  last=t;
 }
 return base;
}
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
float occlusion(vec3 p,vec2 uv,mat4 inv_proj,vec2 scale,vec2 pixel,vec3 light){
 vec3 dx=dFdx(p),dy=dFdy(p);
 float reject=smoothstep(.08,.65,abs(dx.z)+abs(dy.z));
 float ortho=inv_proj[2][3]==0.?1.:0.;
 float range_fade=mix(1.-smoothstep(54.,96.,-p.z),1.,ortho);
 if(range_fade<=0. || reject>=1.) return 0.;
 vec3 normal=normalize(cross(dx,dy));
 if(normal.z<0.) normal=-normal;
 float phase=fract(52.982*fract(dot(pixel,vec2(.06711056,.00583715))))*.81;
 vec2 dir=vec2(cos(phase),sin(phase));
 // Reserve the outer third of the spiral for low sun contacts on
 // detailed views. The number of depth reads stays fixed per preset.
 float facing_sun=smoothstep(.02,.39,dot(normal,light));
 int rays=(samples>=8 && facing_sun>0.)?samples/3:0;
 int taps=samples-rays;
 float sum=0.;
 float shade=0.;
 float view_depth=max(1.,-p.z);
 vec2 parallax=light.xy+light.z*p.xy*((1.-ortho)/view_depth);
 float bias=clamp(.004+.47*(abs(dx.z)+abs(dy.z)),.006,.058);
 for(int i=0;i<12;i++){
  if(i>=samples) break;
  float t=(float(i)+1.)/float(taps);
  vec2 offset=dir*scale*(.043+(.72+.52*ortho)*t*t);
  float travel=0.;
  if(i>=taps){
   // Trace the same world-space segment under both projections.
   float step_t=(float(i-taps)+.78+.19*(phase-.405))/float(rays);
   travel=.032+(.29+.39*ortho)*step_t*step_t;
   float perspective=view_depth/max(.1,view_depth-light.z*travel);
   offset=parallax*scale*travel*mix(perspective,1.,ortho);
  }
  vec3 delta;
  if(inv_proj[3][3]==1. && inv_proj[2][3]==0.){
   // Orthographic camera. The same screen offset spans a fixed
   // distance at any depth. Only the height difference needs a lookup.
   float z=textureLod(depth,uv+offset,0.).r;
   #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
   z=z*2.-1.;
   #endif
   delta=vec3(offset*2.*vec2(inv_proj[0][0],inv_proj[1][1]),z*inv_proj[2][2]+inv_proj[3][2]-p.z);
  }else delta=reconstruct(uv+offset,inv_proj)-p;
  if(i>=taps){
   // A blocker must be in front of the ray and close enough to
   // touch the receiver. Ignore unrelated foreground silhouettes.
   float gap=delta.z-light.z*travel;
   float hit=smoothstep(bias,bias+.032,gap)*(1.-smoothstep(.14,.34,gap));
   shade=max(shade,hit*(1.-smoothstep(.09,.88,travel)));
   continue;
  }
  float r2=dot(delta,delta);
  float facing=max(0.,dot(normal,delta)*inversesqrt(.0002+r2)-.135);
  sum+=facing*max(0.,1.-r2*mix(1.72,.53,ortho));
  dir=mat2(vec2(-.737,.675),vec2(-.675,-.737))*dir;
 }
 float ambient=min(.42,.145*sum*12./float(taps));
 float direct=mix(.26,.37,ortho)*shade*facing_sun;
 return (ambient+direct*(1.-ambient))*(1.-reject)*range_fade;
}
// Trace river, spring and near-ocean pixels. Reject surfaces behind the camera and fade to
// the sky already drawn by meadow when a reflection leaves the viewport.
vec3 stream_reflection(vec3 color,vec3 p,vec3 wp,mat4 view,mat4 proj,mat4 inv_proj,mat4 inv_view,float ortho){
 float footprint=length(fwidth(wp.xz));
 bool ocean=terrain_rays && abs(wp.y+.75)<.035 && -p.z<100.;
 if(!ocean && abs(wp.y)>.048) return color;
 float bank=abs(wp.x-1.45*sin(.24*wp.z));
 bool river=abs(wp.y)<.009 && bank<2.27 && wp.z>=-32. && wp.z<60.8 && abs(wp.z)>2.78;
 bool spring=false;
 vec2 pool=vec2(0.);
 if(abs(wp.y-.04)<.006){
  for(int k=0;k<20;k++){
   if(distance(wp.xz,springs[k])<2.){spring=true;pool=wp.xz-springs[k];break;}
  }
 }
 if(!ocean && !river && !spring) return color;
 vec3 normal;
 if(ocean){
  vec3 bands;
  vec2 caustics;
  normal=mat3(view)*ocean_normal(clouds,wp.xz,TIME,true,footprint,bands,caustics);
 }else{
  vec4 flow;
  vec2 slope;
  if(spring) slope=spring_slope(clouds,pool,wp.xz-pool,TIME,footprint);
  else slope=river_slope(clouds,wp.xz,TIME,footprint,flow);
  normal=mat3(view)*normalize(vec3(slope.x,1.,slope.y));
 }
 vec3 incoming=ortho>.5?vec3(0.,0.,-1.):normalize(p);
 vec3 dir=reflect(incoming,normal);
 float weight=(spring||ocean?1.:1.-smoothstep(1.84,2.27,bank))*(.12+.83*water_reflectance(-dot(normal,incoming)));
 // A nearby reflection replaces the distant one. Trace the range only
 // for missing rays and at the edge of the screen.
 if(!ocean){
  float strength=inland_reflection(-dot(normal,incoming));
  float margin=spring?1.:1.-smoothstep(1.92,2.31,bank);
  // Bank reflections occlude skylight even when the bed is visible.
  weight=margin*min(.94,.29+1.34*strength);
 }
 // On steep wave faces the reflected ray can skim or intersect the
 // flat water plane itself. Keep the bed and horizon in that case.
 if(river) weight*=smoothstep(.012,.17,(mat3(inv_view)*dir).y);
 if(ocean) weight*=.74*(1.-smoothstep(55.,98.,-p.z));
 float hit=0.;
 vec3 reflected=vec3(0.);
 // Resolve short bank contacts first. The original quadratic spread
 // is still needed along the horizon at sea.
 float last=ocean?.08:.012;
 for(int i=1;i<=26;i++){
  if(i>ray_steps) break;
  float step_index=float(i);
  float t=ocean?.09+step_index*step_index*.052:
      .014+step_index*(.047+step_index*(.008+.00117*step_index));
  vec3 sample_pos=p+dir*t;
  if(sample_pos.z>-.1 || sample_pos.z< -150.) break;
  vec4 clip=proj*vec4(sample_pos,1.);
  vec2 uv=clip.xy/clip.w*.5+.5;
  vec2 edge=min(uv,1.-uv);
  float fade=smoothstep(.005,.085,min(edge.x,edge.y));
  if(fade<=0.) break;
  vec3 contact_point=reconstruct(uv,inv_proj);
  float contact=contact_point.z;
  float gap=contact-sample_pos.z;
  if(gap>=0.){
   // Refine before rejecting a depth jump. The first coarse
   // sample can already be behind the far edge of a reed.
   if(ocean && (gap>.51+.17*t || t<.24)) break;
   // Keep the last confirmed hit. The final midpoint may be on the
   // empty side, especially at thin silhouettes and along the bank.
   for(int j=0;j<4;j++){
    float mid=(last+t)*.5;
    vec3 q=p+dir*mid;
    clip=proj*vec4(q,1.);
    vec2 candidate=clip.xy/clip.w*.5+.5;
    vec3 candidate_point=reconstruct(candidate,inv_proj);
    float surface=candidate_point.z;
    if(surface>q.z){
     t=mid;
     uv=candidate;
     contact=surface;
     contact_point=candidate_point;
    }else last=mid;
   }
   float error=abs(contact-(p.z+dir.z*t));
   hit=fade*(1.-smoothstep(.12,.42,error))*smoothstep(1.,1.8,-contact);
   if(!ocean){
    // A ray skimming a quantised depth buffer can hit the water
    // itself. Keep only hits above the receiving plane.
    vec3 surface=(inv_view*vec4(contact_point,1.)).xyz;
    hit*=smoothstep(.003,.029,surface.y-wp.y);
    // Ripple scattering attenuates distant silhouettes more than
    // the bank at the point of contact. Keep reeds and boots sharp.
    hit*=1.-.31*smoothstep(2.1,6.1,t);
   }
   reflected=textureLod(scene,uv,0.).rgb*vec3(.78,.91,.95);
   break;
  }
  last=t;
 }
 vec3 distant=color;
 // Over the narrow river the banks mask distant terrain. A missed
 // ray should keep the diffuse sky instead of a sharp peak silhouette.
 if(!river && hit<.999) distant=mountains(color,wp,mat3(inv_view)*dir,inv_view[3].xyz,weight*.82);
 return mix(distant,mix(color,reflected,weight),hit);
}
// Approximate shafts from visible openings between branches. Limit the
// gather to sunward perspective views and fade it near screen borders.
float shafts(vec2 uv,vec3 sight,vec3 sun,float distance_m,mat4 proj,mat4 inv_proj){
 float facing=smoothstep(.59,.96,dot(sight,normalize(vec3(-.67,.485,.56))));
 if(facing<.002 || sun.z>-.16 || distance_m<2.) return 0.;
 vec4 source=proj*vec4(sun,0.);
 vec2 span=source.xy/source.w*.5+.5-uv;
 float reach=min(.42,.19/max(.01,length(span)));
 float sum=0.;
 for(int i=0;i<12;i++){
  float t=(float(i)+.5)/12.;
  vec2 sample_uv=uv+span*t*reach;
  vec2 edge=min(sample_uv,1.-sample_uv);
  float margin=min(edge.x,edge.y);
  if(margin<=0.) break;
  float gap=-reconstruct(sample_uv,inv_proj).z;
  sum+=smoothstep(32.,87.,gap)*(1.-t)*smoothstep(.0,.069,margin);
 }
 return facing*smoothstep(2.,14.,distance_m)*sum/6.;
}
// Integrate a shallow layer of mist up to the first opaque surface.
// Project through the same drifting cloud field as the meadow shadows.
vec3 valley_air(vec3 color,vec3 eye,vec3 sight,float distance_m,float haze){
 float end=min(distance_m,74.);
 if(end<4. || sight.y>.8) return color;
 float mist=0.;
 vec2 travel=TIME*vec2(.003,.001);
 for(int i=0;i<4;i++){
  vec3 q=eye+sight*(end*(float(i)+.5)*.25);
  float water=1.-smoothstep(2.,13.,abs(q.x-1.45*sin(q.z*.24)));
  float layer=1.-smoothstep(.1,3.8+water*2.,q.y);
  vec2 uv=(q.xz+q.y*vec2(1.37,-1.15))*.009+travel;
  float beam=smoothstep(.35,.73,textureLod(clouds,uv,1.5).r);
  mist+=(.22+.78*beam)*(.15+layer*(.45+water*1.24)+haze*.45);
 }
 float density=mist*.0022*(end-4.)*(1.-smoothstep(.41,.8,sight.y));
 return mix(color,vec3(.715,.816,.924)+vec3(.285,.05,-.20)*haze,clamp(density,0.,.31));
}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 col=textureLod(scene,uv,0.).rgb;
 vec3 p=reconstruct(uv,INV_PROJECTION_MATRIX);
 float ortho=PROJECTION_MATRIX[3][3];
 vec2 meters=.5*vec2(PROJECTION_MATRIX[0][0],abs(PROJECTION_MATRIX[1][1]))/mix(max(-p.z,1.),1.,ortho);
 float ao=occlusion(p,uv,INV_PROJECTION_MATRIX,meters,FRAGCOORD.xy,mat3(VIEW_MATRIX)*to_sun);
 col=stream_reflection(col,p,(INV_VIEW_MATRIX*vec4(p,1.)).xyz,VIEW_MATRIX,PROJECTION_MATRIX,INV_PROJECTION_MATRIX,INV_VIEW_MATRIX,ortho);
 col*=1.-ao*vec3(1.,.95,.88);
 // Airlight increases toward the sun and with distance through the valley.
 if(ortho>.5){
  // Use camera-space distance across the board. Keep the commander
  // markers clear by grading opaque scenery before the overlay pass.
  float distant=smoothstep(29.,71.,-p.z);
  vec3 pos=(INV_VIEW_MATRIX*vec4(p,1.)).xyz;
  float cover=textureLod(clouds,pos.xz*.009+TIME*vec2(.003,.001),2.).r;
  float air=distant*(.076+.125*cover)*(1.-smoothstep(1.,9.,pos.y));
  // Soft sky fill in open shade. Preserve occlusion around foundations
  // and feet. Apply before the transparent contacts and command overlay.
  float shade=1.-smoothstep(.072,.405,dot(col,vec3(.24,.66,.10)));
  col+=vec3(.038,.051,.066)*shade*max(0.,1.-1.84*ao);
  col=mix(col,vec3(.645,.723,.804),air);
 }
 vec3 sight=normalize(mat3(INV_VIEW_MATRIX)*p);
 float haze=pow(max(dot(sight,normalize(vec3(-.74,.407,.537))),0.),6.);
 float depth_weight=smoothstep(3.,58.,length(p));
 col=mix(col,vec3(1.,.822,.60),haze*depth_weight*.235*(1.-ortho));
 if(ortho<.5 && samples>=8) col=valley_air(col,CAMERA_POSITION_WORLD,sight,length(p),haze);
 if(ortho<.5 && samples>=12){
  float rays=shafts(uv,sight,mat3(VIEW_MATRIX)*vec3(-.67,.485,.56),length(p),PROJECTION_MATRIX,INV_PROJECTION_MATRIX);
  col=mix(col,vec3(1.,.87,.614),rays*.16);
 }
 // Blend the distant geometry and skydome through the same low mist.
 // Use a direction on a cylinder so the wisps remain stable across turns.
 if(ortho<.5 && sight.y<.115 && length(p)>62.){
  vec2 ridge=sight.xz*1.77+TIME*vec2(.0007,.00024);
  float cover=textureLod(clouds,ridge,2.).r;
  // Break up the horizontal band with altitude-dependent wisps.
  vec2 curl=vec2(sight.y*2.7,sight.y*4.6);
  float wisp=textureLod(clouds,ridge*2.14+curl+vec2(.21,.36),1.).r;
  float cloud=.58*cover+.42*wisp;
  float line=.025+.066*cloud;
  float layer=1.-smoothstep(.0,line,abs(sight.y+.021-.026*cloud));
  float scatter=layer*smoothstep(62.,153.,length(p));
  vec3 air=mix(vec3(.435,.56,.695),vec3(.882,.838,.742),cloud);
  col=mix(col,air,scatter*(.25+.57*smoothstep(.18,.81,cloud)));
 }
 // Integrate a soft sphere along the visible portion of each ray.
 // The King's orthographic rays have independent origins.
 if(glow.w>.0){
  vec3 axis=mix(normalize(p),vec3(0.,0.,-1.),ortho);
  vec3 start=vec3(p.xy*ortho,0.);
  vec3 delta=(VIEW_MATRIX*vec4(glow.xyz,1.)).xyz-start;
  float along=dot(axis,delta);
  vec3 radial=delta-axis*along;
  float spread=max(0.,1.-dot(radial,radial)/(glow.w*glow.w));
  float half_span=glow.w*sqrt(spread);
  float segment=min(length(p-start),along+half_span)-max(0.,along-half_span);
  // Above a blast most of the visible scattering sits below the
  // shoulders. Shorten the illuminated path over intervening armor.
  float foreground=1.-smoothstep(-.42,.66,length(p-start)-along);
  col+=glow_color*spread*spread*max(segment,0.)/(2.*glow.w)*(1.-.73*ortho*foreground);
 }
 // Gentle highlight rolloff, cool shade and warm sunlight.
 float l=dot(col,vec3(.24,.66,.10));
 // Lift the toe of the response in deep shade while retaining true black.
 float toe=1.-smoothstep(.0,.47,l);
 col=mix(vec3(l),col,.77);
 col+=toe*min(col,vec3(.136))*vec3(.138,.142,.154);
 col*=mix(vec3(.94,1.01,1.09),vec3(1.06,1.014,.96),smoothstep(.16,.76,l));
 col=col*(1.065-.085*col);
 col-=.042*smoothstep(vec3(.72),vec3(1.),col);
 col=mix(col,smoothstep(vec3(-.045),vec3(1.055),col),.28);
 vec2 q=uv-.5;
 col*=1.-.35*pow(dot(q,q),1.38);
 ALBEDO=clamp(col,0.,1.);
 ALPHA=1.;
}
