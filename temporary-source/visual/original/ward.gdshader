shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

void fragment() {
 vec2 p = abs(UV * 2.0 - 1.0);
 float boundary = max(max(p.x,p.y), (p.x+p.y)*0.53);
 float rim = smoothstep(0.92,0.99,boundary);
 float thread = 1.0-smoothstep(0.004,0.018,abs(boundary-0.88));
 float crest = 1.0-smoothstep(0.006,0.023,abs(p.x*1.3+p.y-0.39));
 float ring = 1.0-smoothstep(0.004,0.019,abs(length(p*vec2(1.14,1.0))-0.48));
 float ink = max(max(rim,thread),max(crest,ring));
 ALBEDO = mix(vec3(0.10,0.59,0.83),vec3(0.86,0.98,1.0),ink);
 EMISSION = vec3(0.20,0.55,0.77)*ink;
 ALPHA = (0.14+0.27*pow(boundary,4.0)+0.55*ink)*(1.0-smoothstep(0.986,1.0,boundary));
}
