shader_type spatial;
render_mode cull_disabled;
uniform vec4 banner : source_color;
varying vec3 p;
void vertex(){
 p=VERTEX;
 float wave=TIME*3.2+MODEL_MATRIX[3].x+6.*p.x;
 if(UV.x>1.5) VERTEX.z+=p.x*.14*sin(wave);
 else if(UV.x>.5) VERTEX.z+=.079*sin(wave)*sin(PI*clamp((p.y-1.2)/2.8,0.,1.));
}
void fragment(){
 if(!FRONT_FACING) NORMAL=-NORMAL;
 vec3 dye=COLOR.rgb;
 float wet=1.-smoothstep(-.8,-.24,p.y);
 if(UV.x>.5){
  float seam=abs(fract(p.x*3.6+.5)-.5);
  float cloth=.82+.11*sin(p.x*16.+p.y*.41)+.08*smoothstep(.0,.058,seam);
  vec2 crest=abs(vec2(p.x,(p.y-2.47)*.71));
  float star=min(crest.x*2.43+crest.y,crest.y*2.43+crest.x);
  float ring=abs(length(crest)-.44);
  float edge=max(.008,fwidth(star));
  dye=mix(dye,banner.rgb,1.-smoothstep(.58,.58+edge,star));
  dye=mix(dye,vec3(.79,.49,.17),1.-smoothstep(.021,.021+edge*.45,ring));
  float nap=sin(p.x*227.)*sin(p.y*208.);
  dye*=cloth+.041*nap;
  EMISSION=dye*.13*max(0.,1.-abs(dot(VIEW,NORMAL)));
  EMISSION+=dye*.13;
 }else{
  vec3 axis=mat3(INV_VIEW_MATRIX)*NORMAL;
  float course=abs(axis.y)>.82?p.x:(p.y-.04*p.z*p.z);
  float boards=abs(fract(course*6.+.5)-.5);
  dye*=.65+.32*smoothstep(.0,.071,boards)+.06*sin(267.*course+sin(p.z*4.)+sin(12.*p.x+3.*p.z));
 }
 ALBEDO=dye*(1.-wet*.54);
 ROUGHNESS=.77-wet*.45;
}
