shader_type spatial;
render_mode diffuse_burley;
#include "res://render/shaders/sky_light.gdshaderinc"

uniform sampler2D dye : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D tooling : hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D finish : filter_linear_mipmap_anisotropic;
uniform bool ember;
uniform int livery=0;
uniform vec3 coat=vec3(0.);

uniform bool hero;
uniform bool portrait;
uniform bool weathered;
uniform bool freckles;
uniform bool orc;
uniform vec3 iris : source_color;
uniform vec3 cloth : source_color;
uniform vec3 alloy : source_color;

// Stable in rest space, including across UV seams.
float grain(vec2 cell){
 vec3 h=fract(cell.xyx*vec3(.1031,.1030,.0973));
 h+=dot(h,h.yzx+33.33);
 return fract((h.x+h.y)*h.z);
}

float complexion(vec2 face,float pixel,vec3 pigment,inout vec3 paint,inout float rough){
 vec2 side=vec2(abs(face.x),face.y);
 vec2 eye=side-vec2(1.,0.);
 float socket=1.-smoothstep(.16,.63,length(eye*vec2(.79,1.25)));
 float cheek=1.-smoothstep(.13,.93,length((side-vec2(1.24,-.59))*vec2(.84,1.25)));
 float nose=1.-smoothstep(.06,.51,length(side-vec2(0.,-.8)));
 float skin=smoothstep(.005,.11,pigment.r-pigment.b)*(1.-smoothstep(.21,.46,pigment.r-pigment.g));
 float close_up=1.-smoothstep(.045,.22,pixel);
 float pores=grain(floor(face*23.))-.5;
 float relief=pores*(1.-smoothstep(.012,.048,pixel));
 vec3 flush=orc?vec3(.98,.91,.84):vec3(1.012,.934,.91);
 paint*=mix(vec3(1.),flush,skin*(cheek+.84*nose));
 paint*=1.+skin*(relief*.125-.15*socket);
 if(freckles){
  vec2 cell=face*10.;
  float seed=grain(floor(cell));
  float spot=1.-smoothstep(.075,.285,length(fract(cell)-vec2(.24+1.9*(seed-.75),.25+.5*grain(floor(cell)+17.))));
  paint*=1.-.31*spot*step(.75,seed)*skin*(cheek+nose)*close_up;
 }
 rough=mix(rough,.59-.105*nose+relief*.16,skin*.78);
 // Keep the sculpted eyelids and painted whites. Tint the existing iris
 // inside the lid opening and leave one small reflection on the cornea.
 float radius=weathered?.155:.184;
 float opening=1.-smoothstep(.68,1.15,length(eye*vec2(.47,1.))/radius);
 float disc=opening*(1.-smoothstep(radius-.025,radius+.022,length(eye)));
 float pupil=smoothstep(.055,.105,length(eye));
 vec3 tint=vec3(.038)+iris*pupil*(.56-eye.y*1.4);
 paint=mix(paint,tint,disc*close_up*(weathered?.62:.76));
 vec2 glint=vec2(eye.x*sign(face.x),eye.y)-vec2(-.052,.04);
 paint+=vec3(.65,.71,.8)*(1.-smoothstep(.012,.053+.2*pixel,length(glint)))*close_up;
 return skin;
}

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
 float enamel=0.;
 if(livery>0){
  // Wool takes uneven dye. Preserve heraldry and skin while varying
  // the shade of the tunic and the patina on each suit of armour.
  vec3 wool=ember?vec3(2.53,.27,.17):vec3(.27,1.61,2.18);
  vec3 steel=vec3(.89,1.,1.14);
  float polish=.64;
  if(livery==2){
   wool=ember?vec3(1.34,.14,.17):vec3(.23,.75,1.39);
   steel=vec3(.36,.44,.54);
   polish=.41;
  }else if(livery==3){
   wool=ember?vec3(1.91,.48,.23):vec3(.29,1.21,1.72);
   steel=vec3(1.12,.91,.69);
   polish=.54;
  }else if(livery==4){
   wool=ember?vec3(2.12,.21,.32):vec3(.49,1.12,1.95);
   steel=vec3(1.31,1.28,1.22);
   polish=.86;
  }
  paint=mix(pigment,wool*value,textile);
  paint*=mix(vec3(1.),steel,metal);
  rough=mix(rough,.28+.21*(1.-polish),metal*.77);
  // The lower tunic crosses are woven into the same cloth. Vary
  // the faded thread and mud line using bind height, across UV seams.
  if(COLOR.a<.99){
   float fleck=.19*(detail.x-detail.y)+.14*(rough-.52);
   float height=COLOR.a+fleck;
   float thread=smoothstep(.24,.61,min(pigment.r,min(pigment.g,pigment.b)))*(1.-metal);
   float hem=1.-smoothstep(.78,.99,COLOR.a);
   vec3 trim=vec3(.83,.74,.57);
   if(livery==2) trim=vec3(.42,.248,.098);
   if(livery==3) trim=vec3(.42,.52,.56);
   if(livery==4) trim=vec3(.67,.47,.24);
   paint=mix(paint,trim*value,.66*thread*hem);
   float dirt=1.-smoothstep(.07,.62+.33*(1.-polish),height);
   vec3 soil=vec3(.16,.112,.072)*(.49+.54*surface.g+.48*detail.g);
   paint=mix(paint,soil,(.24+.52*(1.-polish))*dirt*(1.-.55*thread));
   rough=mix(rough,.88,dirt);
  }
  if(PROJECTION_MATRIX[3][3]>.5){
   // Lacquer over the crown and upper arm. Filter the narrow brass
   // edging away at distance while retaining the wider field of color.
   float x=abs(COLOR.g-.5);
   float y=COLOR.b+1.1;
   float crown=max(x-.069,1.933-y);
   float shoulder=max(abs(x-.296)-.078,abs(y-1.611)-.071);
   float edge=min(crown,shoulder);
   float filter_width=clamp(fwidth(edge),.004,.055);
   float field=1.-smoothstep(-filter_width,filter_width,edge);
   float brass=(1.-smoothstep(.003,.007+filter_width,abs(edge)))*min(1.,.009/filter_width);
   enamel=field*smoothstep(.2,.76,metal);
   vec3 lacquer=ember?vec3(.46,.029,.014):vec3(.012,.17,.31);
   paint=mix(paint,lacquer*(.63+1.4*value),enamel);
   paint=mix(paint,vec3(.58,.35,.105),brass*metal);
   rough=mix(rough,.38,enamel);
   metal*=1.-.74*enamel;
  }
 }
 if(coat.r>0.){
  // The coronet picks up dry earth, fading into short hair over
  // the fetlock. Keep the bearing edge of each hoof dark.
  float chestnut=smoothstep(.08,.36,(pigment.r-pigment.b)/max(.025,pigment.r));
  float fur=COLOR.g*chestnut*(1.-metal)*(1.-textile);
  float pale=step(1.5,coat.r);
  vec3 hair=mix(pigment,value*vec3(1.14,1.06,1.),pale*.94)*coat;
  paint=mix(paint,hair,fur);
  vec3 cream=vec3(1.,.94,.84)*(.24+value*.91);
  paint=mix(paint,cream,COLOR.b*step(1.26,coat.r)*(1.-metal)*.8);
  float dirt_height=COLOR.a+.085*(detail.x-detail.y)+.048*(rough-.6);
  float dust=(1.-smoothstep(.11,.51,dirt_height))*smoothstep(.008,.089,COLOR.a);
  float horn=1.-smoothstep(.092,.154,COLOR.a);
  vec3 silt=vec3(.224,.153,.096)*(.62+.76*rough+.34*detail.y);
  paint=mix(paint,silt,dust*(.095+.22*horn));
  rough=mix(rough,.82,dust);
  // Rougher winter hair softens the broad plastic highlight on the flank.
  rough=mix(rough,.69,fur*.78);
  paint*=1.-.12*fur;
 }
 float pixel=length(fwidth(UV2));
 float skin=0.;
 if(hero){
  // Keep a faction band around the waist and personalize the mantle.
  float mantle=portrait?smoothstep(.625,.745,COLOR.g):0.;
  float fabric=max(textile,.62*smoothstep(.54,.8,rough)*(1.-metal)
                    *(1.-smoothstep(.23,.45,value))*(1.-smoothstep(.74,.83,COLOR.g)));
  vec3 thread=cloth/max(.23,dot(cloth,vec3(.22,.67,.11)));
  paint=mix(paint,thread*value,fabric*mantle*.88);
  paint*=mix(vec3(1.),alloy,metal*.52);
  if(!portrait && COLOR.g>.78 && pigment.r>pigment.g*1.6){
   paint=mix(paint,thread*value,.68);
  }
  // Fine fibers catch light at different angles. Filter at the texel
  // footprint so the weave disappears as the camera pulls away.
  vec2 weave=UV*1024.;
  float fibers=sin(weave.x*TAU)*sin(weave.y*TAU);
  float thread_detail=fabric*(1.-smoothstep(.18,.55,length(fwidth(weave))));
  rough=clamp(rough+thread_detail*fibers*.072,.27,.94);
  paint*=1.+thread_detail*fibers*.055;
  float mask=COLOR.b*(1.-smoothstep(1.65,2.37,length(UV2*vec2(1.,.74))))*(1.-metal);
  if(portrait && mask>.001){
   vec3 head=paint;
   float sheen=rough;
   skin=complexion(UV2,pixel,pigment,head,sheen)*mask;
   paint=mix(paint,head,mask);
   rough=mix(rough,sheen,mask);
  }
 }
 // Short-range visibility baked against the assembled armor and clothing.
 // Retain soft sky fill under visors. Occlude bounce more than direct sun.
 float openness=clamp(COLOR.r,0.,1.);
 float cavity=1.-openness;
 ALBEDO=paint*(1.-.36*cavity);
 AO=.35+.65*openness;
 AO_LIGHT_AFFECT=.14;
 NORMAL_MAP=detail;
 NORMAL_MAP_DEPTH=.84-variance-.26*skin;
 SPECULAR=.5-.21*skin;
 METALLIC=metal;
 ROUGHNESS=min(.98,rough+.09*cavity+variance);
 // The valley uses a hand-lit sky with scene reflections disabled.
 // Reflect the same valley panorama as the buildings and river.
 vec2 slope=detail.xy*2.-1.;
 vec3 bevel=normalize(NORMAL+(.59-.2*skin)*(TANGENT*slope.x+BINORMAL*slope.y));
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,bevel);
 vec3 sky=sky_light(ray,2.6+rough*3.);
 vec3 bounce=mix(vec3(.22,.158,.109),sky,smoothstep(-.26,.26,ray.y));
 float rim=pow(1.-clamp(dot(bevel,VIEW),0.,1.),3.);
 // Cloth catches a broad grazing highlight, polished metal a sharper one.
 float nap=smoothstep(.54,.88,rough)*(1.-metal)*rim;
 vec3 sky_fill=paint*(.12+.64*metal*bounce)+bounce*(.035+.13*metal)*rim;
 // Let upward-facing plate catch the bright sky. The lower half
 // reflects much darker ground, keeping the edge of the visor legible.
 if(livery>0){
  float horizon_band=smoothstep(-.11,.27,ray.y);
  sky_fill+=metal*openness*(.085+.32*horizon_band)*bounce*sqrt(max(paint,vec3(0.)));
 }
 vec3 world_normal=mat3(INV_VIEW_MATRIX)*bevel;
 // A vertical strategy camera sees mostly shoulders, helmets and
 // backs. Keep bounced skylight on those faces as normal maps shrink.
 if(PROJECTION_MATRIX[3][3]>.5 && !portrait){
  float up=smoothstep(-.21,.76,world_normal.y);
  vec3 reflection=vec3(.77,.88,1.)*(.085*rim+.07*metal*up);
  sky_fill+=reflection+paint*(.15+.24*up);
  if(livery>0){
   // At map scale the sky fills much of the helmet. Let the tunic
   // contribute a warm or cool reflection below that horizon.
   vec3 dyed_light=ember?vec3(.76,.16,.08):vec3(.09,.42,.78);
   float shoulder=metal*openness*smoothstep(-.42,.16,world_normal.y);
   // The helmet and pauldrons occupy most of a distant soldier.
   // Preserve faction contrast where the coat shrinks below a pixel.
   float far_view=smoothstep(16.,34.,2./PROJECTION_MATRIX[1][1]);
   sky_fill+=dyed_light*shoulder*(.115+.16*rim+far_view*(.32+.26*up));
   sky_fill+=vec3(.72,.85,1.)*up*(.064+.13*rim)*metal;
   sky_fill+=dyed_light*enamel*(.21+.46*far_view);
   sky_fill+=paint*textile*(.58+.32*up)+dyed_light*textile*far_view*.38;
  }else if(coat.r>0.){
   // The dyed saddlecloth remains legible between the hide and rider.
   vec3 wool=ember?vec3(.83,.09,.04):vec3(.025,.42,.76);
   sky_fill+=wool*textile*(.48+.22*up);
  }
 }
 if(coat.r>0.){
  // Narrow highlights on guard hairs separate the cannon bone
  // from the shadow beneath it, even on the shaded side of a hill.
  float grazing=1.-clamp(dot(bevel,VIEW),0.,1.);
  float shin=1.-smoothstep(.28,.97,COLOR.a);
  float fill=grazing*grazing*(.32+.68*smoothstep(-.55,.66,world_normal.y));
  sky_fill+=vec3(.152,.163,.18)*fill*(.32+.31*shin)*COLOR.g;
  sky_fill+=sqrt(max(paint,vec3(0.)))*vec3(.066,.051,.034)*shin;
 }
 float horizon=1.-abs(world_normal.y);
 vec3 wrap=vec3(.15,.186,.225)*horizon+vec3(.147,.093,.057)*max(0.,-world_normal.y);
 sky_fill+=paint*wrap*(1.-.74*metal);
 sky_fill+=paint*vec3(.073,.041,.028)*skin*(.4+horizon);
 EMISSION=(sky_fill+sqrt(max(paint,vec3(0.)))*nap*.19)*(.24+.76*openness);
}
