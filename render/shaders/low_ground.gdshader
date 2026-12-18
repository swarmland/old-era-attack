shader_type spatial;
render_mode unshaded;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D turf_diff : repeat_enable, filter_linear_mipmap;
uniform sampler2D soil_diff : repeat_enable, filter_linear_mipmap;
uniform sampler2D pavers_diff : repeat_enable, filter_linear_mipmap;
#include "res://render/shaders/citadel.gdshaderinc"
#include "res://render/shaders/grassland.gdshaderinc"
uniform sampler2D watershed : repeat_disable,filter_linear_mipmap;
uniform sampler2D trails : repeat_disable,filter_linear;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 q=abs(p);
 float trail_dist=4.*(1.-texture(trails,p/vec2(textureSize(trails,0))+.5).r);
 vec3 grass=texture(turf_diff,p*.244).rgb*vec3(.67,.8,.53);
 vec3 dirt=texture(soil_diff,p*.285).rgb*vec3(1.16,1.,.89);
 vec3 stone=texture(pavers_diff,p*.211).rgb;
 float fleck=texture(noise_map,p*.045).r;
 float moisture=texture(watershed,p/vec2(textureSize(trails,0))+.5).a;
 vec3 stand=grassland(moisture,fleck,texture(noise_map,p*.34).r);
 grass*=mix(mix(vec3(1.),vec3(.81,.89,1.21),stand.x),vec3(1.46,1.17,1.27),stand.y);
 float cloud=texture(noise_map,p*.009+TIME*vec2(.003,.001)).r;
 grass*=mix(vec3(.73,.83,.75),vec3(1.09,1.08,.98),smoothstep(.13,.87,fleck));
 float fork=abs(q.y-15.*(1.-smoothstep(9.,69.,q.x)));
 fork=min(fork,trail_dist*.83);
 float road=min(max(q.y-2.65,q.x-88.),length((p-(vec2(86.,0.)-city_offset)*sign(p.x))*vec2(1.,.87))-9.5);
 road+=1.51*(fleck-.5);
 float trail=abs(fork-.72+.19*(dirt.r-.5));
 float rut=abs(q.y-1.08+.34*(fleck-.5));
 dirt*=.76+.38*fleck-.21*(1.-smoothstep(.09,.33,trail));
 float basin=length(p-vec2(0.,-46.))-12.;
 vec3 land=mix(stone,dirt,smoothstep(-1.9,-.4,road));
 land=mix(land,dirt*.78,(1.-smoothstep(.08,.28,rut))*.47*(1.-smoothstep(59.,68.,q.x)));
 land=mix(land,grass,smoothstep(-.4,.4,min(basin,min(road,fork-1.6))+.44*(dirt.g-.5)));
 float bank=length(vec2(p.x-1.45*sin(p.y*.24),p.y-clamp(p.y,-32.,60.)));
 float yard_cover;
 vec3 inlay;
 land=courtyard(p,land,stone,yard_cover,inlay);
 land*=mix(vec3(.63,.71,.83),vec3(1.07,1.02,.96),smoothstep(.2,.68,cloud));
 vec2 channel=vec2(p.x-1.45*sin(p.y*.24),p.y);
 float ripple=texture(noise_map,channel*vec2(.21,.39)+vec2(.021,.24)*TIME).r;
 float shore=bank+.27*(ripple-.5)+.19*(dirt.r-.5);
 float ford=1.-smoothstep(1.25,3.35,abs(q.y-15.));
 float shelf=smoothstep(.38,2.39,shore);
 vec3 stream=mix(vec3(.046,.236,.264),dirt*vec3(.68,.92,.89),.75*shelf+.23*ford);
 stream+=vec3(.022,.087,.075)*(shelf+ford);
 stream+=.26*(ripple-.46)+.29*smoothstep(.36,.64,ripple)*(1.-smoothstep(.01,.103,abs(shore-2.09)));
 land*=mix(.68,1.,smoothstep(2.32,2.98,shore));
 ALBEDO=mix(stream,land,smoothstep(2.21,2.49,shore));
 float height=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).y;
 ALBEDO=mix(ALBEDO,stone*vec3(.61,.59,.56),1.-smoothstep(-.22,.0,height));
}
