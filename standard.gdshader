shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform vec3 dye : source_color;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying float fold;
void vertex(){
 float t=max(UV.y,0.);
 float phase=TIME*2.+dot(VERTEX.xz,vec2(.63,.37))-t*4.;
 float theta=UV.x*19.+t*sin(phase);
 fold=sin(theta)+.34*cos(theta*1.87+t*4.);
 VERTEX+=NORMAL*(.065*fold*min(1.,t*5.)+.13*t*(1.+sin(phase)));
 VERTEX.y+=t*t*.084*cos(phase*1.4);
}
void fragment(){
 vec2 pos=(UV-vec2(.5,.416))*vec2(1.,1.68);
 vec2 q=abs(pos);
 float rim=min(.5-q.x,1.7*(1.-UV.y));
 float jewel=q.x+q.y;
 float radius=length(pos);
 float angle=atan(pos.y,pos.x+.00001);
 float star=radius*(1.+.43*abs(sin(4.*angle)));
 float hem=min(abs(rim-.045),abs(jewel-.313));
 float seam=min(abs(rim-.078),abs(radius-.195));
 float trim=1.-smoothstep(.007,.007+max(.002,fwidth(hem)),hem);
 trim=max(trim,1.-smoothstep(.003,.003+max(.002,fwidth(seam)),seam));
 trim=max(trim,1.-smoothstep(.166,.17+fwidth(star),star));
 float stain=texture(noise_map,UV*vec2(1.64,2.88)).r;
 float nap=texture(noise_map,UV*vec2(16.,27.)).r;
 float age=smoothstep(.56,1.22,UV.y+.49*(stain-.5));
 vec3 wool=mix(dye,vec3(.21,.145,.083),age*.42);
 vec3 gilt=vec3(.94,.61,.224);
 if(UV.y<0.){
  trim=1.;
  gilt*=.57;
 }else{
  vec3 geometric=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
  NORMAL=normalize(mix(NORMAL,geometric*sign(dot(geometric,NORMAL)),.64));
 }
 ALBEDO=mix(wool,gilt,trim)*(.65+.13*fold+.33*stain+.26*(nap-.5));
 ROUGHNESS=.86-.49*trim;
 METALLIC=.48*trim;
}
