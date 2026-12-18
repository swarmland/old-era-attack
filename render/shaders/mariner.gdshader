shader_type spatial;
render_mode cull_disabled;
uniform vec4 banner : source_color;
uniform sampler2D planks_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D planks_nor_gl : repeat_enable, filter_linear_mipmap;
varying vec3 p;
varying vec3 axis;

void vertex(){
 p=VERTEX;
 axis=NORMAL;
 float wave=TIME*3.2+MODEL_MATRIX[3].x+6.*p.x;
 if(UV.x>1.5) VERTEX.z+=p.x*.14*sin(wave);
 else if(UV.x>.5){
  float foot=clamp((p.y-1.18)/2.82,0.,1.);
  float wind=.091*sin(wave)+.049*sin(.63*wave+foot*3.);
  VERTEX.z+=wind*sin(PI*foot);
  VERTEX.y+=.048*cos(p.x*5.3+TIME*1.8)*(1.-foot)*max(0.,1.-abs(p.x)*.65);
 }
}

void fragment(){
 if(!FRONT_FACING) NORMAL=-NORMAL;
 vec3 dye=COLOR.rgb;
 float wet=1.-smoothstep(-.8,-.24,p.y);
 float rough=.77;
 float rim=pow(1.-clamp(abs(dot(VIEW,NORMAL)),0.,1.),3.);
 if(UV.x>.5){
  float warp=p.x*3.6+.029*sin(p.y*4.2);
  float seam=abs(fract(warp+.5)-.5);
  float aa=max(.002,fwidth(warp));
  float stitch=1.-smoothstep(.003,.019+aa,abs(seam-.041));
  float cloth=.79+.087*sin(warp*4.43)+.12*smoothstep(.0,.066+aa,seam);
  vec2 crest=abs(vec2(p.x,(p.y-2.47)*.71));
  float star=min(crest.x*2.43+crest.y,crest.y*2.43+crest.x);
  float ring=abs(length(crest)-.44);
  float edge=max(.008,fwidth(star));
  dye=mix(dye,banner.rgb,1.-smoothstep(.58,.58+edge,star));
  dye=mix(dye,vec3(.79,.49,.17),1.-smoothstep(.021,.021+edge*.45,ring));
  float nap=sin(p.x*227.)*sin(p.y*208.);
  float stain=texture(planks_diff,p.xy*.31).g;
  dye*=(cloth+.041*nap+.091*stitch)*(.86+.34*stain);
  dye*=mix(vec3(.72,.63,.51),vec3(1.),smoothstep(.96,1.62,p.y+.4*stain));
  vec3 sun=normalize(vec3(-.67,.485,.562));
  float back=max(0.,dot(mat3(INV_VIEW_MATRIX)*(-VIEW),sun));
  EMISSION=dye*(.115+.18*rim+.34*back*back);
 }else if(UV.x< -1.5 && UV.x> -2.5){
  METALLIC=.64;
  float wear=texture(planks_diff,p.xy*.89+p.z*.24).g;
  rough=.28+.29*wear;
  EMISSION=dye*(.14+.38*rim);
 }else if(UV.x<-.5 && UV.x> -1.5){
  rough=.94;
  dye*=.88+.1*sin((p.z+p.y)*99.);
 }else{
  bool deck=abs(axis.y)>.82;
  float course=deck?p.x:(p.y-.04*p.z*p.z);
  vec2 uv=vec2(p.z+p.x*.19,course)*vec2(.26,.47);
  if(UV.x< -2.5) uv=vec2(p.y,p.x+p.z)*.62;
  vec3 wood=texture(planks_diff,uv).rgb;
  vec2 relief=texture(planks_nor_gl,uv).rg*2.-1.;
  vec3 side=mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3(0.,0.,1.);
  vec3 tangent=cross(NORMAL,side);
  NORMAL=normalize(NORMAL+.41*(relief.x*cross(tangent,NORMAL)+relief.y*tangent));
  float boards=abs(fract(course*6.+.5)-.5);
  float joint=1.-smoothstep(.0,.071+fwidth(course)*3.,boards);
  dye*=.56+1.06*wood;
  if(UV.x>-.5) dye*=1.-.33*joint;
  // Tar, a tide stain and moss along the waterline.
  float algae=1.-smoothstep(.0,.19,abs(p.y+.65+.11*(wood.g-.5)));
  dye=mix(dye,dye*vec3(.54,.83,.56),algae);
  rough+=.17*(wood.r-.5);
 }
 ALBEDO=dye*(1.-wet*.54);
 ROUGHNESS=rough-wet*.45;
}
