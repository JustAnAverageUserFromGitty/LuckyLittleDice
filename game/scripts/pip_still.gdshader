shader_type canvas_item;
// Any other picture of Pip: the picture stays as it is, only the body breathes.
#include "res://scripts/pip_pose.gdshaderinc"
void vertex(){VERTEX=posed(VERTEX);}
