shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
varying flat float age;
varying flat float seed;
varying flat float travel;
varying flat float life;

void vertex(){
 // Billows follow the same moving axis as the core. A short jet has
 // smaller billows so that it cannot obscure the mouth and the whole den.
 age=INSTANCE_CUSTOM.x;
 float i=UV2.x;
 seed=fract(INSTANCE_CUSTOM.y+i*.618034);
 vec3 path=-MODEL_MATRIX[2].xyz;
 travel=(i+.45)/16.;
 life=age-.234*travel;
 float sweep=seed*6.283+age*4.;
 float size=(.25+travel*.82)*(.77+.37*seed)*clamp(length(path)*.21,.62,1.);
 vec3 point=MODEL_MATRIX[3].xyz+path*(travel-.5);
 point+=size*(MODEL_MATRIX[0].xyz*sin(sweep)+MODEL_MATRIX[1].xyz*cos(sweep))*(.17+.34*life);
 point.y+=size*life*life*.76;
 point+=mat3(INV_VIEW_MATRIX)*vec3((UV*2.-1.)*size*(.86+.71*life),0.);
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(point,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float r=length(q);
 vec2 uv=q*.089+vec2(seed,seed*.79-.18*age);
 float curl=texture(noise_map,uv).r;
 float ash=texture(noise_map,uv*2.2+vec2(curl*.13,-age*.06)).r;
 float gas=1.-r+.91*(curl-.5)+.52*(ash-.5);
 float burn=smoothstep(.11,.79,gas-.74*life);
 vec3 fire=mix(vec3(.92,.124,.012),vec3(1.,.81,.32),burn*burn);
 vec3 smoke=mix(vec3(.119,.093,.087),vec3(.53,.396,.302),ash);
 ALBEDO=mix(smoke,fire,smoothstep(.04,.48,burn));
 float pulse=smoothstep(-.055,.065,life)*(1.-smoothstep(.38,.765,life));
 ALPHA=pulse*smoothstep(.03,.51,gas)*(1.-smoothstep(.59,1.,r))*(.19+.52*burn);
}
