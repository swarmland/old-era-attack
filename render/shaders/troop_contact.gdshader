shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_disabled, depth_test_disabled;
#include "res://render/shaders/contact_surface.gdshaderinc"

// One footprint per soldier or mount. The narrower inner lobes anchor
// the soles and hooves while the broad lobe softens the body shadow.
varying flat float mounted;
varying flat float hoof;
varying flat float boots;
varying flat float grounded;
varying vec2 plane;
varying flat vec2 extent;
uniform sampler2D ledge : repeat_disable,filter_linear;
uniform bool has_ledges=false;
uniform vec4 summits;
uniform vec3 sun_ray;
varying flat vec2 cast_direction;
uniform int summit_count;
uniform float radius;
uniform float height;
#include "res://render/shaders/summit_profile.gdshaderinc"
void vertex(){
 mounted=INSTANCE_CUSTOM.x;
 hoof=INSTANCE_CUSTOM.y;
 boots=INSTANCE_CUSTOM.w;
 grounded=INSTANCE_CUSTOM.z;
 plane=VERTEX.xz;
 extent=hoof>0.?vec2(MODEL_MATRIX[3].y>.04?.5:.34):mix(vec2(.86,.77),vec2(1.08,1.59),mounted);
 VERTEX.xz*=extent;
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float y=0.;
 if(summit_count>0) y=profile(p.xz-summits.xy);
 if(summit_count>1 && y==0.) y=profile(p.xz-summits.zw);
 // Let the broad shadow climb over a shelf instead of rejecting
 // its top as a shin. Feet already carry exact triangle support.
 if(has_ledges && hoof==0. && y>0.){
  vec2 d=p.xz-summits.xy;
  if(dot(d,d)>=radius*radius) d=p.xz-summits.zw;
  y+=.5*textureLod(ledge,d/(2.*radius)+.5,0.).a;
 }
 // Hoof origins already include the top of any protruding stone.
 // Follow the local slope around that centre and fade at the edge.
 if(hoof>0. && summit_count>0){
  vec3 anchor=MODEL_MATRIX[3].xyz;
  float centre=profile(anchor.xz-summits.xy);
  if(summit_count>1 && centre==0.) centre=profile(anchor.xz-summits.zw);
  y+=max(0.,anchor.y-centre);
 }
 p.y=y+(hoof>0.?.021:.032);
 patch_world=p;
 patch_right=MODEL_MATRIX[0].xyz/max(.001,dot(MODEL_MATRIX[0].xyz,MODEL_MATRIX[0].xyz));
 patch_forward=MODEL_MATRIX[2].xyz/max(.001,dot(MODEL_MATRIX[2].xyz,MODEL_MATRIX[2].xyz));
 cast_direction=normalize(vec2(dot(sun_ray,patch_right),dot(sun_ray,patch_forward))+vec2(.00001));
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec3 offset=surface_offset(SCREEN_UV,INV_PROJECTION_MATRIX,INV_VIEW_MATRIX);
 // Account for the footprint of a pixel projected obliquely on rock.
 float margin=min(.09,fwidth(patch_world.y)*1.5);
 // On a slope the camera often sees the lower leg in front of the
 // receiving surface. Reject elevated pixels before they darken the shin.
 float elevated=step(.04,patch_world.y);
 float receive=1.-smoothstep(.13+margin,.36+margin,abs(offset.z));
 receive*=1.-elevated*smoothstep(.038+margin,.157+margin,offset.z);
 vec2 q=abs(plane+offset.xy/extent);
 float feather=1.-smoothstep(.76,1.,dot(plane,plane));
 float body=1.-smoothstep(.0,1.,dot(q,q));
 vec2 sole=(q-mix(vec2(.185,.05),vec2(.21,.43),mounted))*vec2(4.6,3.75);
 float contact=1.-smoothstep(0.,1.,dot(sole,sole));
 ALBEDO=vec3(.065,.062,.058);
 float kernel=body*body;
 // A torso blocks a wedge of sky beyond the feet. Shift the soft
 // penumbra down-sun while keeping the core under the planted legs.
 float broad=mix(.105,.134,mounted)*body+mix(.18,.186,mounted)*kernel+.48*contact*(1.-mounted)*(1.-boots);
 // The chest and hindquarters cast separate lobes under the barrel.
 // Preserve the lighter space between the legs on a steep bank.
 vec2 barrel=(q-vec2(.0,.39))*vec2(1.57,2.17);
 float mass=1.-smoothstep(.0,1.,dot(barrel,barrel));
 broad+=mounted*mass*.122;
 // The uphill side already occludes most of the sky below a mount.
 // Separate the hoofprints instead of filling the whole bank.
 broad*=1.-.23*mounted*elevated;
 // The command view often resolves a whole hoof to a single pixel.
 // Keep a soft shadow across the footprint of the body in that view.
 if(PROJECTION_MATRIX[3][3]>.5){
  // Retain the sharp near-foot shading, but keep the diffuse patch
  // inside the ribcage and fade it towards the tail and muzzle.
  float inside=1.-smoothstep(.11,.71,2.25*q.x*q.x+q.y*q.y);
  broad*=.68+.45*inside;
 }
 vec2 reach_xy=plane*extent+offset.xy-cast_direction*mix(.21,.28,mounted);
 vec2 pen=reach_xy/mix(vec2(.56,.51),vec2(.72,1.21),mounted);
 float cover=1.-smoothstep(.035,1.,dot(pen,pen));
 broad+=cover*mix(.26,.21,mounted)*(1.-broad);
 float opacity=grounded>0.?grounded*kernel*.77:broad*(1.+.15*elevated);
 if(hoof>0.){
  // A short directional penumbra reaches beyond the sharp contact.
  // The main cascades supply the longer shadow of the leg and body.
  vec2 d=plane*extent+offset.xy;
  vec2 shoe=d/mix(vec2(.099,.134),vec2(.075,.136),boots);
  // The ball of a boot carries the contact through toe-off. Keep the
  // dark core narrow and spread the heel shadow along the sole.
  shoe.y*=1.-.38*boots*elevated;
  // At grazing angles a sole can obscure the entire patch. Retain
  // the soft penumbra just beyond the edge of the visible boot.
  float grazing=1.-smoothstep(.06,.33,abs(dot(normalize(INV_VIEW_MATRIX[3].xyz-patch_world),vec3(0.,1.,0.))));
  float low_boot=boots*elevated*grazing;
  shoe.x*=1.-.3*low_boot;
  // Give loaded shoes a distinct contact band beyond the toe, even
  // when the barrel is already in shade on the reverse slope.
  shoe*=1.-elevated*mix(.12,.09,boots);
  float pressure=1.-smoothstep(.0,1.25,dot(shoe,shoe));
  float along=dot(d,cast_direction);
  // Estimate where the sun ray meets the slope from the change in
  // patch height across the footprint. A downhill shadow is longer.
  float dx=dFdx(d.x), dz=dFdx(d.y);
  float ex=dFdy(d.x), ez=dFdy(d.y);
  float det=dx*ez-ex*dz;
  vec2 rise=vec2(ez,-ex)*dFdx(patch_world.y)+vec2(-dz,dx)*dFdy(patch_world.y);
  vec2 gradient=rise*sign(det)/max(.0000001,abs(det));
  float slope=dot(gradient,cast_direction);
  // Project the sampled surface back onto the tangent plane. On a
  // downhill view the same depth difference can mean exposed leather
  // or a patch of ground several centimetres closer to the camera.
  // Use the local grade for both horseshoes and boots.
  if(elevated>.5){
   float above=offset.z-dot(gradient,offset.xy);
   receive*=1.-smoothstep(.012+margin*.4,.064+margin*.6,above);
  }
  // The lower leg shades a longer strip of rock on the downhill side.
  float reach=clamp((.19+.095*elevated)/max(.21,-sun_ray.y+.86*slope),.14,.46);
  float bank=(1.-boots)*smoothstep(.015,.37,dot(gradient,gradient));
  reach*=1.-.16*bank;
  float t=clamp(along/reach,0.,1.);
  vec2 lateral=d-cast_direction*(reach*t);
  float softness=mix(.08,.118+.061*elevated,t)*(1.-.32*bank);
  float penumbra=(1.-smoothstep(.017,softness,length(lateral)))*(1.-smoothstep(.1,1.,t));
  vec2 surround=d/mix(vec2(.236,.271),vec2(.211,.253),boots);
  surround*=1.-.38*low_boot-.072*elevated;
  float occlusion=1.-smoothstep(.0,1.,dot(surround,surround));
  // A planted hoof shades the shallow joints around a broken slab.
  float spread=elevated*(1.-boots);
  float heel=boots*elevated*(1.-smoothstep(.02,.21,abs(d.x)))*(1.-smoothstep(.08,.32,abs(d.y)));
  // Two boot patches overlap the body occlusion on a bank. Keep
  // pressure at the sole but let rock detail through the outer wash.
  float boot_bank=boots*elevated;
  occlusion*=1.-.11*boot_bank;
  penumbra*=1.-.26*boot_bank;
  opacity=hoof*(.13*heel+(.31+.17*elevated-.09*bank)*occlusion+(.83-.22*boot_bank)*pressure+(.54+.1*spread-.27*bank)*penumbra);
 }
 ALPHA=receive*feather*min(.89,opacity);
}
