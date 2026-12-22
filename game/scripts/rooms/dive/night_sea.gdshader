shader_type sky;
// Open water: bright above, black below (see night_sea.gdshaderinc).
#include "res://scripts/rooms/dive/night_sea.gdshaderinc"

void sky(){
	COLOR = sea_color(EYEDIR, true);
}
