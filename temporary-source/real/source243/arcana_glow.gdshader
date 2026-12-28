shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec4 hue : source_color;
uniform int kind;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform vec3 wake;
varying vec3 local;
void vertex() {
 local=VERTEX;
 if(kind>=2){
  float tail=max(dot(local,wake),0.);
  float warp=sin(4.*local.x+TIME*8.)*cos(local.y*6.-local.z*3.+TIME*5.);
  VERTEX*=.93+.12*warp;
  VERTEX+=wake*tail*tail*(kind==3?1.44:.64);
 }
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
 } else if(kind>=2){
  // Integrate turbulent density inside the sphere along the sightline.
  // The same advection direction drives both the core and trailing veil.
  vec3 ray=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
  float chord=max(.0,dot(ray,local));
  vec3 mid=local-ray*chord;
  float density=0.;
  float heat=0.;
  for(int i=0;i<5;i++){
   vec3 sample_at=mid+ray*(float(i)-2.)*.39*chord;
   float rear=dot(sample_at,wake);
   vec3 flow=sample_at-wake*TIME*2.4;
   vec2 uv=vec2(flow.x+.63*flow.z,flow.y-.44*flow.z);
   float eddy=texture(noise_map,uv*.072).r;
   float grit=texture(noise_map,uv*.193+eddy*.114).r;
   float fuel=1.-length(sample_at)+.88*(eddy-.5)+.49*(grit-.5)-.21*rear;
   density+=smoothstep(.16,.7,fuel);
   heat=max(heat,fuel);
  }
  heat=clamp(heat,0.,1.);
  vec3 flame=mix(vec3(.79,.052,.004),vec3(1.,.47,.041),smoothstep(.17,.71,heat));
  flame=mix(flame,vec3(1.,.95,.67),smoothstep(.68,.96,heat));
  ALBEDO=flame;
  EMISSION=flame*(.27+.56*heat);
  ALPHA=hue.a*(1.-exp(-density*chord*(kind==3?.49:1.3)));
 } else {
  float light=.22+.6*strand+.36*(1.-edge);
  light*=.6+.4*cos(TIME*4.+local.z*4.);
  ALBEDO=mix(hue.rgb*.36,hue.rgb,light);
  EMISSION=hue.rgb*light;
  ALPHA=hue.a;
 }
}
