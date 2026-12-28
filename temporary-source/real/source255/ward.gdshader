shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float remaining=1.;
uniform float impact=0.;

float stroke(float d,float width,float aa){
 return 1.-smoothstep(width,width+aa,abs(d));
}

void fragment(){
 vec2 uv=UV*2.-1.;
 vec2 p=abs(uv);
 float aa=clamp(fwidth(uv.x)+fwidth(uv.y),.002,.045);
 float boundary=max(max(p.x,p.y),(p.x+p.y)*.53);
 float rim=smoothstep(.92,.99,boundary);
 float thread=stroke(boundary-.88,.004,aa);
 float crest=stroke(p.x*1.3+p.y-.39,.008,aa);
 float radius=length(uv*vec2(1.14,1.));
 float ring=stroke(radius-.48,.007,aa);
 // Engraved double border, with a travelling glint on each quadrant.
 float weave=abs(p.x-p.y);
 float knot=stroke(abs(weave-.162)+abs(boundary-.805)-.091,.007,aa);
 float ink=max(max(rim,thread),max(knot,max(crest,ring)));
 float flare=exp(-12.*abs(radius-(1.-impact)*1.61))*impact;
 float glint=pow(.5+.5*cos((p.x-p.y)*8.-TIME*3.6),5.);
 float end=1.-smoothstep(.0,.19,remaining);
 vec3 sky=mix(vec3(.078,.44,.69),vec3(.25,.82,.92),1.-boundary);
 vec3 gold=vec3(1.,.78,.38);
 ALBEDO=mix(sky,mix(vec3(.82,.96,1.),gold,end),ink);
 EMISSION=vec3(.13,.42,.56)*ink*(.62+.38*glint)+gold*flare;
 ALPHA=(.072+.29*pow(boundary,4.)+.61*ink+.22*flare)*(1.-smoothstep(.986,1.,boundary));
}
