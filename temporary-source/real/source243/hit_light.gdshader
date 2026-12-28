shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform vec4 source_point;
uniform vec3 light_tint;

void fragment(){
 // Reuse the visible scattering light. A distant or occluded event
 // supplies no direction, leaving only a brief warm edge on the model.
 vec3 delta=(VIEW_MATRIX*vec4(source_point.xyz,1.)).xyz-VERTEX;
 float range_sq=max(.001,source_point.w*source_point.w);
 float facing=max(0.,dot(NORMAL,normalize(delta+vec3(.0001))));
 float falloff=1.-smoothstep(.05,1.,dot(delta,delta)/range_sq);
 float edge=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),2.);
 ALBEDO=mix(vec3(.85,.344,.116),light_tint,falloff*.54);
 ALBEDO=mix(ALBEDO,vec3(1.,.82,.51),edge*.85);
 // Preserve the material through the centre. Pick out the silhouette
 // of each struck unit against the low, warm spell light.
 float distant=PROJECTION_MATRIX[3][3];
 // At command distance narrow rim highlights fall between pixels.
 // Broaden the reflected light over grazing facets on the struck mesh.
 float rim=smoothstep(.035-.02*distant,.64-.33*distant,edge);
 ALBEDO=mix(ALBEDO,vec3(1.,.95,.74),rim*.72);
 ALPHA=min(.94,.012+.035*distant+(.66-.09*distant)*rim+.13*falloff*facing);
}
