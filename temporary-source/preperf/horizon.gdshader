shader_type sky;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
void sky(){
 float y=max(0.,EYEDIR.y);
 vec3 sky=mix(vec3(1.,.808,.59),vec3(.14,.49,.75),smoothstep(-.048,.37,y));
 vec2 p=EYEDIR.xz/(y+.06)*.064+vec2(.0014,-.0004)*TIME;
 float n=texture(noise_map,p).r*.65+texture(noise_map,2.7*p).r*.26+texture(noise_map,6.1*p).r*.09;
 sky=mix(sky,vec3(1.,.96,.86),smoothstep(.51,.69,n)*smoothstep(.0,.14,y)*.62);
 float halo=max(0.,dot(EYEDIR,normalize(vec3(.91,.24,-.34))));
 sky+=vec3(.22,.14,.061)*pow(halo,18.)+vec3(.34,.27,.16)*pow(halo,250.);
 COLOR=mix(sky,vec3(1.,.97,.81),smoothstep(.9986,.9989,halo));
}
