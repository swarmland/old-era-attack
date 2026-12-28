shader_type spatial;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 float patches=texture(noise_map,p.xz*.17).r;
 float grit=texture(noise_map,p.xz*1.43).r;
 float dry=smoothstep(.003,.063,p.y+.026*(patches-.5));
 vec3 rock=mix(vec3(.28,.338,.34),vec3(.64,.574,.459),COLOR.r*.53+patches*.47);
 ALBEDO=rock*(.72+.27*dry+.33*(grit-.5));
 ROUGHNESS=mix(.23,.82,dry);
}
