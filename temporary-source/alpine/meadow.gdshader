shader_type spatial;
#include "res://sky_light.gdshaderinc"
varying vec2 p;
uniform sampler2D turf_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D turf_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D soil_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D soil_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D pavers_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D pavers_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
float noise(vec2 uv){return texture(noise_map,uv).r;}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 vec2 q=abs(p);
 float n=noise(p*.045);
 float grain=noise(p*.34);
 float fine=noise(p*1.2);
 float dust=noise(p*3.3);
 float split=noise(p*.54+vec2(.22,.24));
 float edge=(n-.5)*1.7+(grain-.5)*.57;
 float city=length((q-vec2(86.,0.))*vec2(1.,.87))-9.5;
 float dist=min(max(q.y-2.65,q.x-88.),city)+edge;
 // Preserve the physical scale across both camera projections.
 vec2 turf_uv=p*.244;
 vec2 soil_uv=p*.285;
 vec2 street_uv=p*.211+(vec2(n,grain)-.5)*.012;
 vec3 turf=texture(turf_diff,turf_uv).rgb;
 vec3 grass=turf*vec3(.71,.84,.63);
 grass*=mix(vec3(.72,.76,.67),vec3(1.16,1.19,1.01),smoothstep(.21,.82,n));
 vec3 stone=texture(pavers_diff,street_uv).rgb*vec3(1.19,1.1,.97);
 float paving=1.-smoothstep(-.95,.12,min(city+edge,dist+1.35+1.7*(n-.5)));
 vec3 earth=texture(soil_diff,soil_uv).rgb*vec3(1.28,1.12,.97);
 // Flank trails and the river use the world-space coordinates in vale.gd.
 float trail=abs(q.y-15.*(1.-smoothstep(9.,69.,q.x)));
 float fork=(1.-smoothstep(1.28,1.81,trail+edge*.49))*(1.-smoothstep(65.,69.,q.x));
 float river=length(vec2(p.x-1.45*sin(p.y*.24),min(0.,p.y+32.)));
 float shore=river+edge*.26;
 float ford=1.-smoothstep(2.9,3.35,abs(q.y-15.));
 float track=1.-smoothstep(.125,.39,abs(trail-.72+.126*(grain-.5)));
 float rut=abs(q.y-1.08+.19*(grain-.5)+.32*(n-.5));
 float wheel=(1.-smoothstep(.054,.279,rut))*(1.-smoothstep(61.,68.,q.x));
 float shoulder=smoothstep(-.30,.27,dist+.59*(fine-.5));
 float turf_weight=shoulder*(1.-fork);
 float stone_weight=(1.-shoulder)*paving;
 vec3 soil=earth*(.91+.21*split-.18*track*fork)+.084*(dust-.5);
 vec3 land=grass*turf_weight+stone*stone_weight+soil*(1.-turf_weight-stone_weight);
 land=mix(land,earth*vec3(.64,.615,.56),wheel*(.19+.33*dust));
 land=mix(land,earth*vec3(.83,.89,.88),1.-smoothstep(2.25,3.04,shore));
 float cloud=noise(p*.009+TIME*vec2(.003,.001));
 land*=mix(vec3(.77,.84,.91),vec3(1.,1.,.97),smoothstep(.21,.62,cloud));
 float ripple=noise(vec2(p.x*.18,p.y*.46+TIME*.16));
 float drift=noise(vec2(p.x*.41+sin(p.y*.88)*.075,p.y*.17+TIME*.077));
 float foam=smoothstep(.72,.84,ripple*.42+drift*.58);
 float bend=shore+.22*(drift-.5)+.07*sin(p.y*4.+TIME*1.8);
 float lace=1.-smoothstep(.01,.076,abs(bend-2.08+.1*sin(4.*TIME+drift*7.)));
 float light=pow(max(0.,1.-abs(drift-ripple)*6.),5.);
 vec3 stream=mix(vec3(.06,.218,.249),vec3(.20,.438,.416),smoothstep(.4,2.42,shore));
 stream=mix(stream,vec3(.31,.59,.52),ford*.32)+.08*(ripple-.5);
 stream=mix(stream,vec3(.87,1.,.92),min(1.,foam*.48+smoothstep(2.12,2.33,bend)*.52+lace*.47+light*.085));
 // The shelf of wet gravel remains visible through the shallows.
 vec2 shift=vec2(drift-.5,ripple-.5)*.071;
 vec3 gravel=texture(soil_diff,p*.47+shift).rgb*vec3(.66,.93,.91);
 stream=mix(stream,gravel+light*.13,smoothstep(.62,2.31,shore)*.69);
 float basin=1.-smoothstep(9.,15.,length(p-vec2(0.,-46.))+edge*2.);
 land=mix(land,earth*vec3(.53,.45,.47)+stone*.19+vec3(.15,.065,.01)*smoothstep(.61,.81,grain),basin);
 float wet=1.-smoothstep(2.29,2.46,shore);
 // Map the OpenGL tangent frame to the horizontal game plane.
 vec2 grass_n=texture(turf_nor_gl,turf_uv).rg*2.-1.;
 vec2 dirt_n=texture(soil_nor_gl,soil_uv).rg*2.-1.;
 vec2 rock_n=texture(pavers_nor_gl,street_uv).rg*2.-1.;
 vec2 slope=(grass_n*turf_weight*.55+rock_n*stone_weight*.85+dirt_n*(1.-turf_weight-stone_weight)*.71)*vec2(-1.,1.);
 vec2 waves=vec2(ripple+drift-1.,drift-ripple)*vec2(.19,.26);
 waves.y+=.047*sin(p.y*12.+TIME*2.7+ripple*4.);
 slope=mix(slope,dirt_n*.33,basin);
 slope=mix(clamp(slope,vec2(-.45),vec2(.45)),waves,wet);
 vec3 up=normalize(vec3(-slope.x,1.,-slope.y));
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float fresnel=.135+.78*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 vec3 sky=vec3(0.);
 if(wet>.001){
  sky=sky_light(ray,1.6);
  float canopy=smoothstep(.19,.36,ray.y+.09*drift);
  sky=mix(vec3(.142,.197,.15)+.119*ripple,sky,canopy);
 }
 float shine=pow(max(0.,dot(ray,normalize(vec3(-.67,.485,.562)))),245.);
 ALBEDO=mix(land*(.89+.15*n),stream*(1.-fresnel),wet);
 EMISSION=wet*(stream*.06+fresnel*sky+vec3(1.,.85,.59)*shine*.55);
 ROUGHNESS=mix(.96,.29,wet);
 SPECULAR=mix(.15,.46,wet);
}
