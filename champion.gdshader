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
 // Reduce distant specular crawl on engraved edges. Work in UV
 // normal space so silhouette discontinuities do not flatten all metal.
 vec3 dx=dFdx(detail),dy=dFdy(detail);
 float variance=min(.18,(dot(dx,dx)+dot(dy,dy))*.43);
 float metal=surface.b;
 float rough=clamp(surface.g,.27,.94);
 // Dye the blue-green sash and skirts, leaving the gilded relief untouched.
 float textile=smoothstep(.018,.069,min(pigment.b,pigment.g)-pigment.r)*(1.-metal);
 float value=dot(pigment,vec3(.22,.67,.11));
 vec3 banner=ember?vec3(1.87,.39,.26):vec3(.36,1.33,1.63);
 vec3 paint=mix(pigment,banner*value,textile);
 // Short-range visibility baked against the assembled armor and clothing.
 // Retain soft sky fill under visors. Occlude bounce more than direct sun.
 float openness=clamp(COLOR.r,0.,1.);
 float cavity=1.-openness;
 ALBEDO=paint*(1.-.36*cavity);
 AO=.35+.65*openness;
 AO_LIGHT_AFFECT=.14;
 NORMAL_MAP=detail;
 NORMAL_MAP_DEPTH=.84-variance;
 METALLIC=metal;
 ROUGHNESS=min(.98,rough+.09*cavity+variance);
 // The valley uses a hand-lit sky with scene reflections disabled.
 // Reflect the same valley panorama as the buildings and river.
 vec2 slope=detail.xy*2.-1.;
 vec3 bevel=normalize(NORMAL+.59*(TANGENT*slope.x+BINORMAL*slope.y));
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,bevel);
 vec3 sky=sky_light(ray,2.6+rough*3.);
 vec3 bounce=mix(vec3(.22,.158,.109),sky,smoothstep(-.26,.26,ray.y));
 float rim=pow(1.-clamp(dot(bevel,VIEW),0.,1.),3.);
 // Cloth catches a broad grazing highlight, polished metal a sharper one.
 float nap=smoothstep(.54,.88,rough)*(1.-metal)*rim;
 vec3 sky_fill=paint*(.12+.64*metal*bounce)+bounce*(.035+.13*metal)*rim;
 vec3 world_normal=mat3(INV_VIEW_MATRIX)*bevel;
 float horizon=1.-abs(world_normal.y);
 vec3 wrap=vec3(.15,.186,.225)*horizon+vec3(.147,.093,.057)*max(0.,-world_normal.y);
 sky_fill+=paint*wrap*(1.-.74*metal);
 EMISSION=(sky_fill+sqrt(max(paint,vec3(0.)))*nap*.19)*(.24+.76*openness);
}
