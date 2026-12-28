uniform sampler2D track_map : repeat_disable,filter_linear;
uniform vec2 track_origin;
uniform float track_span;
uniform bool show_tracks;
float pressure_at(vec2 p){
 if(!show_tracks) return 0.;
 vec2 uv=(p-track_origin)/track_span;
 vec2 edge=abs(uv-.5);
 return textureLod(track_map,uv,0.).r*(1.-smoothstep(.47,.5,max(edge.x,edge.y)));
}
