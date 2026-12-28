shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform float age;
varying vec2 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 float bank=abs(point.x-1.45*sin(point.y*.24));
 float r=length((UV-.5)*2.)+.015*sin(point.y*19.+point.x*11.);
 float crest=.15+.8*sqrt(age);
 float ring=1.-smoothstep(.005,.055,abs(r-crest));
 float trail=1.-smoothstep(.0,.032,abs(r-crest+.15));
 ALBEDO=vec3(.77,.98,1.);
 ALPHA=(ring*.71+trail*.31)*(1.-age)*(1.-smoothstep(1.96,2.3,bank));
}
