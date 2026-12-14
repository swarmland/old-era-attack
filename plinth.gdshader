shader_type spatial;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform vec4 inlay : source_color;
uniform int tier;
varying vec3 point;
void vertex(){ point=VERTEX; }
void fragment(){
 vec2 p=point.xz;
 float radius=length(p);
 float angle=atan(p.y,p.x+.00001);
 float grain=texture(noise_map,p*.71).r;
 float chips=texture(noise_map,p*6.).r;
 float patina=.64+.44*grain+.16*chips;
 vec3 gold=vec3(.81,.535,.235)*patina;
 vec3 slate=vec3(.164,.214,.268)*patina;
 float metal=0.;
 if(tier==0){
  float vein=sin(25.*grain+4.*chips+p.x*13.);
  slate*=.76+.21*grain+.22*smoothstep(.75,1.,vein);
  float annulus=min(abs(radius-.82),abs(radius-1.01));
  float motif=abs(radius-.916-.052*cos(angle*16.));
  float line=min(annulus,motif);
  metal=1.-smoothstep(.006,.006+max(.01,fwidth(line)),line);
  float feet=length((abs(p)-vec2(.18,.02))*vec2(1.34,1.));
  float shadow=.22+.78*smoothstep(.04,.54,feet);
  slate*=shadow;
 }else if(tier==1){
  metal=.87;
  gold=mix(gold,inlay.rgb,.29);
 }else{
  float flute=sin(angle*48.+point.y*5.);
  slate*=.61+.26*flute;
  metal=smoothstep(.045,.064,abs(point.y));
 }
 ALBEDO=mix(slate,gold,metal);
 ROUGHNESS=.69-.36*metal;
 METALLIC=.49*metal;
 EMISSION=ALBEDO*(.07+.19*metal);
}
