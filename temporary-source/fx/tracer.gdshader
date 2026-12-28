shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
varying flat float age;
varying flat float flame;
void vertex(){
 age=INSTANCE_CUSTOM.x;
 flame=INSTANCE_CUSTOM.z;
 vec3 along=-MODEL_MATRIX[2].xyz;
 vec3 crosswise=normalize(cross(along,INV_VIEW_MATRIX[2].xyz)+vec3(.0001));
 vec3 pos=MODEL_MATRIX[3].xyz+along*(UV.y-.5)+crosswise*(UV.x-.5)*mix(.145,.48+2.*UV.y,flame);
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(pos,1.);
}
void fragment(){
 float d=abs(UV.x*2.-1.);
 float head=smoothstep(-.22,.11,age*1.9-UV.y);
 ALBEDO=mix(COLOR.rgb,vec3(1.),exp(-d*9.));
 ALPHA=(.27+.73*head)*(1.-age)*exp(-d*3.);
 if(flame>.5){
  float t=UV.y*36.-TIME*29.;
  float fire=sin(t+sin(t*.42)*4.)*.14+sin(t*.66)*.071;
  ALBEDO=mix(vec3(1.,.21,.014),vec3(1.,.85,.31),1.-smoothstep(.0,.58,d+fire));
  ALPHA=(1.-smoothstep(.09,.92,d+fire))*(1.-age)*(.43+.56*head);
 }
}
