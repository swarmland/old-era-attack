shader_type spatial;
varying vec2 p;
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
 float city=length((q-vec2(41.,0.))*vec2(1.,.87))-9.5;
 float dist=min(max(q.y-2.65,q.x-41.),city)+edge;
 vec3 grass=mix(vec3(.215,.34,.245),vec3(.51,.565,.315),smoothstep(.12,.9,n*.84+grain*.16));
 grass+=.14*(fine-.5)+.083*(grain-.5);
 vec2 path=p*vec2(1.38,1.94)+vec2(n,grain)*.129+vec2(grain,fine)*.051;
 path.x+=.5*mod(floor(path.y),2.)+.27*noise(vec2(floor(path.y)*.059,.2));
 vec2 b=abs(fract(path)-.5);
 float tile=1.-smoothstep(.435,.497,length(max(b-.345,vec2(0.)))+.345);
 float stain=noise(floor(path)*.131);
 vec3 stone=mix(vec3(.41,.345,.31),vec3(.83,.745,.61),.27+.46*stain+.17*grain+.13*fine);
 float age=smoothstep(.39,.67,n*.4+split*.38+dust*.22);
 stone=mix(stone,vec3(.35,.34,.28),age*.39);
 stone*=.55+.45*tile;
 stone+=vec3(.135*(dust-.5)+.155*(split-.5));
 float paving=1.-smoothstep(-.95,.12,min(city+edge,dist+1.35+1.7*(n-.5)));
 vec3 earth=vec3(.62,.46,.33)+.24*(grain-.5)+.1*(fine-.5);
 vec3 road=mix(earth,stone,paving);
 // Flank trails and the river use the world-space coordinates in vale.gd.
 float trail=abs(q.y-15.*(1.-smoothstep(9.,35.,q.x)));
 float fork=(1.-smoothstep(1.28,1.81,trail+edge*.49))*(1.-smoothstep(31.,35.,q.x));
 float river=abs(p.x-1.45*sin(p.y*.24));
 float shore=river+edge*.26;
 float ford=1.-smoothstep(2.9,3.35,abs(q.y-15.));
 float track=1.-smoothstep(.125,.39,abs(trail-.72+.126*(grain-.5)));
 float gravel=smoothstep(.62,.74,fine*.46+dust*.54);
 vec3 soil=earth*(.83+.15*split-.14*track)+.23*(dust-.5)+gravel*.14;
 float clump=smoothstep(.45,.69,split*.53+grain*.32+dust*.15);
 grass=mix(grass,vec3(.367,.341,.216),clump*.48);
 vec3 land=mix(grass,soil,fork);
 land=mix(road,land,smoothstep(-.26,.22,dist+.28*(fine-.5)));
 land=mix(land,vec3(.66,.568,.396)+.15*(grain-.5),1.-smoothstep(2.42,3.07,shore));
 float cloud=noise(p*.011+TIME*vec2(.003,.001));
 land*=mix(vec3(.77,.84,.91),vec3(1.,1.,.97),smoothstep(.21,.62,cloud));
 float ripple=noise(vec2(p.x*.18,p.y*.46+TIME*.16));
 float drift=noise(vec2(p.x*.41+sin(p.y*.88)*.075,p.y*.17+TIME*.077));
 float foam=smoothstep(.72,.84,ripple*.42+drift*.58);
 float bend=shore+.22*(drift-.5)+.07*sin(p.y*4.+TIME*1.8);
 float lace=1.-smoothstep(.01,.076,abs(bend-2.08+.1*sin(4.*TIME+drift*7.)));
 float light=pow(max(0.,1.-abs(drift-ripple)*6.),5.);
 vec3 stream=mix(vec3(.075,.31,.395),vec3(.20,.58,.54),smoothstep(.4,2.42,shore));
 stream=mix(stream,vec3(.41,.77,.72),ford*.48)+.08*(ripple-.5);
 stream=mix(stream,vec3(.87,1.,.92),min(1.,foam*.48+smoothstep(2.12,2.33,bend)*.52+lace*.47+light*.085));
 float wet=1.-smoothstep(2.29,2.46,shore);
 // Reconstruct the slope of the paving and soil in world units.
 float height=.009*fine+.027*grain+.032*tile*paving+.006*dust+.012*gravel-.041*track*fork;
 height+=clump*.034*(1.-max(paving,fork));
 vec2 dx=dFdx(p), dy=dFdy(p);
 float det=dx.x*dy.y-dx.y*dy.x;
 vec2 slope=(vec2(dy.y,-dy.x)*dFdx(height)+vec2(-dx.y,dx.x)*dFdy(height))
            *sign(det)/max(abs(det),.000001);
 vec2 waves=vec2(ripple+drift-1.,drift-ripple)*vec2(.29,.44);
 waves.y+=.047*sin(p.y*12.+TIME*2.7+ripple*4.);
 slope=mix(clamp(slope,vec2(-.45),vec2(.45)),waves,wet);
 vec3 up=normalize(vec3(-slope.x,1.,-slope.y));
 NORMAL=mat3(VIEW_MATRIX)*up;
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float fresnel=.095+.77*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 vec3 sky=mix(vec3(.89,.83,.70),vec3(.32,.58,.78),smoothstep(.08,.65,ray.y));
 float shine=pow(max(0.,dot(ray,normalize(vec3(-.60,.59,.54)))),110.);
 ALBEDO=mix(land*(.89+.15*n),stream*(1.-fresnel),wet);
 EMISSION=wet*(stream*.075+fresnel*sky+vec3(1.,.85,.59)*shine*.55);
 ROUGHNESS=mix(.96,.29,wet);
 SPECULAR=mix(.15,.46,wet);
}
