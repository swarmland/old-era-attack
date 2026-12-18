shader_type sky;
#include "res://render/shaders/sky_light.gdshaderinc"
void sky(){
 COLOR=sky_light(normalize(EYEDIR),0.);
}
