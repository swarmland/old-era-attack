shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, cull_disabled, depth_test_disabled;
#include "res://contact_surface.gdshaderinc"

// One footprint per soldier or mount. The narrower inner lobes anchor
// the soles and hooves while the broad lobe softens the body shadow.
varying flat float mounted;
varying flat float hoof;
varying flat float boots;
varying flat float grounded;
varying vec2 plane;
varying flat vec2 extent;
uniform vec4 summits;
uniform int summit_count;
uniform float radius;
uniform float height;
#include "res://summit_profile.gdshaderinc"
void vertex(){
 mounted=INSTANCE_CUSTOM.x;
 hoof=INSTANCE_CUSTOM.y;
 boots=INSTANCE_CUSTOM.w;
 grounded=INSTANCE_CUSTOM.z;
 plane=VERTEX.xz;
 extent=hoof>0.?mix(vec2(.171,.218),vec2(.134,.221),boots):mix(vec2(.86,.77),vec2(1.08,1.59),mounted);
 VERTEX.xz*=extent;
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float y=0.;
 if(summit_count>0) y=profile(p.xz-summits.xy);
 if(summit_count>1 && y==0.) y=profile(p.xz-summits.zw);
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
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec3 offset=surface_offset(SCREEN_UV,INV_PROJECTION_MATRIX,INV_VIEW_MATRIX);
 // Account for the footprint of a pixel projected obliquely on rock.
 float margin=min(.09,fwidth(patch_world.y)*1.5);
 float receive=1.-smoothstep(.13+margin,.36+margin,abs(offset.z));
 vec2 q=abs(plane+offset.xy/extent);
 float feather=1.-smoothstep(.76,1.,dot(plane,plane));
 float body=1.-smoothstep(.0,1.,dot(q,q));
 vec2 sole=(q-mix(vec2(.185,.05),vec2(.21,.43),mounted))*vec2(4.6,3.75);
 float contact=1.-smoothstep(0.,1.,dot(sole,sole));
 ALBEDO=vec3(.084,.069,.055);
 float kernel=body*body;
 // The depth pass already shades most of the space beneath a body.
 // Keep only a faint wash there and concentrate the weight at the feet.
 float broad=mix(.065,.035,mounted)*body+mix(.12,.062,mounted)*kernel+.48*contact*(1.-mounted)*(1.-boots);
 ALPHA=receive*feather*(grounded>0.?grounded*kernel*.77:(hoof>0.?hoof*(.21*body+.58*kernel):broad));
}
