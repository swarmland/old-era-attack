shader_type spatial;
render_mode diffuse_burley;
#include "res://sky_light.gdshaderinc"

uniform sampler2D dye : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D tooling : hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D finish : filter_linear_mipmap_anisotropic;
uniform bool ember;

void fragment(){
 vec3 pigment=texture(dye,UV).rgb;
 vec3 detail=texture(tooling,UV).rgb;
 vec3 surface=texture(finish,UV).rgb;
 float metal=surface.b;
 float rough=clamp(surface.g,.27,.94);
 // Dye the blue-green sash and skirts, leaving the gilded relief untouched.
 float textile=smoothstep(.018,.069,min(pigment.b,pigment.g)-pigment.r)*(1.-metal);
 float value=dot(pigment,vec3(.22,.67,.11));
 vec3 banner=ember?vec3(1.87,.39,.26):vec3(.36,1.33,1.63);
 vec3 paint=mix(pigment,banner*value,textile);
 ALBEDO=paint;
 NORMAL_MAP=detail;
 NORMAL_MAP_DEPTH=.84;
 METALLIC=metal;
 ROUGHNESS=rough;
 // The valley uses a hand-lit sky with scene reflections disabled.
 // Reflect the same valley panorama as the buildings and river.
 vec2 slope=detail.xy*2.-1.;
 vec3 bevel=normalize(NORMAL+.59*(TANGENT*slope.x+BINORMAL*slope.y));
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,bevel);
 vec3 sky=sky_light(ray,2.6+rough*3.);
 vec3 bounce=mix(vec3(.22,.158,.109),sky,smoothstep(-.26,.26,ray.y));
 float rim=pow(1.-max(0.,dot(bevel,VIEW)),3.);
 EMISSION=paint*(.14+.6*metal*bounce)+bounce*(.039+.107*metal)*rim;
}
