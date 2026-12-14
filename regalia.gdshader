shader_type spatial;
render_mode cull_disabled;
uniform sampler2D lion : source_color,filter_linear_mipmap,repeat_disable;
uniform bool ember;
uniform vec3 stone : source_color;
varying vec3 point;
void vertex(){ point=VERTEX; }
void fragment(){
 if(!FRONT_FACING) NORMAL=-NORMAL;
 vec3 pigment=texture(lion,UV).rgb;
 float gild=smoothstep(.035,.19,pigment.r-pigment.b);
 vec3 cloth=ember?vec3(.39,.016,.008):vec3(.009,.148,.195);
 vec3 enamel=mix(cloth*(.43+pigment.g*4.),pigment,gild);
 vec3 color=UV.x<1.5?enamel:(UV.x<2.5?vec3(.73,.418,.124):(UV.x<3.5?vec3(.55,.61,.66):vec3(.074,.035,.023)));
 float rim=pow(1.-abs(dot(VIEW,NORMAL)),3.);
 float grain=sin(610.*point.x+sin(point.y*50.)+3.*sin(33.*point.y));
 bool lining=UV.x>6.5;
 if(lining){
  // Bookmatched oak with inset bronze bands on the inside of the crest.
  float u=abs(point.x)+.008*sin(11.*point.y);
  float rings=sin(u*156.+sin(u*91.+point.y*9.)*2.3);
  float joint=smoothstep(.0,.04,abs(fract(9.*point.x+.5)-.5));
  color=vec3(.32,.153,.061)*(.92+.11*rings+.06*grain)*(.52+.48*joint);
  float strap=abs(abs(point.y)-.15);
  if(strap<.021) color=vec3(.45,.254,.113)*(.65+.35*smoothstep(.015,.02,strap));
 }else if(UV.x>5.5) color=vec3(.18,.235,.28)*(.93+.07*grain);
 else if(UV.x>4.5) color=stone*(1.5+rim);
 else if(UV.x>1.5) color*=.91+.09*grain;

 ALBEDO=color;
 METALLIC=UV.x<1.5?.2+.55*gild:(UV.x>3.5 && UV.x<5.5?0.:.82);
 ROUGHNESS=UV.x<1.5?.48-.2*gild:.32;
 if(lining){
  METALLIC=abs(abs(point.y)-.15)<.021?.72:.02;
  ROUGHNESS=.69;
 }
 EMISSION=color*((lining?.45:.17)+.39*rim);
 if(UV.x>4.5 && UV.x<5.5) EMISSION+=stone*(.68+.32*sin(TIME*2.));
 if(METALLIC>.6) EMISSION+=color*.34*smoothstep(.18,.73,reflect(-VIEW,NORMAL).y);
}
