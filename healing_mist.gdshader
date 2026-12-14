shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

float hash21(vec2 p) {
 vec3 t = fract(p.xyx*vec3(0.1031,0.1030,0.0973));
 t += dot(t,t.yzx+33.33);
 return fract((t.x+t.y)*t.z);
}

float mist(vec2 p) {
 vec2 cell = floor(p);
 vec2 u = smoothstep(vec2(0.0),vec2(1.0),fract(p));
 return mix(mix(hash21(cell),hash21(cell+vec2(1,0)),u.x),
            mix(hash21(cell+vec2(0,1)),hash21(cell+vec2(1)),u.x),u.y);
}

void fragment() {
 vec2 p = UV*2.0-1.0;
 vec2 drift = vec2(TIME*0.12,-TIME*0.06);
 float f = 0.6*mist(p*3.5+drift)+0.3*mist(p*7.0-drift)+0.1*mist(p*15.0+drift);
 ALBEDO = mix(vec3(0.19,0.58,0.78),vec3(0.85,1.0,0.97),f);
 ALPHA = 0.51*smoothstep(0.19,0.83,f)*(1.0-smoothstep(0.45,1.0,length(p)+0.32*(0.5-f)));
}
