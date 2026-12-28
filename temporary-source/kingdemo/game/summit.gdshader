shader_type spatial;
render_mode cull_disabled;
uniform float radius;
uniform float height;
uniform vec2 passages[16];
uniform int count;
varying vec3 local;

float hash(vec2 p) {
 vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float stone(vec2 p) {
 vec2 i=floor(p);
 vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() {
 float slope=max(0.,1.-dot(VERTEX.xz,VERTEX.xz)/(radius*radius));
 VERTEX.y=height*slope*slope + (hash(VERTEX.xz)-.5)*.32*slope;
 local=VERTEX;
}
void fragment() {
 float r=length(local.xz)/radius;
 if (r>=1.) discard;
 for (int i=0;i<count;i++) {
  if (distance(local.xz,passages[i])<2.3) discard;
 }
 vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 NORMAL=faceforward(n,VERTEX,n);
 vec2 p=local.xz+local.y*vec2(.52,.18);
 float strata=stone(p*1.6)+.44*stone(p*6.)+.21*stone(p*19.);
 float seams=abs(sin(local.y*7.+strata*3.));
 vec3 rock=mix(vec3(.06,.049,.061),vec3(.41,.35,.32),strata*.78);
 rock*=.7+.3*seams;
 float snow=smoothstep(.68,.97,local.y/height+.32*(strata-.8));
 ALBEDO=mix(rock,vec3(.77,.84,.90),snow);
 ALBEDO=mix(ALBEDO,vec3(.15,.22,.07)*(.6+.55*strata),smoothstep(.70,.98,r+.08*strata));
 EMISSION=vec3(1.,.39,.04)*(1.-smoothstep(.0,.048,abs(r-.935)))*.62;
 ROUGHNESS=.94;
}
