shader_type spatial;
render_mode diffuse_burley, cull_disabled;

uniform sampler2D pigment : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D alloy : filter_linear_mipmap_anisotropic;
uniform bool camera_item;
uniform bool ember;
uniform int lineage;
uniform vec3 rune : source_color;
uniform float pulse;

void vertex(){
 POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 if(camera_item) POSITION.z=mix(POSITION.z,POSITION.w,.92);
}

void fragment(){
 vec3 dye=texture(pigment,UV).rgb;
 vec2 rm=texture(alloy,UV).gb;
 NORMAL_MAP=texture(relief,UV).rgb;
 ROUGHNESS=clamp(rm.x,.18,.96);
 METALLIC=rm.y;
 // Keep the baked patina and light only the saturated crystal inlays.
 float azure=smoothstep(.06,.47,min(dye.g,dye.b)-dye.r);
 float fire=smoothstep(.32,.8,dye.r-1.45*dye.g);
 float gem=ember?fire:azure;
 vec3 tint=ember?vec3(1.,.18,.018):rune;
 if(!ember && lineage!=0) dye=mix(dye,tint,azure*.72);
 ALBEDO=dye;
 float sky=smoothstep(-.32,.5,(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL)).y);
 float edge=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),4.);
 EMISSION=dye*(.075+.42*sky*rm.y)+vec3(.13,.18,.22)*edge*rm.y;
 EMISSION+=gem*tint*(.54+.09*sin(TIME*3.)+.66*pulse);
}
