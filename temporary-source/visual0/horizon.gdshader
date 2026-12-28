shader_type sky;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
void sky(){
 float y=max(0.,EYEDIR.y);
 vec3 sun=normalize(vec3(-.60,.59,.54));
 float halo=max(0.,dot(EYEDIR,sun));
 vec3 sky=mix(vec3(.94,.816,.675),vec3(.20,.46,.71),smoothstep(-.07,.45,y));
 sky+=vec3(.34,.22,.11)*pow(halo,9.);
 vec2 p=EYEDIR.xz/(y+.095)*.032+vec2(.00075,-.0002)*TIME;
 float n=texture(noise_map,p).r*.62+texture(noise_map,2.7*p).r*.26+texture(noise_map,6.1*p).r*.12;
 float cover=smoothstep(.43,.68,n)*smoothstep(.005,.13,y);
 vec3 clouds=mix(vec3(1.,.95,.88),vec3(.66,.727,.81),smoothstep(.53,.81,n));
 sky=mix(sky,clouds,cover*.82);
 sky+=vec3(.41,.29,.17)*pow(halo,96.)+vec3(.34,.27,.19)*pow(halo,520.);
 COLOR=mix(sky,vec3(1.,.98,.89),smoothstep(.99975,.99982,halo));
}
