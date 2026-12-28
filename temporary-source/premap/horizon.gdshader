shader_type sky;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
void sky(){
 float y=max(0.,EYEDIR.y);
 vec3 sky=mix(vec3(.97,.848,.722),vec3(.18,.51,.75),smoothstep(-.07,.61,y));
 vec2 p=EYEDIR.xz/(y+.06)*.064;
 float n=texture(noise_map,p).r*.65+texture(noise_map,2.7*p).r*.26+texture(noise_map,6.1*p).r*.09;
 sky=mix(sky,vec3(1.,.96,.86),smoothstep(.51,.69,n)*smoothstep(.0,.14,y)*.62);
 COLOR=sky;
}
