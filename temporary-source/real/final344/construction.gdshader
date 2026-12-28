shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float course;
uniform bool laying;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D blocks_diff : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D blocks_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D planks_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D planks_nor_gl : repeat_enable,filter_linear_mipmap;
varying vec3 site;
varying vec3 face_axis;
void vertex(){
 // Keep the cap inside the plinth until the bed clears it. Once
 // the roof starts, the wall plate stays at the top of the frame.
 if(UV.x>.34 && UV.x<.36 && course>.485) VERTEX.y+=min(course,2.35)-.205;
 site=VERTEX;
 face_axis=NORMAL;
}
void fragment(){
 vec3 n=abs(face_axis);
 vec2 plane=n.y>max(n.x,n.z)?site.xz:(n.x>n.z?site.zy:site.xy);
 vec2 uv=plane*vec2(1.,-1.);
 float grain=texture(noise_map,uv*vec2(.42,1.49)).r;
 float dust=texture(noise_map,uv*3.9).r;
 float top=course+.062*(grain-.5);
 bool cap=UV.x>.34 && UV.x<.36;
 if((!cap && site.y>top) || UV.x< -.5) discard;
 vec3 pigment=COLOR.rgb;
 bool wood=COLOR.a>.55 && COLOR.a<.635;
 bool slate=COLOR.a>=.635 && COLOR.a<.69;
 bool masonry=COLOR.a>.37 && COLOR.a<.43;
 vec2 coord=uv*.29;
 vec2 bump=vec2(0.);
 if(masonry && UV.x>.24 && UV.x<.26){
  // The footing carries its own joints in the mesh.
  coord=uv*.31;
  pigment*=.39+1.54*texture(cliff_diff,coord).rgb;
  bump=texture(cliff_nor_gl,coord).rg*2.-1.;
 }else if(masonry || slate){
  if(COLOR.a<.39) coord=uv*.426;
  if(slate) coord=vec2(n.x>n.z?site.z:site.x,-site.y)*vec2(.6,.8);
  vec3 relief=texture(blocks_nor_gl,coord).rgb;
  vec3 rock=texture(blocks_diff,coord).rgb;
  pigment*=mix(.58,1.05,smoothstep(.01,.33,relief.b))*(.31+rock*1.62);
  bump=relief.rg*2.-1.;
  if(COLOR.a<.39){
   float joint=1.-smoothstep(.016,.185,relief.b);
   pigment=mix(pigment,vec3(.39,.345,.293)*(.81+.37*dust),.56*joint);
  }
  if(laying && n.y>.9 && site.y<.41){
   float sand=smoothstep(.19,.64,grain+.32*(dust-.5));
   pigment=mix(pigment,vec3(.41,.326,.239)*(.42+.78*dust),.6+.35*sand);
   bump*=.53;
  }
 }else if(wood){
  coord=(site.y>1.9?uv.yx:uv)*vec2(.39,.27);
  pigment*=.53+1.96*texture(planks_diff,coord).rgb;
  bump=texture(planks_nor_gl,coord).rg*2.-1.;
 }
 vec3 u=cross(dFdy(VERTEX),NORMAL);
 vec3 v=cross(NORMAL,dFdx(VERTEX));
 vec3 t=u*dFdx(coord.x)+v*dFdy(coord.x);
 vec3 b=u*dFdx(coord.y)+v*dFdy(coord.y);
 NORMAL=normalize(NORMAL+(t*bump.x-b*bump.y)*.72*inversesqrt(max(1.e-12,max(dot(t,t),dot(b,b)))));
 if(COLOR.a>.91) pigment=vec3(.108,.092,.078);
 pigment=mix(pigment,vec3(.73,.595,.417),.33*(1.-smoothstep(.0,.105,top-site.y)));
 float openness=(1.-.73*UV2.x)*mix(.55,1.,smoothstep(.0,.81,site.y+.34*(dust-.5)));
 ALBEDO=pigment*openness*(.71+.33*grain+.23*dust);
 ROUGHNESS=.82+.12*dust;
 AO=openness;
 EMISSION=ALBEDO*.14;
}
