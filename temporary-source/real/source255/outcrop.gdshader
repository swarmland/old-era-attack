shader_type spatial;
render_mode cull_disabled;
uniform sampler2D cliff_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_nor_gl : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
varying vec3 site;
varying float cavity;

void vertex(){
 // Vary the rake of the exposed beds while keeping the buried skirt fixed.
 vec2 origin=MODEL_MATRIX[3].xz;
 vec2 seed=fract(origin*vec2(.149,.317)+origin.yx*.213);
 float h=max(VERTEX.y,0.);
 float scale=.71+.26*seed.x;
 float shear=.24*(seed.y-.5);
 VERTEX.x+=shear*h;
 VERTEX.y*=scale;
 NORMAL=normalize(vec3(NORMAL.x,(NORMAL.y-shear*NORMAL.x)/scale,NORMAL.z));
 site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 cavity=UV2.x;
}

void fragment(){
 vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
 vec3 w=n*n;
 w*=w;
 w/=max(dot(w,vec3(1.)),.001);
 // Project a continuous weathering layer across the separate stones.
 vec3 p=site*.34;
 p.y-=.17*p.x+.08*p.z;
 vec2 x=vec2(p.z,-p.y);
 vec2 y=vec2(p.x,-p.z);
 vec2 z=vec2(p.x,-p.y);
 vec3 strata=texture(cliff_diff,x).rgb*w.x+texture(cliff_diff,y).rgb*w.y+texture(cliff_diff,z).rgb*w.z;
 vec2 a=texture(cliff_nor_gl,x).rg*2.-1.;
 vec2 b=texture(cliff_nor_gl,y).rg*2.-1.;
 vec2 c=texture(cliff_nor_gl,z).rg*2.-1.;
 vec3 bump=vec3(0.,-a.y,a.x)*w.x+vec3(b.x,0.,-b.y)*w.y+vec3(c.x,-c.y,0.)*w.z;
 vec3 face=normalize(n+1.27*(bump-dot(bump,n)*n));
 NORMAL=mat3(VIEW_MATRIX)*face;
 float grain=texture(noise_map,(site.xz+site.y*vec2(.51,.71))*1.39).r;
 float patches=texture(noise_map,(site.xz+site.y*vec2(-.74,.42))*.29).r;
 float root=1.-smoothstep(.08,.74,site.y+.38*(grain-.5));
 float ledge=smoothstep(.19,.87,face.y);
 float moss=smoothstep(.49,.69,patches*.66+grain*.34+.15*root+.12*ledge-.054*site.y);
 vec3 rock=mix(vec3(.415,.426,.43),COLOR.rgb,.31)*(.19+1.62*strata);
 vec3 growth=mix(vec3(.115,.137,.068),vec3(.42,.456,.237),grain);
 rock=mix(rock,growth*(.46+strata),.83*moss);
 ALBEDO=rock*(1.-.44*root)*(1.-.52*cavity)*(.81+.36*grain);
 ROUGHNESS=.83+.14*moss;
 SPECULAR=.24;
}
