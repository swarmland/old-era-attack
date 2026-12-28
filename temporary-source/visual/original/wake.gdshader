shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
varying vec2 point;
varying flat float age;
varying flat float drop;
void vertex(){
 vec2 q=UV*2.-1.;
 float i=UV2.x;
 age=INSTANCE_CUSTOM.x;
 drop=i;
 vec3 p=MODEL_MATRIX[3].xyz;
 if(i<.5){
  p.xz+=q*.66;
 }else{
  float k=fract(i*.618+INSTANCE_CUSTOM.y);
  float angle=i*2.4+INSTANCE_CUSTOM.y*6.;
  float t=min(1.,age/(.42+.25*k));
  vec2 dir=vec2(cos(angle),sin(angle));
  p.xz+=dir*(.114+t*(.31+.48*k));
  p.y+=4.*t*(1.-t)*(.116+.28*fract(k*7.));
  vec2 size=vec2(.028,.036+.051*abs(1.-2.*t));
  p+=mat3(INV_VIEW_MATRIX)*vec3(q*size*(1.-t*t),0.);
 }
 point=p.xz;
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float bank=abs(point.x-1.45*sin(point.y*.24));
 float fade=1.-smoothstep(1.96,2.3,bank);
 if(drop<.5){
  float r=length(q)+.015*sin(point.y*19.+point.x*11.);
  float crest=.14+.81*sqrt(age);
  float ring=1.-smoothstep(.005,.061,abs(r-crest));
  float trail=1.-smoothstep(.0,.038,abs(r-crest+.15));
  ALBEDO=vec3(.77,.98,1.);
  ALPHA=(ring*.76+trail*.35)*(1.-age)*fade;
 }else{
  ALBEDO=mix(vec3(.22,.65,.84),vec3(1.),smoothstep(-.64,.27,q.y));
  ALPHA=(1.-smoothstep(.38,1.,length(q)))*.92*fade;
 }
}
