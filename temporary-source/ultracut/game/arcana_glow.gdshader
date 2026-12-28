shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec4 hue : source_color;
uniform int kind;
varying vec3 local;
void vertex() {
 local=VERTEX;
}
void fragment() {
 float edge=1.0-clamp(dot(NORMAL,VIEW),0.0,1.0);
 float ripple=sin(local.y*19.0-TIME*3.1+2.0*sin(6.0*local.x+TIME)+1.7*cos(7.0*local.z));
 float strand=pow(.5+.5*ripple,7.);
 if (kind==0) {
  float rim=pow(edge,2.2);
  ALBEDO=mix(hue.rgb,vec3(.63,.92,1.),rim);
  EMISSION=hue.rgb*(rim+.14*strand);
  ALPHA=.09+rim*.84+strand*.15;
 } else {
  float light=.22+.6*strand+.36*(1.-edge);
  if (kind==1) light*=.6+.4*cos(TIME*4.+local.z*4.);
  ALBEDO=mix(hue.rgb*.36,hue.rgb,light);
  EMISSION=mix(hue.rgb,vec3(1.,.83,.52),kind==2 ? strand : 0.)*light;
  ALPHA=hue.a*(kind==3 ? .1+.65*strand : 1.);
 }
}
