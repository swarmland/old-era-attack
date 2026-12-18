shader_type spatial;
render_mode diffuse_burley,cull_disabled;
#include "res://render/shaders/arc_finish.gdshaderinc"
uniform int lineage;
uniform vec3 rune : source_color;

void fragment(){
 int kind=int(UV.x+.5);
 vec3 dye=lacquer(COLOR.rgb,kind,lineage);
 float open=smoothstep(.0,.93,COLOR.a);
 float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
 float sky=smoothstep(-.3,.38,(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL)).y);
 float luster=(kind==5 || kind==11)?.0:(kind==3 || kind==14?.26:.67);
 ALBEDO=dye*(.51+.49*open);
 ROUGHNESS=mix(.75,.32,luster);
 METALLIC=luster;
 EMISSION=dye*(.1+.45*luster*sky)*open+vec3(.13,.19,.22)*rim*luster;
 if(kind==14) EMISSION+=rune*.13;
 if(kind==4) EMISSION+=rune*.83;
 if(kind==6) EMISSION+=vec3(.06,.24,.36)*sky;
 if(kind==7 || kind==8 || kind==10) EMISSION+=dye*(.55+.13*sin(TIME*4.)+.3*rim);
}
